extends "res://game/episode/episode_scenes.gd"
## 話（game/episode.gd）の、増援の節「[join 名前]」を読む（docs/story.md の「増援」。ルールは docs/reinforcements.md）。
## 戦闘の途中から加わる兵の組 1 つが 1 節。味方（side = ally）にも敵（side = enemy）にも書ける。

## 増援の節の頭。
const JOIN_SECTION := "join "
## 増援の組の数、1 組の兵の数、加わったときの台詞の行の数の上限。
const JOINS_MAX := 3
const JOIN_UNITS_MAX := 6
const JOIN_SAYS_MAX := 2

## 増援の組（書いた順。Battle.reinforcements の添字と同じ）。1 組は次の辞書:
## name（節の名前）、side（0 = 人の軍、1 = 敵の軍）、trigger（Reinforcement.Trigger）、value（ターンの数か陣営）、
## rows（[駒の種類, 持ち物の列] の列）、growth（[レベル, 経験値] の列）、cells（置くマスの列）、acted（行動済みで加わるか）、
## hidden（出撃準備で伏せるか。敵だけ）、says（加わったときの台詞。TalkLine の列）、line（節の見出しの行）。
var joins: Array[Dictionary] = []


static func is_join_section(section: String) -> bool:
	return section.begins_with(JOIN_SECTION) and _scene_name(section) != ""


func _read_joins(file: RefCounted) -> void:
	for section: String in file.sections:
		if is_join_section(section):
			_read_join(file, section)
	if joins.size() > JOINS_MAX:
		file.problem(joins[JOINS_MAX]["line"], "増援の組は %d つまで（いま %d）" % [JOINS_MAX, joins.size()])


func _read_join(file: RefCounted, section: String) -> void:
	var at: int = file.line_of(section)
	var values: Dictionary = file.values(section, ["side", "when", "unit", "cell", "acted", "hidden", "say"], ["unit", "cell", "say"])
	var join := {"name": _scene_name(section), "side": -1, "trigger": -1, "value": 0, "rows": [], "growth": [], "sizes": [], "cells": [] as Array[Vector2i],
		"acted": false, "hidden": false, "says": [], "line": at}
	for key: String in ["side", "when", "unit", "cell"]:
		if not values.has(key):
			file.problem(at, "[%s] に「%s」が無い" % [section, key])
	if values.has("side"):
		var entry: Dictionary = values["side"][0]
		join["side"] = SIDE_WORDS.get(entry["value"], -1)
		if join["side"] < 0:
			file.problem(entry["line"], "side は ally か enemy: %s" % entry["value"])
	if values.has("when"):
		_read_join_when(file, values["when"][0], join)
	for entry: Dictionary in values.get("unit", []):
		var row := _unit_row(file, entry)
		if row.is_empty():
			continue
		if join["side"] == 1 and enemy_army == UnitKind.Army.NONE and UnitKind.army(row[0]) != UnitKind.Army.NONE:
			file.problem(entry["line"], "軍の無い敵（army = none）に、軍の駒は置けない: %s" % UnitKind.Id.keys()[row[0]].to_lower())
			continue
		var size := _size_of(file, entry, row[0])
		if join["side"] == 0 and size > 1:
			file.problem(entry["line"], "大きい魔物（size）は敵の側だけ")
			size = 1
		join["rows"].append(row)
		join["growth"].append(_growth_of(file, entry, row[0]))
		join["sizes"].append(size)
	if join["rows"].size() > JOIN_UNITS_MAX:
		file.problem(at, "増援の兵は 1 組 %d 体まで（いま %d 体）" % [JOIN_UNITS_MAX, join["rows"].size()])
	for entry: Dictionary in values.get("cell", []):
		join["cells"].append_array(file.cells(entry))
	if values.has("cell") and join["cells"].size() != values.get("unit", []).size():
		file.problem(values["cell"][0]["line"], "増援の置くマス（%d）が、兵の数（%d）と違う" % [join["cells"].size(), values.get("unit", []).size()])
	_check_join_cells(file, join, values["cell"][0]["line"] if values.has("cell") else at)
	for key: String in ["acted", "hidden"]:
		if values.has(key):
			var entry: Dictionary = values[key][0]
			if entry["value"] != "yes":
				file.problem(entry["line"], "%s に書けるのは yes だけ" % key)
			else:
				join[key] = true
	if join["hidden"] and join["side"] == 0:
		file.problem(values["hidden"][0]["line"], "hidden（出撃準備で伏せる）は敵の増援（side = enemy）だけ")
	for entry: Dictionary in values.get("say", []):
		var speech := _speech(file, entry["line"], entry["value"])
		if speech == null:
			continue
		if speech.is_narration():
			file.problem(entry["line"], "say に地の文は書けない（加わったときの台詞は、話し手の札で出す）")
		elif speech.longest() > CUE_MAX_CHARS:
			file.problem(entry["line"], "加わったときの台詞は %d 字まで（いま %d 字）" % [CUE_MAX_CHARS, speech.longest()])
		else:
			join["says"].append(speech)
	if values.get("say", []).size() > JOIN_SAYS_MAX:
		file.problem(values["say"][0]["line"], "加わったときの台詞は %d 行まで" % JOIN_SAYS_MAX)
	joins.append(join)


## when の値: turn N（そのターンの、加わる陣営の番の始め）、fallen ally|enemy、king_half ally|enemy。
func _read_join_when(file: RefCounted, entry: Dictionary, join: Dictionary) -> void:
	var words := (entry["value"] as String).split(" ", false)
	var kinds := {BattleCues.TURN: Reinforcement.Trigger.TURN, BattleCues.FALLEN: Reinforcement.Trigger.FALLEN, BattleCues.KING_HALF: Reinforcement.Trigger.KING_HALF}
	if words.size() != 2 or not kinds.has(StringName(words[0])):
		file.problem(entry["line"], "when は「turn 数」「fallen 陣営」「king_half 陣営」のどれか: %s" % entry["value"])
		return
	join["trigger"] = kinds[StringName(words[0])]
	if join["trigger"] == Reinforcement.Trigger.TURN:
		var turn := words[1].to_int() if words[1].is_valid_int() else 0
		if turn < 1:
			file.problem(entry["line"], "ターンは 1 から: %s" % words[1])
		elif turn < 2 and join["side"] == 0:
			file.problem(entry["line"], "味方の増援は turn 2 から（ターン 1 の人の番は、対戦の始め）")
		elif hold_turns > 0 and turn > hold_turns:
			file.problem(entry["line"], "守り切るターン（%d）の外なので加わらない: turn %d" % [hold_turns, turn])
		join["value"] = turn
		return
	join["value"] = SIDE_WORDS.get(words[1], -1)
	if join["value"] < 0:
		file.problem(entry["line"], "陣営は ally か enemy: %s" % words[1])
	elif join["trigger"] == Reinforcement.Trigger.KING_HALF and join["value"] == 1 and not enemy_king:
		file.problem(entry["line"], "将のいない敵（king = none）に、敵の将の HP のきっかけ（king_half enemy）は書けない")


## 置くマス: 盤の中で、歩けて、物が無く、本陣でなく、組の中で重ならない（ほかの兵がいれば、加わるときに近い空きマスへずれる）。
func _check_join_cells(file: RefCounted, join: Dictionary, line: int) -> void:
	if map == null:
		return
	var board := map.make_board()
	var seen := {}
	var anchors: Array[Vector2i] = join["cells"]
	for i in anchors.size():
		# 大きい魔物は、書いたマスを左上にして、占めるマスの全部（docs/big-monsters.md）。
		var size: int = join["sizes"][i] if i < join["sizes"].size() else 1
		for cell in Footprint.cells(anchors[i], size):
			if not board.is_walkable(cell) or board.object_at(cell) != MapObject.Type.NONE or board.hq_cells.has(cell):
				file.problem(line, "増援の置くマス %d,%d に置けない（歩けないマス、物、本陣、盤の外）" % [cell.x, cell.y])
			elif seen.has(cell):
				file.problem(line, "増援の置くマス %d,%d が重なっている" % [cell.x, cell.y])
			seen[cell] = true


## 話の全部の行に、増援の組の台詞（say）も入れる（主人公の名前の差し込み、印の確かめ、台詞の書き出しが同じに通す）。
## 並びは、対戦の場面の途中の台詞のすぐあと（台本 tools/story_script.gd と同じ順）。episode_base.gd の all_lines に、増援の台詞を足したもの。
func all_lines() -> Array[TalkLine]:
	var found: Array[TalkLine] = []
	for scene in scenes:
		if scene.is_talk():
			found.append_array(scene.lines)
		elif scene.is_battle():
			for cue in cues:
				found.append(cue.line)
			for join in joins:
				for say: TalkLine in join["says"]:
					found.append(say)
	found.append_array(lost)
	return found


## 増援の組を、戦いの定義の組（Reinforcement）に。
func reinforcements() -> Array[Reinforcement]:
	var result: Array[Reinforcement] = []
	for join in joins:
		var group := Reinforcement.new(Unit.Side.PLAYER1 if join["side"] == 0 else Unit.Side.PLAYER2, join["trigger"], join["value"])
		group.acted = join["acted"]
		for i in mini(join["rows"].size(), join["cells"].size()):
			var row: Array = join["rows"][i]
			var items: Array[Equipment.Id] = []
			items.assign(row[1])
			group.add(row[0], join["cells"][i], items, join["growth"][i][0], join["growth"][i][1], join["sizes"][i])
		result.append(group)
	return result
