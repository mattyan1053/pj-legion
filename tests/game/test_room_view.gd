extends "res://tests/base_test.gd"
## 家の中の背景（game/room_view.gd・game/stage_look/room_looks.gd。docs/story.md の「使える背景」）。

const RoomLooks := preload("res://game/stage_look/room_looks.gd")
const RoomView := preload("res://game/room_view.gd")
const Backdrop := preload("res://game/backdrop.gd")
const StageLook := preload("res://game/stage_look.gd")
const STORY_DIR := "res://game/story"

## 騎士領の話で、屋内で話す場面と、その部屋（#771。外の景色で代用していた場面を部屋にしたもの）: [話のファイル, 場面の見出し, 部屋]。
const INDOOR_SCENES := [
	["fantasy/trial_fireball.txt", "[talk 蔵の戸]", &"storehouse"],
	["fantasy/trial_ward.txt", "[talk 祈りの手]", &"chapel_room"],
	["fantasy/trial_eruption.txt", "[talk 蔵の盾]", &"storehouse"],
	["fantasy/trial_eruption.txt", "[talk 四人の卓]", &"court_hall"],
	["fantasy/trial_eruption.txt", "[talk 五日目の夜]", &"court_hall_night"],
	["fantasy/trial_evolution.txt", "[talk 出立の前]", &"study"],
	["fantasy/trial_evolution.txt", "[talk 最後の夕餉]", &"court_hall"],
	["fantasy/trial_evolution.txt", "[talk 六日目の夜]", &"study_night"],
	["fantasy/mist_forest.txt", "[talk 森の砦の夜]", &"knight_hall_night"],
	["fantasy/ridge_siege.txt", "[talk 砦の中]", &"fort_room"],
	["fantasy/ridge_bones.txt", "[talk 返す護符]", &"fort_room"],
	["fantasy/ridge_bones.txt", "[talk 砦の卓]", &"fort_room"],
]


## どの部屋も、形と光が表にあり、置く素材が読める。
func test_every_room_has_a_layout_and_a_light() -> void:
	for room: StringName in RoomLooks.ROOMS:
		var pair: Array = RoomLooks.ROOMS[room]
		assert_true(RoomLooks.LAYOUTS.has(pair[0]), "%s の形 %s" % [room, pair[0]])
		assert_true(RoomLooks.LIGHTS.has(pair[1]), "%s の光 %s" % [room, pair[1]])
		assert_false(StageLook.THEMES.has(room), "%s はマップの見た目の名前と重ならない" % room)
	for name: StringName in RoomLooks.LAYOUTS:
		var layout: Dictionary = RoomLooks.LAYOUTS[name]
		var paths: Array = [layout[RoomLooks.FLOOR]]
		if not layout.has(RoomLooks.TENT):
			for key: StringName in [RoomLooks.BACK, RoomLooks.LEFT, RoomLooks.RIGHT]:
				assert_eq((layout[key] as Array).size(), int(RoomLooks.WIDTH / RoomLooks.TILE) if key == RoomLooks.BACK else int(RoomLooks.DEPTH / RoomLooks.TILE), "%s の %s の壁の数" % [name, key])
				paths.append_array(layout[key])
		for spec: Array in layout[RoomLooks.PROPS]:
			paths.append(spec[0])
			var at: Vector3 = spec[1]
			assert_true(absf(at.x) <= RoomLooks.WIDTH / 2.0 and at.z <= 0.0 and at.z >= -RoomLooks.DEPTH, "%s の %s は部屋の中に置く" % [name, spec[0]])
		for path: String in paths:
			assert_true(ResourceLoader.exists(path), "%s の素材 %s" % [name, path])


## 部屋の背景は、盤を置かずに部屋を組み、カメラを持つ。灯りは光の表のとおり（夜は点き、昼は点かない）。
func test_a_room_backdrop_builds_the_room_instead_of_the_board() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for room: StringName in RoomLooks.ROOMS:
		var backdrop := Backdrop.new(null, room)
		backdrop.scenery_only = true
		tree.root.add_child(backdrop)
		await tree.process_frame
		var view := backdrop.room_view()
		assert_true(view != null and backdrop.board_view() == null, "%s は部屋を組む" % room)
		assert_true(view.prop_count > 10, "%s の素材の数 %d" % [room, view.prop_count])
		var lamps := view.find_children("*", "OmniLight3D", false, false).size()
		var lit: bool = RoomLooks.light_of(room)[RoomLooks.LAMP_ENERGY] > 0.0
		assert_eq(lamps > 0, lit, "%s の灯り %d" % [room, lamps])
		assert_true(view.find_children("*", "Camera3D", false, false).size() == 1, "%s のカメラ" % room)
		var layout := RoomLooks.layout_of(room)
		var windows := 0
		if not layout.has(RoomLooks.TENT):
			for key: StringName in [RoomLooks.BACK, RoomLooks.LEFT, RoomLooks.RIGHT]:
				for path: String in layout[key]:
					windows += 1 if RoomLooks.WINDOWS.has(path) else 0
		var glows := 0
		for found in view.find_children("*", "MeshInstance3D", false, false):
			glows += 1 if (found as MeshInstance3D).mesh is QuadMesh else 0
		assert_eq(glows, windows, "%s の窓（弓形の窓も）の外に、光る空の板" % room)
		backdrop.free()


## どの部屋も、物語のどこかの会話で使う。使う会話は、部屋の名前を look に書き、place と組で書く。
func test_every_room_is_used_by_a_story() -> void:
	var used := {}
	for campaign: String in DirAccess.get_directories_at(STORY_DIR):
		var dir := STORY_DIR.path_join(campaign)
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".txt"):
				continue
			for line: String in FileAccess.get_file_as_string(dir.path_join(file)).split("\n"):
				if line.begins_with("look = ") and RoomLooks.has(StringName(line.trim_prefix("look = "))):
					used[StringName(line.trim_prefix("look = "))] = true
	for room: StringName in RoomLooks.ROOMS:
		assert_true(used.has(room), "部屋 %s を使う会話がある" % room)


## 騎士領の話の屋内の場面は、外の景色でなく部屋で映す（INDOOR_SCENES。場面の見出しの下の look の行）。
func test_knight_indoor_scenes_use_rooms() -> void:
	for entry: Array in INDOOR_SCENES:
		var lines := FileAccess.get_file_as_string(STORY_DIR.path_join(entry[0])).split("\n")
		var at := lines.find(entry[1])
		assert_true(at >= 0, "%s に場面 %s" % [entry[0], entry[1]])
		var look := ""
		for i in range(at + 1, lines.size()):
			if not (lines[i].begins_with("place = ") or lines[i].begins_with("look = ") or lines[i].begins_with("music = ") or lines[i].begins_with("color = ")):
				break
			if lines[i].begins_with("look = "):
				look = lines[i].trim_prefix("look = ")
		assert_eq(StringName(look), entry[2], "%s の %s の背景" % [entry[0], entry[1]])
		assert_true(RoomLooks.has(entry[2]), "%s は部屋" % entry[2])


## 文書の「使える背景」の家の中の表に、どの部屋も載る。
func test_rooms_are_listed_in_the_story_doc() -> void:
	var doc := FileAccess.get_file_as_string("res://docs/story.md")
	for room: StringName in RoomLooks.ROOMS:
		assert_true(doc.contains("| `%s` |" % room), "docs/story.md の表に %s" % room)
