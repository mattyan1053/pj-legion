extends "res://tests/base_test.gd"
## 駒の見た目の組（game/unit_looks.gd と game/looks/）。

const UnitLooks := preload("res://game/unit_looks.gd")
const UnitIcons := preload("res://game/unit_icons.gd")
const UnitView := preload("res://game/unit_view.gd")
const Settings := preload("res://game/settings.gd")


## どの組も、どの種類の駒（将の別の姿も）にも体を作り、高さを返す。
func test_every_set_builds_every_kind() -> void:
	for name: StringName in UnitLooks.SETS:
		var looks := UnitLooks.of(name)
		for kind: UnitKind.Id in UnitKind.Id.values():
			var body := looks.build(kind, Color.RED, &"", Vector3.ZERO)
			assert_true(body != null and body.body_height > 0.3, "%s: %s の体" % [name, UnitKind.Id.keys()[kind]])
			body.free()
		for look: StringName in UnitLooks.KING_LOOKS:
			var body := looks.build(UnitKind.Id.KING, Color.RED, look, Vector3.ZERO)
			assert_true(body != null and body.body_height > 0.3, "%s: 将の姿 %s" % [name, look])
			body.free()


## 名前のある人物の形: 「人形」の組は、人物ごとに部品を付け替えた形を作る。
func test_people_have_their_own_shapes() -> void:
	for person: StringName in UnitLooks.PERSONS:
		var kind: UnitKind.Id = UnitLooks.PERSONS[person]
		for name: StringName in UnitLooks.SETS:
			var view := UnitView.new()
			Engine.get_main_loop().root.add_child(view)
			view.setup(kind, Color.RED, 10, 20, person, name)
			assert_true(view.height() > 0.3, "%s: %s の体" % [name, person])
			view.play_run()
			assert_true(view.play_attack() > 0.0, "%s: %s の攻撃" % [name, person])
			view.free()
	var kaykit := UnitLooks.of(&"kaykit")
	# ウル: 衣の魔法使いの頭を、禿げ頭にひげの頭に替え、帽子を脱ぐ。杖と本を持つ。
	var ul := kaykit.build(UnitKind.Id.PRIEST, Color.RED, &"ul", Vector3.ZERO)
	assert_eq(_shown_meshes(ul).filter(func(each: String) -> bool: return each.ends_with("_Head")), ["Barbarian_Head"])
	assert_true(not _shown_meshes(ul).has("Mage_Hat") and _shown_meshes(ul).has("2H_Staff") and _shown_meshes(ul).has("Spellbook"), "%s" % [_shown_meshes(ul)])
	ul.free()
	# セリス: 軽装（Rogue）に、騎士の両手剣を借りて持つ。
	var seris := kaykit.build(UnitKind.Id.SPELLBLADE, Color.RED, &"seris", Vector3.ZERO)
	assert_true(_shown_meshes(seris).has("2H_Sword") and _shown_meshes(seris).has("Rogue_Head") and not _shown_meshes(seris).has("2H_Crossbow"), "%s" % [_shown_meshes(seris)])
	seris.free()
	# 人物の形は、将の駒に付いても（将の印の人）その人の形。
	var yelda := kaykit.build(UnitKind.Id.KING, Color.RED, &"yelda", Vector3.ZERO)
	assert_true(_shown_meshes(yelda).has("Rogue_Head") and _shown_meshes(yelda).has("Badge_Shield"), "%s" % [_shown_meshes(yelda)])
	yelda.free()
	# 将の別の姿（骸骨の将）は、騎士にならない。
	var skeleton_king := kaykit.build(UnitKind.Id.KING, Color.RED, &"skeleton_mage", Vector3.ZERO)
	assert_true(not _shown_meshes(skeleton_king).has("Knight_Body"), "%s" % [_shown_meshes(skeleton_king)])
	skeleton_king.free()


## 見えている面の名前（親が隠れていれば見えない）。
func _shown_meshes(body: Node) -> Array:
	var names: Array = []
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var shown := true
		var node: Node = mesh
		while node != body:
			if node is Node3D and not (node as Node3D).visible:
				shown = false
			node = node.get_parent()
		if shown:
			names.append(String(mesh.name))
	return names


## どの組にも、写したアイコンが全部ある（無ければ tools/unit_icons.sh <godot> <組> で写す）。
func test_every_set_has_every_icon() -> void:
	for name: StringName in UnitLooks.SETS:
		var dir := UnitLooks.of(name).icon_dir
		for variant: Array in UnitIcons.variants(name):
			var file := UnitIcons.file_name(variant[0], variant[1], variant[2], variant[3])
			assert_true(ResourceLoader.exists("%s/%s" % [dir, file]), "%s: アイコンが無い: %s" % [name, file])


## 組を替えると、アイコンもその組の絵になる。知らない名前（前にあって外した組の名前も）は既定の組。
func test_use_switches_icons() -> void:
	for name: StringName in [&"no_such_set", &"tokens", &"quaternius", &"mini", &"kaykit2"]:
		UnitLooks.use(name)
		assert_eq(UnitLooks.active_name(), UnitLooks.DEFAULT)
	for name: StringName in UnitLooks.SETS:
		UnitLooks.use(name)
		var texture := UnitIcons.texture(UnitKind.Id.SNIPER, 0)
		assert_true(texture != null and texture.resource_path.begins_with(UnitLooks.of(name).icon_dir + "/"), "%s のアイコン" % name)
	UnitLooks.use(UnitLooks.DEFAULT)


## 駒の見た目は、組の体を子に持ち、将には冠のぶん高さを足す。
func test_view_uses_the_body_height() -> void:
	for name: StringName in UnitLooks.SETS:
		var view := UnitView.new()
		view.setup(UnitKind.Id.KING, Color.BLUE, 30, 30, &"", name)
		var body := UnitLooks.of(name).build(UnitKind.Id.KING, Color.BLUE, &"", Vector3.ZERO)
		assert_true(is_equal_approx(view.height(), body.body_height + 0.2), "%s: 将の高さ" % name)
		body.free()
		view.free()


## 大きい魔物（docs/big-monsters.md）は、体と高さを大きさの倍にし、占めるマスの真ん中に立つ。
func test_big_views_grow_and_stand_in_the_middle_of_their_cells() -> void:
	var small := UnitView.new()
	small.setup(UnitKind.Id.SKELETON_BRUTE, Color.RED, 64, 64)
	var big := UnitView.new()
	big.setup(UnitKind.Id.SKELETON_BRUTE, Color.RED, 128, 128, &"", &"", 3)
	assert_true(is_equal_approx(big.height(), small.height() * 3))
	assert_eq(big.spot(Vector2i(2, 4)), Vector3(3.5, 0.0, 5.5), "3x3 の真ん中のマス (3,5) の中心")
	assert_eq(small.spot(Vector2i(2, 4)), Vector3(2.5, 0.0, 4.5))
	assert_eq(UnitView.spot_of(Vector2i(0, 0), 2), Vector3(1.0, 0.0, 1.0), "2x2 は 4 マスの角の点")
	small.free()
	big.free()


## 大きい魔物の走りは、体の倍率ぶん遅く回す（1 マスを歩く秒数は同じなので、歩幅が広いぶん脚を遅く。地面の上を滑らない）。
func test_big_views_run_with_slower_strides() -> void:
	var speeds: Array[float] = []
	for size: int in [1, 2, 3]:
		var view := UnitView.new()
		Engine.get_main_loop().root.add_child(view)
		view.setup(UnitKind.Id.SKELETON_BRUTE, Color.RED, 64, 64, &"", &"", size)
		view.play_run()
		var player := view.find_child("AnimationPlayer", true, false) as AnimationPlayer
		assert_true(player != null and player.is_playing(), "骸骨重兵は走りの動きを持つ")
		speeds.append(player.get_playing_speed() if player != null else 0.0)
		view.play_idle()
		assert_true(is_equal_approx(player.get_playing_speed(), 1.0) if player != null else false, "立ち姿は大きさで変えない")
		view.free()
	assert_true(is_equal_approx(speeds[1], speeds[0] / 2.0) and is_equal_approx(speeds[2], speeds[0] / 3.0), "走りの速さ: %s" % [speeds])


## 組が 1 つのいまは、オプションに「兵の見た目」の行を出さない。前の版の設定（"unit_look" に外した組の番号）を読んでも落ちず、
## 盤の兵は既定の組（「人形」）のまま。
func test_old_unit_look_setting_is_ignored() -> void:
	if UnitLooks.SETS.size() == 1:
		assert_false(Settings.keys().has(&"unit_look"))
	for old: Variant in [0, 1, 2, 3, 4, 99, "mini"]:
		var settings := Settings.new()
		settings.from_dict({"unit_look": old, "piece_outline": true})
		assert_false(settings.to_dict().has("unit_look"))
		assert_eq(settings.value(Settings.PIECE_OUTLINE), true)
	assert_eq(UnitLooks.active_name(), UnitLooks.DEFAULT)


## どの組の体も、攻撃・被弾・倒れる・走る・身ぶりの動きを、エラー無く始められる（動きの無い組は代わりの動き）。
func test_every_body_can_move() -> void:
	for name: StringName in UnitLooks.SETS:
		for kind: UnitKind.Id in [UnitKind.Id.KING, UnitKind.Id.SNIPER, UnitKind.Id.MINION, UnitKind.Id.SKELETON_BRUTE]:
			var view := UnitView.new()
			Engine.get_main_loop().root.add_child(view)
			view.setup(kind, Color.RED, 10, 20, &"", name)
			view.play_run()
			view.play_idle()
			view.play_gesture()
			assert_true(view.play_attack() > 0.0, "%s: %s の攻撃の当たる時" % [name, UnitKind.Id.keys()[kind]])
			view.play_hit()
			view.set_acted(true)
			view.set_acted(false)
			view.free()
