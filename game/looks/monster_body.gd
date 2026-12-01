extends RefCounted
## 骸骨でない魔物（大蝙蝠・ほつれ・糸針・糸蜘蛛・糸喰い・殻蟹・糸茸・夜の竜・夜の狼・夜の小魔・機械の兵）と骸骨旗手の体。どの見た目の組でも同じ形（組が形を持たなければ、look_set.gd がこれを使う）。
##
## - 大蝙蝠: Quaternius の Animated Monster Pack の Bat（assets/quaternius/monsters/Bat.fbx。CC0）。宙に浮かせる。腹を陣営の色に塗る
## - ほつれ: 同じパックの Slime（Slime.fbx）。体を糸の青白い色に塗り、目を陣営の色にする
## - 糸針: 素材を使わず、コードで組む結晶の針の束（crystal_mesh.gd）。根元の輪が陣営の色
## - 糸蜘蛛: CDmir の Alien Bug Animated（assets/cdmir/alien-bug/alien-bug.glb。CC0）。胴の茶色を陣営の色に塗り替え、脚に糸の青白い色を掛ける
## - 糸喰い: Quaternius の Animated Monster Pack の Dragon（Dragon.fbx）。腹を糸の色に光らせ、翼を陣営の色に塗る。宙に浮かせる
## - 殻蟹: Quaternius の Cute Animated Monsters の Crab（assets/quaternius/cute/Crab.fbx。CC0）。殻の赤を陣営の色に塗り替える
## - 糸茸: 同じパックの Mushroom（Mushroom.fbx）。笠の茶色を陣営の色に塗り替える。素材の動きは立つだけ（ほかは unit_body.gd の代わりの動き）
## 絵が 1 枚で面を分けられない素材は、絵の決まった色合いの所を陣営の色に塗り替える（"recolor"。team_recolor.gdshader）。
## - 骸骨旗手: Quaternius の骸骨（quaternius_skeleton.gd）に、陣営の色の旗を持たせたもの
## - 夜の竜（変身した夜の民の長。docs/shifters.md）: 糸喰いと同じ Dragon を、腹を熾火の色、翼を陣営の色に塗る。糸喰いより大きい（仮の姿）
## - 夜の狼（変身した夜の民の兵）: Quaternius の Animal Pack の Wolf（assets/quaternius/animals/Wolf.fbx。CC0）。毛を、陣営の色を夜に沈めた色に塗る。
##   素材の動きは立つ・歩くだけ（噛む・倒れるは unit_body.gd の代わりの動き）
## - 夜の小魔（変身した夜の民の兵）: Cute Animated Monsters の Demon（Demon.fbx）。体の赤を陣営の色に塗り替え、ほかの所を夜の紫に沈める
## - 機械の兵（歯車兵・杭打ち・巻き手。docs/machines.md）: Quaternius の Robot（assets/quaternius/robot/Robot.fbx。CC0）。本体を真鍮の色に、
##   継ぎ目（Grey）を陣営の色に塗る。兵種は大きさと真鍮の色合いで分ける（仮の姿）
## - 歯車砲（据え付けの砲。docs/machines.md）: Quaternius の Turret Pack の GearCannon_1（assets/quaternius/turrets/。CC0）。暗い面を真鍮、明るい面を陣営の色に。
##   動きは無い（unit_body.gd の代わりの動き）
## 動きは素材の 4〜5 つ（立つ・走る・殴る・倒れる。大蝙蝠は被弾も）。糸針は unit_body.gd の代わりの動き。

const UnitBody := preload("res://game/unit_body.gd")
const ModelBody := preload("res://game/looks/model_body.gd")
const Skeleton := preload("res://game/looks/quaternius_skeleton.gd")
const CrystalMesh := preload("res://game/crystal_mesh.gd")
const Palette := preload("res://game/ui_palette.gd")

const DIR := "res://assets/quaternius/monsters/"
const CUTE := "res://assets/quaternius/cute/"
const RECOLOR := preload("res://game/looks/team_recolor.gdshader")
## 糸（結晶）の青白い色。ほつれの体と、糸針の針。
const THREAD := Palette.MONSTER_GLOW
## 夜の竜の腹（熾火の色）。
const EMBER := Color("b0432a")
## 機械の兵の真鍮（歯車兵）、焼けた真鍮（杭打ち）、明るい真鍮（巻き手）。
const BRASS := Color("9a7330")
const BRONZE := Color("7a5228")
const BRASS_LIGHT := Color("b8964a")
## 夜の狼の毛（陣営の色を夜に沈めた色。NIGHT_FUR の割合で夜の色に寄せる）と、夜の小魔の体の陣営の色でない所に掛ける色（夜の紫）。
const NIGHT := Color("161320")
const NIGHT_FUR := 0.78
const NIGHT_TINT := Color(0.72, 0.66, 0.9)
const ROBOT := "res://assets/quaternius/robot/Robot.fbx"
const ROBOT_MOVES := {
	&"idle": &"RobotArmature|Robot_Idle", &"run": &"RobotArmature|Robot_Walking", &"attack": &"RobotArmature|Robot_Punch",
	&"gesture": &"RobotArmature|Robot_Yes", &"death": &"RobotArmature|Robot_Death",
}

## 素材ごとの形。"file" は DIR の FBX の名前（"path" があれば、そのファイル）。"raw" は素材の足から頭の上までの高さ（素材は cm で入っていて、骨の親が 100 倍）、"size" は駒の背に対する大きさ、
## "lift" は浮かせる高さ（駒の背に対する割合）、"turn" は前を向かせる回し方（度）、"paint" は塗り替える面（素材のマテリアルの名前 -> "team" か色）。
## "recolor" は絵の色合いで塗り替えるもの（"texture" は絵のファイル。無ければ素材の絵。"hue"・"width" は陣営の色にする色合い（0〜1）とその幅、
## "value" はその所の絵のふつうの明るさ、"tint" はほかの所に掛ける色、"glow" は自分で光る強さ（陰で沈む所を持ち上げる。無ければ 0））。"recolor" があれば "paint" は見ない。
const MODELS := {
	UnitKind.Id.BAT: {
		"file": "Bat", "raw": 4.3, "size": 0.65, "lift": 0.3,
		"moves": {
			&"idle": &"BatArmature|Bat_Flying", &"run": &"BatArmature|Bat_Flying", &"attack": &"BatArmature|Bat_Attack",
			&"hit": &"BatArmature|Bat_Hit", &"death": &"BatArmature|Bat_Death",
		},
		"paint": {"Belly": "team"},
	},
	UnitKind.Id.FRAY: {
		"file": "Slime", "raw": 3.06, "size": 0.5, "lift": 0.0, "turn": -90.0,
		"moves": {
			&"idle": &"Armature|Slime_Idle", &"run": &"Armature|Slime_Walk", &"attack": &"Armature|Slime_Attack",
			&"death": &"Armature|Slime_Death",
		},
		"paint": {"Body": THREAD, "Eyes": "team"},
	},
	UnitKind.Id.SPIDER: {
		"path": "res://assets/cdmir/alien-bug/alien-bug.glb", "raw": 0.57, "size": 0.44, "lift": 0.0,
		"moves": {&"idle": &"Idle", &"run": &"Run", &"attack": &"Attack_000"},
		"recolor": {"hue": 0.085, "width": 0.07, "value": 0.44, "tint": THREAD},
	},
	UnitKind.Id.EATER: {
		"file": "Dragon", "raw": 4.8, "size": 0.9, "lift": 0.0,
		"moves": {
			&"idle": &"DragonArmature|Dragon_Flying", &"run": &"DragonArmature|Dragon_Flying",
			&"attack": &"DragonArmature|Dragon_Attack", &"hit": &"DragonArmature|Dragon_Hit", &"death": &"DragonArmature|Dragon_Death",
		},
		"paint": {"Belly": THREAD, "Wings": "team"},
	},
	UnitKind.Id.DRAGON: {
		"file": "Dragon", "raw": 4.8, "size": 1.05, "lift": 0.0,
		"moves": {
			&"idle": &"DragonArmature|Dragon_Flying", &"run": &"DragonArmature|Dragon_Flying",
			&"attack": &"DragonArmature|Dragon_Attack2", &"hit": &"DragonArmature|Dragon_Hit", &"death": &"DragonArmature|Dragon_Death",
		},
		"paint": {"Belly": EMBER, "Wings": "team"},
	},
	UnitKind.Id.CRAB: {
		"path": CUTE + "Crab.fbx", "raw": 1.42, "size": 0.45, "lift": 0.0,
		"moves": {
			&"idle": &"MonsterArmature|Idle", &"run": &"MonsterArmature|Walk", &"attack": &"MonsterArmature|Bite_Front",
			&"hit": &"MonsterArmature|HitRecieve", &"death": &"MonsterArmature|Death",
		},
		"recolor": {"texture": CUTE + "Crab_Texture.png", "hue": 0.0, "width": 0.07, "value": 0.27, "tint": Color.WHITE},
	},
	UnitKind.Id.SHROOM: {
		"path": CUTE + "Mushroom.fbx", "raw": 3.3, "size": 0.7, "lift": 0.0,
		"moves": {&"idle": &"MonsterArmature|Idle"},
		"recolor": {"texture": CUTE + "Mushroom_Texture.png", "hue": 0.05, "width": 0.045, "value": 0.31, "tint": Color(1.5, 1.45, 1.3), "glow": 0.35},
	},
	UnitKind.Id.COG: {"path": ROBOT, "raw": 4.6, "size": 0.85, "lift": 0.0, "moves": ROBOT_MOVES, "paint": {"Main": BRASS, "Grey": "team"}},
	UnitKind.Id.PILE: {"path": ROBOT, "raw": 4.6, "size": 0.75, "lift": 0.0, "moves": ROBOT_MOVES, "paint": {"Main": BRONZE, "Grey": "team"}},
	UnitKind.Id.WOLF: {
		"path": "res://assets/quaternius/animals/Wolf.fbx", "raw": 4.5, "size": 0.45, "lift": 0.0,
		"moves": {&"idle": &"WolfArmature|Idle", &"run": &"WolfArmature|Walking"},
		"paint": {"Wolf": "night"},
	},
	UnitKind.Id.DEMON: {
		"path": CUTE + "Demon.fbx", "raw": 1.47, "size": 0.55, "lift": 0.0,
		"moves": {
			&"idle": &"MonsterArmature|Idle", &"run": &"MonsterArmature|Walk", &"attack": &"MonsterArmature|Bite_Front",
			&"hit": &"MonsterArmature|HitRecieve", &"death": &"MonsterArmature|Death",
		},
		"recolor": {"texture": CUTE + "Demon_Texture.png", "hue": 0.0, "width": 0.06, "value": 0.45, "tint": NIGHT_TINT},
	},
	UnitKind.Id.GEAR_GUN: {
		"path": "res://assets/quaternius/turrets/GearCannon_1.fbx", "raw": 1.5, "size": 0.6, "lift": 0.0, "turn": 180.0,
		"moves": {}, "paint": {"Light": "team", "Dark": BRASS},
	},
	UnitKind.Id.WINDER: {"path": ROBOT, "raw": 4.6, "size": 0.7, "lift": 0.0, "moves": ROBOT_MOVES, "paint": {"Main": BRASS_LIGHT, "Grey": "team"}},
}

## 塗り替えたマテリアルの使い回し（"面:色:暗さ" -> Material）。
static var _materials := {}


static func has_shape(kind: UnitKind.Id) -> bool:
	return MODELS.has(kind) or kind == UnitKind.Id.NEEDLE or kind == UnitKind.Id.SKELETON_BANNER


## kind の体。height は、その組の人の駒の背（倍率 1 の駒の高さ）。
static func build(kind: UnitKind.Id, team_color: Color, height: float) -> UnitBody:
	if kind == UnitKind.Id.SKELETON_BANNER:
		return Skeleton.build(Skeleton.KINDS[kind], team_color, height)
	if kind == UnitKind.Id.NEEDLE:
		return _needle(team_color, height)
	return _model(MODELS[kind], team_color, height)


static func _model(shape: Dictionary, team_color: Color, height: float) -> UnitBody:
	var path: String = shape["path"] if shape.has("path") else DIR + "%s.fbx" % shape["file"]
	var model: Node3D = (load(path) as PackedScene).instantiate()
	var size: float = shape["size"]
	model.scale = Vector3.ONE * height * size / float(shape["raw"])
	model.position.y = height * float(shape["lift"])
	model.rotation_degrees.y = shape.get("turn", 0.0)
	var body := ModelBody.new()
	body.body_height = height * (size + float(shape["lift"]))
	body.set_model(model, shape["moves"], Callable())
	if shape.has("recolor"):
		var recolor: Dictionary = shape["recolor"]
		body.set_surface_materials(func(mesh: MeshInstance3D, shade: float) -> void: _recolor(mesh, recolor, team_color, shade))
		return body
	var paint: Dictionary = shape["paint"]
	body.set_surface_materials(func(mesh: MeshInstance3D, shade: float) -> void: _paint(mesh, paint, team_color, shade))
	return body


## 面ごとに、絵の決まった色合いの所を陣営の色に塗り替えたマテリアル（team_recolor.gdshader）を、暗さ shade で当てる。
static func _recolor(mesh: MeshInstance3D, recolor: Dictionary, team_color: Color, shade: float) -> void:
	for i in mesh.mesh.get_surface_count():
		var original := mesh.mesh.surface_get_material(i) as StandardMaterial3D
		var texture: Texture2D = load(recolor["texture"]) if recolor.has("texture") else (original.albedo_texture if original != null else null)
		var key := "recolor:%s:%s:%s:%s" % [texture.resource_path if texture != null else "", recolor["hue"], team_color.to_html(), shade]
		if not _materials.has(key):
			var material := ShaderMaterial.new()
			material.shader = RECOLOR
			material.set_shader_parameter(&"body_texture", texture)
			material.set_shader_parameter(&"team_color", team_color)
			material.set_shader_parameter(&"tint", recolor["tint"])
			material.set_shader_parameter(&"shade", shade)
			material.set_shader_parameter(&"hue_center", recolor["hue"])
			material.set_shader_parameter(&"hue_width", recolor["width"])
			material.set_shader_parameter(&"ref_value", recolor["value"])
			material.set_shader_parameter(&"glow", recolor.get("glow", 0.0))
			_materials[key] = material
		mesh.set_surface_override_material(i, _materials[key])


## 面ごとに、素材の色（paint にあれば、その色か陣営の色）を暗さ shade で塗る。素材に絵があれば、絵に色を掛ける。
static func _paint(mesh: MeshInstance3D, paint: Dictionary, team_color: Color, shade: float) -> void:
	for i in mesh.mesh.get_surface_count():
		var original := mesh.mesh.surface_get_material(i) as StandardMaterial3D
		var name := original.resource_name if original != null else ""
		var color: Color = original.albedo_color if original != null else Color.WHITE
		if paint.has(name):
			color = _paint_color(paint[name], team_color)
		var key := "%s:%s:%s" % [name, color.to_html(), shade]
		if not _materials.has(key):
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(color.r * shade, color.g * shade, color.b * shade)
			material.roughness = 0.8
			if original != null and original.albedo_texture != null:
				material.albedo_texture = original.albedo_texture
			_materials[key] = material
		mesh.set_surface_override_material(i, _materials[key])


## paint の値の色: "team" は陣営の色、"night" は陣営の色を夜に沈めた色（夜の狼）、色ならその色。
static func _paint_color(value: Variant, team_color: Color) -> Color:
	if value is Color:
		return value
	return team_color.lerp(NIGHT, NIGHT_FUR) if value == "night" else team_color


## 糸針: 地面から斜めに突き出す結晶の針の束と、根元の陣営の色の輪。
static func _needle(team_color: Color, height: float) -> UnitBody:
	var body := NeedleBody.new()
	var crystal := StandardMaterial3D.new()
	crystal.albedo_color = THREAD
	crystal.emission_enabled = true
	crystal.emission = THREAD
	crystal.emission_energy_multiplier = 0.35
	crystal.roughness = 0.3
	var shard := CrystalMesh.build()
	# [向き（度）, 外へ出す距離, 傾き（度）, 高さ（駒の背に対する割合）, 太さ]
	for spec: Array in [[0.0, 0.0, 0.0, 0.95, 0.07], [40.0, 0.12, 22.0, 0.62, 0.05], [160.0, 0.13, 26.0, 0.55, 0.05], [280.0, 0.12, 20.0, 0.7, 0.05]]:
		var toward := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(spec[0]))
		var needle := MeshInstance3D.new()
		needle.mesh = shard
		needle.material_override = crystal
		needle.scale = Vector3(spec[4], height * float(spec[3]), spec[4])
		needle.position = toward * float(spec[1])
		if spec[2] > 0.0:
			needle.rotate(toward.cross(Vector3.UP).normalized(), -deg_to_rad(spec[2]))
		body.add_child(needle)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.16
	ring_mesh.outer_radius = 0.22
	var ring := MeshInstance3D.new()
	ring.mesh = ring_mesh
	var band := StandardMaterial3D.new()
	band.albedo_color = team_color
	band.roughness = 0.7
	ring.material_override = band
	ring.position.y = 0.05
	body.add_child(ring)
	body.crystal = crystal
	body.body_height = height * 0.95
	return body


## 糸針の体。暗さは針の光で出す。
class NeedleBody:
	extends "res://game/unit_body.gd"
	var crystal: StandardMaterial3D

	func set_shade(shade: float) -> void:
		if crystal != null:
			crystal.albedo_color = Color(THREAD.r * shade, THREAD.g * shade, THREAD.b * shade)
			crystal.emission_energy_multiplier = 0.35 * shade
