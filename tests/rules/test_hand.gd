extends "res://tests/base_test.gd"
## 手札（選べる決まり OptionalRules.HAND。docs/hand-cards.md）。部隊の山、配る・引く・使う・捨てる、構え、山切れ、札ごとの効果、必殺の札、切のとき何も起きないこと、CPU。
## 札ごとの効果は test_hand_cards.gd。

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
	ranked.assign(CpuCards.RANK + CpuCards.SPECIAL_RANK)
	ranked.sort()
	assert_eq(ranked, Card.all(), "RANK・SPECIAL_RANK に無い札か、2 度ある札がある")
	for card: Card.Id in CpuCards.RANK:
		assert_false(Card.is_special(card), "RANK に必殺の札がある")


func test_cards_are_seven_common_seven_per_army_and_seven_specials_per_army() -> void:
	for id: Card.Id in C.values():
		assert_eq(Card.from_key(Card.key(id)), id)
	assert_eq(Card.COMMON.size(), 7)
	for army: UnitKind.Army in [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]:
		var pool := Card.pool(army)
		assert_eq(pool.size(), 14, "共通 7 と軍の 7")
		assert_eq(Card.specials_of(army).size(), 7)
		for card in pool:
			assert_true(Card.army_of(card) in [UnitKind.Army.NONE, army] and not Card.is_special(card))
		for card in Card.specials_of(army):
			assert_true(Card.army_of(card) == army and Card.is_special(card) and Card.kind_of(card) == Card.Kind.SPECIAL)
	assert_eq(Card.all().size(), 35)
	var seven: Array[int] = [C.SHOVE, C.PULL, C.SWAP, C.RETREAT, C.BARRAGE, C.SNARE, C.SANDBAG]
	assert_true(Card.is_deck(seven, UnitKind.Army.MILITARY))
	assert_false(Card.is_deck(seven, UnitKind.Army.FANTASY), "ほかの軍の札は入らない")
	assert_false(Card.is_deck(seven.slice(0, 6), UnitKind.Army.MILITARY), "6 枚では山にならない")
	var twice := seven.duplicate()
	twice[6] = C.SHOVE
	assert_false(Card.is_deck(twice, UnitKind.Army.MILITARY), "同じ札は 2 枚入らない")
	var specials: Array[int] = [C.ASSAULT, C.BOMBARD, C.RESERVES]
	assert_true(Card.is_specials(specials, UnitKind.Army.MILITARY))
	assert_false(Card.is_specials(specials, UnitKind.Army.FANTASY))
	assert_false(Card.is_specials(specials.slice(0, 2), UnitKind.Army.MILITARY), "必殺は 3 枚")


func test_cpu_builds_a_valid_deck_and_the_setup_falls_back_to_it() -> void:
	for army: UnitKind.Army in [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]:
		var deck := CpuDeck.build(army)
		assert_true(Card.is_deck(deck.cards, army), "CPU の編成の山")
		assert_true(Card.is_specials(deck.specials, army), "CPU の編成の必殺の札")
		assert_eq(CpuCards.choose_cards(deck), deck.cards, "同じ部隊なら同じ山")
	var setup := _setup([OptionalRules.HAND])
	setup.decks[P1].cards = []
	setup.decks[P1].specials = []
	assert_eq(setup.cards_of(P1), CpuCards.choose_cards(setup.decks[P1]), "選んでいなければ CPU の決め方")
	assert_eq(setup.specials_of(P1), CpuCards.choose_specials(setup.decks[P1]))
	setup.decks[P1].cards = [C.SUPPLY, C.DISRUPT, C.WARD]
	var filled := setup.cards_of(P1)
	assert_true(Card.is_deck(filled, UnitKind.Army.MILITARY) and filled.slice(0, 2) == [C.SUPPLY, C.DISRUPT], "足りないぶんを CPU の決め方で足す（ほかの軍の札は外す）: %s" % [filled])
	setup.decks[P1].specials = [C.BLOCKADE]
	var specials := setup.specials_of(P1)
	assert_true(Card.is_specials(specials, UnitKind.Army.MILITARY) and specials[0] == C.BLOCKADE, "必殺の札も足す: %s" % [specials])
	var mine: Array[int] = [C.SNARE, C.RESTOCK, C.DISRUPT, C.BLAST, C.ORDERS, C.SUPPLY, C.FALL_IN]
	setup.decks[P1].cards = mine
	assert_eq(setup.cards_of(P1), mine, "部隊の山")
	assert_eq(setup.decks[P1].copy().cards, mine, "写しにも山")
	setup.decks[P1].specials = [C.SUPPRESS, C.RESUPPLY, C.SECOND_WAVE]
	assert_eq(setup.decks[P1].copy().specials, [C.SUPPRESS, C.RESUPPLY, C.SECOND_WAVE] as Array[int], "写しにも必殺の札")
	var battle := setup.create_battle()
	assert_eq(Hand.specials_of(battle, P1), [C.SUPPRESS, C.RESUPPLY, C.SECOND_WAVE] as Array[int], "必殺の札は山に入らず、手もとに")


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
	var battle := _battle([C.SNARE, C.BARRAGE, C.MEDITATE, C.WARD], [])
	battle.piles = [[C.SHOVE], [C.PULL]]
	var events := battle.apply(EndPhaseAction.new([C.WARD] as Array[int])).events
	var drawn := _of(events, CardDrawnEvent)
	assert_eq(drawn.size(), Hand.DRAW_PER_PHASE)
	assert_eq([drawn[0].side, drawn[0].card, drawn[0].hand_size, drawn[0].pile_left], [P2, C.PULL, 1, 0])
	battle.apply(EndPhaseAction.new())
	assert_eq(Hand.of(battle, P1), [C.SNARE, C.BARRAGE, C.MEDITATE, C.SHOVE], "番の途中は持っていられる枚数を超えてよい")


# ---- 使う ----


func test_any_number_of_cards_a_phase_but_not_while_a_unit_is_acting() -> void:
	var battle := _battle([C.SNARE, C.BARRAGE, C.WARD], [])
	var trooper := _trooper(battle)
	var paladin := _paladin(battle)
	assert_true(battle.apply(MoveAction.new(trooper.id, Vector2i(2, 0))).accepted)
	assert_false(battle.can_apply(PlayCardAction.new(C.SNARE, paladin.cell)), "行動の途中の駒がいる間は使えない")
	assert_true(battle.apply(UndoMoveAction.new(trooper.id)).accepted)
	assert_true(battle.apply(PlayCardAction.new(C.SNARE, paladin.cell)).accepted)
	assert_true(battle.apply(PlayCardAction.new(C.BARRAGE, paladin.cell)).accepted, "1 つの番に何枚でも")
	assert_true(battle.apply(PlayCardAction.new(C.WARD, trooper.cell)).accepted)
	assert_eq(Hand.of(battle, P1), [])
	assert_eq(Hand.discards_of(battle, P1), [C.SNARE, C.BARRAGE, C.WARD] as Array[int], "使った札は捨て札へ")
	assert_false(trooper.acted, "札は、駒の行動を使わない")
	assert_false(battle.can_apply(PlayCardAction.new(C.MEDITATE, trooper.cell)), "手に無い札は使えない")


func test_clone_keeps_hands_piles_and_discards_apart() -> void:
	var battle := _battle([C.SNARE], [])
	battle.piles = [[C.BARRAGE], []]
	var copy := battle.clone()
	copy.apply(PlayCardAction.new(C.SNARE, _paladin(copy).cell))
	assert_eq(Hand.of(battle, P1), [C.SNARE] as Array[int])
	assert_eq(Hand.discards_of(battle, P1), [] as Array[int])
	assert_eq(Hand.discards_of(copy, P1), [C.SNARE] as Array[int])


# ---- 番の終わり ----


func test_ending_the_phase_discards_down_to_keep() -> void:
	var battle := _battle([C.SNARE, C.BARRAGE, C.MEDITATE, C.WARD, C.RESTOCK], [])
	assert_eq(Hand.discards_needed(battle), 2)
	assert_false(battle.can_apply(EndPhaseAction.new()), "持っていられる枚数を超えたまま終えられない")
	assert_false(battle.can_apply(EndPhaseAction.new([C.SNARE] as Array[int])), "ちょうど超えたぶん")
	assert_false(battle.can_apply(EndPhaseAction.new([C.SNARE, C.SNARE] as Array[int])), "手にある札だけ")
	var events := battle.apply(EndPhaseAction.new([C.WARD, C.SNARE] as Array[int])).events
	var dropped := _of(events, CardDiscardedEvent)
	assert_eq(dropped.size(), 2)
	assert_true(events[0] is CardDiscardedEvent, "フェーズを終える前に捨てる")
	assert_eq([dropped[0].card, dropped[0].reason, dropped[1].hand_size], [C.WARD, CardDiscardedEvent.Reason.TURN_END, Hand.KEEP])
	assert_eq(Hand.of(battle, P1), [C.BARRAGE, C.MEDITATE, C.RESTOCK] as Array[int])
	assert_eq(Hand.discards_of(battle, P1), [C.WARD, C.SNARE] as Array[int])


# ---- 構え ----


func test_brace_discards_a_card_and_softens_attacks_until_the_next_own_phase() -> void:
	var battle := _battle([C.SNARE, C.BARRAGE], [])
	var trooper := _trooper(battle)
	var paladin := _paladin(battle)
	assert_false(battle.can_apply(BraceAction.new(C.MEDITATE, trooper.cell)), "手に無い札は捨てられない")
	assert_false(battle.can_apply(BraceAction.new(C.SNARE, paladin.cell)), "構えは味方に")
	assert_true(Hand.can_brace_now(battle), "構えを選び始められる")
	assert_false(Hand.can_brace_now(_battle([], [])), "手札が無ければ構えられない")
	var events := battle.apply(BraceAction.new(C.SNARE, trooper.cell)).events
	assert_false(Hand.can_brace_now(battle), "1 つの番に %d 回（帯の「構え」も押せない）" % Hand.BRACE_PER_PHASE)
	assert_true(events[0] is CardDiscardedEvent and (events[0] as CardDiscardedEvent).reason == CardDiscardedEvent.Reason.BRACE)
	assert_true(events[1] is StatusAppliedEvent and Statuses.has(trooper, Status.Type.BRACE))
	assert_eq(Hand.discards_of(battle, P1), [C.SNARE] as Array[int])
	assert_false(battle.can_apply(BraceAction.new(C.BARRAGE, _king(battle, P1).cell)), "1 つの番に %d 回" % Hand.BRACE_PER_PHASE)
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
	battle.piles = [[C.BARRAGE], []]
	battle.discards = [[C.SNARE], []]
	var king := _king(battle, P1)
	var events := battle.apply(PlayCardAction.new(C.RESTOCK)).events
	assert_eq(_of(events, CardDrawnEvent).size(), 1, "山にあるぶんだけ引く")
	assert_true(_of(events, HandDamagedEvent).is_empty() and _of(events, PileShuffledEvent).is_empty(), "札で引くときは、山が尽きても何も起きない")
	assert_eq(king.hp, king.max_hp())


func test_an_empty_pile_at_the_phase_start_waits_for_a_choice() -> void:
	var battle := _battle([], [])
	battle.discards = [[], [C.SNARE, C.BARRAGE]]
	var events := battle.apply(EndPhaseAction.new()).events
	var offered := _of(events, PileChoiceOfferedEvent)
	assert_eq(offered.size(), 1)
	assert_eq([offered[0].side, offered[0].discard_size, battle.pile_choice], [P2, 2, P2])
	assert_false(battle.can_apply(EndPhaseAction.new()), "選ぶまで、ほかの行動は待つ")
	assert_eq(CpuPlayer.new().next_action(battle).get_script(), PileChoiceAction, "CPU も選ぶ")


func test_rebuilding_hurts_the_king_and_draws() -> void:
	var battle := _battle([], [C.WARD])
	battle.discards = [[], [C.SNARE, C.BARRAGE]]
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
	assert_eq(Hand.of(battle, P2)[0], C.WARD, "手札は山に戻さない")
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
	battle.discards = [[], [C.SNARE, C.BARRAGE, C.MEDITATE, C.WARD]]
	battle.apply(EndPhaseAction.new())
	assert_true(CpuCards.choose_pile(battle).rebuild, "将が元気で、捨て札が多いなら再構築")
	_king(battle, P2).hp = Hand.REBUILD_DAMAGE
	assert_false(CpuCards.choose_pile(battle).rebuild, "再構築で将が倒れるなら、引かない")


# ---- 必殺の札 ----


func test_specials_cost_gauge_one_a_phase_and_leave_the_game() -> void:
	var battle := _battle([], [])
	battle.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	battle.specials = [[C.BOMBARD, C.BLOCKADE], []]
	battle.hands[P2] = [C.SNARE]
	assert_false(Hand.can_play(battle, C.BOMBARD), "ゲージが足りなければ使えない")
	battle.ult_gauge = [Ults.GAUGE_MAX, 0]
	assert_false(Ults.can_use(battle) or Ults.is_ready(battle, P1), "手札が入なら、必殺技のボタンは無い（必殺の札に替わる）")
	assert_false(battle.can_apply(UseUltAction.new()))
	var paladin := _paladin(battle)
	var events := battle.apply(PlayCardAction.new(C.BOMBARD)).events
	assert_true(events[0] is CardPlayedEvent)
	assert_eq(paladin.hp, paladin.max_hp() - Card.BOMBARD_DAMAGE, "将のほかの敵全員に")
	assert_eq(_king(battle, P2).hp, _king(battle, P2).max_hp(), "将には当たらない")
	assert_eq(battle.ult_gauge[P1], Ults.GAUGE_MAX - Card.SPECIAL_COST, "ゲージを使う")
	assert_eq(Hand.specials_of(battle, P1), [C.BLOCKADE] as Array[int])
	assert_false(Hand.discards_of(battle, P1).has(C.BOMBARD), "使った必殺の札は捨て札に行かず、無くなる")
	assert_false(Hand.can_play(battle, C.BLOCKADE), "1 つの番に %d 枚まで" % Card.SPECIALS_PER_PHASE)
	battle.apply(EndPhaseAction.new())
	battle.apply(EndPhaseAction.new())
	assert_true(Hand.can_play(battle, C.BLOCKADE), "次の番には使える")
	battle.apply(PlayCardAction.new(C.BLOCKADE))
	assert_true(Hand.of(battle, P2).is_empty(), "封鎖で、相手の手札は全部捨て札へ")


func test_off_the_ult_is_unchanged() -> void:
	var battle := _battle([], [])
	battle.hand_on = false
	battle.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	battle.ult_gauge = [Ults.GAUGE_MAX, 0]
	assert_true(Ults.can_use(battle), "手札が切なら、必殺技はいまのまま")


# ---- CPU ----


# ---- CPU ----


func test_cpu_plays_cards_it_can_apply_and_never_reads_the_foe_hand() -> void:
	var battle := _battle([C.SNARE], [C.STITCH, C.MEDITATE])
	var action := CpuPlayer.new().next_action(battle)
	assert_true(action is PlayCardAction and (action as PlayCardAction).card == C.SNARE, "手の届く敵を足止めする")
	var blind := battle.clone()
	blind.hands[P2] = [C.WARD]
	blind.piles[P2] = [C.SHOVE, C.PULL]
	assert_eq((CpuPlayer.new().next_action(blind) as PlayCardAction).target, (action as PlayCardAction).target, "相手の手札と山の中身で、手が変わらない")


func test_cpu_scores_blast_by_the_one_effect_it_removes() -> void:
	# 発破が消すのは、マスに掛かる最初の 1 つだけ（Hand.blasted_effect）。重なった空の煙幕の下の、敵のいる聖域のぶんは数えない。
	var battle := _battle([C.BLAST], [])
	FieldEffects.place_smoke(battle, P2, Vector2i(6, 1))
	FieldEffects.place_sanctuary(battle, P2, Vector2i(5, 1))
	battle.add_unit(UnitKind.Id.SORCERER, P2, Vector2i(4, 2))
	assert_eq(Hand.blasted_effect(battle, Vector2i(5, 1)).type, FieldEffect.Type.SMOKE, "先にある煙幕が消える")
	var action := CpuCards._blast(battle, false)
	assert_true(action == null or action.target != Vector2i(5, 1) or Hand.blasted_effect(battle, action.target).cells.has(Vector2i(4, 2)),
		"消えない聖域の中の敵を数えて、空の煙幕を狙った")


func test_cpu_ends_the_phase_with_the_right_discards() -> void:
	var battle := _battle([C.SUPPLY, C.DISRUPT, C.RESTOCK, C.SNARE, C.SWAP], [])
	battle.specials = [[C.RESUPPLY], []]
	battle.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	battle.ult_gauge = [Ults.GAUGE_MAX, 0]
	for unit in battle.units:
		if unit.side == P1:
			battle.apply(WaitAction.new(unit.id))
	var action := CpuCards.finish(battle)
	var specials := 0
	while not action is EndPhaseAction:
		specials += 1 if action is PlayCardAction and Card.is_special((action as PlayCardAction).card) else 0
		assert_true(battle.apply(action).accepted, "CPU の手は受け付けられる")
		action = CpuCards.finish(battle)
	assert_true(battle.can_apply(action))
	assert_eq(specials, 1, "ゲージがいっぱいなら、番の終わりに必殺の札を使う（捨てるぶんを出さない）")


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
	assert_true(battle.specials[P1].size() + battle.specials[P2].size() < 2 * Card.SPECIAL_COUNT or battle.turn < 8, "CPU が必殺の札を使わない")
