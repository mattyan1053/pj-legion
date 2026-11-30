extends RefCounted
## 画面に出す「いま選べること」を、画面が使いやすい形にする。
##
## ルールは持たない。選べることはルールの問い合わせ（Battle.options）に聞き、
## どれも Battle.can_apply() が受け付けるものだけを返す（テストで確かめている）。
## ノードに依存しない。


## その駒がいま動ける行き先。マス -> 巡航でしか届かないか（bool）。いまのマスは含まない。
## 行動できない駒・もう動いた駒では空。
static func move_cells(battle: Battle, unit: Unit) -> Dictionary:
	var result := {}
	if unit == null:
		return result
	var options := battle.options(unit.id)
	for cell in options.move_cells:
		if cell != unit.cell:
			result[cell] = false
	for cell in options.cruise_cells:
		result[cell] = true
	return result


## その駒が、いまのマス（ポータル）から対のポータルへ転移（WarpAction）できるなら行き先。できなければ Board.NO_CELL。
static func warp_exit(battle: Battle, unit: Unit) -> Vector2i:
	if unit == null:
		return Board.NO_CELL
	return battle.options(unit.id).warp_exit


## その駒の移動の範囲の中にある、いま転移に使えるポータル（入るポータル -> 出るポータル）。駒がいま乗っているポータルも含む。
## 動けない駒・転移したばかりで乗っているポータルは含まない。範囲は転移の先まで広げない（転移は止まってから選ぶ）。
static func reachable_portals(battle: Battle, unit: Unit) -> Dictionary:
	var result := {}
	if unit == null:
		return result
	var options := battle.options(unit.id)
	if options.warp_exit != Board.NO_CELL:
		result[unit.cell] = options.warp_exit
	for portal: Vector2i in battle.board.portal_exits:
		if portal == unit.cell or not options.can_move_to(portal):
			continue
		var exit := battle.portal_exit(portal)
		if exit == Board.NO_CELL or exit == unit.cell:
			continue
		var probe := battle.clone()
		var action := MoveAction.new(unit.id, portal, options.cruise_cells.has(portal))
		if probe.apply(action).accepted and probe.options(unit.id).warp_exit != Board.NO_CELL:
			result[portal] = exit
	return result


## その駒が cell へ通常の移動で動いたら、そこから攻撃できる相手（動けないマス・巡航でしか届かないマスでは空）。
## 動く前に、行き先にマウスを乗せたときの「ここからなら撃てる」の印に使う。
static func attack_targets_from(battle: Battle, unit: Unit, cell: Vector2i) -> Array[Unit]:
	var result: Array[Unit] = []
	if unit == null or not battle.options(unit.id).move_cells.has(cell):
		return result
	var probe := battle.clone()
	if not probe.apply(MoveAction.new(unit.id, cell, false)).accepted:
		return result
	for target_id in probe.options(unit.id).attack_target_ids:
		result.append(battle.unit_by_id(target_id))
	return result


## その駒がいまの位置から攻撃できる相手（行動できない駒・巡航で動いた駒では空）。
static func attack_targets(battle: Battle, unit: Unit) -> Array[Unit]:
	var result: Array[Unit] = []
	if unit == null:
		return result
	for target_id in battle.options(unit.id).attack_target_ids:
		result.append(battle.unit_by_id(target_id))
	return result


## unit が foe を、射程の中なのに、間の盾（スキルの戦術バリケード）だけに射線を遮られて撃てないか（下の帯に理由を出す。docs/battle-view.md）。
## 大きい駒は、攻撃と同じく、占めるマスのいちばん近い組で射程を測る（Combat.reaches_from）。どのマスにマウスを乗せても同じ答え。
## 盾のほかに撃てない理由（行動できない、巡航で動いた、殻蟹を離れて狙う、番人を狙わない陣営）があれば偽。
static func only_shielded(battle: Battle, unit: Unit, foe: Unit) -> bool:
	if unit == null or foe == null or not unit.is_enemy_of(foe) or not battle.can_act(unit):
		return false
	if Combat.can_attack(battle, unit, foe):
		return false
	if Footprint.gap(unit.cell, unit.size, foe.cell, foe.size) > unit.attack_range():
		return false
	# 射程の中で届かないのは、射程の中の組の全部が盾に遮られているとき。ほかの理由を除けば、盾だけが遮っている。
	return not (unit.cruised or Monsters.shell_turns_away(unit.cell, foe, unit.size) or battle.spares(unit.side, foe))


## その駒がいまの位置から回復できる味方（回復役だけ。行動できない駒・巡航で動いた駒では空）。
static func heal_targets(battle: Battle, unit: Unit) -> Array[Unit]:
	var result: Array[Unit] = []
	if unit == null:
		return result
	for target_id in battle.options(unit.id).heal_target_ids:
		result.append(battle.unit_by_id(target_id))
	return result


## その駒がいまの位置から攻撃できる起爆樽のマス（行動できない駒・巡航で動いた駒・回復役では空）。
static func barrel_targets(battle: Battle, unit: Unit) -> Array[Vector2i]:
	if unit == null:
		return []
	return battle.options(unit.id).barrel_cells


## その駒がいまの位置から攻撃できる相手の盾のマス（行動できない駒・巡航で動いた駒・回復役では空）。
static func barricade_targets(battle: Battle, unit: Unit) -> Array[Vector2i]:
	if unit == null:
		return []
	return battle.options(unit.id).barricade_cells


## その駒がいまの位置からスキルの対象に選べるマス（スキルを使えない駒・行動できない駒・巡航で動いた駒では空）。
static func skill_cells(battle: Battle, unit: Unit) -> Array[Vector2i]:
	if unit == null:
		return []
	return battle.options(unit.id).skill_cells


## 駒の移動範囲（巡航なし）。ほかの駒を見る（閲覧）ときに使う。
static func inspect_cells(battle: Battle, unit: Unit) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if unit != null:
		result.assign(Movement.reachable(battle, unit, false).keys())  # ポータルの先へは広げない（自分の駒と同じ）
	if unit != null and unit.size > 1:  # 大きい魔物は、止まれる左上ごとの、占めるマス全体
		var covered: Dictionary[Vector2i, bool] = {}
		for anchor in result:
			for cell in unit.cells_at(anchor):
				covered[cell] = true
		result.assign(covered.keys())
	return result


## 駒の脅威範囲（次の自分の番に攻撃・スキルが届くマス。Threat）。相手の駒を見るときに使う。
static func threat_cells(battle: Battle, unit: Unit) -> Array[Vector2i]:
	if unit == null:
		return []
	return Threat.of(battle, unit.id).cells()


## いまのフェーズの陣営の、行動済みでない駒の数。
static func unacted_count(battle: Battle) -> int:
	return unacted_units(battle).size()


## いまの番の陣営の、まだ行動を終えていない駒（ターン終了の確かめで、足元を光らせる）。
static func unacted_units(battle: Battle) -> Array[Unit]:
	var units: Array[Unit] = []
	for unit in battle.units:
		if unit.side == battle.phase and not unit.acted:
			units.append(unit)
	return units


## side の駒の数。
static func unit_count(battle: Battle, side: Unit.Side) -> int:
	var count := 0
	for unit in battle.units:
		if unit.side == side:
			count += 1
	return count


## side の将。いなければ null。
static func king_of(battle: Battle, side: Unit.Side) -> Unit:
	for unit in battle.units:
		if unit.side == side and unit.kind == UnitKind.Id.KING:
			return unit
	return null


## ログの行に関わった駒（unit_ids）の、いまのマス。大きい魔物は占めるマス全部。もう盤にいない駒は飛ばす。
static func unit_cells(battle: Battle, unit_ids: Array[int]) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for unit_id in unit_ids:
		var unit := battle.unit_by_id(unit_id)
		if unit != null:
			cells.append_array(unit.cells())
	return cells
