extends "res://tests/base_test.gd"
## 変身（docs/shifters.md）: HP が半分を切った話の敵が、自分のフェーズの始めに魔物の姿へ変わり、戻らない。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2

const OPEN: Array[String] = [
	"........",
	"........",
	"........",
	"........",
	"........",
	"........",
]


func _battle(rows: Array[String] = OPEN) -> Battle:
	return Maps.battle(rows)


## P2 の、竜（2x2）に変わる夜の民（パラディン）。
func _chief(battle: Battle, at := Vector2i(3, 2)) -> Unit:
	var unit := battle.add_unit(UnitKind.Id.PALADIN, P2, at)
	Shift.prepare(unit, UnitKind.Id.DRAGON, 2)
	return unit


func _wound(unit: Unit) -> void:
	Hit.resolve(null, unit, unit.hp - unit.max_hp() / 2 + 1, UnitDamagedEvent.Cause.SKILL).apply()


func _shifts(events: Array[BattleEvent]) -> Array:
	return events.filter(func(event: BattleEvent) -> bool: return event is UnitShiftedEvent)


func test_only_monsters_are_shapes_to_shift_into() -> void:
	assert_true(Shift.can_shift(UnitKind.Id.PALADIN, UnitKind.Id.DRAGON, 2))
	assert_true(Shift.can_shift(UnitKind.Id.SPELLBLADE, UnitKind.Id.BAT), "1 マスのまま変わってもよい")
	assert_false(Shift.can_shift(UnitKind.Id.PALADIN, UnitKind.Id.SORCERER), "変わる先は魔物だけ")
	assert_false(Shift.can_shift(UnitKind.Id.KING, UnitKind.Id.DRAGON), "将は変わらない")
	assert_false(Shift.can_shift(UnitKind.Id.MINION, UnitKind.Id.DRAGON), "中立の駒は変わらない")
	assert_false(Shift.can_shift(UnitKind.Id.PALADIN, UnitKind.Id.DRAGON, 4), "大きさの上限")
	assert_false(Shift.can_shift(UnitKind.Id.PALADIN, -1))
	var battle := _battle()
	var king := battle.add_unit(UnitKind.Id.KING, P2, Vector2i(0, 0))
	Shift.prepare(king, UnitKind.Id.DRAGON, 2)
	assert_false(Shift.pending(king))


func test_the_sign_reads_the_hp_below_half() -> void:
	var battle := _battle()
	var chief := _chief(battle)
	assert_true(Shift.pending(chief))
	assert_false(Shift.is_due(chief))
	Hit.resolve(null, chief, chief.max_hp() / 2, UnitDamagedEvent.Cause.SKILL).apply()
	assert_false(Shift.is_due(chief), "ちょうど半分は、まだ切っていない")
	Hit.resolve(null, chief, 1, UnitDamagedEvent.Cause.SKILL).apply()
	assert_true(Shift.is_due(chief))
	Mend.give(chief, 10, SpringHealedEvent.new(chief.cell))
	assert_false(Shift.is_due(chief), "半分に戻れば、兆しも消える")


func test_it_shifts_at_the_start_of_its_own_phase() -> void:
	var battle := _battle()
	var chief := _chief(battle)
	_wound(chief)
	var result := battle.apply(EndPhaseAction.new())
	var shifted := _shifts(result.events)
	assert_eq(shifted.size(), 1)
	var event := shifted[0] as UnitShiftedEvent
	assert_true(result.events.find(event) == 1, "番の始めのいちばん先（番の知らせのすぐあと）")
	assert_eq(chief.kind, UnitKind.Id.DRAGON)
	assert_eq(chief.size, 2)
	assert_eq(chief.cell, Vector2i(3, 2), "左上をいまのままにできれば、そのまま")
	assert_eq(chief.hp, chief.max_hp(), "HP は満ちる")
	assert_eq(chief.max_hp(), UnitKind.max_hp(UnitKind.Id.DRAGON) * Footprint.hp_percent(2) / 100)
	assert_false(chief.acted, "そのフェーズから動く")
	assert_false(Shift.pending(chief), "戻らない（もう変身しない）")
	assert_eq(event.from_kind, UnitKind.Id.PALADIN)
	assert_eq(event.kind, UnitKind.Id.DRAGON)
	assert_eq(event.from_size, 1)
	assert_eq(event.size, 2)
	assert_eq(event.hp, chief.hp)
	assert_eq(event.power, chief.power())
	assert_eq(event.move_range, chief.move_range())
	assert_eq(battle.unit_at(Vector2i(4, 3)), chief, "占めるマス全体")
	assert_true(chief.has_trait(Evolution.Trait.FOREST_WALK), "変わった先の特性")


func test_it_waits_for_its_own_phase() -> void:
	var battle := _battle()
	var chief := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(3, 2))
	Shift.prepare(chief, UnitKind.Id.DRAGON, 2)
	_wound(chief)
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 0, "相手の番の始めには変わらない")
	assert_eq(chief.kind, UnitKind.Id.PALADIN)
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 1, "自分の番の始めに変わる")


func test_it_does_not_shift_back_or_again() -> void:
	var battle := _battle()
	var chief := _chief(battle)
	_wound(chief)
	battle.apply(EndPhaseAction.new())
	_wound(chief)
	battle.apply(EndPhaseAction.new())
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 0)
	assert_eq(chief.kind, UnitKind.Id.DRAGON)


func test_a_growing_shifter_looks_left_then_up() -> void:
	var battle := _battle()
	var chief := _chief(battle, Vector2i(3, 2))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(4, 3))
	assert_eq(Shift.landing(battle, chief), Vector2i(2, 2), "右下が塞がっていれば、左へずらす")
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(2, 3))
	assert_eq(Shift.landing(battle, chief), Vector2i(3, 1), "左下も塞がっていれば、上へ")
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(3, 1))
	assert_eq(Shift.landing(battle, chief), Board.NO_CELL)
	assert_eq(Shift.landing_cells(battle, chief), [] as Array[Vector2i])


func test_a_blocked_shifter_tries_again_next_phase() -> void:
	var battle := _battle()
	var chief := _chief(battle, Vector2i(0, 0))
	var blocker := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 1))
	_wound(chief)
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 0, "占めるマスが塞がっていれば変われない")
	assert_eq(chief.kind, UnitKind.Id.PALADIN)
	assert_true(Shift.is_due(chief), "兆しは残る")
	battle.apply(EndPhaseAction.new())
	blocker.cell = Vector2i(5, 5)
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 1, "空けば、次の番の始めに変わる")
	assert_eq(chief.cells(), Footprint.cells(Vector2i(0, 0), 2))


func test_obstacles_and_headquarters_block_the_shift() -> void:
	var rows: Array[String] = [
		"..#.....",
		"........",
		"........",
	]
	var battle := _battle(rows)
	var chief := _chief(battle, Vector2i(1, 1))
	assert_eq(Shift.landing(battle, chief), Vector2i(1, 1))
	battle.board.hq_cells = [Vector2i(2, 2), Vector2i(7, 2)] as Array[Vector2i]
	assert_eq(Shift.landing(battle, chief), Vector2i(0, 1), "本陣のマスには掛からない")
	battle.board.hq_cells = [Vector2i(2, 2), Vector2i(0, 2)] as Array[Vector2i]
	assert_eq(Shift.landing(battle, chief), Vector2i(0, 0))
	battle.board.add_barrel(Vector2i(0, 0))
	assert_eq(Shift.landing(battle, chief), Board.NO_CELL, "障害物と樽も塞ぐ")


func test_shifting_drops_what_a_monster_cannot_hold() -> void:
	var battle := _battle()
	var soldier := battle.add_unit(UnitKind.Id.SPELLBLADE, P2, Vector2i(3, 2), [Equipment.Id.IRON_SHIELD])
	Shift.prepare(soldier, UnitKind.Id.BAT)
	soldier.skill_cooldown = 2
	Growth.start_at(soldier, 2, 0)
	_wound(soldier)
	battle.apply(EndPhaseAction.new())
	assert_eq(soldier.kind, UnitKind.Id.BAT)
	assert_eq(soldier.size, 1)
	assert_eq(soldier.equipment, [] as Array[Equipment.Id], "魔物は持ち物を持てない")
	assert_eq(soldier.skill_cooldown, 0)
	assert_eq(soldier.level, 2, "レベルは残る")
	assert_true(soldier.ignores_zoc(), "変わった先の特性")


func test_the_forecast_tells_an_attack_wakes_the_shift() -> void:
	var battle := _battle()
	var chief := _chief(battle, Vector2i(3, 2))
	var striker := battle.add_unit(UnitKind.Id.COMMANDO, P1, Vector2i(3, 3))
	chief.hp = chief.max_hp() / 2 + 2
	var forecast := Forecast.of(battle, AttackAction.new(striker.id, chief.id))
	assert_true(forecast.accepted)
	assert_true(forecast.outcome(chief.id).shifts, "この攻撃で半分を切る")
	chief.hp = chief.max_hp() / 2 - 1
	striker.cell = Vector2i(3, 4)
	var far := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(3, 5))
	forecast = Forecast.of(battle, AttackAction.new(far.id, chief.id))
	assert_false(forecast.outcome(chief.id).shifts, "もう兆しがある駒には、言い直さない")


func test_threat_reads_the_shifted_form() -> void:
	var battle := _battle()
	var chief := _chief(battle)
	_wound(chief)
	var sim := Threat.next_phase(battle, P2)
	assert_eq(sim.unit_by_id(chief.id).kind, UnitKind.Id.DRAGON, "脅威範囲は、変わったあとの姿で数える")
	assert_eq(chief.kind, UnitKind.Id.PALADIN, "もとの対戦は変わらない")
	assert_true(Threat.of(battle, chief.id).has(Vector2i(1, 5)), "竜の占めるマスから届く（夜の民のままでは届かない）")


func test_clone_keeps_the_shift() -> void:
	var battle := _battle()
	var chief := _chief(battle)
	var copy := battle.clone().unit_by_id(chief.id)
	assert_eq(copy.shift_kind, UnitKind.Id.DRAGON)
	assert_eq(copy.shift_size, 2)


func test_deployment_and_reinforcements_carry_the_shift() -> void:
	var battle := _battle()
	battle.board.hq_cells = [Vector2i(0, 5), Vector2i(7, 0)] as Array[Vector2i]
	var deck := Deck.new(UnitKind.Army.FANTASY)
	var entry := DeckEntry.new(UnitKind.Id.PALADIN)
	entry.shift_kind = UnitKind.Id.DRAGON
	entry.shift_size = 2
	deck.entries.append(entry)
	var twin := deck.copy().entries[0]
	assert_eq([twin.shift_kind, twin.shift_size], [UnitKind.Id.DRAGON, 2], "部隊の写しも変身を持つ")
	var placed := Deployment.deploy(battle, P2, deck, [Vector2i(2, 2)] as Array[Vector2i], [] as Array[Vector2i], false)
	assert_eq(placed.size(), 1)
	assert_eq(placed[0].shift_kind, UnitKind.Id.DRAGON)
	var group := Reinforcement.new(P2, Moment.Kind.TURN, 1).add(UnitKind.Id.SPELLBLADE, Vector2i(5, 4), [], 1, 0, 1, UnitKind.Id.BAT)
	battle.reinforcements.append(group)
	battle.phase = P1
	var joined: Array = battle.apply(EndPhaseAction.new()).events.filter(func(event: BattleEvent) -> bool: return event is UnitJoinedEvent)
	assert_eq(joined.size(), 1)
	assert_eq(battle.unit_by_id((joined[0] as UnitJoinedEvent).unit_id).shift_kind, UnitKind.Id.BAT)


## 兵が 1 マスのまま変わる: ソーサラーは夜の狼に（離れて撃つ後衛が、速い奇襲に裏返る）、
## パラディンは夜の小魔に（壁の前衛が、支配領域を越えて撃つ後衛に裏返る）。
func test_soldiers_turn_into_beasts_of_one_cell() -> void:
	var battle := _battle()
	var witch := battle.add_unit(UnitKind.Id.SORCERER, P2, Vector2i(1, 1))
	Shift.prepare(witch, UnitKind.Id.WOLF)
	var knight := battle.add_unit(UnitKind.Id.PALADIN, P2, Vector2i(5, 1))
	Shift.prepare(knight, UnitKind.Id.DEMON)
	_wound(witch)
	_wound(knight)
	assert_true(UnitKind.exerts_zoc(knight.kind))
	battle.apply(EndPhaseAction.new())
	assert_eq(witch.kind, UnitKind.Id.WOLF)
	assert_eq(witch.size, 1)
	assert_eq(witch.cell, Vector2i(1, 1), "1 マスのまま、同じマス")
	assert_eq(witch.attack_range(), 1)
	assert_eq(witch.move_range(), UnitKind.move_range(UnitKind.Id.WOLF))
	assert_true(witch.has_trait(Evolution.Trait.IGNORES_ZOC))
	assert_true(witch.has_trait(Evolution.Trait.FOREST_WALK))
	assert_eq(knight.kind, UnitKind.Id.DEMON)
	assert_eq(knight.attack_range(), 2)
	assert_false(UnitKind.exerts_zoc(knight.kind), "壁ではなくなる")
	assert_true(knight.has_trait(Evolution.Trait.IGNORES_ZOC))
	assert_eq(knight.hp, knight.max_hp())


## 狼に変わる兵は、相手の盾の支配領域で止まらずに後ろへ回り込む（変わる前は止まる）。
func test_the_wolf_slips_past_a_wall() -> void:
	var rows: Array[String] = OPEN
	var battle := _battle(rows)
	var witch := battle.add_unit(UnitKind.Id.SORCERER, P2, Vector2i(3, 0))
	Shift.prepare(witch, UnitKind.Id.WOLF)
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(3, 2))
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 5))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	var before := Movement.reachable(battle, witch)
	assert_false(before.has(Vector2i(3, 4)), "人の姿は、盾の脇で止まる")
	_wound(witch)
	battle.apply(EndPhaseAction.new())
	assert_eq(witch.kind, UnitKind.Id.WOLF)
	assert_true(Movement.reachable(battle, witch).has(Vector2i(3, 4)), "狼は、盾の脇を抜ける")


func test_a_blow_past_the_rest_does_not_skip_the_shift() -> void:
	var battle := _battle()
	var chief := _chief(battle)
	var hit := Hit.resolve(null, chief, chief.max_hp() * 3, UnitDamagedEvent.Cause.SKILL)
	assert_eq(hit.hp_after, 1, "倒れず、HP 1 で残る（越えたぶんは捨てる）")
	assert_eq(hit.amount, chief.max_hp() - 1)
	hit.apply()
	assert_eq(chief.hp, 1)
	assert_true(Shift.is_due(chief), "兆しが出る")
	Hit.resolve(null, chief, 50, UnitDamagedEvent.Cause.SKILL).apply()
	assert_eq(chief.hp, 1, "変わる前は、続けて当てても倒れない")
	var shifted := _shifts(battle.apply(EndPhaseAction.new()).events)
	assert_eq(shifted.size(), 1, "次の自分の番の始めに変わる")
	assert_eq(chief.hp, chief.max_hp(), "変わったあとの HP は満ちた所から")
	Hit.resolve(null, chief, chief.max_hp() * 3, UnitDamagedEvent.Cause.SKILL).apply()
	assert_eq(chief.hp, 0, "変わったあとは、ふつうに倒れる")


func test_an_attack_that_would_slay_it_leaves_it_standing() -> void:
	var battle := _battle()
	var chief := _chief(battle, Vector2i(3, 2))
	var striker := battle.add_unit(UnitKind.Id.COMMANDO, P1, Vector2i(3, 3))
	chief.hp = 3
	var forecast := Forecast.of(battle, AttackAction.new(striker.id, chief.id))
	assert_false(forecast.outcome(chief.id).defeated, "予測も倒れない")
	assert_eq(forecast.outcome(chief.id).hp_after, 1)
	var result := battle.apply(AttackAction.new(striker.id, chief.id))
	assert_false(result.events.any(func(e: BattleEvent) -> bool: return e is UnitDefeatedEvent))
	assert_true(battle.units.has(chief))


func test_a_blocked_shifter_loses_its_hold() -> void:
	var battle := _battle()
	var chief := _chief(battle, Vector2i(0, 0))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 1))
	Hit.resolve(null, chief, 999, UnitDamagedEvent.Cause.SKILL).apply()
	assert_eq(chief.hp, 1)
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 0, "塞がれて変われない")
	Hit.resolve(null, chief, 999, UnitDamagedEvent.Cause.SKILL).apply()
	assert_eq(chief.hp, 0, "変わり損ねたら、守りは解ける（塞いだ側が倒しきれる）")


## 手負いで加わる味方の増援（話の [join] の「hp 30」）: 半分を切って加わり、次の自分の番の始めに変わる（番外「東の森」の 2 話目）。
func test_a_wounded_ally_reinforcement_shifts_on_its_next_phase() -> void:
	var battle := _battle()
	var group := Reinforcement.new(P1, Moment.Kind.TURN, 1).add(UnitKind.Id.PALADIN, Vector2i(2, 4), [], 1, 0, 1, UnitKind.Id.DEMON, 1, 30)
	battle.reinforcements.append(group)
	battle.phase = P2
	var joined: Array = battle.apply(EndPhaseAction.new()).events.filter(func(event: BattleEvent) -> bool: return event is UnitJoinedEvent)
	assert_eq(joined.size(), 1)
	var knight := battle.unit_by_id((joined[0] as UnitJoinedEvent).unit_id)
	assert_eq(knight.hp, ceili(knight.max_hp() * 0.3), "最大 HP の 3 割で加わる")
	assert_eq((joined[0] as UnitJoinedEvent).hp, knight.hp, "出来事も手負いの HP を載せる")
	assert_eq(knight.kind, UnitKind.Id.PALADIN, "加わった番には、まだ変わらない（変わるのは増援より先）")
	battle.apply(EndPhaseAction.new())
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 1, "次の自分の番の始めに変わる")
	assert_eq(knight.kind, UnitKind.Id.DEMON)



## 手負いで加わった変身する増援の兵は、加わった番に半分より上まで治されても、次の自分の番の始めに変わる（兆しが残る）。
func test_a_wounded_ally_reinforcement_shifts_even_if_healed() -> void:
	var battle := _battle()
	var group := Reinforcement.new(P1, Moment.Kind.TURN, 1).add(UnitKind.Id.PALADIN, Vector2i(2, 4), [], 1, 0, 1, UnitKind.Id.DEMON, 1, 30)
	battle.reinforcements.append(group)
	battle.phase = P2
	var joined: Array = battle.apply(EndPhaseAction.new()).events.filter(func(event: BattleEvent) -> bool: return event is UnitJoinedEvent)
	var knight := battle.unit_by_id((joined[0] as UnitJoinedEvent).unit_id)
	Mend.give(knight, knight.max_hp(), SpringHealedEvent.new(knight.cell))
	assert_eq(knight.hp, knight.max_hp())
	assert_true(Shift.is_due(knight), "治されても兆しが残る")
	assert_true(knight.copy().shift_omen, "写しも兆しを持つ（先読みと脅威範囲）")
	battle.apply(EndPhaseAction.new())
	assert_eq(_shifts(battle.apply(EndPhaseAction.new()).events).size(), 1, "次の自分の番の始めに変わる")
	assert_eq(knight.kind, UnitKind.Id.DEMON)
	assert_false(knight.shift_omen, "変わったら兆しは消える")
