extends "res://tests/base_test.gd"
## 出来事（rules/events/）を種類ごとに読む所の見張り（docs/battle.md の「出来事を 1 つ足すとき」）。
##
## 再生（test_event_playback.gd）とログ（test_battle_log.gd）と同じ作りで、戦績・予測のまとめ・CPU の手の価値・実測の道具・中立の再生・再生の盤の 6 か所を見る。
## どこも「読む出来事」（read_events）と「読まないと決めた出来事」（skipped_events）の表を持つ。
## - 出来事の種類の全部が、どちらか一方に入っていること（親を読めば子も読む）。新しい出来事を足すと、ここで落ちる
## - 読む表が、そのファイルが実際に `is` / `as` で名前を出す出来事と同じであること（表とコードがずれない）
## 親を読めば子も読んだことにするので、回復の原因（UnitHealedEvent の子）を足しても戦績はここでは落ちない。
## 戦績が原因ごとに数えるかは tests/rules/test_battle_stats.gd の HEAL_COUNTED が見る。

const EVENTS_DIR := "res://rules/events"
## 台本の出来事（カットシーンの台本だけが出す。docs/battle-view.md の「盤のカットシーン」）。これを見る読む所は SCRIPT_READERS だけ。
const SCRIPT_EVENTS_DIR := "res://game/cut_events"
const SCRIPT_READERS: Array[String] = ["res://game/replay_board.gd"]
const READERS: Array[String] = [
	"res://rules/battle_stats.gd",
	"res://rules/forecast.gd",
	"res://rules/cpu/cpu_outcome_value.gd",
	"res://tools/cpu_match.gd",
	"res://game/neutral_playback.gd",
	"res://game/replay_board.gd",
]
## 出来事を選んで読む所（決まった種類だけを `is` / `as` で拾う。全部の種類を決める表は持たない）。道 -> 何を拾うか。
## 新しい出来事を足しても、ここは落ちない。出来事を足したら、拾うべきものが無いかをこの一覧で見る（docs/battle.md の「出来事を 1 つ足すとき」）。
## 出来事を `is` / `as` で読むファイルは、READERS・ここ・下の OTHER_NAMERS のどれかに無いと落ちる（黙って読む所が増えないように）。
const PICKERS := {
	"res://game/forecast_text.gd": "予測の文の、札・山・スキルの待ち・場の効果・呼んだ駒の行",
	"res://game/battle_log.gd": "ログの行の前後（占拠の進み・移動の取り消し・状態・加わった駒・呼んだ駒）",
	"res://game/battle_log/log_fights.gd": "ログの回復の行の言い分け（泉・再生・補給）",
	"res://game/battle_log/log_moves.gd": "ログの置いた物の行の言い分け（範囲の効果・バリケード・結び目・残骸）",
	"res://game/battle_playback.gd": "再生の流れ（番の始め・決着・札・必殺技・状態・スキルの待ち）",
	"res://game/battle_playback/playback_base.gd": "再生の振り分けの前（移動・移動の取り消し・カットシーンの退場）",
	"res://game/battle_playback/playback_cards.gd": "札の演出のあとに出す状態・スキルの待ち・封じ",
	"res://game/battle_cues.gd": "対戦の途中の台詞のきっかけ（必殺技・聖遺物・軍略・補給・増援）",
	"res://game/phase_focus.gd": "番の寄せ（行動を終えた駒）",
	"res://game/battle_screen/screen_sides.gd": "決着の陣営",
	"res://game/episode.gd": "話の勝ち負け",
	"res://rules/battle.gd": "倒れた駒・中ボスの後始末",
	"res://tools/shots/battle_info_scenes.gd": "撮る道具の場面の待ち（中ボスが倒れた）",
	"res://tools/shots/story_battle_scenes.gd": "撮る道具の場面の待ち（スキルを使った）",
}
## 出来事の名前を出すが、出来事を読む所ではないもの（出来事のスクリプト自身が、自分の型を返す）。
const OTHER_NAMERS: Array[String] = [
	"res://rules/events/unit_damaged_event.gd",
	"res://rules/events/unit_healed_event.gd",
]
## 出来事を読む所を探すディレクトリ（テストを除く）。
const SOURCE_DIRS: Array[String] = ["res://game", "res://rules", "res://tools"]


## 出来事の種類（抽象の親を除く）。dir を渡せば、そのディレクトリの出来事。
func _event_scripts(dir := EVENTS_DIR) -> Array[Script]:
	var scripts: Array[Script] = []
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			var script: Script = load(dir.path_join(file))
			if not script.is_abstract():
				scripts.append(script)
	return scripts


## script と、その親の出来事（BattleEvent まで）。
func _lineage(script: Script) -> Array[Script]:
	var result: Array[Script] = []
	var current := script
	while current != null:
		result.append(current)
		current = current.get_base_script()
	return result


## ファイルが `is` / `as` で名前を出す出来事のクラス名。
func _named_in_source(path: String) -> Array[String]:
	var source := FileAccess.get_file_as_string(path)
	var pattern := RegEx.create_from_string("\\b(?:is|as)\\s+([A-Z]\\w*Event)\\b")
	var names: Array[String] = []
	for found in pattern.search_all(source):
		var name := found.get_string(1)
		if not names.has(name):
			names.append(name)
	names.sort()
	return names


func _class_names(scripts: Array) -> Array[String]:
	var names: Array[String] = []
	for script: Script in scripts:
		names.append(String(script.get_global_name()))
	names.sort()
	return names


func test_every_event_is_read_or_skipped_by_each_reader() -> void:
	var rule_events := _event_scripts()
	assert_true(rule_events.size() >= 40, "出来事のスクリプトを見つけられていない")
	var script_events := _event_scripts(SCRIPT_EVENTS_DIR)
	assert_true(script_events.size() >= 6, "台本の出来事のスクリプトを見つけられていない")
	for path in READERS:
		var events := rule_events + script_events if SCRIPT_READERS.has(path) else rule_events
		var reader: GDScript = load(path)
		var read: Array = reader.call(&"read_events")
		var skipped: Array = reader.call(&"skipped_events")
		var where := path.get_file()
		for script in events:
			var name := String(script.get_global_name())
			var is_read := _lineage(script).any(func(line: Script) -> bool: return read.has(line))
			var is_skipped := skipped.has(script)
			assert_true(is_read or is_skipped, "%s: 出来事 %s を読むか、読まない表に足す（docs/battle.md の「出来事を 1 つ足すとき」）" % [where, name])
			assert_false(is_read and is_skipped, "%s: 出来事 %s が、読む表と読まない表の両方にある" % [where, name])
		for script: Script in skipped:
			assert_true(events.has(script), "%s: 読まない表に、出来事の種類でないものがある: %s" % [where, script.resource_path])
		var unique := {}
		for script: Script in skipped:
			unique[script] = true
		assert_eq(unique.size(), skipped.size(), "%s: 読まない表に同じものが 2 度ある" % where)


func test_the_read_table_matches_the_code() -> void:
	for path in READERS:
		var reader: GDScript = load(path)
		var read: Array = reader.call(&"read_events")
		assert_eq(_class_names(read), _named_in_source(path),
			"%s: 読む表（read_events）が、コードの `is` / `as` と違う" % path.get_file())


## 出来事を `is` / `as` で読むファイルは、全部を決める表（READERS）か、選んで読む一覧（PICKERS）のどちらかに載っている。
func test_every_file_that_reads_events_is_listed() -> void:
	var found: Array[String] = []
	for dir in SOURCE_DIRS:
		_collect_namers(dir, found)
	assert_true(found.size() >= 15, "出来事を読むファイルを見つけられていない")
	for path in found:
		var listed := READERS.has(path) or SCRIPT_READERS.has(path) or PICKERS.has(path) or OTHER_NAMERS.has(path)
		assert_true(listed, "%s が出来事を `is` / `as` で読むが、READERS にも PICKERS にも無い（全部の種類を決めるなら READERS、選んで読むなら PICKERS に何を拾うかと足す）" % path)
	for path: String in PICKERS.keys() + OTHER_NAMERS:
		assert_true(found.has(path), "%s はもう出来事を読んでいない（一覧から外す）" % path)


func _collect_namers(dir: String, found: Array[String]) -> void:
	for file in DirAccess.get_files_at(dir):
		var path := dir.path_join(file)
		if file.ends_with(".gd") and not _named_in_source(path).is_empty():
			found.append(path)
	for sub in DirAccess.get_directories_at(dir):
		_collect_namers(dir.path_join(sub), found)
