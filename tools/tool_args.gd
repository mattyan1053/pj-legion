extends RefCounted
## 道具の引数（`--` のあとに書いたもの）の打ち間違いを見つける: 折り返しの点検（wrap_audit.gd）・撮る道具（screenshots.gd）・読む時間の道具（reading_time.gd）・
## テストの道具（run_tests.gd）・アイコンを書く道具（unit_icons.gd）。
## 打ち間違えた引数を黙って受けると、効かずに全部を見た気になるので、知らない引数で止める。
## 実測の道具は `--名前=値` の形で、別に確かめる（cpu_matches_base.gd の _argument_problems）。


## 引数 args の打ち間違い（知らない引数、値の要る引数の値が無い）。空なら回してよい。
## flags は値を取らない引数（`--story`）、valued は次の引数を値に取る引数（`--shots 場面`）。
## joined は valued のうち、`--名前=値` とつないでも読めるもの（読む側がその形も読むものだけ。screen_size.gd の --size）。
static func problems(args: PackedStringArray, flags: Array[String], valued: Array[String] = [], joined: Array[String] = []) -> Array[String]:
	var found: Array[String] = []
	var at := 0
	while at < args.size():
		var argument := args[at]
		var name := argument.get_slice("=", 0)
		if argument.contains("=") and joined.has(name):
			if argument.trim_prefix(name + "=") == "":
				found.append("%s の値が無い" % name)
		elif valued.has(argument):
			if at + 1 >= args.size() or args[at + 1].begins_with("--"):
				found.append("%s の値が無い" % argument)
			else:
				at += 1
		elif not flags.has(argument):
			var known := flags + valued
			found.append("知らない引数: %s（%s）" % [argument, "読めるのは " + ", ".join(known) if not known.is_empty() else "引数は取らない"])
		at += 1
	return found
