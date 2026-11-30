extends "res://tests/base_test.gd"
## 地面と、盤の外の景色（game/board_view.gd、game/scenery.gd）。画面を出さずに確かめられる、置き方の決まり。

const BoardView := preload("res://game/board_view.gd")
const StageLook := preload("res://game/stage_look.gd")
const Scenery := preload("res://game/scenery.gd")
const OrbitCamera := preload("res://game/orbit_camera.gd")
const Maps := preload("res://tests/support/maps.gd")
const GameMaps := preload("res://game/maps.gd")

const SIZE := Vector2i(30, 30)
const TEAM_COLORS: Array[Color] = [Color.BLUE, Color.RED]


func test_scenery_keeps_clear_of_the_board() -> void:
	for stage: StringName in StageLook.THEMES:
		var items := Scenery.layout(SIZE, 1, _scenery(stage))
		assert_true(items.size() > 200, "景色が少なすぎる（見た目 %s: %d）" % [stage, items.size()])
		for item in items:
			var at: Vector3 = item.position
			var distance := Scenery.distance_outside(Vector2(at.x, at.z), Vector2(SIZE))
			assert_true(distance >= Scenery.CLEAR, "盤の端のそばに置いている: %s" % at)
			assert_true(distance <= Scenery.REACH, "霞の向こうに置いている: %s" % at)


func test_scenery_never_rises_into_the_view_of_the_board() -> void:
	# カメラがいちばん浅い角度で見下ろしても、盤の中を見る視線より低い。
	assert_true(Scenery.HEIGHT_PER_DISTANCE < tan(deg_to_rad(OrbitCamera.MIN_PITCH)), "高さの決まりが、カメラの角度より急")
	for stage: StringName in StageLook.THEMES:
		var scenery := _scenery(stage)
		for item in Scenery.layout(SIZE, 2, scenery):
			var limit: float = item.distance * Scenery.HEIGHT_PER_DISTANCE
			var prop: Dictionary = scenery[item.role][item.index]
			assert_true(float(prop.height) * float(item.scale) <= limit + 0.001, "高すぎる: %s" % item)


func test_scenery_is_the_same_for_the_same_seed() -> void:
	var scenery := _scenery(StageLook.GRASSLAND)
	assert_eq(Scenery.layout(SIZE, 5, scenery), Scenery.layout(SIZE, 5, scenery))
	assert_ne(Scenery.layout(SIZE, 5, scenery), Scenery.layout(SIZE, 6, scenery))


func test_scenery_stays_light() -> void:
	# 置く数が増えすぎると、描画が重くなる。
	for stage: StringName in StageLook.THEMES:
		for look_seed in 3:
			var count := Scenery.layout(SIZE, look_seed, _scenery(stage)).size()
			assert_true(count < 3000, "景色が多すぎる（見た目 %s、種 %d: %d）" % [stage, look_seed, count])


func test_each_theme_is_complete() -> void:
	# どのマップの見た目も、全部の項目を持つ（マップを足すときに、書き忘れが分かる）。
	for stage: StringName in StageLook.THEMES:
		var look := StageLook.of(stage)
		for key: StringName in StageLook.KEYS:
			assert_true(look.has(key), "見た目 %s の見た目に %s が無い" % [stage, key])
		for key: StringName in [StageLook.OBSTACLE_PROPS, StageLook.FOREST_PROPS]:
			var spec: Dictionary = look[key]
			assert_true(spec.style in [StageLook.SINGLE, StageLook.WALL, StageLook.CRAG], "見た目 %s の %s の置き方" % [stage, key])
			if spec.style == StageLook.CRAG:
				# 岩山は形をコードで作る。面の色だけ持つ。
				for color: String in ["low", "cliff", "top"]:
					assert_true(spec.get(color) is Color, "見た目 %s の %s の岩山の色 %s" % [stage, key, color])
				continue
			assert_true(spec.props.size() >= (3 if spec.style == StageLook.WALL else 1), "見た目 %s の %s の素材" % [stage, key])
			assert_true(spec.has("scale" if spec.style == StageLook.SINGLE else "height"), "見た目 %s の %s の大きさ" % [stage, key])
		var scenery: Dictionary = look[StageLook.SCENERY]
		for role: StringName in [StageLook.BIG, StageLook.SMALL, StageLook.SCATTER, StageLook.TINT]:
			assert_true(scenery.has(role), "見た目 %s の景色に %s が無い" % [stage, role])


func test_prop_heights_match_the_assets() -> void:
	# 素材の定義に書いた高さは、素材の形の高さと合う（景色の高さの決まりは、これで守る）。
	for prop in _all_props():
		var top := StageLook.mesh_of(prop).get_aabb().end.y
		assert_true(absf(top - float(prop.height)) < 0.03, "%s の高さ: 定義 %.2f、形 %.2f" % [prop.get("scene", "結晶"), prop.height, top])


func test_each_stage_tells_the_kinds_of_cells_apart() -> void:
	# 平地・森・障害物の地面の色は、どのマップでも、はっきり違う（置物に加えて、地面でも見分けられる）。
	for stage: StringName in StageLook.THEMES:
		var look := StageLook.of(stage)
		var colors: Array[Color] = [look[StageLook.NORMAL], look[StageLook.FOREST], look[StageLook.OBSTACLE]]
		for i in colors.size():
			for j in range(i + 1, colors.size()):
				var a := colors[i]
				var b := colors[j]
				var apart := Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()
				assert_true(apart > 0.15, "見た目 %s の地面の色 %d と %d が近い（%.2f）" % [stage, i, j, apart])


func test_terrain_image_follows_the_board() -> void:
	var board := Maps.board([
		".#.",
		"F*.",
	])
	var image := BoardView.terrain_image(board, TEAM_COLORS)
	var pad := BoardView.MAP_PAD * BoardView.MAP_SCALE
	assert_eq(image.get_size(), (board.size + Vector2i.ONE * 2 * BoardView.MAP_PAD) * BoardView.MAP_SCALE)
	for y in board.size.y:
		for x in board.size.x:
			var cell := Vector2i(x, y)
			var pixel := Vector2i(pad, pad) + cell * BoardView.MAP_SCALE + Vector2i.ONE * (BoardView.MAP_SCALE / 2)
			var expected := BoardView.ground_color(board, cell, TEAM_COLORS)
			assert_true(image.get_pixelv(pixel).is_equal_approx(_as_stored(expected)), "マス %s の色が違う" % cell)
	# 盤の外は、平地の色で続く。
	assert_true(image.get_pixel(0, 0).is_equal_approx(_as_stored(StageLook.of(StageLook.DEFAULT)[StageLook.NORMAL])))


func test_each_stage_has_its_own_ground() -> void:
	# どのマップも、平地の色と霞の色がほかのマップと違う（一目で見分けられる）。
	var board := Maps.board([".F#*"])
	var normals := {}
	var hazes := {}
	for stage: StringName in StageLook.THEMES:
		var look := StageLook.of(stage)
		normals[look[StageLook.NORMAL]] = true
		hazes[look[StageLook.HAZE]] = true
		var image := BoardView.terrain_image(board, TEAM_COLORS, look)
		assert_true(image.get_pixel(0, 0).is_equal_approx(_as_stored(look[StageLook.NORMAL])), "見た目 %s の盤の外の色" % stage)
	assert_eq(normals.size(), StageLook.THEMES.size(), "平地の色が同じ見た目がある")
	assert_eq(hazes.size(), StageLook.THEMES.size(), "霞の色が同じ見た目がある")


func test_looks_are_named_and_every_versus_stage_has_one() -> void:
	# 見た目は名前で引く。対戦モードの生成のマップは、どれも自分の見た目を持つ（OF_STAGE）。
	for stage: BoardGenerator.Stage in BoardGenerator.Stage.values():
		assert_true(StageLook.THEMES.has(StageLook.name_of_stage(stage)), "マップ %d の見た目が無い" % stage)
	assert_eq(StageLook.OF_STAGE.size(), BoardGenerator.Stage.size())
	assert_eq(StageLook.name_of_stage(-1), StageLook.DEFAULT, "知らないマップは既定の見た目")
	assert_eq(StageLook.of(&"no_such_look"), StageLook.of(StageLook.DEFAULT), "知らない名前は既定の見た目")


func _scenery(stage: StringName) -> Dictionary:
	return StageLook.of(stage)[StageLook.SCENERY]


## どのマップの見た目にも出てくる素材の全部。
func _all_props() -> Array[Dictionary]:
	var props: Array[Dictionary] = []
	for stage: StringName in StageLook.THEMES:
		var look := StageLook.of(stage)
		for key: StringName in [StageLook.OBSTACLE_PROPS, StageLook.FOREST_PROPS]:
			props.append_array(look[key].props)
			if look[key].has("few"):
				props.append_array(look[key].few.props)
		var scenery: Dictionary = look[StageLook.SCENERY]
		for role: StringName in [StageLook.BIG, StageLook.SMALL, StageLook.SCATTER]:
			props.append_array(scenery[role])
	return props


## 8 ビットに丸めた色。
func _as_stored(color: Color) -> Color:
	return Color8(color.r8, color.g8, color.b8)


func test_small_share_thins_out_the_small_scenery() -> void:
	# 小さいものを置く割合（SMALL_SHARE）を下げると、小さいものが減る。大きいものと散らばるものは、そのまま。
	var full := {StageLook.BIG: [StageLook.MOUNTAIN_A], StageLook.SMALL: [StageLook.TREES_A], StageLook.SCATTER: [], StageLook.TINT: Color.WHITE}
	var thin := full.duplicate()
	thin[StageLook.SMALL_SHARE] = 0.3
	var count := func(items: Array[Dictionary], role: StringName) -> int:
		return items.filter(func(item: Dictionary) -> bool: return item.role == role).size()
	var all := Scenery.layout(SIZE, 1, full)
	var fewer := Scenery.layout(SIZE, 1, thin)
	assert_true(count.call(fewer, StageLook.SMALL) < count.call(all, StageLook.SMALL) * 0.5, "小さいものが減らない")
	assert_eq(count.call(fewer, StageLook.BIG), count.call(all, StageLook.BIG))


func test_big_spread_adds_big_scenery() -> void:
	# 大きいものの尾根を太らせる（BIG_SPREAD）と、大きいものが増える（谷の両側の山並み）。
	var plain := {StageLook.BIG: [StageLook.MOUNTAIN_A], StageLook.SMALL: [], StageLook.SCATTER: [], StageLook.TINT: Color.WHITE}
	var spread := plain.duplicate()
	spread[StageLook.BIG_SPREAD] = 0.3
	assert_true(Scenery.layout(SIZE, 1, spread).size() > Scenery.layout(SIZE, 1, plain).size() * 1.5, "大きいものが増えない")


func test_mist_brings_the_haze_nearer_but_not_onto_the_board() -> void:
	# 霞の濃い見た目（MIST）でも、霞は、いちばん引いたカメラから盤の真ん中までの距離より先から始まる。
	assert_true(StageLook.MIST_BEGIN < StageLook.FOG_BEGIN and StageLook.MIST_END < StageLook.FOG_END)
	assert_true(StageLook.MIST_BEGIN > OrbitCamera.MAX_DISTANCE, "霞が、引いたカメラと盤の真ん中の間から始まる")


func test_night_camps_light_only_a_few_fires() -> void:
	# 夜の駐屯地・野営の焚き火は、盤の数か所だけ（1 マスに 1 つずつだと「燃える村」に見える）。
	# マスに混ぜる素材と盤の外の景色には焚き火を入れず、焚き火は few のマスにだけ置く。
	for look_name: StringName in [StageLook.GARRISON_NIGHT, StageLook.CAMP_NIGHT]:
		var look := StageLook.of(look_name)
		var spec: Dictionary = look[StageLook.OBSTACLE_PROPS]
		var scenery: Dictionary = look[StageLook.SCENERY]
		var mixed: Array = spec.props.duplicate()
		for role: StringName in [StageLook.BIG, StageLook.SMALL, StageLook.SCATTER]:
			mixed.append_array(scenery[role])
		for prop: Dictionary in mixed:
			assert_false(prop.has("fire"), "見た目 %s のマスと景色に焚き火が混ざる" % look_name)
		assert_true(int(spec.few.count) in [1, 2], "見た目 %s の焚き火の数" % look_name)
		for place: String in ["boulder_pass", "ridge_path"]:
			var board: Board = (GameMaps.find(place).map as HandMap).make_board()
			var few := BoardView.few_cells(board, spec)
			assert_eq(few.size(), int(spec.few.count), "見た目 %s・%s の焚き火の数" % [look_name, place])


func test_few_cells_are_near_the_middle_and_apart() -> void:
	var board := Maps.board([
		"#.....#",
		"..#.#..",
		"#.....#",
	])
	var spec := {"style": StageLook.SINGLE, "props": [StageLook.TENT_ON_CELL], "scale": 0.5, "tint": Color.WHITE,
		"few": {"props": [StageLook.CAMPFIRE_ON_CELL], "count": 2, "apart": 3}}
	var few := BoardView.few_cells(board, spec)
	# 真ん中に近い (2, 1) と (4, 1) は 2 歩しか離れないので、2 つ目は離れた隅になる。
	assert_eq(few.size(), 2)
	assert_true(few.has(Vector2i(2, 1)), "真ん中に近いマスから選ぶ")
	assert_false(few.has(Vector2i(4, 1)), "近すぎるマスは選ばない")
	assert_eq(few[Vector2i(2, 1)].props, [StageLook.CAMPFIRE_ON_CELL])
	assert_false(few[Vector2i(2, 1)].has("few"))
	assert_true(BoardView.few_cells(board, {"style": StageLook.SINGLE, "props": []}).is_empty(), "few が無ければ置かない")


func test_night_keeps_the_place_and_darkens_only_the_light() -> void:
	# 夜（look = night）は、元の見た目のマスに置くもの・景色の素材をそのまま使い、空と光と色だけ夜にする（古戦場の墓は墓のまま）。
	for stage: StringName in StageLook.THEMES:
		var night_name := StageLook.night_of(stage)
		assert_true(StageLook.has(night_name) and StageLook.base_of_night(night_name) == stage, "見た目 %s の夜の名前" % stage)
		var look := StageLook.of(stage)
		var night := StageLook.of(night_name)
		for key: StringName in StageLook.KEYS:
			assert_true(night.has(key), "見た目 %s の夜に %s が無い" % [stage, key])
		for key: StringName in [StageLook.OBSTACLE_PROPS, StageLook.FOREST_PROPS]:
			assert_eq(night[key].style, look[key].style, "見た目 %s の夜の %s の置き方" % [stage, key])
			assert_eq(night[key].props, look[key].props, "見た目 %s の夜の %s の素材" % [stage, key])
		for role: StringName in [StageLook.BIG, StageLook.SMALL, StageLook.SCATTER]:
			assert_eq(night[StageLook.SCENERY][role], look[StageLook.SCENERY][role], "見た目 %s の夜の景色 %s" % [stage, role])
		assert_eq(night[StageLook.SKY], StageLook.NIGHT_LIGHT[StageLook.SKY], "見た目 %s の夜の空" % stage)
		assert_true((night[StageLook.NORMAL] as Color).get_luminance() < (look[StageLook.NORMAL] as Color).get_luminance(), "見た目 %s の夜の地面が暗くない" % stage)
		# 夜でも、平地・森・障害物の地面の明るさの順は変わらない。
		var order := func(colors: Dictionary) -> Array:
			var keys: Array = [StageLook.NORMAL, StageLook.FOREST, StageLook.OBSTACLE]
			keys.sort_custom(func(a: StringName, b: StringName) -> bool: return (colors[a] as Color).get_luminance() < (colors[b] as Color).get_luminance())
			return keys
		assert_eq(order.call(night), order.call(look), "見た目 %s の夜で、地面の明るさの順が変わる" % stage)
	assert_eq(StageLook.of(&"no_such/night"), StageLook.of(StageLook.DEFAULT), "知らない見た目の夜は、既定の見た目")
	assert_false(StageLook.has(&"no_such/night"))
	# 元の見た目は、夜を作っても変わらない。
	assert_eq(StageLook.of(StageLook.BARROW)[StageLook.SKY], StageLook.THEMES[StageLook.BARROW][StageLook.SKY])
