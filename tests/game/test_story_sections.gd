extends "res://tests/base_test.gd"
## 話のファイルに要る節がそろっているか（docs/story.md の「場面の節」）。
## 読み込み（episode.gd）は、節が欠けても書き方として正しければ通す（[sortie] を書かなければ出撃準備は話の最初、など）。
## 話を書き足すときに節を消したり並びを崩したりしても、読み込みも通しの点検も拾わないので、ここで見る。
## 見るのは物語の本物の話だけ（見本の _template は、書き方の見本として節を省いている）。

const Story := preload("res://game/story.gd")
const Episode := preload("res://game/episode.gd")

## 対戦のある話が、どれも書く節。
const NEEDED := ["[episode]", "[cast]", "[cues]", "[lost]", "[enemy]"]


## 話のファイルの節の見出し（「[talk 名前]」は「[talk]」に縮める）を、書いた順に。
func _headers(path: String) -> Array[String]:
	var found: Array[String] = []
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		var head := line.strip_edges()
		if not head.begins_with("[") or not head.ends_with("]"):
			continue
		var space := head.find(" ")
		found.append(head if space < 0 else head.substr(0, space) + "]")
	return found


func _is_scene(header: String) -> bool:
	return header in ["[talk]", "[cut]", "[board]", "[before]", "[after]"]


func test_every_episode_has_the_needed_sections() -> void:
	var episodes := Story.all_episodes()
	assert_true(episodes.size() >= 35, "物語の話が読めている")
	for episode: Episode in episodes:
		var headers := _headers(episode.path)
		var name := episode.path.trim_prefix("res://game/story/")
		for needed: String in NEEDED:
			assert_eq(headers.count(needed), 1, "%s に %s が 1 つ" % [name, needed])
		assert_eq(headers.count("[battle]"), 1, "%s に [battle] が 1 つ" % name)
		assert_eq(headers.count("[sortie]"), 1, "%s に [sortie] が 1 つ（書かないと出撃準備が話の最初に来る）" % name)
		var sortie := headers.find("[sortie]")
		var battle := headers.find("[battle]")
		if sortie < 0 or battle < 0:
			continue
		assert_true(sortie < battle, "%s の [sortie] は [battle] より前" % name)
		var before := headers.slice(0, sortie)
		var between := headers.slice(sortie + 1, battle)
		var after := headers.slice(battle + 1)
		assert_true(before.any(_is_scene), "%s の出撃準備の前に場面がある" % name)
		assert_true(between.any(_is_scene), "%s の出撃準備と対戦の間に、盤の前の会話がある" % name)
		assert_true(after.any(_is_scene), "%s の対戦のあとに場面がある" % name)
		# 戦いの設定は線の下（場面の節より後ろ）にまとめて書く。
		var settings := headers.find("[enemy]")
		for index: int in range(settings, headers.size()):
			assert_false(_is_scene(headers[index]) or headers[index] in ["[sortie]", "[battle]", "[cues]"],
				"%s の %s は、戦いの設定（[enemy] から下）より前に書く" % [name, headers[index]])
