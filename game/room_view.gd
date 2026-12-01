extends Node3D
## 家の中の背景（会話の look が部屋の名前のとき。stage_look/room_looks.gd）。手前の壁の無い部屋を素材で組み、
## 灯りと窓の光で照らして、手前の開いた所から少し見下ろして映す。盤は映さない（backdrop.gd が盤の代わりに置く）。
## カメラはゆっくり左右に揺れ、炎の灯りはかすかに揺らぐ。

const StageLook := preload("res://game/stage_look.gd")
const RoomLooks := preload("res://game/stage_look/room_looks.gd")
const FireMesh := preload("res://game/fire_mesh.gd")

## カメラの位置と、見る所（部屋の座標）、画角（度）。見る所を床より下に置き、部屋を画面の上のほうへ寄せる（下の文の枠に家具が隠れない）。
const CAMERA_AT := Vector3(0.0, 5.6, 6.0)
const LOOK_AT := Vector3(0.0, 0.6, -4.8)
const FOV := 58.0
## 左右に揺れる角（度）と、ひと巡りの秒数。
const SWAY_DEGREES := 3.0
const SWAY_PERIOD := 24.0
## 灯りの届く距離と、揺らぎの幅（強さの割合）。
const LAMP_RANGE := 8.0
const FLICKER := 0.08
## 天幕の軒と棟の高さ。
const TENT_EAVE := 2.4
const TENT_RIDGE := 5.2

static var _scenes := {}  # 素材のパス -> PackedScene
static var _tinted := {}  # [素材のパス, 面の番号, 色] -> Material

var _name: StringName
var _camera: Camera3D
var _lamps: Array[OmniLight3D] = []
var _lamp_energy: Array[float] = []
var _time := 0.0
## 置いた素材の数（検査用）。
var prop_count := 0


func _init(look_name: StringName) -> void:
	_name = look_name


func _ready() -> void:
	var layout := RoomLooks.layout_of(_name)
	var light := RoomLooks.light_of(_name)
	_build_environment(light)
	var tint: Color = layout.get(RoomLooks.WALL_TINT, Color.WHITE)
	_build_floor(layout[RoomLooks.FLOOR], tint)
	if layout.has(RoomLooks.TENT):
		_build_tent(layout[RoomLooks.TENT])
	else:
		_build_walls(layout, tint, light)
	for spec: Array in layout[RoomLooks.PROPS]:
		var scale_of := float(spec[3]) if spec.size() > 3 else 1.0
		_place(spec[0], spec[1], spec[2], scale_of)
	if light[RoomLooks.FLAMES]:
		for fire: Array in layout.get(RoomLooks.FIRES, []):
			var flame := MeshInstance3D.new()
			flame.mesh = FireMesh.cluster()
			flame.material_override = StageLook.fire_material(light[RoomLooks.LAMP])
			flame.position = fire[0]
			flame.scale = Vector3.ONE * float(fire[1])
			flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(flame)
	if float(light[RoomLooks.LAMP_ENERGY]) > 0.0:
		for lamp: Array in layout[RoomLooks.LAMPS]:
			_add_lamp(lamp[0], float(light[RoomLooks.LAMP_ENERGY]) * float(lamp[1]), light[RoomLooks.LAMP])
	_camera = Camera3D.new()
	_camera.fov = FOV
	add_child(_camera)
	_aim(0.0)
	_camera.make_current()


func _process(delta: float) -> void:
	_time += delta
	_aim(sin(_time * TAU / SWAY_PERIOD) * SWAY_DEGREES)
	for i in _lamps.size():
		var wave := sin(_time * 7.3 + i * 1.7) * 0.6 + sin(_time * 12.1 + i) * 0.4
		_lamps[i].light_energy = _lamp_energy[i] * (1.0 + FLICKER * wave)


## カメラ（部屋の奥の真ん中を軸に yaw 度回した所から、見る所を見る）。
func _aim(yaw: float) -> void:
	var pivot := Vector3(0.0, 0.0, LOOK_AT.z)
	var from := pivot + (CAMERA_AT - pivot).rotated(Vector3.UP, deg_to_rad(yaw))
	_camera.position = from
	_camera.look_at(LOOK_AT, Vector3.UP)


func _build_environment(light: Dictionary) -> void:
	StageLook.build_environment(self)
	for node in get_children():
		if node.name == StageLook.SKY_NODE:
			node.free()
		elif node is DirectionalLight3D:
			node.free()
		elif node is WorldEnvironment:
			var environment: Environment = (node as WorldEnvironment).environment
			environment.fog_enabled = false
			environment.background_color = light[RoomLooks.BACKGROUND]
			environment.ambient_light_color = light[RoomLooks.AMBIENT]
			environment.ambient_light_energy = light[RoomLooks.AMBIENT_ENERGY]


func _build_floor(path: String, tint: Color) -> void:
	var half := RoomLooks.WIDTH / 2.0
	var x := -half + RoomLooks.TILE / 2.0
	while x < half:
		var z := -RoomLooks.DEPTH + RoomLooks.TILE / 2.0
		while z < RoomLooks.TILE:  # 手前の開いた所の先にも 1 列（床が途中で切れて見えない）
			_place(path, Vector3(x, 0.0, z), 0.0, 1.0, tint)
			z += RoomLooks.TILE
		x += RoomLooks.TILE


func _build_walls(layout: Dictionary, tint: Color, light: Dictionary) -> void:
	var half := RoomLooks.WIDTH / 2.0
	var back: Array = layout[RoomLooks.BACK]
	for i in back.size():
		var x := -half + RoomLooks.TILE * (i + 0.5)
		_wall(back[i], Vector3(x, 0.0, -RoomLooks.DEPTH), 0.0, tint, light)
	for side: int in [-1, 1]:
		var pieces: Array = layout[RoomLooks.LEFT if side < 0 else RoomLooks.RIGHT]
		for i in pieces.size():
			var z := -RoomLooks.DEPTH + RoomLooks.TILE * (i + 0.5)
			_wall(pieces[i], Vector3(half * side, 0.0, z), 90.0, tint, light)


## 壁 1 枚。窓なら、外に光る空の板と、部屋へ差す光を置く。
func _wall(path: String, at: Vector3, yaw: float, tint: Color, light: Dictionary) -> void:
	_place(path, at, yaw, 1.0, tint)
	if not RoomLooks.WINDOWS.has(path):
		return
	var outward := Vector3.FORWARD if yaw == 0.0 else Vector3(signf(at.x), 0.0, 0.0)  # 部屋の外の向き
	var glow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(RoomLooks.TILE, RoomLooks.HEIGHT) * 0.7  # 窓の穴より少し大きく（部屋の外へはみ出して見えない）
	glow.mesh = quad
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = (light[RoomLooks.WINDOW_LIGHT] as Color) * (0.5 + 0.25 * float(light[RoomLooks.WINDOW_ENERGY]))
	glow.material_override = material
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)
	glow.position = at + outward * 0.8 + Vector3.UP * RoomLooks.HEIGHT / 2.0
	glow.look_at(glow.position + outward, Vector3.UP)  # 板の表（+Z）を部屋のほうへ
	if float(light[RoomLooks.WINDOW_ENERGY]) <= 0.0:
		return
	var shaft := SpotLight3D.new()
	shaft.light_color = light[RoomLooks.WINDOW_LIGHT]
	shaft.light_energy = light[RoomLooks.WINDOW_ENERGY]
	shaft.spot_range = 18.0
	shaft.spot_angle = 34.0
	shaft.shadow_enabled = true
	add_child(shaft)
	shaft.position = at + outward * 2.5 + Vector3.UP * (RoomLooks.HEIGHT * 0.8)
	shaft.look_at(Vector3(at.x * 0.4, 0.0, -RoomLooks.DEPTH * 0.4), Vector3.UP)


## 天幕の布（軒の低い壁と、棟へ上がる屋根。奥は閉じ、手前は開いている）と、奥の柱。
func _build_tent(color: Color) -> void:
	var half := RoomLooks.WIDTH / 2.0
	var depth := RoomLooks.DEPTH
	var profile: Array[Vector2] = [
		Vector2(-half, 0.0), Vector2(-half, TENT_EAVE), Vector2(0.0, TENT_RIDGE), Vector2(half, TENT_EAVE), Vector2(half, 0.0),
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size() - 1:
		var a := profile[i]
		var b := profile[i + 1]
		var quad: Array[Vector3] = [Vector3(a.x, a.y, -depth), Vector3(b.x, b.y, -depth), Vector3(b.x, b.y, 0.0), Vector3(a.x, a.y, 0.0)]
		for index: int in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(quad[index])
	# 奥の面（棟の三角と、軒の下の四角）。
	for tri: Array in [[profile[0], profile[1], profile[3]], [profile[0], profile[3], profile[4]], [profile[1], profile[2], profile[3]]]:
		for point: Vector2 in tri:
			st.add_vertex(Vector3(point.x, point.y, -depth))
	st.generate_normals()
	var canvas := MeshInstance3D.new()
	canvas.mesh = st.commit()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	canvas.material_override = material
	add_child(canvas)
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color("5a4030")
	for spec: Array in [[Vector3(0.0, TENT_RIDGE / 2.0, -depth + 0.3), Vector3.ZERO, TENT_RIDGE], [Vector3(0.0, TENT_RIDGE - 0.15, -depth / 2.0), Vector3(90.0, 0.0, 0.0), depth]]:
		var pole := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.09
		cylinder.bottom_radius = 0.09
		cylinder.height = spec[2]
		pole.mesh = cylinder
		pole.material_override = pole_material
		pole.position = spec[0]
		pole.rotation_degrees = spec[1]
		add_child(pole)


func _add_lamp(at: Vector3, energy: float, color: Color) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = LAMP_RANGE
	lamp.omni_attenuation = 1.2
	lamp.shadow_enabled = _lamps.is_empty()  # 影は、いちばん強い灯り 1 つだけ（重さを抑える）
	add_child(lamp)
	_lamps.append(lamp)
	_lamp_energy.append(energy)


## 素材を 1 つ置く。tint があれば、面の色に掛ける（壁と床）。
func _place(path: String, at: Vector3, yaw: float, size: float, tint := Color.WHITE) -> void:
	if not _scenes.has(path):
		_scenes[path] = load(path)
	var node: Node3D = (_scenes[path] as PackedScene).instantiate()
	node.position = at
	node.rotation_degrees.y = yaw
	node.scale = Vector3.ONE * size
	add_child(node)
	prop_count += 1
	if tint == Color.WHITE:
		return
	for found in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := found as MeshInstance3D
		for surface in mesh_node.mesh.get_surface_count():
			var key := [path, surface, tint]
			if not _tinted.has(key):
				var material := mesh_node.mesh.surface_get_material(surface).duplicate() as StandardMaterial3D
				material.albedo_color = material.albedo_color * tint
				_tinted[key] = material
			mesh_node.set_surface_override_material(surface, _tinted[key])
