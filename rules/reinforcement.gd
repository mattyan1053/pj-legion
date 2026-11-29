class_name Reinforcement
extends RefCounted
## 戦闘の途中から盤に加わる兵の 1 組（増援）と、加わる決まり。docs/reinforcements.md。
##
## 組は戦いの定義（Scenario.reinforcements）が持ち、対戦を作るときに対戦（Battle.reinforcements）へ渡す。
## 組の中身は対戦の間に変えない（複製と元で同じものを読む）。加わったかは対戦の側（Battle.joined_groups）が持つ。
##
## - 加わるのは、加わる陣営のフェーズの始め（EndPhaseAction。そのフェーズの始めに起きることのあと）。きっかけはそこで見る:
##   ターン（turn がその数以上）、倒れた（その陣営の将でない兵が 1 体でも倒れた）、将の HP が半分を切った。
## - 兵は書いた順に、書いたマスへ置く。マスが塞がっていれば（兵がいる、入れない、樽などがある）、近い空きマスへ（landing_cell）。
## - 既定は、加わったフェーズから動ける。acted が真の組は、行動済みで加わる（次の自分のフェーズから動ける）。
## - 加わる前の兵は盤にいない。全滅の判定にも、脅威範囲にも数えない（Threat は先読みの間、組を加えない。Battle.holds_reinforcements）。

enum Trigger {
	TURN,  ## ターン N（value）の、加わる陣営のフェーズの始め
	FALLEN,  ## 陣営 value の将でない兵が倒れたあとの、加わる陣営のフェーズの始め
	KING_HALF,  ## 陣営 value の将の HP が半分を切ったあとの、加わる陣営のフェーズの始め
}

## 加わる陣営（プレイヤー1 か 2）。
var side := Unit.Side.PLAYER2
var trigger := Trigger.TURN
## きっかけの値（TURN ならターンの数、ほかは陣営）。
var value := 1
## 加わる兵（並びの順に置く）。1 体は {kind, cell, equipment（Equipment.Id の列）, level, experience}。
var units: Array[Dictionary] = []
## 行動済みで加わるか。
var acted := false


func _init(joining_side: Unit.Side, when: Trigger, when_value: int) -> void:
	side = joining_side
	trigger = when
	value = when_value


## 兵を 1 体足す（並びの順に置く）。
func add(kind: UnitKind.Id, cell: Vector2i, equipment: Array[Equipment.Id] = [], level := 1, experience := 0) -> Reinforcement:
	units.append({"kind": kind, "cell": cell, "equipment": equipment.duplicate(), "level": level, "experience": experience})
	return self


## いま（side のフェーズの始め）、きっかけを満たしているか。
func is_due(battle: Battle) -> bool:
	match trigger:
		Trigger.TURN:
			return battle.turn >= value
		Trigger.FALLEN:
			return battle.fallen_counts[value] > 0
		Trigger.KING_HALF:
			for unit in battle.units:
				if unit.side == value and unit.kind == UnitKind.Id.KING:
					return unit.hp * 2 < unit.max_hp()
			return false
	return false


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
			var cell := landing_cell(battle, entry.cell)
			if cell == Board.NO_CELL:
				continue
			var equipment: Array[Equipment.Id] = []
			equipment.assign(entry.equipment)
			var unit := battle.add_unit(entry.kind, joining, cell, equipment)
			if unit == null:
				continue
			Growth.start_at(unit, entry.level, entry.experience)
			unit.acted = group.acted
			events.append(UnitJoinedEvent.new(unit, index, entry.cell))
	return events


## 兵を wanted に置きたいときに置くマス。空いていればそのまま。塞がっていれば、置けるマスのうち
## いちばん近いもの（上下左右の歩数。同じなら上の行、左の列）。置けるマスが無ければ Board.NO_CELL。
static func landing_cell(battle: Battle, wanted: Vector2i) -> Vector2i:
	if _is_free(battle, wanted):
		return wanted
	var best := Board.NO_CELL
	var best_distance := 1 << 30
	for y in battle.board.size.y:
		for x in battle.board.size.x:
			var cell := Vector2i(x, y)
			var distance := Combat.distance(cell, wanted)
			if distance < best_distance and _is_free(battle, cell):
				best = cell
				best_distance = distance
	return best


static func _is_free(battle: Battle, cell: Vector2i) -> bool:
	return battle.board.in_bounds(cell) and battle.board.is_walkable(cell) and battle.unit_at(cell) == null
