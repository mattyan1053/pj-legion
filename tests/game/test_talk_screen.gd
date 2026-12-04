extends "res://tests/base_test.gd"
## 会話の場面（game/talk_screen.gd）。

const Text := preload("res://game/text.gd")
const TalkScreen := preload("res://game/talk_screen.gd")
const Story := preload("res://game/story.gd")
const Episode := preload("res://game/episode.gd")
const Campaign := preload("res://game/campaign.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const BattleHud := preload("res://game/battle_hud.gd")
const SystemMenu := preload("res://game/system_menu.gd")
const TalkScene := preload("res://game/talk_scene.gd")
const Line := TalkScene.Line


## 話の流れの外の会話（"battle" の無いもの。物語の解放の知らせを出すときなど）も、開いて最初の行を出す。
## 背景の盤に立たせる駒が無いだけで、ほかは同じ。
func test_talk_without_a_battle_opens() -> void:
	var episode: RefCounted = Story.military().episodes[0]
	var screen := TalkScreen.new()
	screen.talk = Story.talk_of(episode, [Story.Episode.TalkLine.speech(0, "はじめの台詞", 0)] as Array[Story.Episode.TalkLine])
	await settle(screen)
	assert_eq(screen.speaker(), episode.speakers[0], "最初の行の話し手が出ない（_ready が途中で止まった）")
	assert_true(screen.is_scenery_only(), "兵を立たせない背景に、マス目の線が出ている")
	screen.free()


## 選択肢（docs/story.md の「選択肢」）の会話: 問い → 答え 2 つ（それぞれに続く行）→ 元の流れ → 条件の行。
func _asking_talk() -> TalkScene:
	var talk := TalkScene.make(TalkScene.Shape.MAP)
	talk.figures.assign([{"kind": UnitKind.Id.KING}, {"kind": UnitKind.Id.KING}])
	var ask := Line.new(0, "新兵", "どちらへ？")
	ask.choice = _choice(&"way", {&"a": "左", &"b": "右へ急ぐ"})
	talk.lines = [ask, _when(Line.new(0, "少尉", "左だ。", 1), &"a"), _when(Line.new(0, "少尉", "右だ。", 1), &"b"),
		_when(Line.new(0, "新兵", "走るんですね。"), &"b"), Line.new(0, "少尉", "行くぞ。"), _when(Line.new(0, "新兵", "左で正解でした。"), &"a")]
	return talk


## 選択肢 name（答えの鍵 -> 文）。
static func _choice(name: StringName, answers: Dictionary) -> TalkScene.Choice:
	var options: Array[TalkScene.Option] = []
	for key: StringName in answers:
		options.append(TalkScene.Option.new(key, answers[key]))
	return TalkScene.Choice.new(name, options)


## 行 line に、選択肢 way で answer を選んでいるときだけ出す条件を付ける。
static func _when(line: Line, answer: StringName) -> Line:
	line.when = TalkScene.When.new(&"way", answer)
	return line


## 地の文だけの会話（型 shape。カットシーンなら色の幕 night）。
static func _narration_talk(shape: TalkScene.Shape, texts: Array[String]) -> TalkScene:
	var talk := TalkScene.make(shape, "見出し")
	if shape == TalkScene.Shape.CUT:
		talk.color = &"night"
	for text in texts:
		talk.lines.append(Line.new(TalkScreen.NARRATION_SIDE, "", text, -1))
	return talk


func _asking_screen() -> Node:
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var screen := TalkScreen.new()
	screen.context = context
	screen.talk = _asking_talk()
	await settle(screen)
	return screen


func test_a_choice_asks_and_branches_then_returns_to_the_flow() -> void:
	var screen: Node = await _asking_screen()
	screen.press_next()  # 文を出しきる
	assert_true(screen.is_asking(), "問いの行を出しきると、答えが出る")
	assert_eq(screen.option_texts(), ["左", "右へ急ぐ"] as Array[String])
	screen.press_next()
	screen.press_skip()
	assert_true(screen.line_index() == 0 and screen.is_asking(), "選ぶまで、クリックでも「スキップ」でも進まない")
	screen.press_option(1)
	assert_false(screen.is_asking())
	assert_eq([screen.line_index(), screen.line_text()], [1, "右だ。"], "選んだ答えに続く行へ")
	assert_eq(screen.context.story.answer_of(&"way"), "b", "選んだ答えを覚える")
	assert_eq(screen.line_count(), 4, "右の 2 行と、元の流れの 1 行（左を選んだときだけの行は出ない）")
	screen.press_next()
	screen.press_next()
	screen.press_next()
	screen.press_next()
	assert_eq(screen.line_text(), "行くぞ。", "元の流れに戻る")
	# ログに、選んだ答えが 1 行で残る。
	screen.open_log()
	await settle(screen)
	assert_eq(screen.talk_log().row_texts(), [["新兵", "どちらへ？"], ["選択", "右へ急ぐ"], ["少尉", "右だ。"], ["新兵", "走るんですね。"], ["少尉", "行くぞ。"]])
	screen.talk_log().close()
	# 問いの行まで戻れば、選び直せる。
	for i in 3:
		screen.press_back()
	assert_true(screen.line_index() == 0 and screen.is_asking(), "問いの行へ戻ると、また選ばせる")
	screen.press_option(0)
	assert_eq([screen.line_text(), screen.line_count(), screen.context.story.answer_of(&"way")], ["左だ。", 4, "a"])
	screen.free()


func test_a_choice_is_picked_with_keys_and_skip_stops_at_it() -> void:
	var screen: Node = await _asking_screen()
	screen.talk.lines.push_front(Line.new(0, "少尉", "着いた。"))
	screen._refresh_lines()
	screen._show_line(0)
	screen.press_skip()
	assert_true(screen.line_index() == 1 and screen.is_asking(), "「スキップ」は、選ばせる行で止まる")
	assert_eq(screen._option_at, 0, "答えが出たら、最初の答えに印")
	for code: Key in [KEY_ENTER, KEY_SPACE, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_ENTER]:
		_key(screen, code)
	assert_true(screen.is_asking() and screen._option_at == 1, "出たばかりの Enter・Space では決めない。上下の矢印で印が動く（端で回る）")
	screen._asked_msec -= int(screen.OPTION_GUARD * 1000.0) + 1
	_key(screen, KEY_ENTER)
	assert_eq(screen.context.story.answer_of(&"way"), "b")
	screen.press_back()
	_key(screen, KEY_1)
	assert_eq(screen.context.story.answer_of(&"way"), "a", "数字のキーでも選べる")
	screen.free()


func _key(screen: Node, code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	screen._unhandled_input(event)


## 選択肢の枠は、答えの数や長さで大きさを変えない。いちばん長い答え（22 字）もボタンに収まり、画面からはみ出さない。
func test_the_options_frame_keeps_its_size() -> void:
	var screen: Node = await _asking_screen()
	screen.press_next()
	await settle(screen)
	var small: Rect2 = screen.options_rect()
	var longest := "あ".repeat(Story.Episode.OPTION_MAX_CHARS)
	screen.talk.lines[0].choice = _choice(&"way", {&"a": longest, &"b": longest, &"c": longest})
	screen._refresh_lines()
	screen._show_line(0)
	screen.press_next()
	await settle(screen)
	assert_eq(screen.option_texts().size(), 3)
	assert_eq(screen.options_rect(), small, "答えが 2 つでも 3 つでも、短くても長くても、枠は同じ")
	assert_true(screen.get_viewport().get_visible_rect().encloses(small), "枠が画面からはみ出す: %s" % small)
	var width := UiTheme.FONT_BODY.get_string_size(longest, HORIZONTAL_ALIGNMENT_LEFT, -1, TalkScreen.OPTION_FONT).x
	assert_true(width + 24.0 <= TalkScreen.OPTION_SIZE.x, "いちばん長い答えが、ボタンに 1 行で入らない（要る幅 %d）" % width)
	# 問われている人（答えを選ぶまで、行がどれも出ない）も、選ぶ前から立っている。枠は、左右の姿と重ならない。
	assert_eq(screen.figures().size(), 2, "問われている人が、選ぶ前に立っていない")
	for figure: Control in screen.figures():
		assert_false(figure.get_global_rect().intersects(small), "選択肢の枠が、話し手の姿に重なる: %s / %s" % [figure.get_global_rect(), small])
	screen.free()


## 答えを Enter で決めても、次の文は 1 文字ずつ出る（決めたキーで、次の文まで送らない）。
## 最後の行で答えを選ぶと会話が終わり、答えの枠は出し直さない。ログには、選んだ答えが残る。
func test_the_key_that_picks_an_answer_does_not_also_advance_and_a_last_question_ends_the_talk() -> void:
	var screen: Node = await _asking_screen()
	screen.press_next()
	_key(screen, KEY_DOWN)
	screen._asked_msec -= int(screen.OPTION_GUARD * 1000.0) + 1
	_key(screen, KEY_ENTER)
	assert_true(screen.line_index() == 1 and not screen.is_line_shown(), "答えを決めたキーで、次の文を出しきった")
	screen.free()
	screen = await _asking_screen()
	screen.talk.lines.assign([screen.talk.lines[0]])
	screen._refresh_lines()
	screen._show_line(0)
	var ended := [0]
	screen.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	screen.press_next()
	screen.press_option(0)
	await settle(screen)
	assert_true(ended[0] == 1 and not screen.is_asking(), "最後の行で選ぶと、会話が終わる（答えの枠を出し直さない）")
	assert_eq(screen._log_lines().size(), 2, "ログに、選んだ答えが残る")
	screen.free()


## カットシーン: 話し手の姿を立てず、地の文を出す。色の幕なら、背景の盤を作らない。クリックで送れて、最後で終わる。
func test_a_cutscene_shows_narration_without_figures() -> void:
	var screen := TalkScreen.new()
	screen.talk = _narration_talk(TalkScene.Shape.CUT, ["隊は、夜のうちに谷を抜けた。", "だれも、口をきかなかった。"])
	await settle(screen)
	assert_true(screen.is_cut() and screen.is_narrating() and screen.figures().is_empty())
	assert_eq(screen.backdrop_units(), [0, 0, 0] as Array[int])
	var bottom: Rect2 = screen.bottom_rect()
	var view: Rect2 = screen.get_viewport().get_visible_rect()
	assert_true(view.encloses(bottom) and absf(bottom.get_center().y - view.get_center().y) < 40.0, "文が画面の真ん中の高さに無い: %s" % bottom)
	# 「ログ」「スキップ」は、画面の右上の角。真ん中の文に重ならない。
	assert_false(screen.corner_rect().intersects(bottom), "カットシーンのボタンが、文に重なる: %s / %s" % [screen.corner_rect(), bottom])
	# 上下の黒い帯は、画面の上の端と下の端に、どちらも画面の中に収まる（下の帯が画面の外にずれていた）。
	var bars: Array[Rect2] = screen.cut_bar_rects()
	assert_eq(bars.size(), 2, "カットシーンの帯は上下の 2 本")
	if bars.size() == 2:
		var height := TalkScreen.CUT_BAR
		assert_eq(bars[0], Rect2(view.position.x, view.position.y, view.size.x, height), "上の帯が、画面の上の端に無い")
		assert_eq(bars[1], Rect2(view.position.x, view.end.y - height, view.size.x, height), "下の帯が、画面の下の端に無い")
		assert_false(bars[1].intersects(bottom), "下の帯が、真ん中の文に重なる: %s / %s" % [bars[1], bottom])
	# 枠が無く景色の上に直に置くので、文の番号と操作の案内も縁取る（明るい景色の上で読めなかった）。
	assert_eq(screen._count.get_theme_constant("outline_size"), TalkScreen.CUT_FOOT_OUTLINE, "カットシーンの文の番号に縁取りが無い")
	var words: Array = screen._hint.find_children("*", "Label", true, false).filter(
		func(label: Label) -> bool: return not label.get_parent() is PanelContainer)
	assert_false(words.is_empty(), "カットシーンの操作の案内に一語が無い")
	for label: Label in words:
		assert_eq(label.get_theme_constant("outline_size"), TalkScreen.CUT_FOOT_OUTLINE, "カットシーンの操作の案内「%s」に縁取りが無い" % label.text)
	var ended := [0]
	screen.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	for i in 4:
		screen.press_next()
	assert_eq(ended[0], 1)
	screen.free()


## 盤のカットシーン（docs/story.md の「盤のカットシーン」）: 兵が動いている間は文を進めず、文の間は盤が止まる。
## 盤の動きをまたいで前の文へは戻れない。スキップで、終わりの盤まで済ませて終える。舞台を作って再生するので、長い検査。
func test_long_board_cutscene_alternates_moves_and_lines() -> void:
	var episode: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var run := Story.run_of(episode, Story.default_deck(Story.starting()))
	while not (run.data() is TalkScene and run.data().shape == TalkScene.Shape.BOARD_CUT):
		run.advance()
	var screen := TalkScreen.new()
	screen.talk = run.data()
	await settle(screen)
	assert_true(screen.is_board_cut() and screen.figures().is_empty(), "盤のカットシーンは、話し手の姿を立たせない")
	var cut: RefCounted = run.data().cut_board
	assert_eq(screen.cut_stage().views().size(), cut.start_units.size(), "台本の始めの兵が、みな立つ")
	assert_false(screen.is_beat_playing(), "最初の文の前に動きが無ければ、すぐ文")
	assert_eq(screen.cut_stage().speaker, "", "地の文では、話し手の印を出さない")
	var scale := Engine.time_scale
	Engine.time_scale = 50.0
	_next_line(screen)
	assert_true(screen.is_beat_playing(), "次の文の前の動きを再生する")
	assert_eq(screen.cut_stage().speaker, "", "兵が動いている間は、話し手の印を出さない")
	screen.press_next()
	assert_eq(screen.line_index(), 0, "動いている間は、文を進めない")
	assert_eq(screen._log_lines().size(), 1, "動いている間のログは、動きの前の文まで")
	while screen.is_beat_playing():
		await (Engine.get_main_loop() as SceneTree).process_frame
	assert_eq(screen.line_index(), 1, "動き終えたら、次の文")
	assert_eq(screen.cut_stage().speaker, "新兵", "盤にいる話し手の頭の上に印")
	screen.press_back()
	assert_eq(screen.line_index(), 1, "盤の動きをまたいで、前の文へは戻らない")
	_next_line(screen)
	assert_eq(screen.line_index(), 2, "動きの無い文の間は、そのまま進む")
	screen.press_back()
	assert_eq(screen.line_index(), 1, "動きの無い文の間は、戻れる")
	var ended := [0]
	screen.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await screen.press_skip()
	Engine.time_scale = scale
	assert_eq(ended[0], 1, "スキップで終える")
	var replay: RefCounted = screen.cut_stage().replay()
	var names: Dictionary = cut.names
	assert_true(replay.piece(names["骸骨"]) == null and replay.piece(names["新兵"]).cell == Vector2i(9, 17), "スキップで、終わりの盤まで済ませる")
	assert_eq(screen.cut_stage().views().keys().size(), cut.start_units.size() - 1, "見た目も、終わりの盤（倒れた骸骨の分だけ減る）")
	assert_eq(_sorted(screen.cut_stage().views().keys()), _sorted(replay.pieces), "見た目の兵が、終わりの盤の兵と同じ")
	screen.free()


## 見本の盤のカットシーン（game/story/_template/scenes.txt）は、始めに台本の兵をみな立たせる。PR ごとの検査で回す軽い形
## （上の長いテストは、見本の台本を書き換えると数が食い違って落ちたが、PR ごとの検査では回らず、main に入ってから気付いた）。
func test_the_template_board_cutscene_stands_its_script_units() -> void:
	var episode: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var run := Story.run_of(episode, Story.default_deck(Story.starting()))
	while not (run.data() is TalkScene and run.data().shape == TalkScene.Shape.BOARD_CUT):
		run.advance()
	var cut: RefCounted = run.data().cut_board
	assert_true(cut.problems.is_empty(), "見本の台本に書き損じ: %s" % [cut.problems])
	var screen := TalkScreen.new()
	screen.talk = run.data()
	await settle(screen)
	var views: Dictionary = screen.cut_stage().views()
	assert_eq(views.size(), cut.start_units.size(), "台本の始めの兵が、みな立つ")
	assert_eq(_sorted(views.keys()), _sorted(screen.cut_stage().replay().pieces), "見た目の兵が、始めの盤の兵と同じ")
	assert_true(cut.names.has("骸骨") and cut.names.has("新兵"), "長いテストが動かす骸骨と新兵が、見本の台本にいる")
	screen.free()


func _sorted(ids: Variant) -> Array:
	var list: Array = []
	for id: Variant in ids:
		list.append(id)
	list.sort()
	return list


## 次の文へ（文が出きる前なら、出しきってから）。
func _next_line(screen: Node) -> void:
	if not screen.is_line_shown():
		screen.press_next()
	screen.press_next()


## 「スキップ」「ログ」とホイールの案内は、画面の右上の角（Issue #46 の 11/28）。会話・地の文・カットシーン・盤のカットシーンのどれでも同じ所で、
## 文の長さや話し手、行き先の選択で動かない。「ログ」は、対戦の上の帯の「ログ」と同じ所（対戦の途中の台詞の間も、そこにある）。
func test_log_and_skip_sit_in_the_same_corner_in_every_kind_of_scene() -> void:
	var template: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var run := Story.run_of(template, Story.default_deck(Story.starting()))
	var talks: Array[TalkScene] = [_asking_talk(), _narration_talk(TalkScene.Shape.MAP, ["地の文。"]), _narration_talk(TalkScene.Shape.CUT, ["幕の上の文。"])]
	while not (run.data() is TalkScene and run.data().shape == TalkScene.Shape.BOARD_CUT):
		run.advance()
	talks.append(run.data())
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	await settle(hud)
	var battle_log: Rect2 = hud.log_button_rect()
	var view: Rect2 = hud.get_viewport().get_visible_rect()
	hud.free()
	assert_true(battle_log.has_area() and battle_log.end.x < view.end.x - SystemMenu.CORNER_BUTTON_SIZE.x, "対戦の「ログ」が、右上のボタンに掛かる: %s" % battle_log)
	var corner := Rect2()
	for talk in talks:
		var screen := TalkScreen.new()
		screen.talk = talk
		await settle(screen)
		if not corner.has_area():
			corner = screen.corner_rect()
		assert_eq(screen.corner_rect(), corner, "右上の角が、場面で動く")
		assert_true(screen.corner_rect().encloses(screen.buttons_rect()), "ボタンが角からはみ出す")
		# 操作の案内（ホイールでログも）は、文の枠の右下だけ。角にはボタンだけ。
		assert_true(screen.bottom_rect().encloses(screen._hint.get_global_rect()), "操作の案内が、文の枠の中に無い: %s" % screen._hint.get_global_rect())
		assert_true(screen._hint.get_global_rect().end.x > screen.bottom_rect().get_center().x, "操作の案内が、文の枠の右に寄っていない")
		assert_false(screen._hint.get_global_rect().intersects(corner), "操作の案内が、右上の角に掛かる")
		for node in screen._corner.get_children():
			assert_true(node is Button, "右上の角に、ボタンでないものがある: %s" % node)
		assert_true(Text.t("talk.guide.log") in screen._hint.parts_text(), "文の右下の案内に、ホイールでログが無い: %s" % screen._hint.parts_text())
		assert_true(screen.log_button_rect().position.distance_to(battle_log.position) < 0.6 and screen.log_button_rect().size == battle_log.size,
			"「ログ」が、対戦の帯の「ログ」と同じ所に無い: %s / %s" % [screen.log_button_rect(), battle_log])
		assert_true(corner.position.y >= 0.0 and corner.end.y <= SystemMenu.BAND_HEIGHT and corner.end.x <= view.end.x - SystemMenu.CORNER_BUTTON_SIZE.x - SystemMenu.CORNER_MARGIN,
			"角が、右上のボタンに掛かるか、帯の高さからはみ出す: %s" % corner)
		assert_false(corner.intersects(screen.bottom_rect()), "角が、文の枠に重なる")
		for figure in screen.figures():
			assert_false(corner.intersects(figure.get_global_rect()), "角が、話し手の姿に重なる")
		screen.free()


## 「スキップ」のボタンは、この場面の残りと、続く会話の場面（読み物）をまとめて飛ばす。続く場面は開いたらすぐ飛ばし、選ばせる行では止まる。
## 「スキップ」のクリックは、この場面だけ（Issue #46 の 11/30「一気に２シーンくらいスキップされた」）。続く場面は頭から読める。
## 長押しは、押している間ゲージがたまり、文が飛ぶ先に替わり、たまりきったら続く会話もまとめて飛ばす。ボタンの大きさは変わらない。
func test_skip_click_skips_one_scene_and_a_long_press_skips_the_reading() -> void:
	const HoldButton := preload("res://game/hold_button.gd")
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var ended := [0]
	var first := TalkScreen.new()
	first.context = context
	first.talk = _narration_talk(TalkScene.Shape.MAP, ["一。", "二。", "三。"])
	first.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(first)
	var button: HoldButton = first.skip_button()
	var rest := button.size
	button.press_down()
	button.hold_for(HoldButton.SHOW_AFTER * 0.5)
	button.release()
	assert_true(ended[0] == 1 and not context.skipping_reading, "クリックは、この場面を終えるだけ（続く場面は飛ばさない）")
	first.free()
	var second := TalkScreen.new()
	second.context = context
	second.talk = _narration_talk(TalkScene.Shape.MAP, ["四。", "五。"])
	second.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(second)
	await settle(second)
	assert_true(ended[0] == 1 and second.line_index() == 0, "次の場面は、頭で止まって待つ")
	button = second.skip_button()
	button.press_down()
	button.hold_for(HoldButton.HOLD_SECONDS * 0.5)
	await settle(second)
	assert_true(button.progress() > 0.3 and button.progress() < 0.7, "押している間、ゲージがたまる: %s" % button.progress())
	assert_eq(button.text, Text.t("talk.skip.held.end"), "押している間、文が飛ぶ先に替わる")
	assert_eq(button.size, rest, "押している間も、ボタンの大きさは変わらない")
	assert_eq(ended[0], 1, "たまりきる前は、飛ばさない")
	button.hold_for(HoldButton.HOLD_SECONDS)
	assert_true(ended[0] == 2 and context.skipping_reading, "たまりきったら、この場面を終え、続く場面も飛ばす印を立てる")
	assert_eq(button.text, Text.t("talk.skip"), "離したら、文は元に戻る")
	second.free()
	# 押したまま外へ出たら、長押しをやめる（たまりきる時間を過ぎても飛ばさない。離しても飛ばさない）。
	var third := TalkScreen.new()
	third.context = context
	context.skipping_reading = false
	third.talk = _narration_talk(TalkScene.Shape.MAP, ["六。", "七。"])
	third.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(third)
	button = third.skip_button()
	button.press_down()
	button.hold_for(HoldButton.HOLD_SECONDS * 0.5)
	button.mouse_exited.emit()
	assert_false(button.is_holding(), "外へ出たら、長押しをやめる")
	button.hold_for(HoldButton.HOLD_SECONDS * 2.0)
	button.release()
	assert_true(ended[0] == 2 and not context.skipping_reading, "外へ出たあとは、時間が過ぎても離しても飛ばさない")
	assert_eq(button.text, Text.t("talk.skip"), "外へ出たら、文は元に戻る")
	third.free()


## 長押しの飛ぶ先の文は、流れの先の場面で決まる（出撃準備・対戦・話の最後）。
func test_the_long_press_names_where_it_skips_to() -> void:
	const Run := preload("res://game/run.gd")
	const SceneFlow := preload("res://game/scene_flow.gd")
	for case: Array in [[SceneFlow.SORTIE, "talk.skip.held.sortie"], [SceneFlow.BATTLE, "talk.skip.held.battle"], [SceneFlow.EPISODES, "talk.skip.held.end"]]:
		var context := preload("res://game/app_context.gd").new()
		context.story = Story.new()
		var talk := _narration_talk(TalkScene.Shape.MAP, ["一。"])
		var run := Run.new()
		run.add(SceneFlow.TALK, talk)
		run.add(SceneFlow.TALK, _narration_talk(TalkScene.Shape.MAP, ["二。"]))
		if case[0] != SceneFlow.EPISODES:
			run.add(case[0])
		context.run = run
		var screen := TalkScreen.new()
		screen.context = context
		screen.talk = talk
		await settle(screen)
		assert_eq(screen.skip_button().held_text, Text.t(case[1]), String(case[0]))
		assert_eq(screen.skip_button().tooltip_text, Text.t(case[1].replace(".held.", ".tooltip.")), String(case[0]))
		screen.free()


func test_skip_button_skips_the_following_reading_scenes_too() -> void:
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var ended := [0]
	var first := TalkScreen.new()
	first.context = context
	first.talk = _narration_talk(TalkScene.Shape.MAP, ["一。", "二。", "三。"])
	first.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(first)
	first.press_skip_reading()
	assert_true(ended[0] == 1 and context.skipping_reading, "この場面を終え、続く場面も飛ばす印を立てる")
	first.free()
	var next := TalkScreen.new()
	next.context = context
	next.talk = _narration_talk(TalkScene.Shape.CUT, ["四。", "五。"])
	next.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	next.process_mode = Node.PROCESS_MODE_DISABLED  # アプリが場面を切り替えている間（暗転が明けるまで）は止めてある
	await settle(next)
	await settle(next)
	assert_eq(ended[0], 1, "切り替えの途中（止めてある間）は、まだ飛ばさない")
	next.process_mode = Node.PROCESS_MODE_INHERIT
	await settle(next)
	await settle(next)
	assert_eq(ended[0], 2, "続く会話の場面は、動き出したらすぐ飛ばす")
	next.free()
	var asking := TalkScreen.new()
	asking.context = context
	asking.talk = _asking_talk()
	asking.finished.connect(func(_outcome: StringName) -> void: ended[0] += 1)
	await settle(asking)
	await settle(asking)
	assert_true(ended[0] == 2 and asking.is_asking() and not context.skipping_reading, "選ばせる行では止まり、印を下ろす")
	asking.free()
	# 道具と点検の press_skip は、いままでどおりこの場面だけ。
	var only := TalkScreen.new()
	only.context = context
	only.talk = _narration_talk(TalkScene.Shape.MAP, ["六。"])
	await settle(only)
	only.press_skip()
	assert_false(context.skipping_reading, "press_skip は、続く場面まで飛ばさない")
	only.free()


## キーボードだけで（docs/keyboard.md）: Tab で右上の「スキップ」を選んで Enter でこの場面を飛ばす。
## 終わりの行き先の選択では、矢印で「話の一覧へ」まで行ける（前は Enter の「次の話へ」だけ）。
func test_skip_and_the_end_choice_by_keys() -> void:
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var ended: Array = []
	var first := TalkScreen.new()
	first.context = context
	first.talk = _narration_talk(TalkScene.Shape.MAP, ["一。", "二。"])
	first.finished.connect(func(outcome: StringName) -> void: ended.append(outcome))
	await settle(first)
	_key(first, KEY_TAB)
	assert_eq(first.keys().current(), first.skip_button(), "Tab で、最初に「スキップ」")
	_key(first, KEY_ENTER)
	assert_eq(ended.size(), 1, "選んだ「スキップ」を Enter で押すと、この場面を終える")
	first.free()
	var last := TalkScreen.new()
	last.context = context
	var talk := _narration_talk(TalkScene.Shape.MAP, ["終わり。"])
	talk.next_episode = Story.military().episodes[0]
	last.talk = talk
	last.finished.connect(func(outcome: StringName) -> void: ended.append(outcome))
	await settle(last)
	_key(last, KEY_TAB)
	assert_eq(last.keys().current(), last.skip_button())
	_key(last, KEY_ENTER)  # キーで「スキップ」
	await settle(last)
	await settle(last)
	assert_true(last.is_choosing(), "最後の場面で、行き先を選ぶ")
	assert_eq(last.keys().current(), null, "行き先を出したら、キーで選んでいた「スキップ」の選びをやめる（Enter は「次の話へ」のまま）")
	_key(last, KEY_DOWN)
	_key(last, KEY_DOWN)
	assert_eq((last.keys().current() as Button).text, Text.t("result.to_episodes"), "矢印で「話の一覧へ」を選べる")
	_key(last, KEY_ENTER)
	assert_eq(ended.size(), 2, "Enter で「話の一覧へ」")
	last.free()


## キーで「ログ」を選んで開いたら、選びをやめる（開いている間に金の枠を幕の上に出さない。閉じたあとの Enter は文を送り、ログを開き直さない）。
func test_opening_the_log_by_keys_drops_the_key_choice() -> void:
	var context := preload("res://game/app_context.gd").new()
	context.story = Story.new()
	var screen := TalkScreen.new()
	screen.context = context
	screen.talk = _narration_talk(TalkScene.Shape.MAP, ["一。", "二。", "三。"])
	await settle(screen)
	screen.press_next()  # 1 文目を出しきる
	_key(screen, KEY_TAB)
	_key(screen, KEY_TAB)
	assert_eq(screen.keys().current().get_global_rect(), screen.log_button_rect(), "Tab 2 回で「ログ」")
	_key(screen, KEY_ENTER)
	assert_true(screen.talk_log().is_open(), "Enter でログが開く")
	assert_eq(screen.keys().current(), null, "ログを開いたら、キーでの選びをやめる")
	screen.talk_log().close()
	await settle(screen)
	_key(screen, KEY_ENTER)
	assert_false(screen.talk_log().is_open(), "閉じたあとの Enter で、ログを開き直さない")
	assert_eq(screen.line_index(), 1, "閉じたあとの Enter は、文を送る")
	screen.free()


## 下の案内は、最後に使った入力に合わせる（Issue #46 の 12/4「キーで送っていてもマウスの説明のまま」）。
## マウスなら「クリック 次へ・右クリック 戻る・ホイール ログ」、キーなら「Enter 次へ・L ログ」。入力を替えたら、そのコマで替わる。
func test_the_guide_follows_the_last_input() -> void:
	var InputKind := preload("res://game/input_kind.gd")
	var was := InputKind.keys
	InputKind.keys = false
	var screen := TalkScreen.new()
	screen.talk = _narration_talk(TalkScene.Shape.MAP, ["地の文。", "次の文。"])
	await settle(screen)
	var mouse: String = screen._hint.parts_text()
	assert_true(Text.t("common.key.click") in mouse and Text.t("common.key.wheel") in mouse, "マウスの案内でない: %s" % mouse)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_ENTER
	key.pressed = true
	assert_true(InputKind.note(key), "キーを押したら、キーに替わる")
	await settle(screen)
	var keys: String = screen._hint.parts_text()
	assert_true("[%s] %s" % [Text.t("common.key.enter"), Text.t("talk.guide.next")] in keys, "キーの案内に Enter 次へが無い: %s" % keys)
	assert_true("[%s] %s" % [Text.t("common.key.l"), Text.t("talk.guide.log")] in keys, "キーの案内に L ログが無い: %s" % keys)
	assert_false(Text.t("common.key.click") in keys, "キーなのにクリックの案内: %s" % keys)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(4.0, 0.0)
	assert_true(InputKind.note(motion), "マウスを動かしたら、マウスに替わる")
	await settle(screen)
	assert_eq(screen._hint.parts_text(), mouse, "マウスに戻したら、マウスの案内に戻る")
	screen.free()
	InputKind.keys = was
