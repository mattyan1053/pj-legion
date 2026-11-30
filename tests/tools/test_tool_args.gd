extends "res://tests/base_test.gd"
## 道具の引数の打ち間違い（tools/tool_args.gd）: 折り返しの点検・撮る道具・読む時間の道具・テストの道具・アイコンを書く道具は、知らない引数で止まる。

const ToolArgs := preload("res://tools/tool_args.gd")
const Screenshots := preload("res://tools/screenshots.gd")
const ScreenSize := preload("res://game/screen_size.gd")
const RunTests := preload("res://tools/run_tests.gd")


func test_known_arguments_pass_and_typos_stop() -> void:
	assert_eq(ToolArgs.problems(PackedStringArray(), []), [] as Array[String], "引数なし")
	assert_eq(ToolArgs.problems(PackedStringArray(["--story"]), ["--story"]), [] as Array[String])
	assert_eq(ToolArgs.problems(PackedStringArray(["--stroy"]), ["--story"]).size(), 1, "打ち間違えた名前")
	assert_eq(ToolArgs.problems(PackedStringArray(["--story"]), []).size(), 1, "引数を取らない道具")
	var shots := PackedStringArray(["--shots", "title", "--out", "/tmp/x", "--size", "1280x720", "--dry-run", "--no-effects"])
	assert_eq(ToolArgs.problems(shots, Screenshots.FLAGS, Screenshots.VALUED), [] as Array[String], "撮る道具の引数（tools/screenshots.sh と tools/check.sh が渡す形）")
	assert_eq(ToolArgs.problems(PackedStringArray(["--shots"]), Screenshots.FLAGS, Screenshots.VALUED).size(), 1, "値の無い引数")
	assert_eq(ToolArgs.problems(PackedStringArray(["--shots", "--dry-run"]), Screenshots.FLAGS, Screenshots.VALUED).size(), 1, "値の代わりに次の引数")
	assert_eq(ToolArgs.problems(PackedStringArray(["--shots", "title", "--dryrun"]), Screenshots.FLAGS, Screenshots.VALUED).size(), 1, "撮る道具の打ち間違い")
	assert_eq(ToolArgs.problems(PackedStringArray(["--shots", "title", "extra"]), Screenshots.FLAGS, Screenshots.VALUED).size(), 1, "名前の無い余りの引数")
	# --size は --size=幅x高さ とつないでも読む（screen_size.gd）。つないで読まない引数は、つなぐと打ち間違い。
	var joined := PackedStringArray(["--shots", "title", "--dry-run", "--size=1920x1080"])
	assert_eq(ToolArgs.problems(joined, Screenshots.FLAGS, Screenshots.VALUED, Screenshots.JOINED), [] as Array[String], "--size=幅x高さ")
	assert_eq(ScreenSize.requested(joined), Vector2i(1920, 1080), "つないだ形を、画面の大きさが読む")
	assert_eq(ToolArgs.problems(PackedStringArray(["--size="]), Screenshots.FLAGS, Screenshots.VALUED, Screenshots.JOINED).size(), 1, "つないだ値が空")
	assert_eq(ToolArgs.problems(PackedStringArray(["--shots=title"]), Screenshots.FLAGS, Screenshots.VALUED, Screenshots.JOINED).size(), 1, "--shots はつながない")
	var tests := PackedStringArray(["--long-only", "--only=a.gd,b", "--except=c"])
	assert_eq(ToolArgs.problems(tests, RunTests.FLAGS, [], RunTests.JOINED), [] as Array[String], "テストの道具の引数（tools/check.sh が渡す形）")
	assert_eq(ToolArgs.problems(PackedStringArray(["--onyl=a"]), RunTests.FLAGS, [], RunTests.JOINED).size(), 1, "テストの道具の打ち間違い")
	assert_eq(ToolArgs.problems(PackedStringArray(["--only", "a"]), RunTests.FLAGS, [], RunTests.JOINED).size(), 2, "--only は = でつなぐ")
