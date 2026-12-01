extends RefCounted
## 札の効果が盤の兵に掛かったときの、短い形（docs/hand-cards.md の「使うと何が見えるか」）。素材は使わず、コードで作る形と色と動きだけ。
## 演出の土台（battle_effects.gd の BattleEffects。盤の上の効果の節）に形を足して、出したら待たずに返す。出したものは、消えたら自分で取り除く。
## - 糸と針（絡み）: 頭の上から針が足元へ刺さり、糸の輪が足元へ締まる。
## - 時計の針（クールダウン）: 頭の上に文字盤が出て、針が回る。戻す（瞑想・魔力解放）は逆回りで、終わりに光が弾ける。
##   進める（制圧射撃）は順回りで、終わりに鎖の輪が文字盤を締める。

const BattleEffects := preload("res://game/battle_effects.gd")

## 形の色: 糸（淡い藤色）、時計の文字盤と針（戻す: 明るい水色、進める: くすんだ赤紫）、鎖（鉄の色）。
const COLOR_THREAD := Color("e2d2ff")
const COLOR_CLOCK_BACK := Color("8fe8ff")
const COLOR_CLOCK_ON := Color("d0577e")
const COLOR_CHAIN := Color("9aa0aa")
## 頭の上の文字盤の高さ（足元から）と、形ごとの秒数。
const CLOCK_HEIGHT := 1.45
const NEEDLE_TIME := 0.22
const CLOCK_TIME := 0.42


## 糸と針: at（兵の足元）に、頭の上から針が刺さり、糸の輪が締まる。
static func snare(fx: BattleEffects, at: Vector3) -> void:
	var needle_material: StandardMaterial3D = fx._material(COLOR_THREAD.lightened(0.4))
	var needle: MeshInstance3D = fx._add(fx._bolt(), needle_material, at + Vector3(0.0, 2.0, 0.0))
	needle.rotation.x = PI / 2.0  # 縦に長い
	needle.scale = Vector3(0.6, 0.6, 0.9)
	var tween := fx.create_tween()
	tween.tween_property(needle, "position:y", at.y + 0.35, NEEDLE_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void: _cinch(fx, at))
	tween.tween_interval(0.12)
	tween.tween_property(needle_material, "albedo_color:a", 0.0, 0.18)
	tween.tween_callback(needle.queue_free)


## 糸の輪が、広いところから足元へ締まる（縫い目の刻みつき）。
static func _cinch(fx: BattleEffects, at: Vector3) -> void:
	var material: StandardMaterial3D = fx._material(COLOR_THREAD)
	var ring: MeshInstance3D = fx._add(fx._ring_shape(), material, at + Vector3(0.0, 0.12, 0.0))
	ring.scale = Vector3(2.2, 1.0, 2.2)
	for i in 6:
		var tick: MeshInstance3D = fx._add(fx._bolt(), material, Vector3.ZERO, ring)
		var angle := TAU * i / 6.0
		tick.position = Vector3(cos(angle), 0.0, sin(angle)) * 0.44
		tick.rotation = Vector3(0.0, -angle, 0.0)
		tick.scale = Vector3(1.0, 1.0, 0.22)
	var tween := fx.create_tween()
	tween.tween_property(ring, "scale", Vector3(0.95, 1.0, 0.95), 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_interval(0.18)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.2)
	tween.tween_callback(ring.queue_free)


## 時計の針: at（兵の足元）の頭の上に文字盤が出て、針が回る。back なら逆回り（クールダウンが 0 に戻る）で、終わりに光が弾ける。
## そうでなければ順回り（クールダウンが進む）で、終わりに鎖の輪が文字盤を締める。
static func clock(fx: BattleEffects, at: Vector3, back: bool) -> void:
	var color := COLOR_CLOCK_BACK if back else COLOR_CLOCK_ON
	var face := Node3D.new()
	face.position = at + Vector3(0.0, CLOCK_HEIGHT, 0.0)
	fx.add_child(face)
	var camera := fx.get_viewport().get_camera_3d()
	if camera != null:
		face.look_at(camera.global_position, Vector3.UP)  # 文字盤をカメラへ向ける（-Z がカメラ）
	var dial_material: StandardMaterial3D = fx._material(Color(color, 0.85))
	var dial: MeshInstance3D = fx._add(fx._ring_shape(), dial_material, Vector3.ZERO, face)
	dial.rotation.x = PI / 2.0
	dial.scale = Vector3.ONE * 0.75
	for i in 4:  # 12・3・6・9 の刻み
		var tick: MeshInstance3D = fx._add(fx._bolt(), dial_material, Vector3.ZERO, face)
		var angle := TAU * i / 4.0
		tick.position = Vector3(sin(angle), cos(angle), 0.0) * 0.3
		tick.rotation.x = PI / 2.0
		tick.rotation.y = 0.0
		tick.rotation.z = -angle
		tick.scale = Vector3(0.7, 0.7, 0.12)
	var hand_pivot := Node3D.new()
	face.add_child(hand_pivot)
	var hand_material: StandardMaterial3D = fx._material(color.lightened(0.45))
	var hand: MeshInstance3D = fx._add(fx._bolt(), hand_material, Vector3(0.0, 0.14, 0.0), hand_pivot)
	hand.rotation.x = PI / 2.0
	hand.scale = Vector3(0.8, 0.8, 0.32)
	face.scale = Vector3.ONE * 0.3
	var tween := fx.create_tween()
	tween.tween_property(face, "scale", Vector3.ONE, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(hand_pivot, "rotation:z", (TAU if back else -TAU) * 1.5, CLOCK_TIME).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	if back:
		tween.tween_callback(func() -> void: fx._burst(face.global_position, COLOR_CLOCK_BACK.lightened(0.3), 1.2, 0.22))
	else:
		tween.tween_callback(func() -> void: _chain(fx, face))
	tween.tween_interval(0.1)
	tween.tween_property(dial_material, "albedo_color:a", 0.0, 0.16)
	tween.parallel().tween_property(hand_material, "albedo_color:a", 0.0, 0.16)
	tween.tween_callback(face.queue_free)


## 鎖の輪: 文字盤 face のまわりに、鉄の色の輪が交互の向きで並んで締まる。
static func _chain(fx: BattleEffects, face: Node3D) -> void:
	var material: StandardMaterial3D = fx._material(COLOR_CHAIN)
	var links := Node3D.new()
	face.add_child(links)
	for i in 8:
		var angle := TAU * i / 8.0
		var link: MeshInstance3D = fx._add(fx._ring_shape(), material, Vector3(sin(angle), cos(angle), 0.0) * 0.5, links)
		link.rotation = Vector3(PI / 2.0 if i % 2 == 0 else 0.0, 0.0, -angle)
		link.scale = Vector3(0.22, 0.6, 0.34)
	links.scale = Vector3.ONE * 1.5
	var tween := fx.create_tween()
	tween.tween_property(links, "scale", Vector3.ONE * 0.95, 0.12).set_ease(Tween.EASE_IN)
