extends "res://tests/base_test.gd"
## 戦闘の途中から加わる兵（増援。Reinforcement。docs/reinforcements.md）。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2

const ROWS: Array[String] = [
	"........",
	"..#.....",
	"........",
	"........",
]


func _battle() -> Battle:
	var battle := Maps.battle(ROWS)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	return battle


## フェーズを 1 つ進め、起きたことを返す。
func _end_phase(battle: Battle) -> Array[BattleEvent]:
	return battle.apply(EndPhaseAction.new()).events


func _joined(events: Array[BattleEvent]) -> Array[UnitJoinedEvent]:
	var result: Array[UnitJoinedEvent] = []
	for event in events:
		if event is UnitJoinedEvent:
			result.append(event)
	return result


func test_a_turn_group_joins_at_the_start_of_its_side_phase() -> void:
	var battle := _battle()
	battle.reinforcements.append(Reinforcement.new(P2, Moment.Kind.TURN, 2).add(UnitKind.Id.PALADIN, Vector2i(6, 0)))
	assert_true(_joined(_end_phase(battle)).is_empty(), "ターン 1 のプレイヤー2 では、まだ")
	assert_true(_joined(_end_phase(battle)).is_empty(), "ターン 2 のプレイヤー1 では、まだ（加わるのはプレイヤー2 の番）")
	var events := _end_phase(battle)
	var joined := _joined(events)
	assert_eq(joined.size(), 1)
	assert_eq(events.back(), joined[0], "加わるのは、フェーズの始めに起きることのあと")
	var unit := battle.unit_by_id(joined[0].unit_id)
	assert_eq(unit.cell, Vector2i(6, 0))
	assert_eq(unit.side, P2)
	assert_true(battle.can_act(unit), "既定は、加わった番から動ける")
	assert_false(joined[0].acted)
	# 2 度は加わらない。
	_end_phase(battle)
	_end_phase(battle)
	assert_true(_joined(_end_phase(battle)).is_empty())


func test_an_acted_group_waits_until_its_next_phase() -> void:
	var battle := _battle()
	var group := Reinforcement.new(P1, Moment.Kind.TURN, 2).add(UnitKind.Id.SNIPER, Vector2i(1, 3))
	group.acted = true
	battle.reinforcements.append(group)
	_end_phase(battle)
	var joined := _joined(_end_phase(battle))
	assert_eq(joined.size(), 1)
	assert_true(joined[0].acted)
	assert_false(battle.can_act(battle.unit_by_id(joined[0].unit_id)))


func test_a_blocked_cell_moves_to_the_nearest_free_cell() -> void:
	var battle := _battle()
	battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(3, 1))
	battle.reinforcements.append(
		Reinforcement.new(P2, Moment.Kind.TURN, 1)
			.add(UnitKind.Id.SNIPER, Vector2i(2, 1))  # 壁
			.add(UnitKind.Id.SNIPER, Vector2i(3, 1))  # 兵がいる
			.add(UnitKind.Id.SNIPER, Vector2i(2, 0))  # 前の兵がずれて入った
	)
	var joined := _joined(_end_phase(battle))
	assert_eq(joined.size(), 3)
	# 壁 (2,1) から歩数 1 で、上の行・左の列が先: (2,0)。
	assert_eq(joined[0].cell, Vector2i(2, 0))
	assert_eq(joined[0].wanted_cell, Vector2i(2, 1))
	# (3,1) から歩数 1: (3,0)。
	assert_eq(joined[1].cell, Vector2i(3, 0))
	# (2,0) は塞がった。歩数 1 の (1,0)。
	assert_eq(joined[2].cell, Vector2i(1, 0))
	assert_eq(Reinforcement.landing_cell(battle, Vector2i(2, 1)), Vector2i(1, 1))


func test_fallen_and_king_half_triggers() -> void:
	var battle := _battle()
	var guard := battle.add_unit(UnitKind.Id.PALADIN, P2, Vector2i(5, 0))
	battle.reinforcements.append(Reinforcement.new(P1, Moment.Kind.FALLEN, P2).add(UnitKind.Id.SNIPER, Vector2i(0, 2)))
	battle.reinforcements.append(Reinforcement.new(P2, Moment.Kind.KING_HALF, P2).add(UnitKind.Id.SNIPER, Vector2i(7, 1)))
	assert_true(_joined(_end_phase(battle)).is_empty())
	assert_true(_joined(_end_phase(battle)).is_empty())
	battle.remove_unit(guard)
	var king := battle.units[1]
	king.hp = king.max_hp() / 2 - 1
	assert_eq(_joined(_end_phase(battle)).size(), 1, "プレイヤー2 の番: 将の HP が半分を切った組")
	assert_eq(_joined(_end_phase(battle)).size(), 1, "次のプレイヤー1 の番: 相手の兵が倒れた組")


func test_level_and_equipment_carry_over() -> void:
	var battle := _battle()
	battle.reinforcements.append(
		Reinforcement.new(P2, Moment.Kind.TURN, 1).add(UnitKind.Id.PALADIN, Vector2i(6, 2), [Equipment.Id.IRON_SHIELD], 2, 10)
	)
	var joined := _joined(_end_phase(battle))
	var unit := battle.unit_by_id(joined[0].unit_id)
	assert_eq(unit.level, 2)
	assert_eq(joined[0].level, 2)
	assert_eq(unit.equipment, [Equipment.Id.IRON_SHIELD] as Array[Equipment.Id])
	assert_eq(joined[0].hp, unit.max_hp())
	# 出来事を読む所も、始めのレベルを写す（戦績、再生の盤）。
	var stats := BattleStats.new(battle)
	stats.feed(joined[0])
	assert_eq(stats.units[unit.id].level, 2)
	var replay: RefCounted = preload("res://game/replay_board.gd").of(battle)
	replay.pieces.erase(unit.id)
	replay.feed(joined[0])
	assert_eq(replay.pieces[unit.id].level, 2)


func test_waiting_units_are_not_on_the_board() -> void:
	# 加わる前の兵は盤にいない: 全滅の判定にも、脅威範囲にも数えない。
	var battle := Maps.battle(ROWS)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 3))
	var foe := battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(7, 3))
	battle.win_conditions[P1] = [GameWonEvent.Reason.ROUTED]
	battle.reinforcements.append(Reinforcement.new(P2, Moment.Kind.TURN, 1).add(UnitKind.Id.SNIPER, Vector2i(0, 0)))
	var threat := Threat.against(battle, P1)
	assert_false(threat.has(Vector2i(0, 1)), "まだいない狙撃手の射程を数えた")
	assert_true(Threat.next_phase(battle, P2).units.size() == battle.units.size(), "先読みで増援が加わった")
	assert_true(battle.reinforcements.size() == 1 and battle.joined_groups.is_empty(), "先読みで加わった扱いになった")
	battle.remove_unit(foe)
	battle.settle([])
	assert_eq(battle.winner, P1, "盤の敵がいなければ、待っている増援があっても全滅で勝ち")


func test_clones_share_the_groups_but_not_the_joined_record() -> void:
	var battle := _battle()
	battle.reinforcements.append(Reinforcement.new(P2, Moment.Kind.TURN, 1).add(UnitKind.Id.PALADIN, Vector2i(6, 2)))
	var copy := battle.clone()
	assert_eq(_joined(_end_phase(copy)).size(), 1)
	assert_true(battle.joined_groups.is_empty())
	assert_eq(_joined(_end_phase(battle)).size(), 1)


func test_a_scenario_hands_its_groups_to_the_battle() -> void:
	var scenario := Scenario.versus(BoardGenerator.Stage.PLAIN)
	scenario.reinforcements.append(Reinforcement.new(P2, Moment.Kind.TURN, 3))
	var setup := MatchSetup.new()
	setup.scenario = scenario
	setup.set_human(P1, MatchSetup.default_deck(UnitKind.Army.MILITARY))
	setup.set_human(P2, MatchSetup.default_deck(UnitKind.Army.FANTASY))
	var battle := setup.create_battle()
	assert_eq(battle.reinforcements.size(), 1)


## 大きい魔物（docs/big-monsters.md）の増援: 書いたマスを左上に、占めるマスの全部が空いた所へ置く。
## 書いたマスが塞がっていれば、占めるマスが全部空く、いちばん近い左上へ。出来事に大きさが乗る（画面が大きく歩かせる）。
func test_a_big_monster_joins_whole() -> void:
	var battle := _battle()
	battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(5, 1))  # 書いたマス（4,0）の 2x2 に掛かる
	battle.reinforcements.append(Reinforcement.new(P2, Moment.Kind.TURN, 1).add(UnitKind.Id.CRAB, Vector2i(4, 0), [], 1, 0, 2))
	var joined := _joined(_end_phase(battle))
	assert_eq(joined.size(), 1)
	assert_eq(joined[0].size, 2)
	var crab := battle.unit_by_id(joined[0].unit_id)
	assert_eq(crab.size, 2)
	assert_ne(crab.cell, Vector2i(4, 0), "塞がった所には置かない")
	for cell: Vector2i in crab.cells():
		assert_true(battle.board.in_bounds(cell))
		assert_true(Terrain.is_walkable(battle.board.terrain_at(cell)), "岩（2,1）に掛からない: %s" % cell)
		assert_eq(battle.unit_at(cell), crab)
	assert_eq(crab.max_hp(), UnitKind.max_hp(UnitKind.Id.CRAB) * Footprint.HP_PERCENT_2 / 100, "大きさの能力値")


## 書いたマスが塞がっていて、いちばん近い空きマスが本陣でも、本陣には降りない（敵の本陣に降りて、すぐ占拠を始めない）。大きい駒も同じ。
func test_a_shifted_unit_never_lands_on_a_headquarters() -> void:
	var battle := Maps.battle(ROWS)
	battle.board.hq_cells = [Vector2i(0, 3), Vector2i(7, 0)] as Array[Vector2i]
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(3, 3))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(5, 0))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 3))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 2))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(2, 3))
	var landed := Reinforcement.landing_cell(battle, Vector2i(1, 3))
	assert_false(battle.board.hq_cells.has(landed), "本陣に降りた: %s" % landed)
	assert_eq(Combat.distance(landed, Vector2i(1, 3)), 2, "本陣のほかで、いちばん近いマス")
	# 大きい駒: 書いたマスは塞がっていて、近いところで占めるマスが本陣に掛かる左上を選ばない。
	var big := Reinforcement.landing_cell(battle, Vector2i(6, 0), 2)
	assert_ne(big, Board.NO_CELL)
	for at in Footprint.cells(big, 2):
		assert_false(battle.board.hq_cells.has(at), "大きい駒が本陣に掛かった: %s" % big)
	# 書いたマスが本陣でも、本陣には置かない。
	assert_false(battle.board.hq_cells.has(Reinforcement.landing_cell(battle, Vector2i(7, 0))), "書いたマスが本陣")
