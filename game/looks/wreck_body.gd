extends RefCounted
## 残骸（倒れた機械の兵が盤に残すもの。docs/machines.md）の形。
##
## 素材: Quaternius の Turret Pack の Base（歯車の形の低い台。assets/quaternius/turrets/Base.fbx）を平たくして床に置き、
## その上に Quaternius の Robot（assets/quaternius/robot/Robot.fbx）を、倒れる動きの最後の姿（頭と手足がばらばらに落ちた形）で止めて寝かせる。
## 色は暗い真鍮（倒れた兵より沈めて、立っている兵と見分ける）。継ぎ目（Grey）だけ持ち主の陣営の色を暗くして残す。
## 大きさはマス 1 つに収まる（差し渡しおよそ 0.9、高さ 0.3 ほど）。

const ROBOT := "res://assets/quaternius/robot/Robot.fbx"
const BASE := "res://assets/quaternius/turrets/Base.fbx"
const DEATH := &"RobotArmature|Robot_Death"
## 倒れた姿の素材の大きさ（足から頭まで 4.6 の人形が、倒れて広がった範囲の中心。素材の単位）。
const ROBOT_SCALE := 0.13
const ROBOT_CENTER := Vector3(0.0, 0.0, -2.6)
## 歯車の台（素材は差し渡し 1.38、高さ 0.57）を、差し渡し 0.76・高さ 0.08 ほどに。
const BASE_SCALE := Vector3(0.55, 0.14, 0.55)
## 暗い真鍮。
const BRASS := Color("5e4520")
const GEAR := Color("4a3a22")


## 残骸の形。team_color は持ち主の色。
static func build(team_color: Color) -> Node3D:
	var root := Node3D.new()
	var base: Node3D = (load(BASE) as PackedScene).instantiate()
	base.scale = BASE_SCALE
	root.add_child(base)
	_paint(base, {}, GEAR, team_color)
	var robot: Node3D = (load(ROBOT) as PackedScene).instantiate()
	robot.scale = Vector3.ONE * ROBOT_SCALE
	robot.position = -ROBOT_CENTER * ROBOT_SCALE + Vector3(0.0, 0.07, 0.0)
	robot.rotation_degrees.y = 35.0
	root.add_child(robot)
	_paint(robot, {"Grey": team_color.darkened(0.45), "Black": Color("1c1a18")}, BRASS, team_color)
	var player := robot.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player != null and player.has_animation(DEATH):
		player.play(DEATH)
		player.seek(player.get_animation(DEATH).length, true)
		player.pause()
	for mesh: Node in root.find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


## 面ごとに色を塗る（素材のマテリアルの名前 -> 色。無い面は fallback）。
static func _paint(model: Node, colors: Dictionary, fallback: Color, _team: Color) -> void:
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		for i in mesh.mesh.get_surface_count():
			var original := mesh.mesh.surface_get_material(i)
			var name := original.resource_name if original != null else ""
			var material := StandardMaterial3D.new()
			material.albedo_color = colors.get(name, fallback)
			material.metallic = 0.4
			material.roughness = 0.7
			mesh.set_surface_override_material(i, material)
