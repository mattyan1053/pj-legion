extends RefCounted
## ストーリーの台本を、物語と話のファイル（game/story/）から作る。
## 人間が、遊ばずに読み物として会話を読むためのもの（Issue #49）。作るものは 2 つ:
## - 目次（game/story/README.md。コミットする）: 物語ごとに、話の順に話のファイルへのリンクを並べる。
##   会話そのものは話のファイルを読む（会話を写さないので、台詞を直しても作り直しが要らない）。
## - 通しの台本（build/story-script/。コミットしない）: 物語 1 つが Markdown 1 つ。1 本で読みたいときに手元で作る。
##
## 書き出すのは tools/write_story_script.gd。テスト（tests/tools/test_story_script.gd）は、
## 置いてある目次が、いまの物語のファイルから作り直したものと同じことを確かめる。
## ノードに依存しない。

const Story := preload("res://game/story.gd")
const Campaign := preload("res://game/campaign.gd")
const Episode := preload("res://game/episode.gd")
const StoryBattle := preload("res://game/story_battle.gd")
const BattleCues := preload("res://game/battle_cues.gd")
const SortieChoice := preload("res://game/sortie_screen/sortie_choice.gd")
const WinText := preload("res://game/win_text.gd")
const Names := preload("res://game/names.gd")
const TalkScene := preload("res://game/talk_scene.gd")

## 名前のある会話の場面の見出し（会話の場面の型ごと。型を足したら、ここにも足す。tests/game/test_talk_shapes.gd が見る）。
const SCENE_HEADINGS := {
	TalkScene.Shape.MAP: "### 場面「%s」",
	TalkScene.Shape.PLACE: "### 場面「%s」",
	TalkScene.Shape.CUT: "### カットシーン「%s」",
	TalkScene.Shape.BOARD_CUT: "### 盤のカットシーン「%s」",
}
## 通しの台本を書き出す所（物語の id が、ファイルの名前）。コミットしない（.gitignore の /build/）。
const DIR := "res://build/story-script/"
## 目次を置く所（GitHub で game/story/ を開くと、下に出る）。
const INDEX := "res://game/story/README.md"
## きっかけ（battle_cues.gd）の読み方。陣営ごとのものは [人の軍, 敵の軍]。
const CUE_WORDS := {
	BattleCues.KING_HALF: ["味方の将の HP が半分を切ったら", "敵の将の HP が半分を切ったら"],
	BattleCues.FALLEN: ["味方の駒が初めて倒れたら", "敵の駒が初めて倒れたら"],
	BattleCues.ULT_READY: ["味方の必殺技のゲージがたまったら", "敵の必殺技のゲージがたまったら"],
	BattleCues.RELIC: ["味方が聖遺物を受け取ったら", "敵が聖遺物を受け取ったら"],
	BattleCues.TRAIT: ["味方の軍略が初めて効いたら", "敵の軍略が初めて効いたら"],
}
const SIDE_WORDS := ["味方", "敵"]


## 目次（Markdown）。物語ごとに、話の順に、話の名前と話のファイルへのリンク。
## 持つのは話の並びと名前だけ（敵や勝ち方は写さない。話を足す・並べ替える・名前を変えたときだけ作り直す）。
static func index_text() -> String:
	var lines: PackedStringArray = []
	lines.append("# ストーリーの台本")
	lines.append("")
	lines.append("<!-- 生成物。手で書かない。話を足す・並べ替える・名前を変えたら `tools/write_story_script.sh` で作り直す。 -->")
	lines.append("")
	lines.append("話の順に並べた目次。会話は、それぞれの話のファイルにそのまま書いてある（ここには写さない）。")
	lines.append("")
	lines.append("- `[before]`: 対戦の前の会話。`[after]`: 勝ったあとの会話。1 行が「話し手: 文」（頭が `>` の行は地の文）。`[lost]`: 負けたときの台詞（決着の画面に出す）。")
	lines.append("- 場面の節で書く話は、`[talk 名前]`（会話）・`[cut 名前]`（カットシーン）・`[board 名前]`（盤のカットシーン）・`[sortie]`（出撃準備）・`[battle]`（対戦）を、書いた順に通る。")
	lines.append("- `[cues]`: 対戦の途中の台詞。頭の括弧が出るとき（`(turn 3)` はターン 3 の始め、`(fallen ally)` は味方が初めて倒れたとき、など）。")
	lines.append("- 書き方の決まり（節・選択肢・条件・長さ）は `docs/story.md` の「話のファイル」と「場面の節」。")
	lines.append("- 頭の `[episode]` は話の名前・マップ・勝ち方、`[cast]` は話し手（`ally` が遊ぶ人の軍、`enemy` が敵の軍。後ろは会話に立つ姿）。")
	lines.append("- 「ここから下は、戦いの設定」の線より下は、部隊・初期位置・クリアで増えるもの（書式は `docs/story.md` の「話のファイル」）。")
	lines.append("- 物語を足すときは、`_template/` のフォルダを写す（`docs/story.md` の「物語を 1 つ足す」）。")
	lines.append("- 登場人物は `docs/story.md` の「世界と登場人物」。")
	for campaign: Campaign in Story.campaigns():
		lines.append("")
		lines.append("## %s（%s）" % [campaign.title, Names.army(campaign.army)])
		lines.append("")
		lines.append("物語のファイル: [%s](%s)" % [campaign.path.trim_prefix("res://game/story/"), campaign.path.trim_prefix("res://game/story/")])
		lines.append("")
		for at in campaign.episodes.size():
			var episode: Episode = campaign.episodes[at]
			var drill := "（演習）" if episode.lesson != "" else ""
			lines.append("%d. %s[%s](%s)" % [at + 1, drill, episode.title, episode.path.trim_prefix("res://game/story/")])
	lines.append("")
	return "\n".join(lines)


## 物語 campaign の台本を置くファイル。
static func path_of(campaign: Campaign) -> String:
	return DIR + String(campaign.id) + ".md"


## 物語 campaign の台本（Markdown）。
static func text_of(campaign: Campaign) -> String:
	var lines: PackedStringArray = []
	lines.append("# %s" % campaign.title)
	lines.append("")
	lines.append("ストーリーの会話を、遊ばずに通しで読むための台本。人が使う軍は %s、全 %d 話。" % [Names.army(campaign.army), campaign.episodes.size()])
	lines.append("話のファイル（`game/story/<物語>/`）から作った写しで、コミットしない。直すのは話のファイル。")
	lines.append("")
	var given := Story.starting(campaign)
	for episode: Episode in campaign.episodes:
		_episode(lines, campaign, episode, given)
		given.add(episode)
	return "\n".join(lines)


static func _episode(lines: PackedStringArray, campaign: Campaign, episode: Episode, given: Story.Unlocked) -> void:
	var number := campaign.episodes.find(episode) + 1
	lines.append("## 第 %d 話%s　%s" % [number, "（演習）" if episode.lesson != "" else "", episode.title])
	lines.append("")
	lines.append("- 話のファイル: `%s`" % episode.path.trim_prefix("res://"))
	lines.append("- マップ: %s" % episode.map_title)
	# 勝ち方の文（出撃準備と同じ）の 1 行目。2 行目は負け方で、どの話も同じ。
	if episode.has_battle():
		var goal := WinText.of_scenario(StoryBattle.scenario_of(episode), Unit.Side.PLAYER1)
		lines.append("- 勝ち方: %s" % goal.get_slice("\n", 0))
		lines.append("- 敵: %s" % _enemy(episode))
	else:
		lines.append("- 対戦の無い話（読み終えたらクリア）")
	if episode.lesson != "":
		lines.append("- 覚えること: %s" % episode.lesson)
	lines.append("- 話し手: %s" % "、".join(_cast(episode)))
	lines.append("")
	var fought := false
	for scene: Episode.StoryScene in episode.scenes:
		if scene.is_talk():
			if scene.name != "":
				lines.append(SCENE_HEADINGS[scene.talk_shape()] % scene.name)
			else:
				lines.append("### 対戦のあと" if fought else "### 対戦の前")
			lines.append("")
			_talk(lines, episode, scene.lines)
		elif scene.is_battle():
			fought = true
			_battle_lines(lines, episode)
	if not episode.lost.is_empty():
		lines.append("### 負けたとき（決着の画面）")
		lines.append("")
		_talk(lines, episode, episode.lost)
	var news := given.news_of(episode)
	if not news.is_empty():
		lines.append("クリアで増えるもの:")
		lines.append("")
		for row: TalkScene.Line in news:
			lines.append("- %s" % row.text)
		lines.append("")


## 対戦の場面の、途中の台詞（負けたときの台詞は、台本の読みやすさから、話の最後にまとめる）。
## 増援（[join 名前]）の台詞は、途中の台詞のあとに、加わる組といつかを添えて並べる。
static func _battle_lines(lines: PackedStringArray, episode: Episode) -> void:
	if not episode.cues.is_empty() or not episode.joins.is_empty():
		lines.append("### 対戦の途中")
		lines.append("")
		for cue: Episode.TalkCue in episode.cues:
			lines.append("- （%s）**%s**　%s" % [_cue_word(cue), cue.line.speaker_in(episode.speakers), cue.line.shown_text()])
		for join: Dictionary in episode.joins:
			var when := SortieChoice.join_when_text(join)
			lines.append("- （%sの増援「%s」が%s）" % [SIDE_WORDS[join["side"]], join["name"], when])
			for say: Episode.TalkLine in join["says"]:
				lines.append("  - **%s**　%s" % [say.speaker_in(episode.speakers), say.shown_text()])
		lines.append("")


static func _talk(lines: PackedStringArray, episode: Episode, rows: Array[Episode.TalkLine]) -> void:
	var texts := {}  # 選択肢の名前 -> {答えの鍵: 画面の文}（この会話で選ばせるもの）
	var answered := ""  # いま並べている答え（"名前=鍵"）
	for row in rows:
		# 出す条件のある行は、条件を頭に添える（選択肢の答えの中の行は、答えの見出しの下に字下げ）。
		var indent := ""
		if row.when_choice != &"":
			var shown: String = texts.get(row.when_choice, {}).get(row.when_answer, "")
			if shown != "" and not row.when_not:
				indent = "  "
				if answered != "%s=%s" % [row.when_choice, row.when_answer]:
					answered = "%s=%s" % [row.when_choice, row.when_answer]
					lines.append("- 〔選ぶ: %s〕" % shown)
			else:
				indent = "〔%s %s %s のとき〕" % [row.when_choice, "≠" if row.when_not else "=", row.when_answer]
		if row.is_narration():
			lines.append("%s- %s*%s*" % ["  " if indent == "  " else "", "" if indent == "  " else indent, row.shown_text()])
		else:
			lines.append("%s- %s**%s**　%s" % ["  " if indent == "  " else "", "" if indent == "  " else indent, row.speaker_in(episode.speakers), row.shown_text()])
		if row.asks():
			texts[row.choice] = {}
			for option: Dictionary in row.options:
				texts[row.choice][option["key"]] = option["text"]
	lines.append("")


## 話し手の一覧（「隊長（味方・将）」。味方が先。姿は駒の名前、進化後の形なら「進化後」を添える）。台詞の無い話し手は並べない。
static func _cast(episode: Episode) -> PackedStringArray:
	var talks := {}
	for row: Episode.TalkLine in episode.all_lines():
		talks[row.who] = true
	var cast: PackedStringArray = []
	for side in 2:
		for who in episode.speakers.size():
			if episode.speaker_sides[who] == side and talks.has(who):
				var figure: Dictionary = episode.figures[who]
				var shape := Names.kind(figure["kind"]) + ("・進化後" if figure.get("evolved", false) else "")
				cast.append("%s（%s・%s）" % [episode.speakers[who], SIDE_WORDS[side], shape])
	return cast


## 敵の軍と顔ぶれ（「FANTASY（将と 3 体: パラディン 2、ソーサラー）」。将のいない群れは「将なし、」）。
static func _enemy(episode: Episode) -> String:
	var counts := {}
	for row: Array in episode.enemy:
		counts[row[0]] = counts.get(row[0], 0) + 1
	var parts: PackedStringArray = []
	for kind: UnitKind.Id in counts:
		parts.append(Names.kind(kind) if counts[kind] == 1 else "%s %d" % [Names.kind(kind), counts[kind]])
	var leader := "将と " if episode.enemy_king else "将なし、"
	return "%s（%s%d 体: %s）" % [Names.army(episode.enemy_army), leader, episode.enemy.size(), "、".join(parts)]


static func _cue_word(cue: Episode.TalkCue) -> String:
	if cue.trigger == BattleCues.TURN:
		return "対戦の始め" if cue.value == 1 else "ターン %d の始め" % cue.value
	return CUE_WORDS[cue.trigger][cue.value]
