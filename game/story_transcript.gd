extends RefCounted
## 1 つの話の中で読んだ文の控え（docs/story.md の「会話のログ」）。話の流れ（story.gd の run_of）が 1 つ作り、
## その話の会話の場面（talk_scene.gd の transcript）と対戦（story_battle.gd の transcript）に渡す。
## 会話のログ（talk_log.gd）は、これを場面の順に、場面の見出しをはさんで並べる。前の場面の文も遡れる。
##
## 場面ごとに 1 つの区切り（section）。区切りは、場面を表すもの（key。会話なら talk_scene.gd、対戦なら story_battle.gd）で引く。
## 同じ場面をもう一度通ったら（出撃準備へ戻って出撃し直した対戦など）、その区切りを書き直す（区切りの順は、初めて通った順のまま）。
## 話を抜けると、流れごと捨てられて消える（セーブには書かない）。
## ここはノードに依存しない（テストから呼べる）。

const TalkScene := preload("res://game/talk_scene.gd")

## 区切りの列: {key（場面の get_instance_id）, heading, lines: Array[TalkScene.Line]}。
var _sections: Array[Dictionary] = []


## 場面 key の区切り（見出し heading）の行を、lines に置き換える（無ければ、終わりに足す）。会話の場面が、行を出すたびに呼ぶ。
func put(key: Object, heading: String, lines: Array[TalkScene.Line]) -> void:
	var section := _section(key, heading)
	section["heading"] = heading
	var rows: Array[TalkScene.Line] = []
	rows.assign(lines)
	section["lines"] = rows


## 場面 key の区切りを、空にして始め直す（無ければ、終わりに足す）。対戦が始まるたびに呼ぶ（やり直した対戦の台詞を重ねない）。
func begin(key: Object, heading: String) -> void:
	put(key, heading, [])


## 場面 key の区切りの終わりに、行 line を足す（対戦の途中の台詞）。
func append(key: Object, heading: String, line: TalkScene.Line) -> void:
	(_section(key, heading)["lines"] as Array).append(line)


## ログに並べるもの: 区切りごとに、見出し（String）と、その行（TalkScene.Line）を順に。行の無い区切りは出さない。
func entries() -> Array:
	var out := []
	for section in _sections:
		if (section["lines"] as Array).is_empty():
			continue
		out.append(String(section["heading"]))
		out.append_array(section["lines"])
	return out


## ログに並べるもののうち、場面 key の区切りより前のもの（entries と同じ形）。key の区切りがまだ無ければ、全部。
## 対戦の画面が、対戦のログの頭に置く（その話の前の会話も、対戦のログから遡れる）。
func entries_before(key: Object) -> Array:
	var out := []
	var id := key.get_instance_id()
	for section in _sections:
		if section["key"] == id:
			break
		if (section["lines"] as Array).is_empty():
			continue
		out.append(String(section["heading"]))
		out.append_array(section["lines"])
	return out


## 控えた行の数（見出しは数えない）。検査用。
func line_count() -> int:
	var count := 0
	for section in _sections:
		count += (section["lines"] as Array).size()
	return count


func _section(key: Object, heading: String) -> Dictionary:
	# 場面そのものは持たない（場面がこの控えを持つので、持ち合うと消えない）。番号で引く。
	var id := key.get_instance_id()
	for section in _sections:
		if section["key"] == id:
			return section
	var lines: Array[TalkScene.Line] = []
	var section := {"key": id, "heading": heading, "lines": lines}
	_sections.append(section)
	return section
