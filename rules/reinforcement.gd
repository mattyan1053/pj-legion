class_name Reinforcement
extends RefCounted
## 戦闘の途中から盤に加わる兵の 1 組（増援）と、加わる決まり。docs/reinforcements.md。
##
## 組は戦いの定義（Scenario.reinforcements）が持ち、対戦を作るときに対戦（Battle.reinforcements）へ渡す。
## 組の中身は対戦の間に変えない（複製と元で同じものを読む）。加わったかは対戦の側（Battle.joined_groups）が持つ。
##
## - 加わるのは、加わる陣営のフェーズの始め（EndPhaseAction。そのフェーズの始めに起きることのあと）。きっかけ（Moment）はそこで見る:
##   ターン（turn がその数以上）、倒れた（その陣営の将でない兵が 1 体でも倒れた）、将の HP が半分を切った。
## - 兵は書いた順に、書いたマスへ置く。マスが塞がっていれば（兵がいる、入れない、樽などがある）、近い空きマスへ（landing_cell）。
## - 既定は、加わったフェーズから動ける。acted が真の組は、行動済みで加わる（次の自分のフェーズから動ける）。
## - 兵ごとに、手負いで加わらせられる（hp_percent。変身する兵なら、半分を切っていれば次の自分のフェーズの始めに変わる）。
## - 加わる前の兵は盤にいない。全滅の判定にも、脅威範囲にも数えない（Threat は先読みの間、組を加えない。Battle.holds_reinforcements）。

## 加わる陣営（プレイヤー1 か 2）。
var side := Unit.Side.PLAYER2
var trigger := Moment.Kind.TURN
## きっかけの値（TURN ならターンの数、ほかは陣営）。
var value := 1
## 加わる兵（並びの順に置く）。1 体は {kind, cell, equipment（Equipment.Id の列）, level, experience, size, shift_kind, shift_size, hp_percent}。
var units: Array[Dictionary] = []
## 行動済みで加わるか。
var acted := false


func _init(joining_side: Unit.Side, when: Moment.Kind, when_value: int) -> void:
	side = joining_side
	trigger = when
	value = when_value


## 兵を 1 体足す（並びの順に置く）。
## size が 2・3 なら大きい魔物（cell は左上。docs/big-monsters.md）。shift_kind が -1 でなければ、変身する兵（docs/shifters.md）。
## hp_percent が 100 より小さければ、手負いで加わる（最大 HP のその割合。切り上げ、1 以上）。
func add(kind: UnitKind.Id, cell: Vector2i, equipment: Array[Equipment.Id] = [], level := 1, experience := 0, size := 1, shift_kind := -1, shift_size := 1, hp_percent := 100) -> Reinforcement:
	units.append({"kind": kind, "cell": cell, "equipment": equipment.duplicate(), "level": level, "experience": experience, "size": size,
		"shift_kind": shift_kind, "shift_size": shift_size, "hp_percent": hp_percent})
	return self


## いま（side のフェーズの始め）、きっかけを満たしているか。
func is_due(battle: Battle) -> bool:
	return Moment.is_met(battle, trigger, value)


## side のフェーズの始めに加わる組を盤へ置く。置いた兵ごとに UnitJoinedEvent（組の順、組の中は書いた順）。
## 置けるマスが盤に 1 つも無い兵は飛ばす。
static func start_phase(battle: Battle, joining: Unit.Side) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if battle.holds_reinforcements:
		return events
	for index in battle.reinforcements.size():
		var group: Reinforcement = battle.reinforcements[index]
		if group.side != joining or battle.joined_groups.has(index) or not group.is_due(battle):
			continue
		battle.joined_groups.append(index)
		for entry: Dictionary in group.units:
			var size: int = entry.get("size", 1)
			var cell := landing_cell(battle, entry.cell, size)
			if cell == Board.NO_CELL:
				continue
			var equipment: Array[Equipment.Id] = []
			equipment.assign(entry.equipment)
			var unit := battle.add_unit(entry.kind, joining, cell, equipment, size)
			if unit == null:
				continue
			Growth.start_at(unit, entry.level, entry.experience)
			Shift.prepare(unit, entry.get("shift_kind", -1), entry.get("shift_size", 1))
			var percent: int = entry.get("hp_percent", 100)
			if percent < 100:
				unit.hp = clampi(ceili(unit.max_hp() * percent / 100.0), 1, unit.max_hp())
				# 半分を切って加わった変身する兵は、治されても兆しが残る（次の自分のフェーズの始めに必ず変わる）。
				unit.shift_omen = Shift.is_due(unit)
			unit.acted = group.acted
			events.append(UnitJoinedEvent.new(unit, index, entry.cell))
	return events


## 兵を wanted に置きたいときに置くマス。空いていればそのまま。塞がっていれば、置けるマスのうち
## いちばん近いもの（上下左右の歩数。同じなら上の行、左の列）。置けるマスが無ければ Board.NO_CELL。
## 大きい駒（size）は、左上をそのマスにして、占めるマスが全部空いているところ。
static func landing_cell(battle: Battle, wanted: Vector2i, size := 1) -> Vector2i:
	if _is_free(battle, wanted, size):
		return wanted
	var best := Board.NO_CELL
	var best_distance := 1 << 30
	for y in battle.board.size.y:
		for x in battle.board.size.x:
			var cell := Vector2i(x, y)
			var distance := Combat.distance(cell, wanted)
			if distance < best_distance and _is_free(battle, cell, size):
				best = cell
				best_distance = distance
	return best


## 本陣のマスには降りない（敵の本陣に降りて、そのまま占拠を始めないように。大きい駒は、占めるマスのどれも）。
static func _is_free(battle: Battle, cell: Vector2i, size := 1) -> bool:
	for at in Footprint.cells(cell, size):
		if battle.board.hq_cells.has(at):
			return false
	if size > 1:
		return battle.can_place(cell, size)
	return battle.board.in_bounds(cell) and battle.board.is_walkable(cell) and battle.unit_at(cell) == null
