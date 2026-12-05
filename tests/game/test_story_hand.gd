extends "res://tests/base_test.gd"
## ストーリーの手札（docs/story-hand.md）: 札の解放、手札ありの話、人の山（解放した札だけ）、敵の山（話のファイルの cards・specials）、
## 編成の決まりの札の絞り、取っておく部隊の山、解放の知らせ。

const Story := preload("res://game/story.gd")
const Episode := preload("res://game/episode.gd")
const StoryBattle := preload("res://game/story_battle.gd")
const DeckLibrary := preload("res://game/deck_library.gd")
const SaveStore := preload("res://game/save_store.gd")
const UnlockWindow := preload("res://game/unlock_window.gd")
const RewardMarks := preload("res://game/reward_marks.gd")
const TalkScene := preload("res://game/talk_scene.gd")
const AppContext := preload("res://game/app_context.gd")

const ENEMY_PROBE := """[episode]
title = 見本
map = ridge_path

[cast]
ハーデン = ally
セリス = enemy, spellblade

[before]
ハーデン: 行くぞ。

[after]
ハーデン: 済んだ。

[enemy]
army = fantasy
unit = paladin
unit = sorcerer
"""


func _episode(id: StringName) -> Episode:
	for campaign: RefCounted in Story.campaigns():
		var found: Episode = campaign.find_episode(id)
		if found != null:
			return found
	return null


## 札を解放した話より前は手札なし、次の話から手札あり（物語の並びで決まる）。
func test_the_hand_starts_after_the_first_card_unlock() -> void:
	for campaign: RefCounted in Story.campaigns():
		var unlocked := false
		for episode: Episode in campaign.episodes:
			assert_eq(episode.hand, unlocked, "%s の手札" % episode.id)
			if not episode.unlock_cards.is_empty():
				unlocked = true


## 手札ありの話の対戦は、選べる決まりの手札が入。人の山は解放した札だけ、必殺の札も解放したものだけ。
func test_a_hand_episode_arms_the_hand_with_unlocked_cards() -> void:
	var episode := _episode(&"ridge_ambush")
	assert_true(episode.hand)
	var given: RefCounted = Story.unlocked_before(episode)
	var setup := Story.first_battle(episode).make_setup(3)
	assert_true(setup.rules.has(OptionalRules.HAND))
	var cards := setup.cards_of(Unit.Side.PLAYER1)
	assert_eq(cards.size(), mini(Card.DECK_SIZE, given.cards.filter(func(card: int) -> bool: return not Card.is_special(card)).size()))
	for card in cards + setup.specials_of(Unit.Side.PLAYER1):
		assert_true(given.cards.has(card), "解放していない札: %s" % Card.key(card))
	assert_eq(setup.specials_of(Unit.Side.PLAYER1), [Card.Id.ASSAULT], "必殺の札は解放した 1 枚だけ")
	var battle := setup.create_battle()
	assert_true(battle.hand_on)
	battle.ult_gauge[Unit.Side.PLAYER1] = Ults.GAUGE_MAX
	assert_false(Ults.can_use(battle), "手札ありの話は、必殺技が必殺の札に替わる")
	# 手札なしの話（札を解放する前）は、いまのまま。
	var plain := Story.first_battle(_episode(&"ridge_path")).make_setup(3)
	assert_false(plain.rules.has(OptionalRules.HAND))
	assert_false(plain.create_battle().hand_on)


## 敵の山: 書いていなければ山は無し、必殺の札は軍のある敵だけ必殺技と同じ札 1 枚。軍の無い敵（魔物）は札なし。
func test_enemy_piles_default_by_army() -> void:
	var episode: Episode = Episode.parse(ENEMY_PROBE)
	assert_eq(episode.problems, PackedStringArray())
	var deck := episode.enemy_deck()
	assert_true(deck.exact_cards)
	assert_eq(deck.cards, [])
	assert_eq(deck.specials, [Card.Id.ERUPTION])
	var monsters: Episode = Episode.parse(ENEMY_PROBE.replace("army = fantasy", "army = none").replace("unit = paladin\nunit = sorcerer", "unit = skeleton_brute"))
	assert_eq(monsters.problems, PackedStringArray())
	assert_eq(monsters.enemy_deck().cards, [])
	assert_eq(monsters.enemy_deck().specials, [])
	# 魔物の話でも、手札ありなら対戦は進む（敵は札が無いので、引かずに番を始める）。
	var story := StoryBattle.new(monsters, Story.default_deck(Story.starting()))
	monsters.hand = true
	var battle := story.make_setup(1).create_battle()
	assert_true(battle.hand_on)
	assert_eq(Hand.of(battle, Unit.Side.PLAYER2), [])
	assert_eq(Hand.start_phase(battle, Unit.Side.PLAYER2), [] as Array[BattleEvent])


## 敵の山を書いた話は、そのとおり（足さない）。none は札なし。書き間違いは弾く。
func test_enemy_piles_read_as_written() -> void:
	var episode: Episode = Episode.parse(ENEMY_PROBE.replace("unit = sorcerer\n", "unit = sorcerer\ncards = shove, ward, rift\nspecials = starfall, aegis\n"))
	assert_eq(episode.problems, PackedStringArray())
	episode.hand = true
	var setup := StoryBattle.new(episode, Story.default_deck(Story.starting())).make_setup(1)
	assert_eq(setup.cards_of(Unit.Side.PLAYER2), [Card.Id.SHOVE, Card.Id.WARD, Card.Id.RIFT])
	assert_eq(setup.specials_of(Unit.Side.PLAYER2), [Card.Id.STARFALL, Card.Id.AEGIS])
	var none: Episode = Episode.parse(ENEMY_PROBE.replace("unit = sorcerer\n", "unit = sorcerer\ncards = none\nspecials = none\n"))
	assert_eq(none.enemy_deck().cards, [])
	assert_eq(none.enemy_deck().specials, [])
	for wrong: String in ["cards = barrage", "cards = shove, shove", "specials = assault", "cards = sparkle",
			"cards = shove, pull, swap, retreat, snare, restock, disrupt, ward"]:
		var bad: Episode = Episode.parse(ENEMY_PROBE.replace("unit = sorcerer\n", "unit = sorcerer\n%s\n" % wrong))
		assert_eq(bad.problems.size(), 1, "%s: %s" % [wrong, bad.problems])
	var monsters: Episode = Episode.parse(ENEMY_PROBE.replace("army = fantasy", "army = none").replace("unit = paladin\nunit = sorcerer", "unit = skeleton_brute\ncards = shove"))
	assert_eq(monsters.problems.size(), 1, "軍の無い敵は札を書けない: %s" % monsters.problems)


## 解放の行（[unlock] の card）。知らない札は弾く。
func test_card_unlocks_read() -> void:
	var episode: Episode = Episode.parse(ENEMY_PROBE + "\n[unlock]\ncard = shove\ncard = assault\n")
	assert_eq(episode.problems, PackedStringArray())
	assert_eq(episode.unlock_cards, [Card.Id.SHOVE, Card.Id.ASSAULT])
	assert_eq(Episode.parse(ENEMY_PROBE + "\n[unlock]\ncard = sparkle\n").problems.size(), 1)


## 物語の決まりは、解放した札だけを選ばせる。解放していない札を入れて取っておいた部隊も、対戦では解放した札だけになる。
func test_story_rules_limit_the_cards() -> void:
	var episode := _episode(&"ridge_ambush")
	var given: RefCounted = Story.unlocked_before(episode)
	var rules: DeckRules = Story.rules_of(given)
	assert_true(rules.limits_cards())
	assert_false(rules.allows_card(Card.Id.SNARE), "尾根の待ち伏せの前には、足止めはまだ")
	assert_true(rules.allows_card(Card.Id.SHOVE))
	assert_eq(rules.special_pool(UnitKind.Army.MILITARY), [Card.Id.ASSAULT])
	var deck := Story.default_deck(given)
	deck.cards = [Card.Id.SNARE, Card.Id.SHOVE]
	var story := StoryBattle.new(episode, deck)
	var cards := story.make_setup(1).cards_of(Unit.Side.PLAYER1)
	assert_false(cards.has(Card.Id.SNARE))
	assert_eq(cards[0], Card.Id.SHOVE, "選んだ札を先に残す")
	assert_false(DeckRules.versus().limits_cards(), "対戦の決まりは絞らない")
	# まだ札の無い物語の決まり（最初）は、山の欄を出さない（選べる札が無い）。
	assert_eq(Story.rules_of(Story.starting()).card_pool(UnitKind.Army.MILITARY), [] as Array[int])


## 物語の終わりには、その軍の札と必殺の札が全部そろう。
func test_every_card_is_unlocked_by_the_end() -> void:
	for campaign: RefCounted in Story.campaigns():
		var given: RefCounted = Story.Unlocked.new(campaign)
		for episode: Episode in campaign.episodes:
			given.add(episode)
		if given.cards.is_empty():
			continue  # 札の無い物語（まだ）
		var every: Array[int] = Card.pool(campaign.army) + Card.specials_of(campaign.army)
		for card in every:
			assert_true(given.cards.has(card), "%s: %s が解放されない" % [campaign.id, Card.key(card)])
		# 最初の解放で山がそろう（山が 7 枚に足りないと、すぐ山が尽きて罰を受ける）。
		for episode: Episode in campaign.episodes:
			if not episode.unlock_cards.is_empty():
				var plain := episode.unlock_cards.filter(func(card: int) -> bool: return not Card.is_special(card))
				assert_true(plain.size() >= Card.DECK_SIZE, "%s: 最初の解放で山の 7 枚がそろう" % episode.id)
				assert_true(episode.unlock_cards.has(Card.ult_card(campaign.army)), "%s: 最初の解放に必殺技と同じ札" % episode.id)
				break


## 解放の知らせ: 札ごとに 1 行。解放の窓の札は「新しい札」「新しい必殺の札」、話のカードの印は 1 つ。
func test_card_news() -> void:
	var episode := _episode(&"ridge_path")
	var lines: Array = Story.unlocked_before(episode).news_of(episode)
	var cards := lines.filter(func(line: RefCounted) -> bool: return line.card >= 0)
	assert_eq(cards.size(), episode.unlock_cards.size())
	var special: RefCounted = cards.filter(func(line: RefCounted) -> bool: return Card.is_special(line.card))[0]
	assert_eq(UnlockWindow.card_parts(special)[0], "新しい必殺の札")
	assert_eq(UnlockWindow.card_parts(cards[0])[0], "新しい札")
	assert_eq(RewardMarks.count_of(episode), episode.unlock_kinds.size() + episode.unlock_items.size() + 1 + (1 if episode.budget_up > 0 else 0))


## ストーリー用の部隊の山は、取っておく部隊に書き、読み戻せる（解放していない札も消さずに残す）。
func test_story_piles_are_saved() -> void:
	var dir := "user://test_story_hand_%d" % randi()
	var library := DeckLibrary.new()
	library.store = SaveStore.new(dir)
	var rules: DeckRules = Story.rules_of(Story.unlocked_before(_episode(&"ridge_ambush")))
	library.rules_lookup = func(id: StringName) -> DeckRules: return rules if id == rules.id else DeckRules.by_id(id)
	var deck := Story.default_deck(Story.unlocked_before(_episode(&"ridge_ambush")))
	deck.cards = [Card.Id.SHOVE, Card.Id.BARRAGE, Card.Id.SNARE]
	deck.specials = [Card.Id.ASSAULT]
	library.add("山の部隊", deck)
	library.save()
	var again := DeckLibrary.new()
	again.store = library.store
	again.rules_lookup = library.rules_lookup
	again.load_saved()
	var read: Deck = again.items()[0].deck
	assert_eq(read.cards, [Card.Id.SHOVE, Card.Id.BARRAGE, Card.Id.SNARE])
	assert_eq(read.specials, [Card.Id.ASSAULT])
	library.store.remove(DeckLibrary.STORE_NAME)
	DirAccess.remove_absolute(dir)


## 出撃準備: 手札ありの話は、敵の部隊と出撃する部隊の見出しの行の右に、札の 1 行（山札と必殺の札の枚数。話ごとに違う）。
## 手札なしの話は出さない。1 行は決まった幅で、長ければ切る（枠の大きさを変えない）。Issue #46 の 12/4。
func test_the_sortie_tells_the_cards_of_both_sides() -> void:
	var StorySteps := preload("res://tests/support/story_steps.gd")
	var Text := preload("res://game/text.gd")
	var cases := {
		&"ridge_path": "",
		&"ridge_ambush": Text.t("sortie.cards.specials_only", {"specials": 3}),
		&"ridge_hold": Text.t("sortie.cards", {"deck": Card.DECK_SIZE, "specials": 1}),
	}
	for id: StringName in cases:
		var context := preload("res://game/app_context.gd").new()
		context.story.choose_campaign(Story.military())
		var episode := _episode(id)
		context.run = context.story.run_now(episode)
		StorySteps.to_sortie(context.run)
		context.scene = Story.SORTIE
		var sortie := preload("res://game/sortie_screen.gd").new()
		sortie.context = context
		var root := Node.new()
		root.add_child(sortie)
		sortie._ready()  # 木に入れずに組み立てる（root は SceneTree の外）
		assert_eq(sortie.cards_line(Unit.Side.PLAYER2).text, cases[id], "敵の札の 1 行: %s" % id)
		var mine: Label = sortie.cards_line(Unit.Side.PLAYER1)
		if episode.hand:
			assert_true(mine.text != "", "手札ありの話は、出撃する部隊にも札の 1 行: %s" % id)
		else:
			assert_eq(mine.text, "", "手札なしの話は、札の 1 行を出さない")
		for line: Label in [mine, sortie.cards_line(Unit.Side.PLAYER2)]:
			assert_true(line.clip_text and line.custom_minimum_size.x == sortie.CARDS_LINE_WIDTH, "札の 1 行は決まった幅で切る")
		root.free()


## まっさらの記録で本編の 1 話目をクリアする流れ: 最後（カットシーンのあとに足す、知らせだけの会話の場面）に、札の知らせが並ぶ。
## 見せたら覚え、話の一覧ではもう見せない。
func test_the_first_clear_shows_the_cards() -> void:
	var story := Story.new()
	var episode := _episode(&"ridge_path")
	story.choose_campaign(Story.campaign_of(episode))
	for earlier: Episode in story.campaign.episodes:
		if earlier == episode:
			break
		story.clear(earlier.id)
	assert_eq(story.unseen_card_news().size(), 0, "札を解放する前は、見せる札が無い")
	var run: RefCounted = story.run_now(episode)
	var talks: Array = run.all_data().filter(func(data: Variant) -> bool: return data is TalkScene)
	var last: TalkScene = talks.back()
	var cards := last.lines.filter(func(line: TalkScene.Line) -> bool: return line.card >= 0)
	assert_eq(cards.size(), episode.unlock_cards.size(), "クリアのあとの会話に、札の知らせが無い")
	story.clear(episode.id)
	assert_eq(story.unseen_card_news().size(), episode.unlock_cards.size(), "勝って、まだ窓を見ていなければ、見せる札が残る")
	story.mark_seen(last.lines)
	assert_eq(story.unseen_card_news().size(), 0, "窓で見せた札を、また見せる")


## 手札が入る前に 1 話目をクリアしていた記録（版 5。見せた札の欄が無い）: 解放した札を、話の一覧で 1 度だけ窓で見せる。
## 見せたことは記録に書き、読み直しても、もう見せない。ほかの欄は壊さない。
func test_old_clears_show_their_cards_once() -> void:
	var story := Story.new()
	story.load_data({"campaign": "military", "campaigns": {"military": {"cleared": ["ridge_path"], "squad": "s1"}}}, 5)
	story.choose_campaign(Story.military())
	var news := story.unseen_card_news()
	assert_eq(news.map(func(line: TalkScene.Line) -> int: return line.card), _episode(&"ridge_path").unlock_cards)
	story.mark_seen(news)
	assert_eq(story.unseen_card_news().size(), 0)
	var written := story.to_data()
	assert_eq(written["campaigns"]["military"]["cleared"].has("ridge_path"), true)
	assert_eq(written["campaigns"]["military"]["squad"], "s1")
	assert_eq(written["campaigns"]["military"]["seen_cards"].size(), news.size())
	var again := Story.new()
	again.load_data(written, Story.FORMAT_VERSION)
	again.choose_campaign(Story.military())
	assert_eq(again.unseen_card_news().size(), 0, "読み直したら、見せた札をまた見せる")
	# 物語ごとに別: 騎士領の物語は、まだ何も解放していない。
	again.choose_campaign(Story.campaign_of_army(UnitKind.Army.FANTASY))
	assert_eq(again.unseen_card_news().size(), 0)


## 話の一覧: まだ見せていない札があれば、開いたときに解放の窓で見せる。閉じたら、次に開いても出ない。
func test_the_episode_list_shows_unseen_cards() -> void:
	var context := AppContext.new()
	context.story.load_data({"campaigns": {"military": {"cleared": ["ridge_path"]}}}, 5)
	context.story.choose_campaign(Story.military())
	var list: Node = preload("res://game/episode_list_screen.gd").new()
	list.context = context
	await settle(list)
	var window: UnlockWindow = list.unlock_window()
	assert_true(window.is_open() and context.overlays.is_open(), "まだ見せていない札の窓が開かない")
	assert_eq(window.page_count(), ceili(_episode(&"ridge_path").unlock_cards.size() / float(UnlockWindow.PER_PAGE)))
	# 最初の組だけ見て右クリックで閉じた: 残りの組の札は、次に開いたときに見せる。
	window.press_back()
	assert_true(not context.overlays.is_open())
	assert_eq(context.story.unseen_card_news().size(), _episode(&"ridge_path").unlock_cards.size() - UnlockWindow.PER_PAGE, "見ていない組の札まで、見せたことになる")
	list.free()
	var rest: Node = preload("res://game/episode_list_screen.gd").new()
	rest.context = context
	await settle(rest)
	window = rest.unlock_window()
	assert_true(window.is_open(), "見ていない組の札の窓が開かない")
	while window.is_open():
		window.press_next()
	rest.free()
	var again: Node = preload("res://game/episode_list_screen.gd").new()
	again.context = context
	await settle(again)
	assert_true(not again.unlock_window().is_open(), "見せた札の窓が、また開く")
	again.free()


## ストーリー用の部隊の山の窓: 解放した札だけを並べる（まだの札は出さない。Issue #46 の 12/5）。
## 取っておいた山に入っている、まだの札は外せるように出す。札が減っても、列の見出しと下の枠は動かない（対戦用の窓と同じ所）。
func test_the_story_pile_window_shows_only_unlocked_cards() -> void:
	var CardPileWindow: GDScript = load("res://game/card_pile_window.gd")
	preload("res://game/ui_theme.gd").install()
	var given: RefCounted = Story.unlocked_before(_episode(&"ridge_ambush"))
	var deck := Story.default_deck(given)
	deck.cards = []
	deck.specials = []
	var window: Control = CardPileWindow.new()
	window.setup(null)
	window.open_for(deck)
	await settle(window)
	var shown: Array[int] = window.usable_cards()
	shown.sort()
	var unlocked: Array[int] = []
	unlocked.assign(deck.rules.card_pool(deck.army) + deck.rules.special_pool(deck.army))
	unlocked.sort()
	assert_eq(shown, unlocked, "解放した札だけが並ぶ")
	var story_places := _places(window)
	deck.cards = [Card.Id.SNARE]  # まだの札（手で書き換えた山など）
	window.open_for(deck)
	await settle(window)
	assert_true(window.usable_cards().has(Card.Id.SNARE), "山に入っている、まだの札を外せない")
	var versus := CpuDeck.build(deck.army)
	window.open_for(versus)
	await settle(window)
	assert_eq(_places(window), story_places, "札が減ると、見出しか下の枠が動く")
	window.free()


## 窓の板の中の、並びの部品の位置（見出し・列・下の枠・ボタン）。
func _places(window: Control) -> Array:
	var column: Control = window.window_panel().get_child(0)
	var places := []
	for child: Node in column.find_children("*", "Control", true, false):
		if child is Label or child is PanelContainer:
			places.append((child as Control).position)
	return places
