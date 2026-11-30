extends "res://tests/base_test.gd"
## 手札の札ごとの効果（docs/hand-cards.md の「札」「必殺の札」）。共通の札・軍の札・必殺の札。配る・引く・山切れ・CPU は test_hand.gd。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2
const C := Card.Id

const ROWS: Array[String] = [
	"........",
	"...F....",
	"........",
]


## MILITARY（P1）と FANTASY（P2）の小さな対戦。手札は入で、手は first / second のとおり（山と捨て札は空）。
## P1: 将 (0,2)、シールドトルーパー (2,1)。P2: 将 (7,0)、パラディン (3,1)。必殺の札はゲージいっぱい。
func _battle(first: Array = [], second: Array = []) -> Battle:
	var battle := Maps.battle(ROWS)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 2))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(2, 1))
	battle.add_unit(UnitKind.Id.PALADIN, P2, Vector2i(3, 1))
	battle.board.hq_cells = [Vector2i(0, 2), Vector2i(7, 0)]
	battle.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	battle.hand_on = true
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	for side: Unit.Side in [P1, P2]:
		for card: int in (first if side == P1 else second):
			if Card.is_special(card):
				battle.specials[side].append(card)
			else:
				battle.hands[side].append(card)
	return battle


func _trooper(battle: Battle) -> Unit:
	return battle.unit_at(Vector2i(2, 1))


func _paladin(battle: Battle) -> Unit:
	for unit in battle.units:
		if unit.kind == UnitKind.Id.PALADIN:
			return unit
	return null


func _king(battle: Battle, side: Unit.Side) -> Unit:
	for unit in battle.units:
		if unit.side == side and unit.kind == UnitKind.Id.KING:
			return unit
	return null


func _of(events: Array[BattleEvent], type: Script) -> Array[BattleEvent]:
	return events.filter(func(event: BattleEvent) -> bool: return is_instance_of(event, type))


# ---- 共通 ----


func test_shove_and_pull_move_a_foe() -> void:
	var battle := _battle([C.SHOVE, C.PULL], [])
	var paladin := _paladin(battle)
	assert_eq(Hand.targets(battle, C.SHOVE), [paladin.cell] as Array[Vector2i], "味方と隣り合う敵だけ（遠い将は選べない）")
	assert_eq(Hand.spots(battle, C.SHOVE, paladin.cell), [Vector2i(3, 0), Vector2i(4, 1), Vector2i(3, 2)] as Array[Vector2i])
	assert_false(Hand.targets(battle, C.PULL).has(paladin.cell), "もう隣にいる敵は引き寄せない")
	var events := battle.apply(PlayCardAction.new(C.SHOVE, paladin.cell, Vector2i(4, 1))).events
	var pushed := events[1] as UnitPushedEvent
	assert_eq([pushed.unit_id, pushed.from, pushed.to, paladin.cell], [paladin.id, Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 1)])
	var spots := Hand.spots(battle, C.PULL, paladin.cell)
	assert_true(spots.has(Vector2i(3, 1)), "味方の隣へ")
	assert_false(spots.has(Vector2i(5, 1)), "味方の隣でないマスへは引き寄せない")
	battle.apply(PlayCardAction.new(C.PULL, paladin.cell, Vector2i(3, 1)))
	assert_eq(paladin.cell, Vector2i(3, 1))


func test_shove_off_the_hq_resets_the_capture_count() -> void:
	var battle := _battle([C.SHOVE], [])
	var paladin := _paladin(battle)
	battle.board.hq_cells = [Vector2i(3, 1), Vector2i(7, 0)]
	battle.capture_turns[P2] = 2
	var events := battle.apply(PlayCardAction.new(C.SHOVE, paladin.cell, Vector2i(4, 1))).events
	assert_eq(battle.capture_turns[P2], 0, "本陣から押し出すと、占拠の数が戻る")
	assert_true(not _of(events, CaptureProgressEvent).is_empty())


func test_swap_and_retreat() -> void:
	var battle := _battle([C.SWAP, C.RETREAT], [])
	var trooper := _trooper(battle)
	var king := _king(battle, P1)
	var events := battle.apply(PlayCardAction.new(C.SWAP, trooper.cell, king.cell)).events
	assert_true(events[1] is UnitsSwappedEvent)
	assert_eq([trooper.cell, king.cell], [Vector2i(0, 2), Vector2i(2, 1)])
	assert_eq(Hand.spots(battle, C.RETREAT, king.cell), [Vector2i(0, 1), Vector2i(1, 2)] as Array[Vector2i], "本陣の隣の空いたマス")
	events = battle.apply(PlayCardAction.new(C.RETREAT, king.cell, Vector2i(1, 2))).events
	assert_true(events[1] is UnitTeleportedEvent)


func test_snare_roots_a_foe_through_their_next_phase() -> void:
	var battle := _battle([C.SNARE], [])
	battle.piles = [[C.WARD, C.WARD, C.WARD], [C.WARD, C.WARD, C.WARD]]  # 番の始めに山が尽きないように
	var paladin := _paladin(battle)
	assert_false(Hand.targets(battle, C.SNARE).has(_king(battle, P2).cell), "将は足止めできない")
	battle.apply(PlayCardAction.new(C.SNARE, paladin.cell))
	battle.apply(EndPhaseAction.new())
	assert_true(paladin.is_rooted(), "相手の次の番に動けない")
	battle.apply(EndPhaseAction.new())
	battle.apply(EndPhaseAction.new())
	assert_false(paladin.is_rooted(), "相手の次の番の始めには外れている")


func test_restock_and_disrupt_move_the_hand() -> void:
	var battle := _battle([C.RESTOCK, C.DISRUPT], [C.SNARE, C.WARD])
	battle.piles = [[C.PULL, C.SHOVE, C.SWAP], []]
	battle.apply(PlayCardAction.new(C.RESTOCK))
	assert_eq(Hand.of(battle, P1), [C.DISRUPT, C.SWAP, C.SHOVE, C.PULL] as Array[int], "補充で %d 枚" % Card.RESTOCK_DRAW)
	battle.apply(PlayCardAction.new(C.DISRUPT))
	assert_eq(Hand.of(battle, P2), [C.SNARE] as Array[int], "撹乱で、相手の最後の札を捨てさせる")
	assert_eq(Hand.discards_of(battle, P2), [C.WARD] as Array[int])


# ---- 連邦 ----


func test_barrage_hits_the_target_and_foes_beside_it() -> void:
	var battle := _battle([C.BARRAGE], [])
	var paladin := _paladin(battle)
	var second := battle.add_unit(UnitKind.Id.SORCERER, P2, Vector2i(4, 1))
	var far := battle.add_unit(UnitKind.Id.PRIEST, P2, Vector2i(5, 2))
	assert_false(Hand.targets(battle, C.BARRAGE).has(_king(battle, P2).cell), "味方から %d マスより遠い敵は選べない" % Card.BARRAGE_RANGE)
	var events := battle.apply(PlayCardAction.new(C.BARRAGE, second.cell)).events
	var hurt := _of(events, HandDamagedEvent)
	assert_eq(hurt.size(), 2, "相手と、その上下左右の敵")
	assert_eq((hurt[0] as HandDamagedEvent).reason, HandDamagedEvent.Reason.CARD)
	assert_eq([paladin.hp, second.hp, far.hp], [paladin.max_hp() - Card.BARRAGE_DAMAGE, second.max_hp() - Card.BARRAGE_DAMAGE, far.max_hp()])


func test_sandbag_places_a_barricade_beside_an_ally() -> void:
	var battle := _battle([C.SANDBAG], [])
	var cells := Hand.targets(battle, C.SANDBAG)
	assert_true(cells.has(Vector2i(2, 0)) and not cells.has(Vector2i(5, 0)), "味方の隣の空いたマスだけ")
	var events := battle.apply(PlayCardAction.new(C.SANDBAG, Vector2i(2, 0))).events
	assert_true(events[1] is BarricadePlacedEvent)
	assert_true(Statuses.has(_trooper(battle), Status.Type.BRACE), "隣の味方は構える")
	assert_eq(battle.board.field_effects[0].side, P1)


func test_blast_clears_a_foe_effect_or_sets_off_a_barrel() -> void:
	var battle := _battle([C.BLAST], [C.BLAST])
	FieldEffects.place_barricade(battle, P2, Vector2i(5, 1))
	FieldEffects.place_barricade(battle, P1, Vector2i(1, 1))
	battle.board.add_barrel(Vector2i(4, 1))
	assert_eq(Hand.targets(battle, C.BLAST), [Vector2i(4, 1), Vector2i(5, 1)] as Array[Vector2i], "相手の効果と樽（自分の盾は選べない）")
	var events := battle.apply(PlayCardAction.new(C.BLAST, Vector2i(5, 1))).events
	assert_true(events[1] is FieldEffectRemovedEvent)
	battle.apply(EndPhaseAction.new())
	var paladin := _paladin(battle)
	events = battle.apply(PlayCardAction.new(C.BLAST, Vector2i(4, 1))).events
	assert_true(events[1] is BarrelExplodedEvent and (events[1] as BarrelExplodedEvent).attacker_id == 0, "起こした駒はいない")
	assert_eq(paladin.hp, paladin.max_hp() - MapObject.BLAST_DAMAGE, "周りの駒すべてに当たる（自分の兵にも）")
	assert_eq(battle.board.object_at(Vector2i(4, 1)), MapObject.Type.NONE)


func test_blast_hurts_the_foes_inside_the_cleared_effect() -> void:
	var battle := _battle([C.BLAST], [])
	FieldEffects.place_smoke(battle, P2, Vector2i(5, 1))
	var inside := battle.add_unit(UnitKind.Id.SORCERER, P2, Vector2i(5, 0))
	var paladin := _paladin(battle)
	var events := battle.apply(PlayCardAction.new(C.BLAST, Vector2i(5, 1))).events
	assert_true(events[1] is FieldEffectRemovedEvent)
	assert_eq(inside.hp, inside.max_hp() - Card.BLAST_DAMAGE, "消した煙幕の中の敵に")
	assert_eq(paladin.hp, paladin.max_hp(), "煙幕の外の敵には当たらない")


func test_orders_lets_a_spent_unit_near_the_king_act_again() -> void:
	var battle := _battle([C.ORDERS], [])
	var trooper := _trooper(battle)
	assert_true(Hand.targets(battle, C.ORDERS).is_empty(), "行動を終えた兵がいない")
	battle.apply(WaitAction.new(trooper.id))
	trooper.cell = Vector2i(5, 2)
	assert_true(Hand.targets(battle, C.ORDERS).is_empty(), "将から %d マスより遠い" % Card.ORDERS_RANGE)
	trooper.cell = Vector2i(1, 2)
	var events := battle.apply(PlayCardAction.new(C.ORDERS, trooper.cell)).events
	assert_true(events[1] is UnitReactivatedEvent)
	assert_true(battle.can_act(trooper))


func test_fall_in_moves_a_unit_beside_one_of_its_kind() -> void:
	var battle := _battle([C.FALL_IN], [])
	var trooper := _trooper(battle)
	assert_true(Hand.targets(battle, C.FALL_IN).is_empty(), "同じ兵種の味方がいない")
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(6, 2))
	var spots := Hand.spots(battle, C.FALL_IN, trooper.cell)
	assert_eq(spots, [Vector2i(6, 1), Vector2i(5, 2), Vector2i(7, 2)] as Array[Vector2i])
	var events := battle.apply(PlayCardAction.new(C.FALL_IN, trooper.cell, Vector2i(5, 2))).events
	assert_true(events[1] is UnitTeleportedEvent and trooper.cell == Vector2i(5, 2))
	assert_true(Statuses.has(trooper, Status.Type.BRACE) and Statuses.has(battle.unit_at(Vector2i(6, 2)), Status.Type.BRACE), "2 体とも構える")


func test_spotter_aims_a_fresh_rearguard() -> void:
	var battle := _battle([C.SPOTTER], [])
	assert_true(Hand.targets(battle, C.SPOTTER).is_empty(), "後衛がいない")
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(0, 0))
	battle.apply(PlayCardAction.new(C.SPOTTER, sniper.cell))
	assert_true(Statuses.has(sniper, Status.Type.AIM))


func test_supply_shuffles_the_discards_back_and_draws() -> void:
	var battle := _battle([C.SUPPLY], [])
	battle.discards = [[C.SNARE, C.PULL], []]
	var events := battle.apply(PlayCardAction.new(C.SUPPLY)).events
	assert_true(events[1] is PileShuffledEvent)
	assert_eq(Hand.of(battle, P1).size(), Card.SUPPLY_DRAW)
	assert_eq(Hand.pile_left(battle, P1), 2 - Card.SUPPLY_DRAW)
	assert_eq(Hand.discards_of(battle, P1), [C.SUPPLY] as Array[int], "補給そのものは捨て札へ")


# ---- 騎士領 ----


func test_interpose_brings_a_vanguard_beside_an_ally() -> void:
	var battle := _battle([], [C.INTERPOSE])
	battle.apply(EndPhaseAction.new())
	var paladin := _paladin(battle)
	var spots := Hand.spots(battle, C.INTERPOSE, paladin.cell)
	assert_true(spots.has(Vector2i(6, 0)) and spots.has(Vector2i(7, 1)), "将の隣へ")
	battle.apply(PlayCardAction.new(C.INTERPOSE, paladin.cell, Vector2i(6, 0)))
	assert_eq(paladin.cell, Vector2i(6, 0))


func test_ward_gives_a_barrier() -> void:
	var battle := _battle([], [C.WARD])
	battle.apply(EndPhaseAction.new())
	var paladin := _paladin(battle)
	assert_false(Hand.targets(battle, C.WARD).has(_king(battle, P2).cell), "将には付けない")
	battle.apply(PlayCardAction.new(C.WARD, paladin.cell))
	assert_true(Statuses.has(paladin, Status.Type.BARRIER))
	assert_false(Hand.targets(battle, C.WARD).has(paladin.cell))


func test_rift_swaps_a_foe_with_an_ally() -> void:
	var battle := _battle([], [C.RIFT])
	battle.apply(EndPhaseAction.new())
	var trooper := _trooper(battle)
	var paladin := _paladin(battle)
	assert_false(Hand.targets(battle, C.RIFT).has(_king(battle, P1).cell), "将は選べない")
	assert_eq(Hand.spots(battle, C.RIFT, trooper.cell), [paladin.cell] as Array[Vector2i])
	var events := battle.apply(PlayCardAction.new(C.RIFT, trooper.cell, paladin.cell)).events
	assert_true(events[1] is UnitsSwappedEvent)
	assert_eq([trooper.cell, paladin.cell], [Vector2i(3, 1), Vector2i(2, 1)])


func test_challenge_pulls_a_foe_beside_a_vanguard() -> void:
	var battle := _battle([], [C.CHALLENGE])
	battle.apply(EndPhaseAction.new())
	var trooper := _trooper(battle)
	var paladin := _paladin(battle)
	paladin.cell = Vector2i(6, 1)
	assert_true(Hand.targets(battle, C.CHALLENGE).has(trooper.cell))
	assert_true(Hand.spots(battle, C.CHALLENGE, trooper.cell).has(Vector2i(5, 1)), "前衛の隣へ")
	battle.apply(PlayCardAction.new(C.CHALLENGE, trooper.cell, Vector2i(5, 1)))
	assert_eq(trooper.cell, Vector2i(5, 1))


func test_mourn_hits_a_foe_that_felled_an_ally() -> void:
	var battle := _battle([], [C.MOURN])
	battle.apply(EndPhaseAction.new())
	var trooper := _trooper(battle)
	assert_true(Hand.targets(battle, C.MOURN).is_empty(), "味方を倒した敵がいない")
	trooper.slew_sides |= 1 << P2
	battle.apply(PlayCardAction.new(C.MOURN, trooper.cell))
	assert_eq(trooper.hp, trooper.max_hp() - Card.MOURN_DAMAGE)


func test_stitch_roots_a_foe_and_its_neighbours() -> void:
	var battle := _battle([], [C.STITCH])
	var next := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(2, 2))
	battle.apply(EndPhaseAction.new())
	var trooper := _trooper(battle)
	var events := battle.apply(PlayCardAction.new(C.STITCH, trooper.cell)).events
	assert_eq(_of(events, StatusAppliedEvent).size(), 2)
	assert_true(trooper.is_rooted() and next.is_rooted())


func test_meditate_readies_a_skill() -> void:
	var battle := _battle([], [C.MEDITATE])
	battle.apply(EndPhaseAction.new())
	var paladin := _paladin(battle)
	assert_true(Hand.targets(battle, C.MEDITATE).is_empty(), "クールダウンの無い味方は選べない")
	paladin.skill_cooldown = 3
	battle.apply(PlayCardAction.new(C.MEDITATE, paladin.cell))
	assert_eq(paladin.skill_cooldown, 0)


# ---- 必殺の札 ----


func test_assault_and_eruption_are_the_ults() -> void:
	var battle := _battle([C.ASSAULT], [C.ERUPTION])
	var events := battle.apply(PlayCardAction.new(C.ASSAULT)).events
	assert_true(Statuses.has(_trooper(battle), Status.Type.ASSAULT), "総員突撃と同じ")
	assert_false(_of(events, UltUsedEvent).size() > 0, "必殺技を使ったことにはしない")
	battle.apply(EndPhaseAction.new())
	var paladin := _paladin(battle)
	paladin.skill_cooldown = 3
	battle.apply(PlayCardAction.new(C.ERUPTION))
	assert_eq(paladin.skill_cooldown, 0, "魔力解放と同じ")


func test_reserves_and_recall_bring_a_unit_beside_the_hq() -> void:
	var battle := _battle([C.RESERVES], [C.RECALL])
	var cells := Hand.targets(battle, C.RESERVES)
	assert_eq(cells, [Vector2i(0, 1), Vector2i(1, 2)] as Array[Vector2i])
	var events := battle.apply(PlayCardAction.new(C.RESERVES, Vector2i(0, 1))).events
	var joined := battle.unit_at(Vector2i(0, 1))
	assert_true(events[1] is UnitSpawnedEvent and joined.kind == UnitKind.Id.SHIELD_TROOPER and joined.side == P1)
	assert_true(joined.acted, "加わった番は動けない")
	battle.apply(EndPhaseAction.new())
	assert_true(Hand.targets(battle, C.RECALL).is_empty(), "倒れた兵がいない")
	var paladin := _paladin(battle)
	Growth.grow_to(paladin, 3)
	battle.remove_unit(paladin, null)
	assert_eq(Hand.targets(battle, C.RECALL), [Vector2i(6, 0), Vector2i(7, 1)] as Array[Vector2i])
	battle.apply(PlayCardAction.new(C.RECALL, Vector2i(7, 1)))
	var back := battle.unit_at(Vector2i(7, 1))
	assert_eq([back.kind, back.level, back.hp], [UnitKind.Id.PALADIN, 3, back.max_hp() / Card.RECALL_HP_DIVISOR])


func test_starfall_hits_around_the_target() -> void:
	var battle := _battle([], [C.STARFALL])
	var corner := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(3, 2))
	battle.apply(EndPhaseAction.new())
	var trooper := _trooper(battle)
	battle.apply(PlayCardAction.new(C.STARFALL, trooper.cell))
	assert_eq([trooper.hp, corner.hp], [trooper.max_hp() - Card.STARFALL_DAMAGE, corner.max_hp() - Card.STARFALL_DAMAGE], "周り 8 マス")


func test_mass_specials() -> void:
	var battle := _battle([C.SECOND_WAVE, C.SUPPRESS], [C.AEGIS, C.GREAT_STITCH, C.WARCRY, C.SANCTUM])
	var trooper := _trooper(battle)
	battle.apply(WaitAction.new(trooper.id))
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	battle.apply(PlayCardAction.new(C.SECOND_WAVE))
	assert_true(battle.can_act(trooper) and Statuses.has(trooper, Status.Type.FATIGUE), "もう一度行動でき、反動が付く")
	battle.apply(EndPhaseAction.new())
	var paladin := _paladin(battle)
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	battle.apply(PlayCardAction.new(C.AEGIS))
	assert_true(Statuses.has(paladin, Status.Type.BARRIER) and Statuses.has(_king(battle, P2), Status.Type.BARRIER))
	battle.apply(EndPhaseAction.new())
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	battle.apply(PlayCardAction.new(C.SUPPRESS))
	assert_eq(paladin.skill_cooldown, Card.SUPPRESS_TURNS)
	battle.apply(EndPhaseAction.new())
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	battle.apply(PlayCardAction.new(C.GREAT_STITCH))
	assert_true(trooper.is_rooted() and _king(battle, P1).is_rooted(), "将も")
	battle.apply(EndPhaseAction.new())
	battle.apply(EndPhaseAction.new())
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	battle.apply(PlayCardAction.new(C.WARCRY))
	assert_true(Statuses.has(paladin, Status.Type.RESOLVE))
	battle.apply(EndPhaseAction.new())
	battle.apply(EndPhaseAction.new())
	battle.ult_gauge = [Ults.GAUGE_MAX, Ults.GAUGE_MAX]
	battle.apply(PlayCardAction.new(C.SANCTUM))
	assert_eq(battle.board.field_effects.back().type, FieldEffect.Type.SANCTUARY)
	assert_eq(battle.board.field_effects.back().center, _king(battle, P2).cell)
