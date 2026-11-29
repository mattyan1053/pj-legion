class_name Movement
extends RefCounted
## 駒の移動範囲と、そこまでの道。
##
## - 入るのに使う移動力は地形で決まる（平地・結晶泉 1、森 2）。合計が移動力以下のマスへ行ける。
##   森を歩く特性の駒は、森にも 1 で入る（Unit.move_cost）
## - 障害物、起爆樽、敵の駒のいるマスは通れない
## - 味方の駒のいるマスは通り抜けられるが、そこで止まることはできない
## - 敵の支配領域（ZOC）のマスには入れるが、そこで止まる（その先へは進めない）。
##   ただし、いま立っているマスが敵の ZOC でも、最初の 1 歩は踏み出せる。
##   ZOC で止まらない特性の駒（Unit.ignores_zoc）は、敵の ZOC を無いものとして進む
## - 大きい駒（docs/big-monsters.md）は、占めるマスがどれも通れるところだけを進む（_search_big）。ポータルは使わない
## - 巡航（攻撃を諦める移動）は移動力が 2 倍
## - 移動（MoveAction）はポータルを越えない。ポータルの転移は別の行動（WarpAction）で、転移のあと残りの移動力で続けて動ける。
## - 「転移も使えばどこまで行けるか」を知りたいとき（CPU の見積もり、脅威範囲、中立の駒）は through_portals を真にする。
##   ポータルのマスからは、対になるポータルへ移動力を使わずに移れる（行き先に駒がいなく、ポータルのマスに止まれるとき）。
##   道の中でポータルの対が続けて並んでいたら、そこは転移（Battle.portal_exit で見分ける）。route() が行動の列に直す


## 移動に使える移動力。動けない駒（Unit.is_rooted。糸針と、絡みの付いた駒）は 0。
static func budget(unit: Unit, cruise: bool) -> int:
	if unit.is_rooted():
		return 0
	return unit.move_range() * 2 + unit.cruise_bonus if cruise else unit.move_range()


## いまの行動の残りの移動力（転移のあと、続けて動くとき）。もう巡航で動いていれば、巡航の移動力から数える。
## まだ動いていない駒では budget と同じ。
static func budget_left(unit: Unit, cruise: bool) -> int:
	return budget(unit, cruise or unit.cruised) - unit.move_spent


## いまの行動で、移動（MoveAction）1 回で止まれるマスと、そこまでに使う移動力の最小値（残りの移動力の中。ポータルは越えない）。
## いまのマス（0）も含む。続けて動ける・まだ動いていない駒のほかでも、移動力だけで答える（動けるかどうかは MoveAction が見る）。
static func reachable_now(battle: Battle, unit: Unit, cruise := false) -> Dictionary:
	return search_now(battle, unit, cruise).stops()


## reachable_now の探索の結果そのもの（道の親も含む。MoveAction と UnitOptions が使う）。
static func search_now(battle: Battle, unit: Unit, cruise := false) -> Search:
	return _search(battle, unit, budget_left(unit, cruise), [], false)


## 行動の始めから（移動力をまるごと使えるとして）止まれるマスと、そこまでに使う移動力の最小値。Vector2i -> int。いまのマス（0）も含む。
## through_portals が真なら、ポータルの転移も使う（移動と転移を続けた行き先）。
static func reachable(battle: Battle, unit: Unit, cruise := false, through_portals := false) -> Dictionary:
	return _search(battle, unit, budget(unit, cruise), [], through_portals).stops()


## starts のどのマスからでも動き出せるとしたときに、止まれるマスと、そこまでに使う移動力の最小値（starts のマスは 0）。
## 「どこかで止まったあと、もう一度動く」ときの範囲を、1 回の探索で出す（脅威範囲。docs/threat-range.md）。
## starts のどのマスでも、いまのマスと同じに扱う（敵の ZOC でも最初の 1 歩は踏み出せる）。駒のいまのマスは空いているものとする。
static func reachable_from_any(
	battle: Battle, unit: Unit, starts: Array[Vector2i], cruise := false, through_portals := false
) -> Dictionary:
	return _search(battle, unit, budget(unit, cruise), starts, through_portals).stops()


## 行動の始めから、いまのマスから to までの道（両端を含む）。行けなければ空。
## 同じ移動力で行ける道がいくつかあるときも、毎回同じ道を返す。
static func path_to(battle: Battle, unit: Unit, to: Vector2i, cruise := false, through_portals := false) -> Array[Vector2i]:
	return _search(battle, unit, budget(unit, cruise), [], through_portals).path(to)


## 行動の始めからの移動範囲の探索の結果そのもの（止まれないマスと、道の親も含む）。
## 通常の移動と巡航の範囲を 1 回の探索で分けたいときに使う（CPU の見積もり）。
static func search(battle: Battle, unit: Unit, cruise := false, through_portals := false) -> Search:
	return _search(battle, unit, budget(unit, cruise), [], through_portals)


## 行動の始めから、移動と転移を続けて to へ行く行動の列（MoveAction と WarpAction。Battle.apply に順に渡せる）。
## 道は path_to(through_portals = 真) と同じ。転移の前後の、1 歩も歩かない区間の移動は入れない（ポータルの上から転移するなど）。
## 動かない（to がいまのマス）なら、動かない移動 1 つ。行けなければ空。
static func route(battle: Battle, unit: Unit, to: Vector2i, cruise := false) -> Array[BattleAction]:
	var actions: Array[BattleAction] = []
	var path := path_to(battle, unit, to, cruise, true)
	if path.is_empty():
		return actions
	var leg_start := path[0]
	for i in range(1, path.size()):
		if battle.portal_exit(path[i - 1]) == path[i]:
			if path[i - 1] != leg_start:
				actions.append(MoveAction.new(unit.id, path[i - 1], cruise))
			actions.append(WarpAction.new(unit.id))
			leg_start = path[i]
	if to != leg_start or actions.is_empty():
		actions.append(MoveAction.new(unit.id, to, cruise))
	return actions


## 探索の結果。cost は通れるマス（味方のいるマスも含む）までの移動力の最小値、parent は道の 1 つ前のマス。
class Search:
	var cost: Dictionary[Vector2i, int] = {}
	var parent: Dictionary[Vector2i, Vector2i] = {}
	## ほかの駒のいるマス（通れても、止まれない）。
	var occupied: Dictionary[Vector2i, Unit] = {}
	## 探し始めたマス。
	var starts: Dictionary[Vector2i, bool] = {}
	## 大きい駒（docs/big-monsters.md）の探索で、占めるマスのどれかにほかの駒がいる左上（通れても、止まれない）。
	var crowded: Dictionary[Vector2i, bool] = {}

	## 始めのマスから to までの道（両端を含む）。止まれなければ空。
	func path(to: Vector2i) -> Array[Vector2i]:
		var result: Array[Vector2i] = []
		if not cost.has(to) or not can_stop(to):
			return result
		var cell := to
		result.append(cell)
		while not starts.has(cell):
			cell = parent[cell]
			result.append(cell)
		result.reverse()
		return result

	func can_stop(cell: Vector2i) -> bool:
		return not occupied.has(cell) and not crowded.has(cell)

	## 止まれるマスと、そこまでの移動力。
	func stops() -> Dictionary:
		var result := {}
		for cell in cost:
			if can_stop(cell):
				result[cell] = cost[cell]
		return result


## 通れるマスを、移動力の少ない順に広げる（ダイクストラ法）。味方のいるマスも通る。
## 同じ移動力のマスは見つけた順に広げるので、結果は毎回同じになる。
##
## 移動力は小さい整数なので、候補は移動力ごとの列に入れる。列の中は見つけた順に並ぶので、
## 「移動力の小さい順、同じなら見つけた順」に取り出すことになる。
## 駒の位置と敵の支配領域は、始めに 1 回だけ表にする（マスごとに全部の駒を調べない）。
static func _search(battle: Battle, unit: Unit, limit: int, from: Array[Vector2i], through_portals: bool) -> Search:
	var found := Search.new()
	limit = maxi(limit, 0)
	through_portals = through_portals and not unit.is_rooted()  # 動けない駒は、ポータルでも動かない
	var board := battle.board
	var enemy_zoc: Dictionary[Vector2i, bool] = {}
	var stopped_by_zoc := not unit.ignores_zoc()
	for other in battle.units:
		if other == unit:
			continue
		if other.size == 1:
			found.occupied[other.cell] = other
		else:
			for cell in other.cells():
				found.occupied[cell] = other
		if stopped_by_zoc and other.side != unit.side and other.exerts_zoc():
			if other.size == 1:
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if dx != 0 or dy != 0:
							enemy_zoc[other.cell + Vector2i(dx, dy)] = true
			else:
				for cell in Footprint.ring(other.cell, other.size):
					enemy_zoc[cell] = true
	if unit.size > 1:
		_search_big(battle, unit, limit, from, found, enemy_zoc)
		return found
	var occupied := found.occupied
	var cost := found.cost
	var parent := found.parent
	var starts := found.starts
	for cell in (from if not from.is_empty() else [unit.cell] as Array[Vector2i]):
		starts[cell] = true
	var done: Dictionary[Vector2i, bool] = {}
	var queues: Array[Array] = []
	for i in limit + 1:
		queues.append([] as Array[Vector2i])
	for cell in starts:
		cost[cell] = 0
		queues[0].append(cell)
	for spent in limit + 1:
		var queue: Array[Vector2i] = queues[spent]
		var head := 0
		# 転移（移動力 0）は、いま見ている列の後ろに足される。
		while head < queue.size():
			var cell := queue[head]
			head += 1
			if done.has(cell):
				continue
			done[cell] = true
			# 敵の ZOC に入ったマスからは先へ進めない（出発したマスだけは別）。
			if not starts.has(cell) and enemy_zoc.has(cell):
				continue
			# 行き先。ポータルの転移（移動力 0。through_portals のときだけ）を先に、そのあと上下左右。
			# 転移できるのは、行き先に駒（陣営を問わない。自分も含む）がいなくて（Battle.portal_exit と同じ）、
			# ポータルのマスに止まれる（ほかの駒がいない）ときだけ（WarpAction は、止まってから使う）。
			var exit := board.portal_exit(cell) if through_portals else Board.NO_CELL
			if starts.has(exit) or occupied.has(exit) or occupied.has(cell):
				exit = Board.NO_CELL
			for i in range(0 if exit != Board.NO_CELL else 1, 5):
				var next := exit if i == 0 else cell + Board.DIRECTIONS[i - 1]
				if done.has(next):
					continue  # もう広げたマス。これより安くは入れない
				var step := unit.move_cost(board, next)
				if step < 0:
					continue
				var occupant: Unit = occupied.get(next)
				if occupant != null and occupant.is_enemy_of(unit):
					continue
				var next_cost := spent if next == exit else spent + step
				if next_cost > limit or cost.get(next, limit + 1) <= next_cost:
					continue
				cost[next] = next_cost
				parent[next] = cell
				queues[next_cost].append(next)
	return found


## 大きい駒（大きさ 2・3）の探索。左上のマスを広げる。ポータルは使わない（転移できない）。
## 1 歩は、占めるマスがどれも入れて（盤の中、入れる地形、物が無い）、敵の駒がいないこと。使う移動力は、占めるマスのうち入るのにいちばん掛かるマスのぶん。
## 占めるマスのどれかが敵の ZOC に入ったら、その先へは進めない（出発したマスだけは別）。占めるマスのどれかにほかの駒がいれば、通れても止まれない。
static func _search_big(battle: Battle, unit: Unit, limit: int, from: Array[Vector2i], found: Search, enemy_zoc: Dictionary[Vector2i, bool]) -> void:
	var board := battle.board
	var size := unit.size
	var occupied := found.occupied
	var cost := found.cost
	var parent := found.parent
	var starts := found.starts
	for cell in (from if not from.is_empty() else [unit.cell] as Array[Vector2i]):
		starts[cell] = true
	var step_of: Dictionary[Vector2i, int] = {}  # 左上 -> 入るのに使う移動力（入れなければ -1）
	var in_zoc: Dictionary[Vector2i, bool] = {}
	var done: Dictionary[Vector2i, bool] = {}
	var queues: Array[Array] = []
	for i in limit + 1:
		queues.append([] as Array[Vector2i])
	for cell in starts:
		cost[cell] = 0
		queues[0].append(cell)
		_note_big(unit, board, cell, size, occupied, enemy_zoc, step_of, in_zoc, found.crowded)
	for spent in limit + 1:
		var queue: Array[Vector2i] = queues[spent]
		var head := 0
		while head < queue.size():
			var cell := queue[head]
			head += 1
			if done.has(cell):
				continue
			done[cell] = true
			if not starts.has(cell) and in_zoc.has(cell):
				continue
			for direction in Board.DIRECTIONS:
				var next: Vector2i = cell + direction
				if done.has(next):
					continue
				if not step_of.has(next):
					_note_big(unit, board, next, size, occupied, enemy_zoc, step_of, in_zoc, found.crowded)
				var step := step_of[next]
				if step < 0:
					continue
				var next_cost := spent + step
				if next_cost > limit or cost.get(next, limit + 1) <= next_cost:
					continue
				cost[next] = next_cost
				parent[next] = cell
				queues[next_cost].append(next)


## 左上 anchor に立つときの、入るのに使う移動力（入れなければ -1）、ZOC に入るか、ほかの駒と重なるかを控える。
static func _note_big(
	unit: Unit, board: Board, anchor: Vector2i, size: int, occupied: Dictionary[Vector2i, Unit],
	enemy_zoc: Dictionary[Vector2i, bool], step_of: Dictionary[Vector2i, int], in_zoc: Dictionary[Vector2i, bool],
	crowded: Dictionary[Vector2i, bool]
) -> void:
	var step := 0
	for cell in Footprint.cells(anchor, size):
		var into := unit.move_cost(board, cell)
		var occupant: Unit = occupied.get(cell)
		if into < 0 or (occupant != null and occupant.is_enemy_of(unit)):
			step_of[anchor] = -1
			return
		step = maxi(step, into)
		if occupant != null:
			crowded[anchor] = true
		if enemy_zoc.has(cell):
			in_zoc[anchor] = true
	step_of[anchor] = step
