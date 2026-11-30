extends "res://tests/base_test.gd"
## 話の中で読んだ文の控え（game/story_transcript.gd。docs/story.md の「会話のログ」）: 前の場面の文も、場面の見出しをはさんでログで遡れる。

const StoryTranscript := preload("res://game/story_transcript.gd")
const TalkScene := preload("res://game/talk_scene.gd")
const TalkScreen := preload("res://game/talk_screen.gd")
const BattleCues := preload("res://game/battle_cues.gd")
const Story := preload("res://game/story.gd")
const Campaign := preload("res://game/campaign.gd")
const Episode := preload("res://game/episode.gd")
const AppContext := preload("res://game/app_context.gd")
const SceneFlow := preload("res://game/scene_flow.gd")
const Text := preload("res://game/text.gd")
const Line := TalkScene.Line


func test_sections_keep_the_order_they_were_first_seen_and_are_rewritten_in_place() -> void:
	var transcript := StoryTranscript.new()
	var first := TalkScene.new()
	var second := TalkScene.new()
	transcript.put(first, "一", [Line.new(0, "甲", "あ")] as Array[Line])
	transcript.begin(second, "二")
	transcript.append(second, "二", Line.new(1, "乙", "い"))
	transcript.put(first, "一", [Line.new(0, "甲", "あ"), Line.new(0, "甲", "う")] as Array[Line])
	var shown := transcript.entries().map(func(entry: Variant) -> String: return entry if entry is String else entry.text)
	assert_eq(shown, ["一", "あ", "う", "二", "い"], "初めて通った順のまま、書き直した区切りはその場で")
	transcript.begin(second, "二")
	assert_eq(transcript.entries().size(), 3, "始め直した区切りは空になり、行の無い区切りは見出しも出さない")
	assert_eq(transcript.line_count(), 2)


## 見本の話（場面の節の話）を、流れのとおりに通す: 会話・カットシーン・盤のカットシーン・対戦の途中の台詞を読んだあとの会話で、
## ログを開くと、前の場面の文が場面の見出しのあとに並ぶ。
func test_the_log_reaches_back_across_scenes_and_the_battle() -> void:
	var template: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var run := Story.run_of(template, Story.default_deck(Story.starting()))
	var context := AppContext.new()
	context.story = Story.new()
	context.run = run
	var transcript: StoryTranscript = run.data().transcript
	var headings: Array[String] = []
	var said := 0
	while not run.is_done():
		context.scene = run.scene()
		if run.scene() == SceneFlow.TALK:
			var talk: TalkScene = run.data()
			var screen := TalkScreen.new()
			screen.context = context
			screen.talk = talk
			await settle(screen)
			screen.open_log()
			await settle(screen)
			var log_headings := screen.talk_log().heading_texts()
			assert_eq(log_headings.slice(0, headings.size()), headings, "%s: 前の場面の見出しが、通った順に並ぶ" % talk.log_heading)
			assert_true(screen.talk_log().row_count() >= said + 1, "%s: 前の場面の文と、いまの文がある" % talk.log_heading)
			for row: Control in screen.talk_log()._rows_box.get_children():
				if row.has_meta(&"heading"):
					assert_true((row.get_child(1) as Label).size.x > 0.0, "%s: 見出しの字が潰れている" % row.get_meta(&"heading"))
			screen.talk_log().close()
			# この場面を最後まで読み、文の数を数える（盤のカットシーンは、スキップで終わりの盤まで済ませる）。
			if talk.shape == TalkScene.Shape.BOARD_CUT:
				screen.press_skip()
			else:
				var guard := 0
				while screen.line_index() + 1 < screen.line_count() and guard < 200:
					guard += 1
					screen.press_next()
					screen.press_next()
					if screen.is_asking():
						screen.press_option(0)
			said = talk.transcript.line_count()
			if headings.is_empty() or headings[-1] != talk.log_heading:
				headings.append(talk.log_heading)
			screen.free()
		elif run.scene() == SceneFlow.BATTLE:
			# 対戦の画面が、始めるときと台詞を出すたびに呼ぶもの（battle_screen/screen_start.gd・screen_talk.gd）。
			var source: RefCounted = run.data()
			source.note_said(BattleCues.Line.new(0, "見本", "やり直す前の台詞"))
			source.note_battle_start()
			source.note_said(BattleCues.Line.new(0, "見本", "対戦の途中の台詞"))
			said = source.transcript.line_count()
			headings.append(Text.t("talk.log.battle"))
		run.advance()
	assert_true(headings.size() >= 5, "見本の話は、場面を 5 つ以上通る: %s" % [headings])
	assert_true(Text.t("talk.log.battle") in headings)
	var texts := transcript.entries().map(func(entry: Variant) -> String: return entry if entry is String else entry.text)
	assert_true("対戦の途中の台詞" in texts, "対戦の途中の台詞が、あとの会話のログに残る")
	assert_false("やり直す前の台詞" in texts, "やり直した対戦の、前の台詞は重ねない")


## 対戦の画面のログ（battle_log.gd）からも、その話の前の会話が遡れる（Issue #46 の 11/30「戦闘始まったらその前までの会話みえなかった」）。
## 対戦の画面が始めるときにすること（battle_screen/screen_start.gd）: ログを作り、頭に前の会話を置き、控えの対戦の区切りを始め直す。
## 出撃し直した対戦のログにも前の会話があり、前の対戦の台詞は重ねない。対戦のあとの会話のログには、前の会話と対戦の台詞の両方がある。
func test_the_battle_log_starts_with_the_talk_before_the_battle() -> void:
	const BattleLog := preload("res://game/battle_log.gd")
	var template: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var run := Story.run_of(template, Story.default_deck(Story.starting()))
	var transcript: StoryTranscript = run.data().transcript
	var before_texts: Array[String] = []
	var checked := 0
	while not run.is_done():
		if run.scene() == SceneFlow.TALK:
			var talk: TalkScene = run.data()
			# 会話の場面が文を出すたびに書くもの（talk_screen.gd）。ここでは全部の文を読んだことにする。
			var lines: Array[TalkScene.Line] = []
			lines.assign(talk.lines.filter(func(line: Line) -> bool: return line.when == null))
			transcript.put(talk, talk.log_heading, lines)
		elif run.scene() == SceneFlow.BATTLE:
			var source: RefCounted = run.data()
			before_texts.assign(transcript.entries().map(func(entry: Variant) -> String: return entry if entry is String else entry.text))
			assert_false(before_texts.is_empty(), "見本の話は、対戦の前に会話がある")
			for attempt in 2:
				var battle: Battle = source.make_setup(1).create_battle()
				var book := BattleLog.new(battle)
				book.put_story(source.story_before())
				source.note_battle_start()
				book.say("見本", "対戦の途中の台詞 %d" % attempt, 0)
				source.note_said(BattleCues.Line.new(0, "見本", "対戦の途中の台詞 %d" % attempt))
				var story := book.entries.filter(func(entry: RefCounted) -> bool: return entry.turn == 0)
				assert_eq(story.size(), before_texts.size(), "%d 度目: 対戦のログの頭に、前の会話の見出しと文が全部ある" % attempt)
				for i in story.size():
					assert_true(story[i].text.contains(before_texts[i]), "%d 度目: 前の会話の %d 行目: %s" % [attempt, i, story[i].text])
				assert_true(story[0].header, "前の会話は、場面の見出しから始まる")
				assert_true(book.entries[story.size()].header and book.entries[story.size()].turn == 1, "前の会話のあとに、対戦の最初の見出し")
				assert_eq(book.entries.filter(func(entry: RefCounted) -> bool: return entry.text.contains("対戦の途中の台詞")).size(), 1,
					"%d 度目: 前の対戦の台詞は、対戦のログに重ねない" % attempt)
			checked += 1
		run.advance()
	assert_eq(checked, 1, "見本の話の対戦を通った")
	var texts := transcript.entries().map(func(entry: Variant) -> String: return entry if entry is String else entry.text)
	assert_true("対戦の途中の台詞 1" in texts and not "対戦の途中の台詞 0" in texts, "あとの会話のログに、やり直した対戦の台詞だけがある")
	assert_eq(texts.slice(0, before_texts.size()), before_texts, "あとの会話のログに、対戦の前の会話がある")


func test_a_new_run_starts_with_an_empty_log() -> void:
	var template: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var first := Story.run_of(template, Story.default_deck(Story.starting()))
	var second := Story.run_of(template, Story.default_deck(Story.starting()))
	assert_ne(first.data().transcript, second.data().transcript, "話を抜けて入り直したら、控えは別")


## 長い読み物のログ（何百行）: 開くときは新しいほうから CHUNK だけ作り、上の端まで遡ったら古い行を足す（見ていた行は動かない）。Home でいちばん古い行まで。
## 窓の大きさは、行の数で変えない。
func test_a_long_log_builds_older_rows_as_you_scroll_back() -> void:
	const TalkLog := preload("res://game/talk_log.gd")
	var log := TalkLog.new()
	var holder := Node.new()
	await settle(holder)
	holder.add_child(log)
	log.setup(preload("res://game/overlay_stack.gd").new())
	var rows := []
	for i in 300:
		if i % 15 == 0:
			rows.append("場面 %d" % (i / 15))
		rows.append(Line.new(i % 2, "隊長", "行 %d。" % i))
	log.open(rows.slice(0, 20))
	await settle(holder)
	var small := log.panel_rect()
	log.close()
	log.open(rows)
	await settle(holder)
	assert_eq(log.row_count(), 300, "行の数は、まだ作っていない行も数える")
	assert_eq(log.pending_count(), rows.size() - TalkLog.CHUNK, "開くときは、新しいほうから CHUNK だけ作る")
	assert_eq(log.row_texts()[-1], ["隊長", "行 299。"], "いちばん下は、いまの文")
	assert_eq(log.panel_rect(), small, "行の数で、窓の大きさを変えない")
	var first_built: Control = log._rows_box.get_child(0)
	log.scroll_to(0)
	await settle(holder)
	await settle(holder)
	assert_eq(log.pending_count(), rows.size() - TalkLog.CHUNK * 2, "上の端まで遡ると、古い行を足す")
	assert_true(first_built.get_global_rect().intersects(log.panel_rect()), "見ていた行は、窓の中に残る")
	var home := InputEventKey.new()
	home.physical_keycode = KEY_HOME
	home.pressed = true
	log._input(home)
	await settle(holder)
	assert_eq(log.pending_count(), 0, "Home で、いちばん古い行まで作る")
	assert_eq(log.heading_texts()[0], "場面 0")
	log.close()
	holder.free()
