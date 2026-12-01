extends "res://tests/base_test.gd"
## 対戦の画面の枠（game/battle_hud.gd）: 拠点の札、対戦の始めの「対戦ルール」。
## どれも大きさは中身で変えない（CLAUDE.md の人間の決定。11/22）。

const BattleHud := preload("res://game/battle_hud.gd")
const Palette := preload("res://game/ui_palette.gd")
const Text := preload("res://game/text.gd")
const BattleTexts := preload("res://game/battle_texts.gd")
const StrongholdFlags := preload("res://game/stronghold_flags.gd")
const WinText := preload("res://game/win_text.gd")


func _hud() -> BattleHud:
	var hud := BattleHud.new()
	hud.setup([Palette.TEAM_BLUE, Palette.TEAM_RED] as Array[Color])
	return hud


func test_stronghold_chip_keeps_its_size_whatever_the_holds() -> void:
	var hud := _hud()
	await settle(hud)
	hud.set_stronghold([0, 0] as Array[int], 6, -1, "")
	await settle(hud)
	var before := hud.stronghold_chip_size()
	assert_eq(before, BattleHud.STRONGHOLD_CHIP_SIZE)
	assert_eq(hud.stronghold_text(), "拠点 青 0 / 6 赤 0 / 6")
	assert_false(hud.stronghold_urgent())
	hud.set_stronghold([5, 0] as Array[int], 6, 0, "あと 1 回")
	await settle(hud)
	assert_eq(hud.stronghold_chip_size(), before)
	assert_eq(hud.stronghold_text(), "拠点 青 5 / 6 赤 0 / 6")
	assert_true(hud.stronghold_urgent())
	hud.set_stronghold([0, 0] as Array[int], 0, -1, "")
	assert_eq(hud.stronghold_text(), "", "拠点の無い対戦では出さない")
	hud.free()


## 拠点が 1 つでも 3 つでも、もっと多くても、札は同じ大きさで、旗の並びは決まった幅の欄に収まる。
func test_stronghold_chip_is_the_same_for_any_number_of_bases() -> void:
	var hud := _hud()
	await settle(hud)
	var needed := Stronghold.HOLDS_TO_WIN
	for owners: Array in [[], [-1], [0], [0, -1, 1], [0, 1, 1, -1, 0, 1]]:
		var typed: Array[int] = []
		typed.assign(owners)
		hud.set_stronghold([3, 2] as Array[int], needed, -1, "", typed)
		await settle(hud)
		assert_eq(hud.stronghold_chip_size(), BattleHud.STRONGHOLD_CHIP_SIZE, "拠点 %d つで札の大きさが変わる" % owners.size())
		assert_eq(hud.stronghold_owners(), typed)
		assert_eq(hud.stronghold_text(), "拠点 青 3 / %d 赤 2 / %d" % [needed, needed], "陣営ごとの数は、拠点の数に依らない")
		var flags := hud._stronghold_flags
		assert_eq(flags.size.x, StrongholdFlags.WIDTH, "旗の欄の幅")
		for index in owners.size():
			var at: Vector2 = flags.flag_position(index)
			assert_true(at.x >= 0.0 and at.x + StrongholdFlags.FLAG.x <= StrongholdFlags.WIDTH + 0.01, "旗 %d が欄からはみ出す（拠点 %d つ）" % [index, owners.size()])
	hud.free()


## 拠点の持ち主は、確保を進めている陣営（いまの決まりでは、拠点は盤に 1 つ）。
func test_stronghold_owner_is_the_side_that_holds() -> void:
	var setup := MatchSetup.versus_human(
		BoardGenerator.Stage.PLAIN, 1, MatchSetup.default_deck(UnitKind.Army.MILITARY), MatchSetup.default_deck(UnitKind.Army.FANTASY))
	assert_eq(WinText.stronghold_owners(setup.create_battle()), [] as Array[int], "拠点の無い対戦")
	setup.rules = [OptionalRules.STRONGHOLD] as Array[StringName]
	var battle := setup.create_battle()
	assert_eq(WinText.stronghold_owners(battle), [-1] as Array[int], "だれも確保していない")
	battle.stronghold_holds[1] = 2
	assert_eq(WinText.stronghold_owners(battle), [1] as Array[int])
	battle.stronghold_holds[1] = 0
	battle.stronghold_holds[0] = 1
	assert_eq(WinText.stronghold_owners(battle), [0] as Array[int])


## 中身が枠に収まる（はみ出して切れない）。
func test_stronghold_chip_fits_its_content() -> void:
	var hud := _hud()
	await settle(hud)
	var needed := Stronghold.HOLDS_TO_WIN
	hud.set_stronghold([needed, needed] as Array[int], needed, 0, "")
	await settle(hud)
	var row := hud._stronghold_panel.get_child(0) as Control
	assert_true(row.get_combined_minimum_size().x + 20.0 <= BattleHud.STRONGHOLD_CHIP_SIZE.x,
		"拠点の札の中身が収まらない: %s" % row.get_combined_minimum_size())
	assert_eq(hud.stronghold_chip_size(), BattleHud.STRONGHOLD_CHIP_SIZE)
	hud.free()


## 「対戦ルール」: 札の数（勝利条件 1〜3 枚、縫い目の様子 0〜2 枚）で枠の大きさを変えず、中身が収まり、どの札の説明も切れない。
func test_notice_keeps_its_size_and_fits_any_cards() -> void:
	var hud := _hud()
	await settle(hud)
	var sizes := {}
	var goals: Array[int] = [GameWonEvent.Reason.KING_DEFEATED, GameWonEvent.Reason.HQ_CAPTURED, GameWonEvent.Reason.STRONGHOLD_HELD,
		GameWonEvent.Reason.TURNS_HELD, GameWonEvent.Reason.ROUTED, GameWonEvent.Reason.BOSS_SLAIN]
	for goal_count: int in [1, 2, 3]:
		for sign_count: int in [0, 2]:
			for hand: bool in [false, true]:
				var cards: Array[Array] = []
				for i in goal_count:
					cards.append([&"goal", goals[i], "名前", "3 ターン、敵の本陣を占拠し続ける"])
				for i in sign_count:
					cards.append([&"sign", i, "名前", "森にいる駒が受けるダメージ 0.6 倍"])
				if hand:
					cards.append([&"hand", BattleTexts.hand_rule_line()])
				hud.show_notice(cards)
				await settle(hud)
				sizes[hud.notice_rect().size] = true
				var column := hud._notice.get_child(0) as Control
				assert_true(column.get_combined_minimum_size().y + 28.0 <= BattleHud.NOTICE_SIZE.y,
					"中身が収まらない（勝利条件 %d・様子 %d・手札 %s）: %s" % [goal_count, sign_count, hand, column.get_combined_minimum_size()])
				assert_eq(hud.notice_cut_texts(), [] as Array[String])
				assert_eq(hud.notice_text().split("\n").size(), goal_count + sign_count + (1 if hand else 0))
	assert_eq(sizes.keys(), [BattleHud.NOTICE_SIZE])
	hud.hide_notice()
	assert_eq(hud.notice_text(), "")
	hud.free()


## 対戦の始めの「対戦ルール」の札: 人の側から見た、いま効いている勝利条件（並びは WinText.ORDER）と縫い目の様子。
func test_rule_cards_list_the_live_win_conditions() -> void:
	var board := preload("res://tests/support/maps.gd").board(["1...", "...2"])
	var battle := Battle.new(board)
	battle.win_conditions = [Scenario.STANDARD_WIN_CONDITIONS.duplicate(), Scenario.STANDARD_WIN_CONDITIONS.duplicate()]
	var cards := BattleTexts.rule_cards(battle, Unit.Side.PLAYER1)
	assert_eq(cards.map(func(card: Array) -> int: return card[1]), [GameWonEvent.Reason.KING_DEFEATED, GameWonEvent.Reason.HQ_CAPTURED])
	assert_eq(cards[0][2], "大将の撃破")
	# 大将の撃破の無い話（全滅だけ）でも成り立つ。相手が守り切る戦いは「時間の限り」が付く。
	battle.win_conditions = [[GameWonEvent.Reason.ROUTED], [GameWonEvent.Reason.KING_DEFEATED, GameWonEvent.Reason.TURNS_HELD]]
	battle.hold_turns = 10
	cards = BattleTexts.rule_cards(battle, Unit.Side.PLAYER1)
	assert_eq(cards.map(func(card: Array) -> int: return card[1]), [GameWonEvent.Reason.ROUTED, GameWonEvent.Reason.TURNS_HELD])
	assert_true(cards[1][3].contains("10"), cards[1][3])
	cards = BattleTexts.rule_cards(battle, Unit.Side.PLAYER2)
	assert_eq(cards.map(func(card: Array) -> int: return card[1]), [GameWonEvent.Reason.TURNS_HELD, GameWonEvent.Reason.KING_DEFEATED])
	# 手札のある対戦は、手札の決まりの 1 行が最後に付く（山の枚数、番の始めに引く枚数、持っていられる枚数）。
	battle.hand_on = true
	cards = BattleTexts.rule_cards(battle, Unit.Side.PLAYER1)
	assert_eq(cards[-1][0], &"hand")
	assert_true(cards[-1][1].contains(str(Card.DECK_SIZE)) and cards[-1][1].contains(str(Hand.KEEP)), cards[-1][1])


## 実際の札の文（どの勝利条件も、どの縫い目の様子も）が、札の欄に収まる（説明は 2 行まで）。
func test_every_real_card_text_fits() -> void:
	const RuleCard := preload("res://game/rule_card.gd")
	const Names := preload("res://game/names.gd")
	var card := RuleCard.new()
	await settle(card)
	var args := {"turns": 10, "capture": Battle.CAPTURE_TURNS_TO_WIN, "holds": Stronghold.HOLDS_TO_WIN}
	for reason: int in GameWonEvent.Reason.values():
		var word := String(GameWonEvent.Reason.find_key(reason)).to_lower()
		card.show_goal(reason, Text.t("battle.goal.name." + word), Text.t("battle.goal.win." + word, args))
		await settle(card)
		assert_true(card.fits(), card.shown_text())
	card.show_goal(GameWonEvent.Reason.TURNS_HELD, Text.t("battle.goal.name.deadline"), Text.t("battle.goal.deadline", args))
	await settle(card)
	assert_true(card.fits(), card.shown_text())
	for sign: int in Seam.Sign.values():
		card.show_sign(sign, Names.sign_name(sign), Names.sign_summary(sign))
		await settle(card)
		assert_true(card.fits(), card.shown_text())
		assert_eq(card.size, RuleCard.SIZE)
	card.free()


## 番人の名前がいちばん長い（Maps.BOSS_NAME_MAX 字）ときも、「〜の撃破」の名前が札の欄で切れない。枠の大きさは変わらない。
func test_longest_boss_name_fits_the_card() -> void:
	const RuleCard := preload("res://game/rule_card.gd")
	const Maps := preload("res://game/maps.gd")
	var card := RuleCard.new()
	await settle(card)
	var before: Variant = Text.shared.get("boss")
	Text.shared["boss"] = "縫".repeat(Maps.BOSS_NAME_MAX)
	card.show_goal(GameWonEvent.Reason.BOSS_SLAIN, Text.t("battle.goal.name.boss_slain"), Text.t("battle.goal.win.boss_slain"))
	await settle(card)
	assert_true(card.fits(), card.shown_text())
	var name_label: Label = card._name
	var width := name_label.get_theme_font("font").get_string_size(name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_label.get_theme_font_size("font_size")).x
	assert_true(width <= RuleCard.SIZE.x - RuleCard.MARK_SIDE - 40.0, "名前が切れる: %s（%.0f px）" % [name_label.text, width])
	assert_eq(card.size, RuleCard.SIZE)
	# 短い名前は、もとの大きさのまま。
	card.show_goal(GameWonEvent.Reason.KING_DEFEATED, Text.t("battle.goal.name.king_defeated"), Text.t("battle.goal.win.king_defeated"))
	await settle(card)
	assert_true(card.fits(), card.shown_text())
	if before == null:
		Text.shared.erase("boss")
	else:
		Text.shared["boss"] = before
	card.free()
