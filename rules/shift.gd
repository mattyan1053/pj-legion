class_name Shift
extends RefCounted
## 変身（話の敵だけ。docs/shifters.md）: HP が半分を切った駒が、自分のフェーズの始めに別の姿（魔物）へ変わり、戻らない。
##
## - 変身する駒は、変わる先の種類と大きさを持つ（Unit.shift_kind・shift_size）。話のファイルの敵の駒の行の `shift`（docs/story.md）。
##   変わる先は魔物だけ（UnitKind.is_monster）。将と中立の駒は変身しない（prepare が断る）。
## - 兆し（is_due）: HP が最大 HP の半分を切っている（HP × 2 < 最大 HP。将の HP の「半分を切った」と同じ見方）。
##   兆しは状態として持たず、HP から読む（回復して半分に戻れば、兆しも消える）。
## - 持ち主のフェーズの始めに（EndPhaseAction。番の始めに起きることのいちばん先）、兆しのある駒が番号の順に変わる（start_phase）:
##   種類・大きさ・左上のマスが変わり、HP は変わったあとの最大 HP まで満ちる（Unit.become）。行動済みでなく、そのフェーズから動く。
## - 大きくなるときの置き方（landing）: いまの占めるマスを含む置き方を、決まった順に見る（左上をいまのまま → 左へ → 上へ → 左上へ、の順に 1 つずつずらす）。
##   占めるマスが全部、盤の中で歩けて（樽・盾が無い）、ほかの駒がいなくて、本陣でない最初の所。どこも塞がっていれば、変わらない（次のフェーズの始めに、また見る）。
## - 変わる前の守り（holds）: 変わる前の駒は、残りの HP を越える被害を受けても倒れず、HP 1 で残る（越えたぶんは捨てる。Hit.resolve）。
##   だから、倒しきって変身を見ないまま終わることは無い。変わったあとは、満ちた HP からふつうに倒れる。
##   変わる番の始めに塞がれて変われなかった駒は、守りを失う（shift_hold が偽。塞いだ側は、そのまま倒しきれる）。
## - 起きたことは UnitShiftedEvent（変わる前と後の種類・マス・大きさ、変わったあとの能力値）。
##
## 予測（Forecast）・脅威範囲（Threat.next_phase）・CPU の先読みは、複製の上で同じ処理を走らせて知る。対戦モードの駒は変身を持たないので、何も起きない。


## unit を変身する駒にする（話の敵を置くとき。Deployment・Reinforcement が呼ぶ）。to が -1 なら何もしない。
## 変われないもの（将・中立の駒、変わる先が魔物でない、大きさが範囲の外）は何もしない（話のファイルの検査が先に弾く）。
static func prepare(unit: Unit, to: int, to_size := 1) -> void:
	if not can_shift(unit.kind, to, to_size):
		return
	unit.shift_kind = to
	unit.shift_size = to_size


## from の駒が to（大きさ to_size）へ変われるか。
static func can_shift(from: UnitKind.Id, to: int, to_size := 1) -> bool:
	if to < 0 or not UnitKind.Id.values().has(to):
		return false
	if from == UnitKind.Id.KING or UnitKind.is_neutral(from):
		return false
	return UnitKind.is_monster(to) and to_size >= 1 and to_size <= Footprint.MAX_SIZE


## unit が変身する駒か（まだ変わっていない）。
static func pending(unit: Unit) -> bool:
	return unit.shift_kind >= 0


## unit に兆しがあるか（変身する駒で、HP が半分を切っている。次の自分のフェーズの始めに変わる）。
## 手負いで加わった増援の兵（Unit.shift_omen）は、治されて半分に戻っても兆しが残る（加わったときの姿の変わり目を、話が必ず見せるため）。
static func is_due(unit: Unit) -> bool:
	return pending(unit) and unit.hp > 0 and (unit.shift_omen or unit.hp * 2 < unit.max_hp())


## unit が変わる前の守りを持つか（倒れるほどの被害でも HP 1 で残る。Hit.resolve が読む）。
static func holds(unit: Unit) -> bool:
	return pending(unit) and unit.shift_hold


## unit が変わるときの左上のマス。どこにも入れなければ Board.NO_CELL。
static func landing(battle: Battle, unit: Unit) -> Vector2i:
	if not pending(unit):
		return Board.NO_CELL
	var grow := maxi(0, unit.shift_size - unit.size)
	for dy in grow + 1:
		for dx in grow + 1:
			var at := unit.cell - Vector2i(dx, dy)
			if _fits(battle, unit, at, unit.shift_size):
				return at
	return Board.NO_CELL


## unit が変わったときに占めるマス（landing の置き方。入れなければ空）。兆しの見せ方が読む。
static func landing_cells(battle: Battle, unit: Unit) -> Array[Vector2i]:
	var at := landing(battle, unit)
	if at == Board.NO_CELL:
		return []
	return Footprint.cells(at, unit.shift_size)


## side のフェーズの始めに、兆しのある side の駒が変わる（番号の順）。変わった駒ごとに UnitShiftedEvent。
static func start_phase(battle: Battle, side: Unit.Side) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	for unit: Unit in battle.units.duplicate():
		if unit.side != side or not is_due(unit):
			continue
		var at := landing(battle, unit)
		if at == Board.NO_CELL:
			unit.shift_hold = false  # 塞がれて変われなければ、守りは外れる（塞いだ側が倒しきれる）
			continue
		var from_kind := unit.kind
		var from_cell := unit.cell
		var from_size := unit.size
		unit.become(unit.shift_kind as UnitKind.Id, unit.shift_size, at)
		Seam.equip(battle, unit)  # 縫い目の様子の札は役割で掛かる（変わる先の役割で付け直す）
		unit.site_range = MapObject.battery_bonus(battle.board, unit, unit.cell)
		events.append(UnitShiftedEvent.new(unit, from_kind, from_cell, from_size))
	return events


static func _fits(battle: Battle, unit: Unit, at: Vector2i, size: int) -> bool:
	for cell in Footprint.cells(at, size):
		if not battle.board.is_walkable(cell) or battle.board.hq_cells.has(cell):
			return false
		var standing := battle.unit_at(cell)
		if standing != null and standing != unit:
			return false
	return true
