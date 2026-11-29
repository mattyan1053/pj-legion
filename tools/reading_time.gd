extends SceneTree
## 話ごとの「読む時間のめやす」を、読み物の字数から出す（docs/reading-time.md の表を作る道具。docs/story.md の「読み物の長さ」）。
##
##   godot --headless --path . -s res://tools/reading_time.gd
##
## 全部の物語の全部の話について、会話の場面（会話・カットシーン・盤のカットシーン）の文の字数を、対戦より前と後に分けて数え、
## READ_CHARS_PER_MINUTE で割った分を、Markdown の表で出す。対戦の途中の台詞（[cues]）と負けの台詞（[lost]）は数えない（読み物ではない）。
## 選択肢は、どの答えも 1 つ目を選んだとして数える（答えの文と、その答えのときだけ出る行）。主人公の名前の印は既定の名前で数える。

const Story := preload("res://game/story.gd")
const Episode := preload("res://game/episode.gd")
const ToolArgs := preload("res://tools/tool_args.gd")

## 1 分で読む字数のめやす。黙読の速さ（1 分に 500〜600 字）より遅めにする: 1 行ごとにクリックで送り、話し手の姿や盤の動きも見るため。
const READ_CHARS_PER_MINUTE := 400.0


func _initialize() -> void:
	var problems := ToolArgs.problems(OS.get_cmdline_user_args(), [])  # 引数は取らない
	if not problems.is_empty():
		printerr("reading_time: %s" % "。".join(problems))
		quit(2)
		return
	print("| 物語 | 話 | 会話の場面 | 対戦の前（字） | 対戦のあと（字） | 合わせて（字） | めやす（分） |")
	print("| --- | --- | --- | --- | --- | --- | --- |")
	for campaign: RefCounted in Story.campaigns():
		var firsts := first_answers(campaign.episodes)
		for i: int in campaign.episodes.size():
			var episode: Episode = campaign.episodes[i]
			var counted := measure(episode, firsts)
			print("| %s | 第 %d 話「%s」 | %d | %d | %d | %d | %.1f |" % [campaign.title, i + 1, episode.title, counted["scenes"],
				counted["before"], counted["after"], counted["before"] + counted["after"], minutes(counted["before"] + counted["after"])])
	quit(0)


## 字数 chars を読む分のめやす（0.1 分刻み）。
static func minutes(chars: int) -> float:
	return snappedf(chars / READ_CHARS_PER_MINUTE, 0.1)


## 物語の話 episodes の選択肢の名前 -> 1 つ目の答えの鍵（あとの話の (if …) も、同じ答えで数える）。
static func first_answers(episodes: Array) -> Dictionary:
	var firsts := {}
	for episode: Episode in episodes:
		for scene: RefCounted in episode.scenes:
			for line: Episode.TalkLine in scene.lines:
				if line.asks() and not line.options.is_empty():
					firsts[line.choice] = line.options[0]["key"]
	return firsts


## 話 episode の読み物の字数: {"scenes": 会話の場面の数, "before": 対戦より前の字数, "after": 対戦のあとの字数}。
## 対戦の無い話は、全部を before に数える。firsts は選択肢の名前 -> 選んだとする答え（first_answers）。
static func measure(episode: Episode, firsts: Dictionary) -> Dictionary:
	var counted := {"scenes": 0, "before": 0, "after": 0}
	var after := false
	for scene: RefCounted in episode.scenes:
		if scene.is_battle():
			after = true
		if not scene.is_talk():
			continue
		counted["scenes"] += 1
		var chars := 0
		for line: Episode.TalkLine in scene.lines:
			if not line.holds(func(choice: StringName) -> String: return String(firsts.get(choice, ""))):
				continue  # 選んだとする答えでは出ない行
			chars += line.shown_text(episode.hero).length()
			if line.asks():
				chars += String(line.options[0]["text"]).length()
		counted["after" if after else "before"] += chars
	return counted
