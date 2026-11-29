extends "res://tests/base_test.gd"
## 読む時間のめやす（tools/reading_time.gd）と、長い読み物を書ける上限（docs/story.md の「読み物の長さ」）。

const ReadingTime := preload("res://tools/reading_time.gd")
const Episode := preload("res://game/episode.gd")
const Campaign := preload("res://game/campaign.gd")

const SCENES := "res://game/story/_template/scenes.txt"


## 1 話 10 分の読み物（場面 20 ほど、3000〜4000 字）を、対戦の前の読み物として書いても、読み込みが弾かない。
func test_a_ten_minute_reading_fits_the_limits() -> void:
	var text := FileAccess.get_file_as_string(SCENES)
	var extra := ""
	var sentence := "縫い目の土地では、冬を越す燃料の石をめぐって、二十年もの小競り合いが続いている。"  # 40 字
	assert_eq(sentence.length(), 40)
	for i: int in 12:
		extra += "[talk 長い読み物 %d]\nmusic = talk_calm\n" % i
		for j: int in 6:
			extra += "%s\n" % ("> " + sentence if j % 2 == 0 else "レオ: " + sentence)
	var long_text := text.replace("[sortie]\n", extra + "[sortie]\n")
	var episode := Episode.parse(long_text, SCENES)
	assert_eq(episode.problems, PackedStringArray(), "10 分の読み物が、上限で弾かれる")
	var counted := ReadingTime.measure(episode, ReadingTime.first_answers([episode]))
	assert_true(counted["scenes"] >= 20, "場面 20 ほど: %d" % counted["scenes"])
	assert_between(counted["before"] + counted["after"], 3000, 4500, "3000〜4000 字ほど")
	assert_between(ReadingTime.minutes(counted["before"] + counted["after"]), 7.5, 11.5, "10 分ほど")


## 字数は、対戦より前と後に分けて数える。選択肢は 1 つ目の答えで数える（2 つ目の答えのときだけの行は数えない）。
func test_counts_split_at_the_battle_and_follow_the_first_answer() -> void:
	var episode: Episode = Campaign.load_file("res://game/story/_template/story.txt").episodes[1]
	var counted := ReadingTime.measure(episode, ReadingTime.first_answers([episode]))
	var all := 0
	var before := 0
	var after := false
	for scene: RefCounted in episode.scenes:
		after = after or scene.is_battle()
		for line: Episode.TalkLine in scene.lines if scene.is_talk() else []:
			var n := line.shown_text(episode.hero).length()
			all += n
			if not after:
				before += n
	assert_true(counted["before"] > 0 and counted["after"] > 0)
	assert_true(counted["before"] <= before, "対戦より前の字数は、前の場面の全部の行より多くならない")
	assert_true(counted["before"] + counted["after"] < all + 100, "答えのときだけの行を、全部は数えない")
	assert_eq(ReadingTime.minutes(400), 1.0)
