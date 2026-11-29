extends "res://game/stage_look/look_parts.gd"
## マップの見た目（テーマ）。見た目ごとに 1 つの定義（THEMES の 1 項目。鍵は見た目の名前）で、次をまとめて決める。
## - 地面: 色（平地・森・岩場・結晶泉）と模様（石畳、乾き）。ground.gdshader に渡す。
## - 盤の上の置物: 障害物と森のマスに置くもの（素材か、コードで作った結晶）。泉の石と、結晶泉の結晶の色。board_view.gd が使う。
## - 盤の外の景色: 大きいもの（岩山など）・小さいもの（木など）・散らばるもの（石など）の候補。scenery.gd が並べる。
## - 空と霞と光: 色、日の向きと強さ。build_environment で作り、apply で当てる。
## - マップ選択のカードと、ミニマップの色（map_card.gd）も、ここの色を使う。
##
## マップを足す・素材を替えるときは、定義を 1 つ書く（または書き換える）だけにする（マップの見た目は stage_look/map_looks.gd、読み物の背景は stage_look/scape_looks.gd。
## 項目の名前・素材・見た目の名前の定数は stage_look/look_parts.gd）。
## 盤の形はルール（BoardGenerator）が決める。ここは見た目だけ。
## 見た目は名前で引く（マップの番号では引かない）。どの見た目で描くかは、対戦の画面に渡すもの（battle_source.gd の look）が決める。
## 対戦モードの生成のマップは、OF_STAGE で見た目の名前に直す。
##
## 守ること（遊びやすさが先）:
## - マスの種類（通れない・森・平地）が、どのテーマでもひと目で見分けられる。障害物は背の高い硬いもの（岩山・壁）、
##   森は木、平地は何も置かない。地面の色も 3 つで明るさを変える。
## - 本陣の陣営の色、マスの塗り分け、駒、HP の棒、起爆樽とポータルの色は、どのテーマでも変えない（読み方を変えないため）。

const CrystalMesh := preload("res://game/crystal_mesh.gd")
const GraveMesh := preload("res://game/grave_mesh.gd")
const FireMesh := preload("res://game/fire_mesh.gd")
const BOARD_SKY := preload("res://game/board_sky.gdshader")
const RenderTone := preload("res://game/render_tone.gd")
const MapLooks := preload("res://game/stage_look/map_looks.gd")
const ScapeLooks := preload("res://game/stage_look/scape_looks.gd")

## 空の球の半径（カメラの見える距離より内側）と、その名前（apply が探す）。
const SKY_RADIUS := 220.0
const SKY_NODE := "Sky"
## 画面の効果（オプションの「画面の効果」。光るものの光のにじみ、物の合わせ目の陰、色の調子）。
## にじむのは、この明るさを超えたところだけ（結晶、ポータル、泉、演出の光）。地面や駒はにじませない。
const GLOW_THRESHOLD := 1.0
const GLOW_INTENSITY := 0.55
## 光るもの（結晶など）の光の強さ。GLOW_THRESHOLD を超えて、にじむ。
const CRYSTAL_GLOW := 1.3
## 焚き火の炎の光の強さ（景色の「fire」。fire_mesh.gd）。
const FIRE_GLOW := 3.0

## 霞が始まる距離と、すっかり霞む距離（カメラから）。いちばん引いて盤の端から端を見ても、盤の中はほとんど霞まない。
const FOG_BEGIN := 64.0
const FOG_END := 108.0
## 霞の濃い見た目（MIST が 1）の、霞が始まる距離と、すっかり霞む距離。盤の外の景色は近くから霞むが、盤の中は、まだほとんど霞まない。
const MIST_BEGIN := 46.0
const MIST_END := 84.0

## 名前を渡されないとき・知らない名前のときの見た目。
const DEFAULT := GRASSLAND
## 対戦モードの生成のマップ（BoardGenerator.Stage）-> 見た目の名前。
const OF_STAGE := {
	BoardGenerator.Stage.PLAIN: GRASSLAND,
	BoardGenerator.Stage.LABYRINTH: STONE_WALLS,
	BoardGenerator.Stage.TWIN_SPRINGS: CRYSTAL_FOREST,
}

## 見た目の名前 -> 定義。マップの見た目（map_looks.gd）と読み物の背景（scape_looks.gd）を合わせたもの（この順）。
static var THEMES: Dictionary = MapLooks.LOOKS.merged(ScapeLooks.LOOKS)

## 夜の光（話の場面の look に「night」と書く）。場所（place）のマップの見た目のまま、空と霞と光を夜にし、地面と置物の色を沈める。
## マスに置くもの・まわりの景色・地面の模様は替えない（古戦場の墓は墓のまま、尾根の石の壁は壁のまま）。
## 夜の見た目の名前は「元の見た目の名前 + NIGHT_MARK」（night_of）。THEMES には並べない（of が元から作る）。
const NIGHT := &"night"
const NIGHT_MARK := "/night"
## 夜の空と霞と光（月の光。結晶の岩山の月夜 CRYSTAL_NIGHT に近い色）。日の向き（SUN_YAW）と霞の量（MIST）は元のまま。
const NIGHT_LIGHT := {
	HAZE: Color("26325e"), SKY: Color("0a0e2a"), SUN: Color("c8d6ff"), AMBIENT: Color("7c8cb8"),
	SUN_PITCH: -62.0, SUN_ENERGY: 0.85, AMBIENT_ENERGY: 0.6,
}
## 地面の色と、置物・景色の色に掛ける色（暗く、青く）。平地・森・障害物の明るさの差は、掛けたあとも残る。
const NIGHT_SHADE := Color(0.66, 0.72, 0.9)

static var _nights := {}  # 夜の見た目の名前 -> 見た目
static var _meshes := {}  # 素材の定義の文字列 -> Mesh
static var _materials := {}  # [素材, 色] -> Material


## 名前 look_name の見た目。夜の見た目（night_of の名前）なら、元の見た目から作る。知らない名前なら、既定（DEFAULT）。
static func of(look_name: StringName) -> Dictionary:
	if THEMES.has(look_name):
		return THEMES[look_name]
	var base := base_of_night(look_name)
	if base == &"":
		return THEMES[DEFAULT]
	if not _nights.has(look_name):
		_nights[look_name] = _night(THEMES[base])
	return _nights[look_name]


## 名前 look_name の見た目があるか（THEMES の名前か、その夜の見た目）。
static func has(look_name: StringName) -> bool:
	return THEMES.has(look_name) or base_of_night(look_name) != &""


## 見た目 look_name の、夜の見た目の名前（マスに置くものと景色はそのまま、光だけ夜）。
static func night_of(look_name: StringName) -> StringName:
	return StringName(String(look_name) + NIGHT_MARK)


## 夜の見た目の名前 look_name の、元の見た目の名前。夜の見た目の名前でなければ空。
static func base_of_night(look_name: StringName) -> StringName:
	var text := String(look_name)
	if not text.ends_with(NIGHT_MARK):
		return &""
	var base := StringName(text.trim_suffix(NIGHT_MARK))
	return base if THEMES.has(base) else &""


static func _night(look: Dictionary) -> Dictionary:
	var night := look.duplicate(true)
	for key: StringName in NIGHT_LIGHT:
		night[key] = NIGHT_LIGHT[key]
	for key: StringName in [NORMAL, FOREST, OBSTACLE, SPRING_STONE]:
		night[key] = (look[key] as Color) * NIGHT_SHADE
	for key: StringName in [OBSTACLE_PROPS, FOREST_PROPS]:
		var spec: Dictionary = night[key]
		for color: String in ["tint", "low", "cliff", "top"]:
			if spec.has(color):
				spec[color] = (spec[color] as Color) * NIGHT_SHADE
	var scenery: Dictionary = night[SCENERY]
	scenery[TINT] = (scenery[TINT] as Color) * NIGHT_SHADE
	return night


## 対戦モードの生成のマップ stage の見た目の名前。知らないマップなら、既定（DEFAULT）。
static func name_of_stage(stage: int) -> StringName:
	return OF_STAGE.get(stage, DEFAULT)


## 素材の形（シーンの中の形はどれも 1 つで、原点に置いてある）。結晶の群れはコードで作る。1 回だけ読む。
static func mesh_of(prop: Dictionary) -> Mesh:
	var key := _key(prop)
	if not _meshes.has(key):
		if prop.has("crystal"):
			_meshes[key] = CrystalMesh.cluster()
		elif prop.has("grave"):
			_meshes[key] = GraveMesh.cluster()
		elif prop.has("fire"):
			_meshes[key] = FireMesh.cluster()
		else:
			var root: Node = (load(prop.scene) as PackedScene).instantiate()
			var found: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
			_meshes[key] = found.mesh
			root.free()
	return _meshes[key]


## 素材の色（素材の色に tint を掛ける）。結晶は光る。同じ素材と色なら、同じものを返す。
static func material_of(prop: Dictionary, tint: Color) -> Material:
	var key := [_key(prop), tint]
	if not _materials.has(key):
		var material: StandardMaterial3D
		if prop.has("crystal"):
			material = crystal_material(prop.crystal)
		elif prop.has("fire"):
			material = fire_material(prop.fire)
		elif prop.has("grave"):
			material = StandardMaterial3D.new()
			material.albedo_color = (prop.grave as Color) * tint
			material.roughness = 1.0
		else:
			material = mesh_of(prop).surface_get_material(0).duplicate()
			material.albedo_color = material.albedo_color * tint
		_materials[key] = material
	return _materials[key]


## 結晶の色（光る、つやのある面。画面の効果があれば、光がにじむ）。
static func crystal_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = CRYSTAL_GLOW
	material.roughness = 0.25
	return material


## 焚き火の炎の色（光る、つやの無い面。結晶より強く光り、画面の効果があれば、光がにじむ）。
static func fire_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = FIRE_GLOW
	material.roughness = 1.0
	return material


static func _key(prop: Dictionary) -> String:
	if prop.has("grave"):
		return "grave:%s" % prop.grave
	if prop.has("fire"):
		return "fire:%s" % prop.fire
	return str(prop.get("scene", prop.get("crystal")))


## 画面の効果を使うか（オプション。アプリの入口が set_effects で決める）。
static var effects := true
static var _environments: Array[WeakRef] = []


## 画面の効果を入れる・切る。いま出ている景色にも、すぐ効く。
static func set_effects(on: bool) -> void:
	effects = on
	var alive: Array[WeakRef] = []
	for ref in _environments:
		var environment := ref.get_ref() as Environment
		if environment != null:
			_apply_effects(environment)
			alive.append(ref)
	_environments = alive


static func _apply_effects(environment: Environment) -> void:
	environment.ssao_enabled = effects
	environment.glow_enabled = effects
	environment.adjustment_enabled = effects


## 空・霞・光を parent に足す（タイトルと対戦設定の場面の背景も、同じ景色にする。backdrop.gd）。
## 色と光の向きは、中央平原のもの。マップの見た目は apply で当てる。
static func build_environment(parent: Node) -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	if RenderTone.is_forward():  # 互換の描画で決めた見え方に寄せる（render_tone.gd）
		environment.tonemap_mode = RenderTone.FORWARD_TONEMAP
		environment.tonemap_exposure = RenderTone.FORWARD_EXPOSURE
	# 遠くの地面と景色は、空の色の霞に溶かす（盤の外の端が、ぷつりと切れて見えないように）。
	# 盤の中は、いちばん引いても霞まない距離から始める。
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_sun_scatter = 0.0
	environment.fog_depth_begin = FOG_BEGIN
	environment.fog_depth_end = FOG_END
	environment.fog_depth_curve = 1.6
	# 画面の効果: 光るものだけを、控えめににじませる。色は、ほんの少し締める。
	environment.glow_hdr_threshold = GLOW_THRESHOLD
	environment.glow_intensity = GLOW_INTENSITY
	environment.glow_bloom = 0.0
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = 1.04
	_apply_effects(environment)
	_environments.append(weakref(environment))

	var world := WorldEnvironment.new()
	world.environment = environment
	parent.add_child(world)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	parent.add_child(sun)

	# 空: 大きな球の内側に描く（低く構えて引いたとき、地平の上に見える）。
	var dome := SphereMesh.new()
	dome.radius = SKY_RADIUS
	dome.height = SKY_RADIUS * 2.0
	dome.radial_segments = 32
	dome.rings = 16
	var material := ShaderMaterial.new()
	material.shader = BOARD_SKY
	var sky := MeshInstance3D.new()
	sky.name = SKY_NODE
	sky.mesh = dome
	sky.material_override = material
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.extra_cull_margin = 4000.0  # カメラがどこにいても描く
	parent.add_child(sky)
	apply(parent, of(DEFAULT))


## マップの見た目（of）の霞・空・光を、build_environment で足したものに当てる。
static func apply(parent: Node, look: Dictionary) -> void:
	for node in parent.get_children():
		var world := node as WorldEnvironment
		if world != null:
			world.environment.background_color = look[HAZE]
			world.environment.fog_light_color = look[HAZE]
			world.environment.ambient_light_color = look[AMBIENT]
			world.environment.ambient_light_energy = look[AMBIENT_ENERGY] * RenderTone.ambient_scale()
			var mist := float(look.get(MIST, 0.0))
			world.environment.fog_depth_begin = lerpf(FOG_BEGIN, MIST_BEGIN, mist)
			world.environment.fog_depth_end = lerpf(FOG_END, MIST_END, mist)
		var sun := node as DirectionalLight3D
		if sun != null:
			sun.light_color = look[SUN]
			sun.light_energy = look[SUN_ENERGY]
			sun.rotation_degrees = Vector3(look[SUN_PITCH], look[SUN_YAW], 0.0)
		if node.name == SKY_NODE:
			var material := (node as MeshInstance3D).material_override as ShaderMaterial
			material.set_shader_parameter(&"zenith", look[SKY])
			material.set_shader_parameter(&"horizon", look[HAZE])
			material.set_shader_parameter(&"sun_color", look[SUN])
			var pitch := deg_to_rad(float(look[SUN_PITCH]))
			var yaw := deg_to_rad(float(look[SUN_YAW]))
			material.set_shader_parameter(&"sun_direction", Basis.from_euler(Vector3(pitch, yaw, 0.0)) * Vector3.BACK)
