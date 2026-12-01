class_name HandMap
extends RefCounted
## 手で作ったマップ（docs/hand-map.md）。文字の格子（1 文字 1 マス、1 行が盤の 1 行）から盤面（Board）を作る。
##
## マップは盤の形だけを持つ（地形、本陣、結晶泉、中ボス、置く物）。初期位置と部隊は戦いの定義（Scenario）が持つ。
## 同じマップを、初期位置を変えて使い回せるようにするため。

## 文字の格子が盤にできない理由（problems() の並び）。
enum Problem {
	EMPTY,  ## 行が無い、または空の行がある
	RAGGED,  ## 行の長さがそろっていない
	UNKNOWN_CHAR,  ## 決まっていない文字がある
	HQ_COUNT,  ## 本陣（1 と 2）が 1 つずつでない
	MID_BOSS_COUNT,  ## 中ボスが 0 か 2 でない
	PORTAL_PAIR,  ## ポータルの文字が、ちょうど 2 マスずつでない
	HQ_NOT_CONNECTED,  ## 本陣どうしが歩いてつながっていない
	MID_BOSS_UNREACHABLE,  ## 本陣から歩いて行けない中ボスがいる
	STRONGHOLD_COUNT,  ## 拠点の場所（H）が 2 つ以上ある
	STRONGHOLD_UNUSABLE,  ## 拠点の場所（H）に拠点を置けない（中ボスの縄張りの中、またはどちらかの本陣から歩いて行けない）
}

const PLAIN := "."
const OBSTACLE := "#"
const FOREST := "F"
const FONT := "*"
const HQ_PLAYER1 := "1"
const HQ_PLAYER2 := "2"
const MID_BOSS := "M"
const BARREL := "B"
const SPRING := "S"
const BATTERY := "C"
## 対戦モードだけの砲台（地形は平地。対戦モードの戦いの定義（Scenario.on_map の for_versus）でだけ砲台になる。話では、ただの平地。
## 話と同じマップに、話の盤を変えずに砲台を置くため。docs/hand-map.md）。
const VERSUS_BATTERY := "V"
## 対戦モードだけの通り道（対戦モードの戦いの定義では平地。話では障害物。話と同じマップに、話の盤を変えずに対戦モードの道を開けるため。docs/hand-map.md）。
const VERSUS_PASS := "P"
## 拠点の場所（地形は平地。拠点が入の対戦でだけ拠点になる。無ければ道のりから選ぶ。docs/map-objects.md の「拠点」）。
const STRONGHOLD := "H"
## 中ボスは、関わりのある聖遺物が番号で決まる（Relics.OF_BOSS）ので、0 か 2 体だけ（docs/neutral-mid-boss.md）。
const MID_BOSS_COUNTS: Array[int] = [0, 2]

var rows: PackedStringArray
var size := Vector2i.ZERO


## rows（上の行から）のマップ。盤にできるかは problems() で調べる。
func _init(map_rows: PackedStringArray) -> void:
	rows = map_rows
	if not rows.is_empty():
		size = Vector2i(rows[0].length(), rows.size())


## 盤にできない理由の一覧。空なら make_board() が盤を返す。並びは Problem の順で、同じ理由は 1 回だけ。
## 形の理由（EMPTY〜PORTAL_PAIR）があれば、つながりは調べない。
func problems() -> Array[Problem]:
	var found: Array[Problem] = []
	if rows.is_empty() or Array(rows).any(func(row: String) -> bool: return row.is_empty()):
		return [Problem.EMPTY]
	if Array(rows).any(func(row: String) -> bool: return row.length() != size.x):
		return [Problem.RAGGED]
	var counts := {}
	for row in rows:
		for c in row:
			counts[c] = counts.get(c, 0) + 1
	for c: String in counts:
		if not _is_known(c):
			found.append(Problem.UNKNOWN_CHAR)
			break
	if counts.get(HQ_PLAYER1, 0) != 1 or counts.get(HQ_PLAYER2, 0) != 1:
		found.append(Problem.HQ_COUNT)
	if not MID_BOSS_COUNTS.has(counts.get(MID_BOSS, 0)):
		found.append(Problem.MID_BOSS_COUNT)
	for c: String in counts:
		if _is_portal(c) and counts[c] != 2:
			found.append(Problem.PORTAL_PAIR)
			break
	if counts.get(STRONGHOLD, 0) > 1:
		found.append(Problem.STRONGHOLD_COUNT)
	if not found.is_empty():
		return found
	var board := _build(true)  # 対戦モードの物も置いた形で調べる（拠点は対戦モードでだけ置くので）
	var story := _build(false)  # 対戦モードだけの通り道（VERSUS_PASS）が障害物の、話の形でも通じること
	if not board.is_reachable(board.hq_cells[0], board.hq_cells[1]) or not story.is_reachable(story.hq_cells[0], story.hq_cells[1]):
		found.append(Problem.HQ_NOT_CONNECTED)
	for cell in board.mid_boss_cells:
		if not board.is_reachable(board.hq_cells[0], cell):
			found.append(Problem.MID_BOSS_UNREACHABLE)
			break
	var site := board.stronghold_site
	if site != Board.NO_CELL and (not Stronghold.can_hold(board, site)
			or not board.is_reachable(board.hq_cells[0], site) or not board.is_reachable(board.hq_cells[1], site)):
		found.append(Problem.STRONGHOLD_UNUSABLE)
	return found


## 拠点の場所（H）のマス。無ければ Board.NO_CELL。
func stronghold_site() -> Vector2i:
	for y in rows.size():
		var x := rows[y].find(STRONGHOLD)
		if x >= 0:
			return Vector2i(x, y)
	return Board.NO_CELL


func is_valid() -> bool:
	return problems().is_empty()


## マップの盤面。盤にできなければ null。毎回、新しい盤を作る。
## for_versus なら、対戦モードだけの物（VERSUS_BATTERY）も置き、VERSUS_PASS を平地にする。偽なら、VERSUS_BATTERY は平地、VERSUS_PASS は障害物。
func make_board(for_versus := false) -> Board:
	return _build(for_versus) if is_valid() else null


## 対戦モードだけの物（VERSUS_BATTERY・VERSUS_PASS）があるか。
func has_versus_objects() -> bool:
	return Array(rows).any(func(row: String) -> bool: return row.contains(VERSUS_BATTERY) or row.contains(VERSUS_PASS))


func _build(for_versus := false) -> Board:
	var board := Board.new(size)
	board.hq_cells = [Board.NO_CELL, Board.NO_CELL]
	var portals := {}
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			var c := rows[y][x]
			match c:
				OBSTACLE:
					board.set_terrain(cell, Terrain.Type.OBSTACLE)
				FOREST:
					board.set_terrain(cell, Terrain.Type.FOREST)
				FONT:
					board.set_terrain(cell, Terrain.Type.FONT)
					board.font_cells.append(cell)
				HQ_PLAYER1:
					board.hq_cells[Unit.Side.PLAYER1] = cell
				HQ_PLAYER2:
					board.hq_cells[Unit.Side.PLAYER2] = cell
				MID_BOSS:
					board.mid_boss_cells.append(cell)
				BARREL:
					board.add_barrel(cell)
				SPRING:
					board.add_spring(cell)
				BATTERY:
					board.battery_spots.append(cell)
					board.add_battery(cell)
				VERSUS_BATTERY:
					if for_versus:
						board.battery_spots.append(cell)
						board.add_battery(cell)
				VERSUS_PASS:
					if not for_versus:
						board.set_terrain(cell, Terrain.Type.OBSTACLE)
				STRONGHOLD:
					board.stronghold_site = cell
				_:
					if _is_portal(c):
						if portals.has(c):
							board.add_portal_pair(portals[c], cell)
						else:
							portals[c] = cell
	return board


static func _is_portal(c: String) -> bool:
	return c >= "a" and c <= "z"


static func _is_known(c: String) -> bool:
	return _is_portal(c) or [
		PLAIN, OBSTACLE, FOREST, FONT, HQ_PLAYER1, HQ_PLAYER2, MID_BOSS, BARREL, SPRING, BATTERY, VERSUS_BATTERY, VERSUS_PASS, STRONGHOLD,
	].has(c)
