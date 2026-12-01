extends "res://tests/base_test.gd"
## 機械の兵の残骸と修理（docs/machines.md）: 倒れると残骸が残り、隣の巻き手が持ち主の番の始めに直して立たせる。
## 相手が乗っていれば潰れる。全滅の判定では数えない。予測・脅威範囲・CPU が残骸を知っていること。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2
const WRECK_CELL := Vector2i(4, 3)


func _battle() -> Battle:
	return Maps.battle(["..........", "..........", "..........", "..........", "..........", ".........."])


func _of_type(events: Array[BattleEvent], script: Script) -> Array:
	return events.filter(func(event: BattleEvent) -> bool: return is_instance_of(event, script))


## P1 の狙撃が、P2 の歯車兵（HP 1）を撃てる盤。winder_at に P2 の巻き手を置く（NO_CELL なら置かない）。
## [battle, 狙撃, 歯車兵, 巻き手か null]
func _cog_battle(winder_at := Vector2i(5, 3)) -> Array:
	var battle := _battle()
	var killer := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 3))
	var cog := battle.add_unit(UnitKind.Id.COG, P2, WRECK_CELL)
	var winder: Unit = null
	if winder_at != Board.NO_CELL:
		winder = battle.add_unit(UnitKind.Id.WINDER, P2, winder_at)
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(9, 0))
	cog.hp = 1
	return [battle, killer, cog, winder]


func _kill(made: Array) -> ActionResult:
	var battle: Battle = made[0]
	var result := battle.apply(AttackAction.new((made[1] as Unit).id, (made[2] as Unit).id))
	assert_true(result.accepted, "攻撃が断られた")
	return result


func test_machines_carry_their_traits() -> void:
	var battle := _battle()
	var cog := battle.add_unit(UnitKind.Id.COG, P1, Vector2i(0, 0))
	var pile := battle.add_unit(UnitKind.Id.PILE, P1, Vector2i(2, 0))
	var winder := battle.add_unit(UnitKind.Id.WINDER, P1, Vector2i(4, 0))
	for unit: Unit in [cog, pile, winder]:
		assert_true(UnitKind.is_monster(unit.kind))
		assert_true(unit.has_trait(Evolution.Trait.WRECK_ON_FALL))
	assert_true(winder.has_trait(Evolution.Trait.REPAIRS))
	assert_false(cog.has_trait(Evolution.Trait.REPAIRS) or pile.has_trait(Evolution.Trait.REPAIRS))
	assert_eq(UnitKind.role(UnitKind.Id.WINDER), UnitKind.Role.HEALER, "巻き手は回復役（隣の味方も巻き直す）")
	assert_true(cog.exerts_zoc())


## 巻き手は、回復役として隣の味方を巻き直す（回復の道はいつもの回復）。
func test_winder_heals_a_neighbour() -> void:
	var battle := _battle()
	var winder := battle.add_unit(UnitKind.Id.WINDER, P1, Vector2i(3, 3))
	var cog := battle.add_unit(UnitKind.Id.COG, P1, Vector2i(4, 3))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(9, 0))
	cog.hp = 5
	var result := battle.apply(HealAction.new(winder.id, cog.id))
	assert_true(result.accepted)
	assert_eq(cog.hp, 5 + winder.power())


## 倒れると、そのマスに残骸が残る（倒れた駒の種類とレベル）。入れて、射線を遮らず、期間は無い。
func test_a_fallen_machine_leaves_a_wreck() -> void:
	var made := _cog_battle()
	var cog: Unit = made[2]
	cog.level = 3
	var result := _kill(made)
	var placed := _of_type(result.events, WreckPlacedEvent)
	assert_eq(placed.size(), 1)
	var event: WreckPlacedEvent = placed[0]
	assert_eq([event.center, event.side, event.kind, event.level], [WRECK_CELL, P2, UnitKind.Id.COG, 3])
	var wreck := Monsters.wreck_at(made[0], WRECK_CELL)
	assert_true(wreck != null and wreck.is_walkable() and not wreck.blocks_line_of_fire() and not wreck.is_timed())


## 巻き手がいなければ、残骸は何番たっても残るだけ（立たない、消えない）。
func test_a_wreck_without_a_winder_just_lies() -> void:
	var made := _cog_battle(Board.NO_CELL)
	var battle: Battle = made[0]
	_kill(made)
	for i in 6:
		var result := battle.apply(EndPhaseAction.new())
		assert_eq(_of_type(result.events, UnitSpawnedEvent).size(), 0)
		assert_eq(_of_type(result.events, FieldEffectRemovedEvent).size(), 0)
	assert_true(Monsters.wreck_at(battle, WRECK_CELL) != null)


## 隣（上下左右）に巻き手がいれば、持ち主の次のフェーズの始めに直って立つ。HP は巻き手の回復量、レベルは倒れたときのまま。
## 立った駒はそのフェーズから動け、直した巻き手は行動済み。出来事は、消えた → 現れた → 回復 → 巻き手の行動済み、の順。
func test_a_winder_repairs_the_wreck_next_turn() -> void:
	var made := _cog_battle()
	var battle: Battle = made[0]
	var winder: Unit = made[3]
	Growth.grow_to(made[2], Growth.MAX_LEVEL)  # 最大のレベル（始めのレベルの上限より上）でも、そのまま立つ
	(made[2] as Unit).hp = 1
	_kill(made)
	var result := battle.apply(EndPhaseAction.new())  # P2 の番の始め
	var removed := _of_type(result.events, FieldEffectRemovedEvent)
	assert_eq(removed.size(), 1)
	assert_eq((removed[0] as FieldEffectRemovedEvent).reason, FieldEffectRemovedEvent.Reason.REPAIRED)
	var risen := battle.unit_at(WRECK_CELL)
	assert_true(risen != null and risen.kind == UnitKind.Id.COG and risen.side == P2)
	assert_eq(risen.level, Growth.MAX_LEVEL)
	assert_eq(risen.max_hp(), (made[2] as Unit).max_hp(), "レベルのぶんの伸びも戻る")
	assert_eq(risen.hp, Healing.limit(winder), "HP は巻き手の回復量")
	assert_true(battle.can_act(risen), "そのフェーズから動ける")
	assert_true(winder.acted, "直した巻き手は行動済み")
	assert_eq(Monsters.wreck_at(battle, WRECK_CELL), null)
	var order: Array[Script] = []
	for event in result.events:
		for script: Script in [FieldEffectRemovedEvent, UnitSpawnedEvent, HealerHealedEvent, UnitActedEvent]:
			if is_instance_of(event, script):
				order.append(script)
	assert_eq(order, [FieldEffectRemovedEvent, UnitSpawnedEvent, HealerHealedEvent, UnitActedEvent] as Array[Script])
	var healed := _of_type(result.events, HealerHealedEvent)[0] as HealerHealedEvent
	assert_eq([healed.healer_id, healed.unit_id, healed.amount, healed.hp], [winder.id, risen.id, risen.hp, risen.hp])
	var spawned := _of_type(result.events, UnitSpawnedEvent)[0] as UnitSpawnedEvent
	assert_eq(spawned.hp, risen.hp, "現れたときの HP は直ったあとの HP")


## 兆しの問い（any_state）は、行動済みの巻き手でも、隣にいれば直る見込みとして答える。乗られていれば答えない。
func test_the_sign_query_ignores_whether_the_winder_acted() -> void:
	var made := _cog_battle()
	var battle: Battle = made[0]
	var winder: Unit = made[3]
	_kill(made)
	var wreck := Monsters.wreck_at(battle, WRECK_CELL)
	winder.acted = true
	assert_eq(Monsters.repairer_of(battle, wreck), null)
	assert_eq(Monsters.repairer_of(battle, wreck, true), winder)
	battle.add_unit(UnitKind.Id.COMMANDO, P1, WRECK_CELL)
	assert_eq(Monsters.repairer_of(battle, wreck, true), null)


## 斜めの巻き手は直さない。
func test_a_diagonal_winder_does_not_repair() -> void:
	var made := _cog_battle(Vector2i(5, 2))
	var battle: Battle = made[0]
	_kill(made)
	var result := battle.apply(EndPhaseAction.new())
	assert_eq(_of_type(result.events, UnitSpawnedEvent).size(), 0)
	assert_true(Monsters.wreck_at(battle, WRECK_CELL) != null)


## 相手の駒が乗っていれば、巻き手が隣にいても、持ち主のフェーズの始めに潰れる。
func test_standing_on_a_wreck_crushes_it() -> void:
	var made := _cog_battle()
	var battle: Battle = made[0]
	var stepper := battle.add_unit(UnitKind.Id.COMMANDO, P1, Vector2i(4, 5))
	_kill(made)
	assert_true(battle.apply(MoveAction.new(stepper.id, WRECK_CELL)).accepted, "残骸のマスに入れる")
	battle.apply(WaitAction.new(stepper.id))
	var result := battle.apply(EndPhaseAction.new())
	var removed := _of_type(result.events, FieldEffectRemovedEvent)
	assert_eq(removed.size(), 1)
	assert_eq((removed[0] as FieldEffectRemovedEvent).reason, FieldEffectRemovedEvent.Reason.CRUSHED)
	assert_eq(_of_type(result.events, UnitSpawnedEvent).size(), 0)
	assert_eq(Monsters.wreck_at(battle, WRECK_CELL), null)
	assert_false((made[3] as Unit).acted, "巻き手は直していないので動ける")


## 持ち主の駒が乗っていれば、空くまで待つ（直らず、潰れず）。
func test_a_wreck_waits_under_a_friend() -> void:
	var made := _cog_battle()
	var battle: Battle = made[0]
	_kill(made)
	var friend := battle.add_unit(UnitKind.Id.SKELETON, P2, WRECK_CELL)
	var result := battle.apply(EndPhaseAction.new())
	assert_eq(_of_type(result.events, UnitSpawnedEvent).size(), 0)
	assert_true(Monsters.wreck_at(battle, WRECK_CELL) != null)
	assert_eq(battle.unit_at(WRECK_CELL), friend)


## 巻き手 1 体は、1 つのフェーズに残骸を 1 つだけ直す（番号の若い残骸から）。
func test_one_winder_repairs_one_wreck_a_turn() -> void:
	var battle := _battle()
	var killer := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(3, 0))
	var other := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(5, 0))
	var left := battle.add_unit(UnitKind.Id.COG, P2, Vector2i(3, 3))
	var right := battle.add_unit(UnitKind.Id.PILE, P2, Vector2i(5, 3))
	var winder := battle.add_unit(UnitKind.Id.WINDER, P2, Vector2i(4, 3))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(9, 0))
	left.hp = 1
	right.hp = 1
	assert_true(battle.apply(AttackAction.new(killer.id, left.id)).accepted)
	assert_true(battle.apply(AttackAction.new(other.id, right.id)).accepted)
	var result := battle.apply(EndPhaseAction.new())
	assert_eq(_of_type(result.events, UnitSpawnedEvent).size(), 1)
	assert_eq(battle.unit_at(Vector2i(3, 3)).kind, UnitKind.Id.COG, "先に倒れたほう")
	assert_true(Monsters.wreck_at(battle, Vector2i(5, 3)) != null, "もう 1 つは次の番")
	assert_true(winder.acted)


## 全滅の判定は、残骸を数えない（盤に残骸だけが残れば、全滅）。
func test_wrecks_do_not_count_against_a_rout() -> void:
	var scenario := Scenario.on_map(HandMap.new(PackedStringArray([
		".....2.....", "...........", "...........", "...........", "...........", ".....1.....",
	])), "試し")
	var deck := Deck.new(UnitKind.Army.NONE)
	deck.entries.append(DeckEntry.new(UnitKind.Id.COG))
	deck.entries.append(DeckEntry.new(UnitKind.Id.WINDER))
	scenario.fix_deck(P2, deck)
	scenario.remove_king(P2)
	scenario.set_win_conditions(P1, [GameWonEvent.Reason.ROUTED])
	var setup := MatchSetup.versus_cpu(BoardGenerator.Stage.PLAIN, 3, MatchSetup.default_deck(UnitKind.Army.MILITARY), UnitKind.Army.MILITARY)
	setup.scenario = scenario
	var battle := setup.create_battle()
	var events: Array[BattleEvent] = []
	for unit: Unit in battle.units.duplicate():
		if unit.side == P2:
			events.append_array(battle.remove_unit(unit))
	assert_eq(_of_type(events, WreckPlacedEvent).size(), 2, "残骸は残る")
	battle.settle(events)
	assert_eq(battle.winner, P1, "残骸しか残っていなければ全滅")


## 結び目や残骸のあるマスで倒れても、残骸は重ねない。大きい駒は残骸を残さない。
func test_no_wreck_on_a_taken_cell_or_from_a_big_machine() -> void:
	var made := _cog_battle()
	var battle: Battle = made[0]
	var knot := FieldEffect.new(FieldEffect.Type.KNOT, P2, WRECK_CELL, [WRECK_CELL])
	battle.board.add_field_effect(knot)
	var result := _kill(made)
	assert_eq(_of_type(result.events, WreckPlacedEvent).size(), 0)
	var big_battle := _battle()
	var big := big_battle.add_unit(UnitKind.Id.COG, P2, Vector2i(4, 2), [], 2)
	var sniper := big_battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 2))
	big_battle.add_unit(UnitKind.Id.KING, P2, Vector2i(9, 0))
	big.hp = 1
	var big_result := big_battle.apply(AttackAction.new(sniper.id, big.id))
	assert_true(big_result.accepted)
	assert_eq(_of_type(big_result.events, WreckPlacedEvent).size(), 0)


## 予測は、残る残骸を知っている（盤は変えない）。
func test_forecast_shows_the_wreck() -> void:
	var made := _cog_battle()
	var battle: Battle = made[0]
	var forecast := Forecast.of(battle, AttackAction.new((made[1] as Unit).id, (made[2] as Unit).id))
	assert_eq(forecast.placed.size(), 1)
	assert_true(forecast.placed[0] is WreckPlacedEvent)
	assert_eq(Monsters.wreck_at(battle, WRECK_CELL), null, "予測は盤を変えない")


## 脅威範囲（敵の全員）は、次の番に直って立つ機械の兵が届くマスも含む。
func test_threat_counts_the_machine_that_will_rise() -> void:
	var made := _cog_battle(Vector2i(4, 2))
	var battle: Battle = made[0]
	_kill(made)
	var map := Threat.against(battle, P1)
	assert_true(map.has(Vector2i(4, 5)), "直った歯車兵が 2 歩動いて隣を叩けるマス（4, 6 は盤の外なので 4, 5 の隣まで）")
	var without := _cog_battle(Board.NO_CELL)
	_kill(without)
	assert_false(Threat.against(without[0], P1).has(Vector2i(4, 5)), "巻き手がいなければ立たない")


## CPU は、相手に巻き手がいれば相手の残骸に乗りに行き、機械の兵を倒す価値を残骸のぶん下げる。巻き手がいなければ下げない。
func test_cpu_reads_wrecks_on_both_sides() -> void:
	var made := _cog_battle(Vector2i(6, 1))
	var battle: Battle = made[0]
	var with_winder := _cpu_value(battle, AttackAction.new((made[1] as Unit).id, (made[2] as Unit).id))
	var lonely := _cog_battle(Board.NO_CELL)
	var alone := _cpu_value(lonely[0], AttackAction.new((lonely[1] as Unit).id, (lonely[2] as Unit).id))
	assert_eq(alone - with_winder, CpuPlayer.WRECK_PENALTY)
	_kill(made)
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(4, 5))
	_play_cpu_phase(battle, P1)
	assert_eq(paladin.cell, WRECK_CELL, "残骸を踏みに行く")


## CPU の巻き手は、自分の残骸の隣へ寄る。
func test_cpu_winder_walks_to_its_wreck() -> void:
	var made := _cog_battle(Vector2i(4, 0))
	var battle: Battle = made[0]
	var winder: Unit = made[3]
	_kill(made)
	battle.apply(EndPhaseAction.new())
	_play_cpu_phase(battle, P2)
	assert_eq(Footprint.gap(winder.cell, 1, WRECK_CELL, 1), 1, "残骸の隣で番を終える")


func _play_cpu_phase(battle: Battle, side: Unit.Side) -> void:
	var cpu := CpuPlayer.new()
	var steps := 0
	while battle.phase == side and steps < 30:
		var action := cpu.next_action(battle)
		if action is EndPhaseAction:
			break
		assert_true(battle.apply(action).accepted)
		steps += 1


## CPU が、いまの手番の陣営として action の結果をどう見るか（_outcome_value）。
func _cpu_value(battle: Battle, action: BattleAction) -> float:
	var cpu := CpuPlayer.new()
	cpu._begin(battle)
	var sim := battle.clone()
	var result := sim.apply(action)
	assert_true(result.accepted)
	return cpu._outcome_value(sim, result.events)


# ---- 歯車砲（据え付けの砲。隣に巻き手がいる間だけ撃つ） ----


## P2 の歯車砲を (4, 1) に、P1 の盾兵を射程 3 の (4, 4) に置く。winder_at に P2 の巻き手（NO_CELL なら置かない）。[battle, 砲, 盾兵, 巻き手か null]
func _gun_battle(winder_at := Vector2i(4, 0)) -> Array:
	var battle := _battle()
	var gun := battle.add_unit(UnitKind.Id.GEAR_GUN, P2, Vector2i(4, 1))
	var target := battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(4, 4))
	var winder: Unit = null
	if winder_at != Board.NO_CELL:
		winder = battle.add_unit(UnitKind.Id.WINDER, P2, winder_at)
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(9, 0))
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 5))
	battle.apply(EndPhaseAction.new())  # P2 の番
	return [battle, gun, target, winder]


func test_the_gun_is_a_rooted_machine() -> void:
	var made := _gun_battle()
	var gun: Unit = made[1]
	assert_true(UnitKind.is_monster(gun.kind))
	assert_true(gun.is_rooted())
	assert_true(gun.has_trait(Evolution.Trait.WRECK_ON_FALL))
	assert_true(gun.has_trait(Evolution.Trait.WOUND_TO_FIRE))
	assert_eq(Movement.reachable(made[0], gun).size(), 1, "動けない（いまのマスだけ）")


## 隣（上下左右）に味方の巻き手がいれば撃てる。巻き手が行動済みでもよい。いなければ、斜めにいても撃てない。
func test_the_gun_fires_only_while_wound() -> void:
	var wound := _gun_battle()
	var battle: Battle = wound[0]
	(wound[3] as Unit).acted = true
	assert_false(Monsters.is_unwound(battle, wound[1]))
	assert_true(Combat.can_attack(battle, wound[1], wound[2]))
	assert_true(battle.apply(AttackAction.new((wound[1] as Unit).id, (wound[2] as Unit).id)).accepted)
	var lonely := _gun_battle(Board.NO_CELL)
	assert_true(Monsters.is_unwound(lonely[0], lonely[1]))
	assert_false(Combat.can_attack(lonely[0], lonely[1], lonely[2]))
	assert_false((lonely[0] as Battle).apply(AttackAction.new((lonely[1] as Unit).id, (lonely[2] as Unit).id)).accepted)
	var diagonal := _gun_battle(Vector2i(5, 0))
	assert_false(Combat.can_attack(diagonal[0], diagonal[1], diagonal[2]), "斜めの巻き手は巻かない")


## 巻き手がその番に隣へ歩いてくれば、砲はそのあと撃てる。巻き手が倒れれば、砲は黙る。
func test_a_winder_can_walk_up_and_wind() -> void:
	var made := _gun_battle(Vector2i(7, 1))
	var battle: Battle = made[0]
	var winder: Unit = made[3]
	assert_false(Combat.can_attack(battle, made[1], made[2]))
	assert_true(battle.apply(MoveAction.new(winder.id, Vector2i(5, 1))).accepted)
	assert_true(Combat.can_attack(battle, made[1], made[2]))
	battle.remove_unit(winder)
	assert_false(Combat.can_attack(battle, made[1], made[2]), "巻き手がいなくなれば、撃てない")


## 脅威範囲: 次の番に巻き手が隣に来られるなら撃てるとして数え、巻き手がいない・届かないなら数えない。
func test_threat_counts_the_gun_only_if_it_can_be_wound() -> void:
	for case: Array in [[Vector2i(4, 0), true], [Vector2i(7, 1), true], [Board.NO_CELL, false], [Vector2i(9, 5), false]]:
		var made := _gun_battle(case[0])
		var battle: Battle = made[0]
		battle.apply(EndPhaseAction.new())  # P1 の番。P2 の次の番の脅威を見る
		var map := Threat.of(battle, (made[1] as Unit).id)
		assert_eq(map.has(Vector2i(4, 4)), case[1], "巻き手 %s" % [case[0]])


## 倒れた歯車砲も残骸を残し、隣の巻き手が直すと、砲として立つ。
func test_a_fallen_gun_is_repaired_into_a_gun() -> void:
	var made := _gun_battle()
	var battle: Battle = made[0]
	var gun: Unit = made[1]
	battle.apply(EndPhaseAction.new())  # P1 の番
	gun.hp = 1
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 1))
	assert_true(battle.apply(AttackAction.new(sniper.id, gun.id)).accepted)
	assert_true(Monsters.wreck_at(battle, Vector2i(4, 1)) != null)
	battle.apply(EndPhaseAction.new())
	var risen := battle.unit_at(Vector2i(4, 1))
	assert_true(risen != null and risen.kind == UnitKind.Id.GEAR_GUN)


## CPU の巻き手は、巻かれていない自分の砲の隣へ寄る。
func test_cpu_winder_walks_to_its_gun() -> void:
	var made := _gun_battle(Vector2i(7, 1))
	var battle: Battle = made[0]
	_play_cpu_phase(battle, P2)
	assert_eq(Footprint.gap((made[3] as Unit).cell, 1, Vector2i(4, 1), 1), 1, "砲の隣で番を終える")


## 巻き手が巡航でだけ砲の隣に届くときも、脅威範囲は砲を数える（巡航は攻撃しない移動だが、巻くのは攻撃ではない）。
func test_threat_counts_a_winder_that_cruises_up() -> void:
	var made := _gun_battle(Vector2i(9, 1))  # 隣の (5, 1) まで 4 歩。巻き手の移動 3 では届かず、巡航なら届く
	var battle: Battle = made[0]
	battle.apply(EndPhaseAction.new())
	assert_true(Threat.of(battle, (made[1] as Unit).id).has(Vector2i(4, 4)))
