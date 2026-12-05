extends "res://tests/base_test.gd"
## 画面の文の表（game/text/*.csv。docs/text.md）と、コードの文の見張り。
## - コードが引く鍵（Text.t("…") の文字の鍵）は、どれも表にある。
## - 表の鍵は、どれもコードから引かれる（文字の鍵か、names.gd が列挙から作る鍵）。
## - 表に無い直書きの日本語が、ルールと画面のコードに増えていない（まだ表へ移していないファイルは、いまの数まで許す）。

const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")
const Story := preload("res://game/story.gd")
const Episode := preload("res://game/episode.gd")
const TEXT_DIR := "res://game/text/"
## 見張るコード。
const CODE_DIRS := ["res://game/", "res://rules/"]
## 直書きの日本語を見ないファイル（画面に出さない文だけを持つもの）。
const NOT_SHOWN := [
	"res://game/autoplay.gd",  # 自動の対戦が、くい違いを知らせる文（開発用）
	"res://game/autoplay/autoplay_base.gd",  # 同じく（自動の対戦を、確かめる画面ごとに分けたもの）
	"res://game/autoplay/result_checks.gd",
	"res://game/autoplay/action_checks.gd",
	"res://game/autoplay/board_checks.gd",
	"res://game/autoplay/unit_checks.gd",
	"res://game/autoplay/setup_checks.gd",
	"res://game/autoplay/cpu_checks.gd",
	"res://game/autoplay/title_checks.gd",
	"res://game/autoplay/scene_walk.gd",
	"res://game/autoplay/story_checks.gd",
	"res://game/steady_probe.gd",  # 枠の見張りが、動いた枠を知らせる文（開発用）
	"res://game/autoplay_sweeps.gd",  # 自動の対戦の通しの点検が、くい違いを知らせる文（開発用）
	"res://game/story_file.gd",  # 話・物語・マップのファイルの書き間違いの文（開発用。ファイルを書く人が読む）
	"res://game/episode.gd",
	"res://game/episode/episode_sides.gd",  # 同じく（話のファイルの節ごとに分けたもの）
	"res://game/episode/episode_joins.gd",  # 同じく
	"res://game/episode/episode_talks.gd",
	"res://game/episode/episode_scenes.gd",
	"res://game/campaign.gd",
	"res://game/maps.gd",
	"res://game/cut_script.gd",  # 盤のカットシーンの台本の書き間違いの文（話のファイルを書く人が読む）
	"res://game/text_wrap.gd",  # 折り返しの決まり（行頭・行末に置かない文字の並び。画面の文ではない）
]
## まだ表へ移していないファイルと、そこに残っている直書きの日本語の数（これより増えたら落ちる）。移したら行を消す。
const PENDING := {
}
## names.gd が列挙から作る鍵の頭と、その列挙（表の鍵が、どれかの列挙の値に当たること）。
## 画面の文に 1 字で出てよい漢字（test_texts_do_not_shorten_nouns_to_one_kanji）。docs/wording.md の「一文字の名詞」。
## 人間が前に決めた言葉（兵・札・番）、ゲームの言葉（軍・話・第）、数え方（体・枚・回・個・本・倍）、
## 位置（上・下・隣・間…）、ふつう一文字で言う景色・物・色（森・岩・盾・樽・旗・竜・青…）と、かなが続く言葉の頭（防がれた・結び目・巻き手・持ち物）。
const SINGLE_KANJI_OK := "兵札番" + "軍話第" + "体枚回個本倍" + "上下中左右前横縦端側脇角間隣先次" \
	+ "岩峠森泉道谷野壁樽盾旗砦祠竜狼獣骨鱗蓑糸針縁腹風光色音曲文形型組版姿声鬨夏冬夜月空青赤緑陰力傷敵人長" \
	+ "手目物防元何全別代対方用調"
const FAMILIES := {
	"side": [Unit.Side, ["", ".short"]],
	"army": [UnitKind.Army, [""]],
	"role": [UnitKind.Role, ["", ".summary"]],
	"stat": [Unit.Stat, [""]],
	"trait": [Evolution.Trait, ["", ".short"]],
	"field_effect": [FieldEffect.Type, [""]],
	"unit": [UnitKind.Id, [""]],
	"evolution": [Evolution.Id, [""]],
	"item": [Equipment.Id, [""]],
	"skill": [Skill.Id, ["", ".summary"]],
	"ult": [Ult.Id, ["", ".summary"]],
	"status": [Status.Type, ["", ".summary"]],
	"troop_trait": [Traits.Id, ["", ".effect", ".text"]],
	"sign": [Seam.Sign, ["", ".summary"]],
	"card": [Card.Id, ["", ".summary"]],
	"relic": [Relics.Id, ["", ".summary", ".short", ".effect"]],
	"stage": [BoardGenerator.Stage, [""]],
}
## 画面の文のうち、列挙から鍵を作るもの（頭 -> [列挙, 欄]。鍵は「頭.列挙の名前の小文字[.欄]」）。
const SCREEN_FAMILIES := {
	"battle.goal.win": [GameWonEvent.Reason, ["", ".last"]],
	"battle.goal.lose": [GameWonEvent.Reason, ["", ".last"]],
	"battle.goal.name": [GameWonEvent.Reason, [""]],
	"stats.ending": [BattleStats.Ending, [""]],
	"credits.group": [{"FONT": 0, "UNIT": 1, "BOARD": 2, "SOUND": 3}, [""]],
	"side.story.army": [UnitKind.Army, ["", ".short"]],
	"side.story": [{"PLAYER1": 0, "PLAYER2": 1}, [""]],
	"setup.rule": [{"STRONGHOLD": 1, "SEAM": 3, "HAND": 4}, [".note", ".short"]],
	"setup.caption": [{"STRONGHOLD": 1, "SEAM": 3, "HAND": 4}, [""]],
}


## 表の鍵（ファイルの名前 -> 鍵の列）。
func _table() -> Dictionary:
	var found := {}
	for file: String in DirAccess.get_files_at(TEXT_DIR):
		if not file.ends_with(".csv"):
			continue
		var keys: Array[String] = []
		var csv := FileAccess.open(TEXT_DIR + file, FileAccess.READ)
		var header := csv.get_csv_line()
		assert_eq(Array(header), ["keys", "ja"], "%s の 1 行目" % file)
		while not csv.eof_reached():
			var row := csv.get_csv_line()
			if row.size() >= 1 and row[0] != "":
				assert_eq(row.size(), 2, "%s の %s: 列が 2 つでない（文の中の , は \"\" で囲む）" % [file, row[0]])
				keys.append(row[0])
		found[file] = keys
	return found


## コードのファイル（res:// のパス）の並び。
func _code_files() -> Array[String]:
	var files: Array[String] = []
	var dirs: Array[String] = []
	dirs.assign(CODE_DIRS)
	while not dirs.is_empty():
		var dir: String = dirs.pop_back()
		for sub: String in DirAccess.get_directories_at(dir):
			dirs.append(dir + sub + "/")
		for file: String in DirAccess.get_files_at(dir):
			if file.ends_with(".gd"):
				files.append(dir + file)
	return files


## コードが文字で書いた鍵。all が偽なら Text.t("鍵") の形だけ、真なら鍵の形の文字の値すべて
## （表の鍵を、いったん定数の表に置いてから Text.t に渡すもの。勝ち方の理由など）。
func _literal_keys(all := false) -> Dictionary:
	var keys := {}
	var head := "\"" if all else "Text\\.(?:t|has)\\(\""
	var pattern := RegEx.create_from_string(head + "([a-z0-9_]+(?:\\.[a-z0-9_]+)+)\"")
	for file: String in _code_files() + _tool_files():
		for found in pattern.search_all(FileAccess.get_file_as_string(file)):
			keys[found.get_string(1)] = file
	return keys


## 道具のファイル（res://tools/ の下。分けた先のディレクトリ（tools/shots/ など）も見る）。
func _tool_files() -> Array[String]:
	var files: Array[String] = []
	var dirs: Array[String] = ["res://tools/"]
	while not dirs.is_empty():
		var dir: String = dirs.pop_back()
		for sub: String in DirAccess.get_directories_at(dir):
			dirs.append(dir + sub + "/")
		for file: String in DirAccess.get_files_at(dir):
			if file.ends_with(".gd"):
				files.append(dir + file)
	return files


func test_the_table_has_unique_keys_with_text() -> void:
	var seen := {}
	for file: String in _table():
		for key: String in _table()[file]:
			assert_false(seen.has(key), "鍵 %s が %s と %s の 2 か所にある" % [key, seen.get(key), file])
			seen[key] = file
			assert_ne(Text.t(key), key, "%s の %s の文が空か、表が読み込まれていない" % [file, key])
	assert_true(seen.size() > 0)


## 画面の文は、どのモードでも「駒」「コマ」「ユニット」と言わない（docs/wording.md の「兵と呼ぶ」）。


func test_texts_do_not_say_piece() -> void:
	var piece := RegEx.create_from_string("駒|ユニット|コマ(?!ンド)")
	var checked := 0
	for file: String in _table():
		for key: String in _table()[file]:
			checked += 1
			assert_true(piece.search(Text.t(key)) == null, "%s の %s: 「駒」と言っている（%s）" % [file, key, Text.t(key)])
	assert_true(checked > 600)
	# 話のファイルの、出撃準備に出す文（覚えること）と、物語・話の名前。
	for campaign in Story.campaigns():
		for episode: Episode in campaign.episodes:
			for text: String in [episode.title, episode.lesson]:
				assert_true(piece.search(text) == null, "%s の話 %s: 「駒」と言っている（%s）" % [campaign.id, episode.id, text])


## 名詞を漢字一文字に縮めない（docs/wording.md の「一文字の名詞」。人間の 12/1「将とか砲とか。日本語で先ず使わない表現」）。
## 前後に漢字・カタカナの無い漢字 1 字（後ろが助詞か、かなでないもの）を拾い、許す字の外なら落とす。
## 新しい字で落ちたら、ふつう一文字で言う言葉か（山・森・盾・敵）、縮めた言い方か（将 → 大将、砲 → 大砲）を見て、
## 縮めた言い方なら言い換え、ふつうの言葉なら SINGLE_KANJI_OK に足す。
func test_texts_do_not_shorten_nouns_to_one_kanji() -> void:
	var single := RegEx.create_from_string(
		"(?<![\\x{4e00}-\\x{9fff}々\\x{30a1}-\\x{30f6}ー])([\\x{4e00}-\\x{9fff}])"
		+ "(?=$|[^\\x{4e00}-\\x{9fff}々\\x{30a1}-\\x{30f6}ー\\x{3041}-\\x{3096}]|[のがをにはもとへでや])")
	var texts := {}
	for file: String in _table():
		for key: String in _table()[file]:
			texts["%s の %s" % [file, key]] = Text.t(key)
	for campaign in Story.campaigns():
		for episode: Episode in campaign.episodes:
			texts["%s の話 %s の題" % [campaign.id, episode.id]] = episode.title
			texts["%s の話 %s の覚えること" % [campaign.id, episode.id]] = episode.lesson
	assert_true(texts.size() > 600)
	for where: String in texts:
		for found: RegExMatch in single.search_all(texts[where]):
			var kanji := found.get_string(1)
			assert_true(SINGLE_KANJI_OK.contains(kanji), "%s: 「%s」1 字で名詞を言っている（%s）" % [where, kanji, texts[where]])


## 部隊が選ぶ戦い方の効果は、画面で「軍略」と呼ぶ。「特徴」「組み方」「戦法」と言わない（docs/wording.md の表。人間の 11/25 の決定）。
func test_texts_call_troop_traits_gunryaku() -> void:
	var old_word := RegEx.create_from_string("特徴|組み方|戦法")
	for file: String in _table():
		for key: String in _table()[file]:
			assert_true(old_word.search(Text.t(key)) == null, "%s の %s: 「軍略」を古い言葉で呼んでいる（%s）" % [file, key, Text.t(key)])
	assert_eq(Text.t("deck.trait.title"), "軍略")
	for campaign in Story.campaigns():
		for episode: Episode in campaign.episodes:
			for text: String in [episode.title, episode.lesson]:
				assert_true(old_word.search(text) == null, "%s の話 %s: 「軍略」を古い言葉で呼んでいる（%s）" % [campaign.id, episode.id, text])


## 必殺技（必殺の札）のためにたまる量は、画面のどこでも「必殺のゲージ」と呼ぶ（docs/wording.md の表）。
func test_texts_call_the_gauge_one_name() -> void:
	var old_word := RegEx.create_from_string("必殺技のゲージ|必殺ゲージ")
	var named := 0
	for file: String in _table():
		for key: String in _table()[file]:
			assert_true(old_word.search(Text.t(key)) == null, "%s の %s: ゲージを別の名前で呼んでいる（%s）" % [file, key, Text.t(key)])
			if Text.t(key).contains("必殺のゲージ"):
				named += 1
	assert_true(named >= 4, "「必殺のゲージ」と呼ぶ文が見つからない")


## 差し込んだ名前（駒・陣営・スキルなど）と、前後の かな・漢字 の間に空白を置かない（docs/wording.md の 8。「スペルブレード を表示中」にしない）。
## 英字や数で終わりうる名前（軍の名前 {army}・{origin}、部隊の名前 {name}）と、数・マスの座標は見ない。
func test_no_space_between_a_name_and_kana() -> void:
	var names := "unit|attacker|target|healer|other|side|effect|status|enemy|evolution|ult|relic|skill|place|kind|role"
	var after := RegEx.create_from_string("\\{(" + names + ")\\} [\\x{3041}-\\x{30ff}\\x{4e00}-\\x{9fff}]")
	var before := RegEx.create_from_string("[\\x{3041}-\\x{30ff}\\x{4e00}-\\x{9fff}] \\{(" + names + ")\\}")
	for file: String in DirAccess.get_files_at(TEXT_DIR):
		if not file.ends_with(".csv"):
			continue
		var csv := FileAccess.open(TEXT_DIR + file, FileAccess.READ)
		while not csv.eof_reached():
			var row := csv.get_csv_line()
			if row.size() >= 2:
				assert_true(after.search(row[1]) == null and before.search(row[1]) == null, "%s の %s: 名前の前後に空白（%s）" % [file, row[0], row[1]])


## 表の CSV は Godot の翻訳の取り込みに乗せない（取り込みが並べて取り込むところで落ちることがあった。docs/text.md）。
func test_the_tables_are_kept_as_they_are_not_imported() -> void:
	for file: String in _table():
		var settings := ConfigFile.new()
		assert_eq(settings.load(TEXT_DIR + file + ".import"), OK, "%s.import が無い" % file)
		assert_eq(settings.get_value("remap", "importer", ""), "keep", "%s.import の importer が keep でない" % file)


func test_every_key_in_code_is_in_the_table() -> void:
	var keys := _literal_keys()
	for key: String in keys:
		assert_true(Text.has(key), "%s が引く鍵 %s が表に無い" % [keys[key], key])


func test_every_key_in_the_table_is_used() -> void:
	var literal := _literal_keys(true)
	for file: String in _table():
		for key: String in _table()[file]:
			assert_true(literal.has(key) or _is_family_key(key), "%s の鍵 %s を、どのコードも引いていない" % [file, key])


## names.gd や画面が列挙から作る鍵か（頭.列挙の名前の小文字[.欄]）。
func _is_family_key(key: String) -> bool:
	for head: String in SCREEN_FAMILIES:
		if key.begins_with(head + "."):
			var rest := key.trim_prefix(head + ".").split(".")
			var enum_names: Dictionary = SCREEN_FAMILIES[head][0]
			var field := "" if rest.size() == 1 else "." + ".".join(rest.slice(1))
			return enum_names.has(rest[0].to_upper()) and (SCREEN_FAMILIES[head][1] as Array).has(field)
	var parts := key.split(".")
	if not FAMILIES.has(parts[0]) or parts.size() < 2:
		return false
	var names: Dictionary = FAMILIES[parts[0]][0]
	var suffix := "" if parts.size() == 2 else "." + ".".join(parts.slice(2))
	return names.has(parts[1].to_upper()) and (FAMILIES[parts[0]][1] as Array).has(suffix)


## 直書きの日本語（文字の値のうち、かな・漢字・全角の記号を含むもの）を数える。コメントと、開発用の出力の行は数えない。
func _hard_coded(file: String) -> int:
	var count := 0
	var literal := RegEx.create_from_string("\"([^\"\\\\]|\\\\.)*\"")
	var japanese := RegEx.create_from_string("[\\x{3000}-\\x{30ff}\\x{4e00}-\\x{9fff}\\x{ff01}-\\x{ff60}]")
	for line: String in FileAccess.get_file_as_string(file).split("\n"):
		var code := line.strip_edges()
		if code.begins_with("#") or code.begins_with("push_error") or code.begins_with("push_warning") or code.begins_with("printerr") \
				or code.begins_with("print(") or code.begins_with("assert("):
			continue
		var at := code.find("##")
		if at >= 0:
			code = code.substr(0, at)
		for found in literal.search_all(code):
			if japanese.search(found.get_string()) != null:
				count += 1
	return count


func test_no_new_hard_coded_japanese() -> void:
	for file: String in _code_files():
		if NOT_SHOWN.has(file):
			continue
		var count := _hard_coded(file)
		var allowed: int = PENDING.get(file, 0)
		assert_true(count <= allowed, "%s に、表に無い直書きの日本語が %d（許すのは %d）。画面の文は game/text/ の表へ（docs/text.md）" % [file, count, allowed])
		if PENDING.has(file):
			assert_true(count == allowed, "%s の直書きが %d に減った。PENDING を %d に直す（0 なら行を消す）" % [file, count, count])


## 見張りそのものが効くこと。
func test_the_watch_counts_literals_but_not_comments() -> void:
	var probe := "user://text_probe_%d.gd" % (Time.get_ticks_usec() + randi())  # 並べて回すプロセスと名前がぶつからないように
	var file := FileAccess.open(probe, FileAccess.WRITE)
	file.store_string("# コメント「無視」\nvar a := \"直書き\"  ## 説明「無視」\npush_error(\"開発用\")\nvar b := \"plain\" + \"、\"\n")
	file.close()
	assert_eq(_hard_coded(probe), 2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(probe))


## 括弧の中に括弧を入れない（docs/wording.md の 8）。差し込む文が括弧を持つ文（持ち物の効果、聖遺物の効果）で、組み上がった文を見る。
func test_no_brackets_inside_brackets() -> void:
	const DeckText := preload("res://game/deck_text.gd")
	var lines: Array[String] = []
	for item: Equipment.Id in Equipment.Id.values():
		lines.append(Text.t("story.news.item", {"item": Names.item(item), "effect": DeckText.equipment_effect(item)}))
	for relic: Relics.Id in Relics.Id.values():
		for key: String in ["battle.log.relic", "battle.banner.relic", "battle.forecast.relic"]:
			lines.append(Text.t(key, {"side": "青", "relic": Names.relic(relic), "effect": Names.relic_summary(relic)}))
	for line: String in lines:
		var depth := 0
		var deepest := 0
		for letter: String in line:
			depth += 1 if letter == "（" else (-1 if letter == "）" else 0)
			deepest = maxi(deepest, depth)
		assert_true(deepest <= 1, "括弧が二重: %s" % line)
