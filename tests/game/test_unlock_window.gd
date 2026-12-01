extends "res://tests/base_test.gd"
## 解放の窓（game/unlock_window.gd。docs/story.md の「解放」）: 話のクリアで増えたものを、絵・種類・名前・中身の札で並べる。
## Issue #46 の 11/30「『知らせ』これひどい」で、会話の文の枠に「知らせ」の札で出していたのを作り直した。

const TalkScreen := preload("res://game/talk_screen.gd")
const TalkScene := preload("res://game/talk_scene.gd")
const UnlockWindow := preload("res://game/unlock_window.gd")
const Story := preload("res://game/story.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Line := TalkScene.Line


## 全部の物語の全部の話の知らせが、札に収まる（名前は 1 行、表の要点は POINT_LINES 行まで、裏の詳しい説明は TEXT_LINES 行まで）。種類・名前・要点は空でない。
func test_every_news_fits_its_card() -> void:
	var font: Font = UiTheme.FONT_HEADING
	var seen := 0
	for campaign: RefCounted in Story.campaigns():
		for episode: RefCounted in campaign.episodes:
			for line: Line in Story.unlocked_before(episode).news_of(episode):
				var parts := UnlockWindow.card_parts(line)
				seen += 1
				assert_true(parts[0] != "" and parts[1] != "" and parts[2] != "", "%s: 札の種類・名前・中身が空: %s" % [episode.id, parts])
				assert_true(font.get_string_size(parts[1], HORIZONTAL_ALIGNMENT_LEFT, -1, UnlockWindow.NAME_FONT).x <= UnlockWindow.TEXT_WIDTH,
					"%s: 札の名前が 1 行に収まらない: %s" % [episode.id, parts[1]])
				var points := 0
				for paragraph: String in parts[2].split("\n"):
					points += UnlockWindow.text_lines(paragraph, UnlockWindow.POINT_FONT)
				assert_true(points <= UnlockWindow.POINT_LINES, "%s: 札の要点が %d 行で、長い: %s" % [episode.id, points, parts[2]])
				var lines := 0
				for paragraph: String in parts[3].split("\n"):
					lines += UnlockWindow.text_lines(paragraph)
				assert_true(lines <= UnlockWindow.TEXT_LINES, "%s: 札の裏の説明が %d 行で、収まらない: %s" % [episode.id, lines, parts[3]])
	assert_true(seen >= 10, "知らせが少なすぎる（話のファイルを読めていない）: %d" % seen)


## 会話の中の知らせの行: まとめて 1 つの窓に札で並べる（PER_PAGE 枚ずつ）。窓の間は、文の枠を下げ、会話は送らない。
## 札の大きさは中身で変わらない。見終えたら会話の次へ（ここでは終わり）。ログには知らせの文が残る。右クリックで前の文へ戻る。
func test_news_lines_open_one_window_of_cards() -> void:
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var talk := TalkScene.make(TalkScene.Shape.MAP, "見出し")
	talk.lines.append(Line.new(0, "隊長", "よくやった。"))
	var news := _news(UnlockWindow.PER_PAGE + 1)
	talk.lines.append_array(news)
	var screen := TalkScreen.new()
	screen.context = context
	screen.talk = talk
	var ended := [0]
	screen.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(screen)
	var window: UnlockWindow = screen.unlock_window()
	assert_false(window.is_open())
	for i in 3:
		if not window.is_open():
			screen.press_next()  # 文を出しきる（出しきっていれば、次へ）
	assert_true(window.is_open() and context.overlays.is_open(), "知らせの行で、解放の窓が開く")
	assert_eq(screen.line_index(), talk.lines.size() - 1, "いまの行は、知らせのまとまりの最後")
	assert_eq(window.page_count(), 2)
	assert_eq(window.cards().size(), UnlockWindow.PER_PAGE)
	assert_false(screen._bottom.visible, "窓の間は、文の枠を下げる")
	await settle(screen)
	for card: Control in window.cards():
		assert_eq(card.get_meta(&"face").size, UnlockWindow.CARD_SIZE, "札の大きさが中身で変わる: %s" % [card.get_meta(&"texts")])
	# 乗せると裏返って詳しい説明（大きさは同じ）。外すと表へ。
	window.flip_card(0)
	await settle(screen)
	assert_true(window.is_flipped(0) and not window.is_flipped(1), "乗せた札だけが裏返る")
	assert_eq(window.cards()[0].get_meta(&"face").size, UnlockWindow.CARD_SIZE, "裏返しても札の大きさは同じ")
	window.flip_card(-1)
	assert_false(window.is_flipped(0))
	var first_rects := window.cards().map(func(card: Control) -> Rect2: return card.get_global_rect())
	# 右クリック: 前の文へ戻る（窓は閉じる）。送り直すと、また窓。
	screen.press_back()
	assert_true(not window.is_open() and screen.line_index() == 0 and screen._bottom.visible, "右クリックで、知らせの前の文へ戻る")
	screen.press_next()
	assert_true(window.is_open() and window.page() == 0, "送り直すと、また窓が開く")
	screen.press_next()
	await settle(screen)
	assert_eq(window.cards().size(), 1, "2 つ目の組は、残りの 1 枚")
	assert_eq(window.cards()[0].get_global_rect().size, first_rects[0].size, "1 枚でも札の大きさは同じ")
	assert_eq(ended[0], 0, "窓を見ている間は、会話を終えない")
	screen.press_next()
	assert_true(not window.is_open() and not context.overlays.is_open() and ended[0] == 1, "最後の組で次へ: 窓を閉じて、会話を終える")
	# 窓を出したまま場面が捨てられても（システムメニューから話の一覧へ戻る）、重なる画面の積み上げに残らない（後ろの画面を止めない）。
	screen.press_back()
	if not window.is_open():
		screen.press_next()
	assert_true(window.is_open() and context.overlays.is_open())
	screen.get_parent().remove_child(screen)
	assert_false(context.overlays.is_open(), "木から抜けた窓が、重なる画面の積み上げに残る")
	var logged: Array = talk.transcript.entries().map(func(entry: Variant) -> String: return entry if entry is String else entry.text)
	for line: Line in news:
		assert_true(line.text in logged, "ログに知らせの文が残る: %s" % line.text)
	screen.free()


## 「スキップ」は、知らせの行で止まって窓を出す。窓が開いている間のスキップは、窓を送る。
func test_skip_stops_at_the_window() -> void:
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var talk := TalkScene.make(TalkScene.Shape.MAP, "見出し")
	for text: String in ["一。", "二。", "三。"]:
		talk.lines.append(Line.new(0, "隊長", text))
	talk.lines.append_array(_news(2))
	var screen := TalkScreen.new()
	screen.context = context
	screen.talk = talk
	var ended := [0]
	screen.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(screen)
	screen.press_skip()
	assert_true(screen.unlock_window().is_open() and ended[0] == 0, "スキップは、解放の窓で止まる")
	assert_eq(screen.unlock_window().card_texts().size(), 2)
	screen.press_skip()
	assert_true(not screen.unlock_window().is_open() and ended[0] == 1, "窓の間のスキップは、窓を送る（ここでは会話の終わり）")
	screen.free()


## 知らせの行を count 個（駒・持ち物・軍略・コスト上限を順に）。
static func _news(count: int) -> Array[Line]:
	var lines: Array[Line] = []
	for i in count:
		var line := Line.new(TalkScene.NOTICE_SIDE, Story.notice_name(), "知らせ %d" % i)
		match i % 4:
			0:
				line.unit_kind = UnitKind.Id.COMMANDO
			1:
				line.item = Equipment.Id.SPEED_BOOTS
			2:
				line.troop_trait = Traits.of_army(UnitKind.Army.MILITARY)[0]
			3:
				line.budget = 20
				line.budget_up = 2
		lines.append(line)
	return lines
