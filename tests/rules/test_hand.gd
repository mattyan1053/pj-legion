extends "res://tests/base_test.gd"
## 手札（選べる決まり OptionalRules.HAND。docs/hand-cards.md）。部隊の山、配る・引く・使う・捨てる、構え、山切れ、札ごとの効果、切のとき何も起きないこと、CPU。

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
## P1: 将 (0,2)、シールドトルーパー (2,1)。P2: 将 (7,0)、パラディン (3,1)。
func _battle(first: Array = [], second: Array = []) -> Battle:
	var battle := Maps.battle(ROWS)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 2))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(2, 1))
	battle.add_unit(UnitKind.Id.PALADIN, P2, Vector2i(3, 1))
	battle.board.hq_cells = [Vector2i(0, 2), Vector2i(7, 0)]
	battle.hand_on = true
	battle.hands = [first.duplicate(), second.duplicate()]
	return battle


func _setup(rules: Array[StringName], battle_seed := 3) -> MatchSetup:
	var setup := MatchSetup.new()
	setup.battle_seed = battle_seed
	setup.set_cpu(P1, UnitKind.Army.MILITARY)
	setup.set_cpu(P2, UnitKind.Army.FANTASY)
	setup.rules = rules
	return setup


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


# ---- 部隊の山 ----


func test_the_cpu_ranks_every_card_once() -> void:
	# 札を足して RANK に書き忘れると、CPU はその札を使わず、山を組むときも選ばない（docs/hand-cards.md の「札を足すとき」）。
	var ranked: Array[int] = []
	ranked.assign(CpuCards.RANK)
	var sorted := ranked.duplicate()
	sorted.sort()
	assert_eq(sorted, Card.pool(), "RANK に無い札か、2 度ある札がある")


func test_the_pool_has_21_cards_and_a_deck_is_seven_different_ones() -> void:
	assert_eq(Card.pool().size(), 21, "札は 21 種")
	for id: Card.Id in C.values():
		assert_eq(Card.from_key(Card.key(id)), id)
	var seven: Array[int] = [C.SHOVE, C.PULL, C.SWAP, C.RETREAT, C.ECHO, C.SNARE, C.CLEAR]
	assert_true(Card.is_deck(seven))
	var short := seven.slice(0, 6)
	assert_false(Card.is_deck(short), "6 枚では山にならない")
	var twice := seven.duplicate()
	twice[6] = C.SHOVE
	assert_false(Card.is_deck(twice), "同じ札は 2 枚入らない")


func test_cpu_builds_a_valid_deck_and_the_setup_falls_back_to_it() -> void:
	for army: UnitKind.Army in [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]:
		var deck := CpuDeck.build(army)
		assert_true(Card.is_deck(deck.cards), "CPU の編成の山")
		assert_eq(CpuCards.choose_cards(deck), deck.cards, "同じ部隊なら同じ山")
	var setup := _setup([OptionalRules.HAND])
	setup.decks[P1].cards = []
	assert_eq(setup.cards_of(P1), CpuCards.choose_cards(setup.decks[P1]), "選んでいなければ CPU の決め方")
	setup.decks[P1].cards = [C.RECYCLE, C.KEEP]
	var filled := setup.cards_of(P1)
	assert_true(Card.is_deck(filled) and filled.slice(0, 2) == [C.RECYCLE, C.KEEP], "足りないぶんを CPU の決め方で足す: %s" % [filled])
	var mine: Array[int] = [C.SNARE, C.RESTOCK, C.FLOOD, C.SEAL, C.READY, C.SURGE, C.TRAIN]
	setup.decks[P1].cards = mine
	assert_eq(setup.cards_of(P1), mine, "部隊の山")
	assert_eq(setup.decks[P1].copy().cards, mine, "写しにも山")


# ---- 配る・引く ----


func test_off_by_default_and_nothing_is_dealt() -> void:
	var battle := _setup([]).create_battle()
	assert_false(battle.hand_on)
	assert_eq(battle.hands, [[], []])
	assert_false(battle.can_apply(PlayCardAction.new(C.SNARE, battle.units[0].cell)))
	var events := battle.apply(EndPhaseAction.new()).events
	assert_true(_of(events, CardDrawnEvent).is_empty(), "切なら、札は引かない")
	assert_true(OptionalRules.DEFAULTS.has(OptionalRules.HAND), "対戦モードの既定は入（Issue #47 の 11/30）")
	assert_false(MatchSetup.new().rules.has(OptionalRules.HAND), "対戦設定（MatchSetup）の既定は切（ストーリーの話は入にしない）")
	assert_true(OptionalRules.choosable().has(OptionalRules.HAND), "対戦設定で入にできる")
	assert_eq(CpuCards.pick(battle), null, "切なら、CPU は札を使わない")


func test_arm_deals_the_starting_hand_from_the_squad_deck_without_touching_the_battle_rng() -> void:
	var off := _setup([]).create_battle()
	var setup := _setup([OptionalRules.HAND])
	var on := setup.create_battle()
	assert_true(on.hand_on)
	assert_eq(on.rng.state, off.rng.state, "山は対戦の乱数で混ぜない")
	for side: Unit.Side in [P1, P2]:
		assert_eq(Hand.of(on, side).size(), Hand.START_CARDS)
		assert_eq(Hand.pile_left(on, side), Card.DECK_SIZE - Hand.START_CARDS)
		var all: Array = on.hands[side] + on.piles[side]
		all.sort()
		var deck := setup.cards_of(side)
		deck.sort()
		assert_eq(all, deck, "部隊の山の 7 枚")
	assert_eq(_setup([OptionalRules.HAND]).create_battle().hands, on.hands, "同じ種なら同じ手札")
	assert_ne(_setup([OptionalRules.HAND], 4).create_battle().piles, on.piles, "種が違えば山の並びも違う")


func test_draws_at_the_start_of_the_phase_and_the_hand_has_no_cap_mid_turn() -> void:
	var battle := _battle([C.SNARE, C.SEAL, C.READY, C.TRAIN], [])
	battle.piles = [[C.SHOVE], [C.PULL]]
	var events := battle.apply(EndPhaseAction.new([C.TRAIN] as Array[int])).events
	var drawn := _of(events, CardDrawnEvent)
	assert_eq(drawn.size(), Hand.DRAW_PER_PHASE)
	assert_eq([drawn[0].side, drawn[0].card, drawn[0].hand_size, drawn[0].pile_left], [P2, C.PULL, 1, 0])
	battle.apply(EndPhaseAction.new())
	assert_eq(Hand.of(battle, P1), [C.SNARE, C.SEAL, C.READY, C.SHOVE], "番の途中は持っていられる枚数を超えてよい")


# ---- 使う ----


func test_any_number_of_cards_a_phase_but_not_while_a_unit_is_acting() -> void:
	var battle := _battle([C.SNARE, C.SEAL, C.TRAIN], [])
	var trooper := _trooper(battle)
	var paladin := _paladin(battle)
	assert_true(battle.apply(MoveAction.new(trooper.id, Vector2i(2, 0))).accepted)
	assert_false(battle.can_apply(PlayCardAction.new(C.SNARE, paladin.cell)), "行動の途中の駒がいる間は使えない")
	assert_true(battle.apply(UndoMoveAction.new(trooper.id)).accepted)
	assert_true(battle.apply(PlayCardAction.new(C.SNARE, paladin.cell)).accepted)
	assert_true(battle.apply(PlayCardAction.new(C.SEAL, paladin.cell)).accepted, "1 つの番に何枚でも")
	assert_true(battle.apply(PlayCardAction.new(C.TRAIN, trooper.cell)).accepted)
	assert_eq(Hand.of(battle, P1), [])
	assert_eq(Hand.discards_of(battle, P1), [C.SNARE, C.SEAL, C.TRAIN] as Array[int], "使った札は捨て札へ")
	assert_false(trooper.acted, "札は、駒の行動を使わない")
	assert_false(battle.can_apply(PlayCardAction.new(C.READY, trooper.cell)), "手に無い札は使えない")


func test_clone_keeps_hands_piles_and_discards_apart() -> void:
	var battle := _battle([C.SNARE], [])
	battle.piles = [[C.SEAL], []]
	var copy := battle.clone()
	copy.apply(PlayCardAction.new(C.SNARE, _paladin(copy).cell))
	assert_eq(Hand.of(battle, P1), [C.SNARE] as Array[int])
	assert_eq(Hand.discards_of(battle, P1), [] as Array[int])
	assert_eq(Hand.discards_of(copy, P1), [C.SNARE] as Array[int])


# ---- 番の終わり ----


func test_ending_the_phase_discards_down_to_keep() -> void:
	var battle := _battle([C.SNARE, C.SEAL, C.READY, C.TRAIN, C.SURGE], [])
	assert_eq(Hand.discards_needed(battle), 2)
	assert_false(battle.can_apply(EndPhaseAction.new()), "持っていられる枚数を超えたまま終えられない")
	assert_false(battle.can_apply(EndPhaseAction.new([C.SNARE] as Array[int])), "ちょうど超えたぶん")
	assert_false(battle.can_apply(EndPhaseAction.new([C.SNARE, C.SNARE] as Array[int])), "手にある札だけ")
	var events := battle.apply(EndPhaseAction.new([C.TRAIN, C.SNARE] as Array[int])).events
	var dropped := _of(events, CardDiscardedEvent)
	assert_eq(dropped.size(), 2)
	assert_true(events[0] is CardDiscardedEvent, "フェーズを終える前に捨てる")
	assert_eq([dropped[0].card, dropped[0].reason, dropped[1].hand_size], [C.TRAIN, CardDiscardedEvent.Reason.TURN_END, Hand.KEEP])
	assert_eq(Hand.of(battle, P1), [C.SEAL, C.READY, C.SURGE] as Array[int])
	assert_eq(Hand.discards_of(battle, P1), [C.TRAIN, C.SNARE] as Array[int])


func test_keep_raises_the_limit_for_this_phase_only() -> void:
	var battle := _battle([C.KEEP, C.SNARE, C.SEAL, C.READY, C.TRAIN, C.SURGE], [])
	battle.apply(PlayCardAction.new(C.KEEP))
	assert_eq(Hand.discards_needed(battle), 0, "温存で、この番は %d 枚まで" % (Hand.KEEP + Card.KEEP_BONUS))
	assert_true(battle.apply(EndPhaseAction.new()).accepted)
	battle.apply(EndPhaseAction.new())
	assert_eq(Hand.keep_of(battle, P1), Hand.KEEP, "次の番には戻る")


# ---- 構え ----


func test_brace_discards_a_card_and_softens_attacks_until_the_next_own_phase() -> void:
	var battle := _battle([C.SNARE, C.SEAL], [])
	var trooper := _trooper(battle)
	var paladin := _paladin(battle)
	assert_false(battle.can_apply(BraceAction.new(C.READY, trooper.cell)), "手に無い札は捨てられない")
	assert_false(battle.can_apply(BraceAction.new(C.SNARE, paladin.cell)), "構えは味方に")
	assert_true(Hand.can_brace_now(battle), "構えを選び始められる")
	assert_false(Hand.can_brace_now(_battle([], [])), "手札が無ければ構えられない")
	var events := battle.apply(BraceAction.new(C.SNARE, trooper.cell)).events
	assert_false(Hand.can_brace_now(battle), "1 つの番に %d 回（帯の「構え」も押せない）" % Hand.BRACE_PER_PHASE)
	assert_true(events[0] is CardDiscardedEvent and (events[0] as CardDiscardedEvent).reason == CardDiscardedEvent.Reason.BRACE)
	assert_true(events[1] is StatusAppliedEvent and Statuses.has(trooper, Status.Type.BRACE))
	assert_eq(Hand.discards_of(battle, P1), [C.SNARE] as Array[int])
	assert_false(battle.can_apply(BraceAction.new(C.SEAL, _king(battle, P1).cell)), "1 つの番に %d 回" % Hand.BRACE_PER_PHASE)
	battle.apply(EndPhaseAction.new())
	var plain := Combat.hit(battle, paladin, trooper).amount
	Statuses.remove(trooper, Status.Type.BRACE, StatusRemovedEvent.Reason.EXPIRED)
	var full := Combat.hit(battle, paladin, trooper).amount
	assert_eq(full - plain, Hand.BRACE_GUARD, "受ける攻撃のダメージ -%d" % Hand.BRACE_GUARD)
	Statuses.add(trooper, Status.Type.BRACE, Hand.BRACE_TURNS)
	battle.apply(EndPhaseAction.new())
	assert_false(Statuses.has(trooper, Status.Type.BRACE), "次の自分の番の始めに外れる")


# ---- 山が尽きたとき ----


func test_card_draws_stop_at_an_empty_pile_without_penalty() -> void:
	var battle := _battle([C.RESTOCK], [])
	battle.piles = [[C.SEAL], []]
	battle.discards = [[C.SNARE], []]
	var king := _king(battle, P1)
	var events := battle.apply(PlayCardAction.new(C.RESTOCK)).events
	assert_eq(_of(events, CardDrawnEvent).size(), 1, "山にあるぶんだけ引く")
	assert_true(_of(events, HandDamagedEvent).is_empty() and _of(events, PileShuffledEvent).is_empty(), "札で引くときは、山が尽きても何も起きない")
	assert_eq(king.hp, king.max_hp())


func test_an_empty_pile_at_the_phase_start_waits_for_a_choice() -> void:
	var battle := _battle([], [])
	battle.discards = [[], [C.SNARE, C.SEAL]]
	var events := battle.apply(EndPhaseAction.new()).events
	var offered := _of(events, PileChoiceOfferedEvent)
	assert_eq(offered.size(), 1)
	assert_eq([offered[0].side, offered[0].discard_size, battle.pile_choice], [P2, 2, P2])
	assert_false(battle.can_apply(EndPhaseAction.new()), "選ぶまで、ほかの行動は待つ")
	assert_eq(CpuPlayer.new().next_action(battle).get_script(), PileChoiceAction, "CPU も選ぶ")


func test_rebuilding_hurts_the_king_and_draws() -> void:
	var battle := _battle([], [C.TRAIN])
	battle.discards = [[], [C.SNARE, C.SEAL]]
	battle.hand_seed = 7
	battle.apply(EndPhaseAction.new())
	var foe_king := _king(battle, P2)
	var rng_state := battle.rng.state
	var events := battle.apply(PileChoiceAction.new(true)).events
	assert_true(events[0] is PileShuffledEvent and (events[0] as PileShuffledEvent).reason == PileShuffledEvent.Reason.REBUILD)
	var hurt := _of(events, HandDamagedEvent)
	assert_eq(hurt.size(), 1)
	assert_eq([hurt[0].unit_id, hurt[0].reason, foe_king.hp], [foe_king.id, HandDamagedEvent.Reason.REBUILD, foe_king.max_hp() - Hand.REBUILD_DAMAGE])
	assert_eq(Hand.of(battle, P2).size(), 2, "再構築した山から引く")
	assert_eq(Hand.of(battle, P2)[0], C.TRAIN, "手札は山に戻さない")
	assert_eq(Hand.pile_left(battle, P2) + Hand.of(battle, P2).size(), 3)
	assert_eq(battle.rng.state, rng_state, "混ぜるのに対戦の乱数は使わない")
	assert_eq(battle.pile_choice, -1)
	assert_true(battle.can_apply(EndPhaseAction.new()))


func test_not_rebuilding_draws_nothing_and_hurts_every_other_ally() -> void:
	var battle := _battle([], [])
	battle.discards = [[], [C.SNARE]]
	battle.apply(EndPhaseAction.new())
	var foe_king := _king(battle, P2)
	var paladin := _paladin(battle)
	var events := battle.apply(PileChoiceAction.new(false)).events
	var hurt := _of(events, HandDamagedEvent)
	assert_eq(hurt.size(), 1, "将のほかの味方の全員（ここではパラディンだけ）")
	assert_eq([hurt[0].unit_id, hurt[0].reason], [paladin.id, HandDamagedEvent.Reason.NO_DRAW])
	assert_eq(paladin.hp, paladin.max_hp() - Hand.NO_DRAW_DAMAGE)
	assert_eq(foe_king.hp, foe_king.max_hp())
	assert_true(Hand.of(battle, P2).is_empty(), "何も引かない")
	assert_eq(Hand.discards_of(battle, P2), [C.SNARE] as Array[int], "捨て札は残る")


func test_nothing_to_rebuild_means_no_draw_and_no_choice() -> void:
	var battle := _battle([], [C.SNARE])
	var events := battle.apply(EndPhaseAction.new()).events
	assert_true(_of(events, PileChoiceOfferedEvent).is_empty() and _of(events, CardDrawnEvent).is_empty())
	assert_eq(battle.pile_choice, -1)


func test_flood_makes_the_foe_draw_and_can_empty_their_pile() -> void:
	var battle := _battle([C.FLOOD], [])
	battle.piles = [[], [C.SHOVE]]
	battle.discards = [[], [C.PULL]]
	var events := battle.apply(PlayCardAction.new(C.FLOOD)).events
	assert_eq(Hand.of(battle, P2), [C.SHOVE] as Array[int], "相手の手札が増える（山にあるぶん）")
	assert_true(_of(events, HandDamagedEvent).is_empty())
	battle.apply(EndPhaseAction.new())
	assert_eq(battle.pile_choice, P2, "相手の番の始めに、山が 0 枚の選択へ追い込む")


func test_a_king_felled_by_rebuilding_ends_the_battle() -> void:
	var battle := _battle([], [])
	battle.discards = [[], [C.SNARE]]
	battle.apply(EndPhaseAction.new())
	_king(battle, P2).hp = Hand.REBUILD_DAMAGE
	battle.apply(PileChoiceAction.new(true))
	assert_true(battle.is_over())
	assert_eq(battle.winner, P1)


func test_cpu_rebuilds_unless_the_king_is_at_risk() -> void:
	var battle := _battle([], [])
	battle.discards = [[], [C.SNARE, C.SEAL, C.READY, C.TRAIN]]
	battle.apply(EndPhaseAction.new())
	assert_true(CpuCards.choose_pile(battle).rebuild, "将が元気で、捨て札が多いなら再構築")
	_king(battle, P2).hp = Hand.REBUILD_DAMAGE
	assert_false(CpuCards.choose_pile(battle).rebuild, "再構築で将が倒れるなら、引かない")


func test_echo_hits_for_the_discard_pile() -> void:
	var battle := _battle([C.ECHO], [])
	var paladin := _paladin(battle)
	assert_false(Hand.can_play(battle, C.ECHO), "捨て札が無ければ使えない")
	battle.discards = [[C.SNARE, C.SEAL, C.READY], []]
	var events := battle.apply(PlayCardAction.new(C.ECHO, paladin.cell)).events
	assert_eq(paladin.hp, paladin.max_hp() - 3 * Card.ECHO_DAMAGE)
	assert_eq((_of(events, HandDamagedEvent)[0] as HandDamagedEvent).reason, HandDamagedEvent.Reason.ECHO)


# ---- 札ごとの効果 ----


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


func test_snare_strip_and_cleanse_move_statuses() -> void:
	var battle := _battle([C.SNARE, C.STRIP, C.CLEANSE], [])
	battle.piles = [[C.TRAIN, C.SEAL, C.READY], [C.TRAIN, C.SEAL, C.READY]]  # 番の始めに山が尽きないように
	var paladin := _paladin(battle)
	var trooper := _trooper(battle)
	assert_false(Hand.targets(battle, C.SNARE).has(_king(battle, P2).cell), "将は足止めできない")
	battle.apply(PlayCardAction.new(C.SNARE, paladin.cell))
	battle.apply(EndPhaseAction.new())
	assert_true(paladin.is_rooted(), "相手の次の番に動けない")
	battle.apply(EndPhaseAction.new())
	battle.apply(EndPhaseAction.new())
	assert_false(paladin.is_rooted(), "相手の次の番の始めには外れている")
	battle.hands[P1] = [C.STRIP, C.CLEANSE]
	battle.apply(EndPhaseAction.new())
	Statuses.add(paladin, Status.Type.BARRIER, 2)
	Statuses.add(paladin, Status.Type.AIM, 2)
	assert_true(Hand.targets(battle, C.STRIP).has(paladin.cell))
	var events := battle.apply(PlayCardAction.new(C.STRIP, paladin.cell)).events
	assert_eq(_of(events, StatusRemovedEvent).size(), 2)
	assert_false(Statuses.has(paladin, Status.Type.BARRIER) or Statuses.has(paladin, Status.Type.AIM))
	assert_true(Hand.targets(battle, C.CLEANSE).is_empty(), "悪い状態の無い味方は選べない")
	Statuses.add(trooper, Status.Type.FATIGUE, 2)
	battle.apply(PlayCardAction.new(C.CLEANSE, trooper.cell))
	assert_false(Statuses.has(trooper, Status.Type.FATIGUE))


func test_clear_removes_one_foe_field_effect() -> void:
	var battle := _battle([], [])
	FieldEffects.place_barricade(battle, P1, Vector2i(5, 1))
	battle.hands[P2] = [C.CLEAR]
	battle.apply(EndPhaseAction.new())
	assert_eq(Hand.targets(battle, C.CLEAR), [Vector2i(5, 1)] as Array[Vector2i])
	var events := battle.apply(PlayCardAction.new(C.CLEAR, Vector2i(5, 1))).events
	assert_true(events[1] is FieldEffectRemovedEvent and (events[1] as FieldEffectRemovedEvent).reason == FieldEffectRemovedEvent.Reason.DISPELLED)
	assert_true(battle.board.field_effects.is_empty())


func test_deck_cards_move_the_hand_and_the_pile() -> void:
	var battle := _battle([C.RESTOCK, C.SALVAGE, C.REDRAW, C.RECYCLE], [C.SURGE])
	battle.piles = [[C.SAP, C.SURGE, C.CLEANSE, C.SNARE, C.SEAL, C.READY, C.TRAIN], []]
	battle.discards = [[C.PULL], []]
	battle.apply(PlayCardAction.new(C.RESTOCK))
	assert_eq(Hand.of(battle, P1), [C.SALVAGE, C.REDRAW, C.RECYCLE, C.TRAIN, C.READY] as Array[int], "補充で 2 枚")
	battle.apply(PlayCardAction.new(C.SALVAGE))
	assert_true(Hand.of(battle, P1).has(C.RESTOCK), "回収は、捨て札のいちばん上（使った補充）を戻す")
	assert_false(Hand.discards_of(battle, P1).has(C.SALVAGE), "回収は、使うと無くなる")
	var before := Hand.of(battle, P1).size()
	battle.apply(PlayCardAction.new(C.REDRAW))
	assert_eq(Hand.of(battle, P1).size(), before - 1, "引き直しは、ほかの札と同じ枚数を引く")
	assert_true(Hand.can_play(battle, C.DISRUPT) == false, "手に無い")
	if Hand.of(battle, P1).has(C.RECYCLE):
		battle.apply(PlayCardAction.new(C.RECYCLE))
		assert_eq(Hand.discards_of(battle, P1), [] as Array[int], "再編で、捨て札は全部山へ（再編は無くなる）")
	battle.hands[P1].append(C.DISRUPT)
	battle.apply(PlayCardAction.new(C.DISRUPT))
	assert_eq(Hand.of(battle, P2), [] as Array[int], "撹乱で、相手の最後の札を捨てさせる")
	assert_eq(Hand.discards_of(battle, P2), [C.SURGE] as Array[int])


func test_skill_gauge_and_growth_cards() -> void:
	var battle := _battle([C.SEAL, C.READY, C.SURGE, C.SAP, C.TRAIN], [])
	var paladin := _paladin(battle)
	var trooper := _trooper(battle)
	battle.apply(PlayCardAction.new(C.SEAL, paladin.cell))
	assert_eq(paladin.skill_cooldown, Card.SEAL_TURNS)
	assert_false(Hand.targets(battle, C.READY).has(trooper.cell), "クールダウンの無い味方は選べない")
	trooper.skill_cooldown = 3
	battle.apply(PlayCardAction.new(C.READY, trooper.cell))
	assert_eq(trooper.skill_cooldown, 0)
	battle.ult_gauge = [0, 500]
	battle.apply(PlayCardAction.new(C.SURGE))
	battle.apply(PlayCardAction.new(C.SAP))
	assert_eq(battle.ult_gauge, [Card.SURGE_GAUGE, 500 - Card.SAP_GAUGE] as Array[int])
	var events := battle.apply(PlayCardAction.new(C.TRAIN, trooper.cell)).events
	assert_eq(trooper.experience, Card.TRAIN_EXPERIENCE)
	assert_eq((_of(events, ExperienceGainedEvent)[0] as ExperienceGainedEvent).reason, ExperienceGainedEvent.Reason.CARD)


# ---- CPU ----


func test_cpu_plays_cards_it_can_apply_and_never_reads_the_foe_hand() -> void:
	var battle := _battle([C.SNARE], [C.SEAL, C.READY])
	var action := CpuPlayer.new().next_action(battle)
	assert_true(action is PlayCardAction and (action as PlayCardAction).card == C.SNARE, "手の届く敵を足止めする")
	var blind := battle.clone()
	blind.hands[P2] = [C.TRAIN]
	blind.piles[P2] = [C.SHOVE, C.PULL]
	assert_eq((CpuPlayer.new().next_action(blind) as PlayCardAction).target, (action as PlayCardAction).target, "相手の手札と山の中身で、手が変わらない")


func test_cpu_ends_the_phase_with_the_right_discards() -> void:
	var battle := _battle([C.RECYCLE, C.KEEP, C.REDRAW, C.SNARE, C.SALVAGE], [])
	for unit in battle.units:
		if unit.side == P1:
			battle.apply(WaitAction.new(unit.id))
	var action := CpuCards.finish(battle)
	while not action is EndPhaseAction:
		assert_true(battle.apply(action).accepted, "CPU の手は受け付けられる")
		action = CpuCards.finish(battle)
	assert_true(battle.can_apply(action))


func test_cpu_games_with_cards_finish_and_use_cards() -> void:
	var setup := _setup([OptionalRules.STRONGHOLD, OptionalRules.HAND], 2)
	setup.scenario = Scenario.versus(BoardGenerator.Stage.LABYRINTH)
	var battle := setup.create_battle()
	var cpu := CpuPlayer.new()
	var plays := 0
	for i in 160:
		if battle.is_over():
			break
		var action := cpu.next_action(battle)
		assert_true(battle.can_apply(action))
		plays += 1 if action is PlayCardAction else 0
		if action is EndPhaseAction:
			assert_eq(Hand.of(battle, battle.phase).size() - (action as EndPhaseAction).discards.size() <= Hand.keep_of(battle, battle.phase), true)
		battle.apply(action)
	assert_true(plays >= 1, "CPU が札を使わない")
