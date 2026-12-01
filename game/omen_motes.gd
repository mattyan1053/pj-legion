extends CPUParticles3D
## 兆しの粒: 「次の番の始めに、この駒（この残骸）に何かが起きる」を、文字に頼らずに見せる。体のまわりから小さな光の粒が
## にじみ出て、ゆっくり立ちのぼって消える。足元には何も置かない（軍略の印・状態の輪と喧嘩しない）。
## 変身の兆し（docs/shifters.md。夜色。night）と、残骸の直る兆し（docs/machines.md。真鍮色。make）が使う。駒の時間（Engine.time_scale）で動く。
## 夜色の粒は、明るい駒（白い鎧）の上でも、暗い盤（夜・森）の上でも目に入るように、2 層にする: 体の輪郭に沿って立つ暗い煙の筋（明るい地に効く）と、
## 縁の暗い明るい粒（暗い地に効く。縁で明るい駒の上でも形が切れる）。

## 夜色（変身）と真鍮色（直る）: [明るい色, 消えぎわの暗い色]。
const NIGHT: Array[Color] = [Color(0.5, 0.3, 0.95), Color(0.16, 0.06, 0.34)]
const BRASS: Array[Color] = [Color(1.0, 0.82, 0.42), Color(0.45, 0.3, 0.1)]
## 1 マスぶんの粒の数と、粒の大きさ・寿命（秒）。
const AMOUNT := 48
const MOTE_SIZE := 0.2
const LIFETIME := 1.8
## 夜色（変身の兆し）: 1 マスぶんの明るい粒と暗い煙の筋の数、それぞれの大きさ。粒は体の輪郭（半径 NIGHT_RIM の輪の面）から出る。
## 兵の姿がはっきり見える薄さにする（Issue #46 の 12/1「エフェクトが濃い......兵がよく見えないくらい」）: 粒は少なく小さく、体の輪郭より少し外から出す。
const NIGHT_MOTES := 20
const NIGHT_WISPS := 14
const NIGHT_MOTE_SIZE := 0.15
const NIGHT_WISP_SIZE := 0.36
const NIGHT_RIM := 0.42
## 暗い煙の筋の色（夜の深い紫）。
const NIGHT_SMOKE := Color(0.1, 0.02, 0.2)


## 変身の兆し（夜色）: 暗い煙の筋と、縁の暗い明るい粒の 2 層を持つ節を返す。height は駒の高さ、size は占めるマスの大きさ。
static func night(height: float, size: int) -> Node3D:
	var omen := Node3D.new()
	omen.name = "ShiftOmen"
	var wisps := _rising(height, size, NIGHT_WISPS * size, NIGHT_WISP_SIZE, 0.8)
	var smoke := Gradient.new()
	smoke.set_color(0, Color(NIGHT_SMOKE, 0.0))
	smoke.add_point(0.25, Color(NIGHT_SMOKE, 0.38))
	smoke.add_point(0.7, Color(NIGHT_SMOKE.lerp(NIGHT[1], 0.5), 0.22))
	smoke.set_color(smoke.get_point_count() - 1, Color(NIGHT_SMOKE, 0.0))
	wisps.color_ramp = smoke
	wisps.mesh = _quad(NIGHT_WISP_SIZE, _soft_dot(), 2)
	omen.add_child(wisps)
	var motes := _rising(height, size, NIGHT_MOTES * size, NIGHT_MOTE_SIZE, 1.0)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(NIGHT[0], 0.0))
	ramp.add_point(0.15, Color(NIGHT[0], 0.9))
	ramp.add_point(0.65, Color(NIGHT[0], 0.8))
	ramp.set_color(ramp.get_point_count() - 1, Color(NIGHT[1], 0.0))
	motes.color_ramp = ramp
	motes.mesh = _quad(NIGHT_MOTE_SIZE, _rimmed_dot(), 4)
	# 明るい粒は、手前に立つ駒（長に詰め寄った味方など）に隠れないよう、いつも手前に描く（番外 6 話「夜のにじむ森」で、
	# 長の真下のマスから攻めた味方が、兆しを隠した）。暗い煙の筋は隠れてよい（手前の駒を汚さない）。
	(motes.mesh.surface_get_material(0) as StandardMaterial3D).no_depth_test = true
	omen.add_child(motes)
	return omen


## 体の輪郭（駒の高さの下から 8 割の、半径 NIGHT_RIM の輪の面）から出て、ゆっくり立ちのぼる粒。
static func _rising(height: float, size: int, amount: int, _mote: float, speed: float) -> CPUParticles3D:
	var motes := new()
	motes.amount = amount
	motes.lifetime = LIFETIME
	motes.preprocess = LIFETIME
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	motes.emission_ring_axis = Vector3.UP
	motes.emission_ring_radius = NIGHT_RIM * size
	motes.emission_ring_inner_radius = NIGHT_RIM * size * 0.9
	motes.emission_ring_height = height * 0.8
	motes.position.y = height * 0.45
	motes.direction = Vector3.UP
	motes.spread = 20.0
	motes.gravity = Vector3(0.0, 0.4 * speed, 0.0)
	motes.initial_velocity_min = 0.08 * speed
	motes.initial_velocity_max = 0.25 * speed
	motes.scale_amount_min = 0.7 * size
	motes.scale_amount_max = 1.3 * size
	return motes


## 粒の板（いつもカメラを向く）。priority は描く順（煙を先に、明るい粒を後に）。
static func _quad(side: float, texture: Texture2D, priority: int) -> QuadMesh:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * side
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.render_priority = priority
	material.albedo_texture = texture
	quad.material = material
	return quad


## 真ん中から縁へ薄れる丸（煙の筋）。
static func _soft_dot() -> GradientTexture2D:
	var dot := Gradient.new()
	dot.set_color(0, Color.WHITE)
	dot.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	return _radial(dot)


## 明るい芯と、暗い縁の丸（明るい駒の上でも形が切れる）。頂点の色を掛けるので、縁は粒の色の暗い側になる。
static func _rimmed_dot() -> GradientTexture2D:
	var dot := Gradient.new()
	dot.set_color(0, Color(0.95, 0.95, 0.95, 1.0))
	dot.add_point(0.4, Color(0.8, 0.8, 0.8, 1.0))
	dot.add_point(0.6, Color(0.1, 0.06, 0.14, 0.9))
	dot.set_color(dot.get_point_count() - 1, Color(0.0, 0.0, 0.0, 0.0))
	return _radial(dot)


static func _radial(gradient: Gradient) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


## height は粒の出るものの高さ、size は占めるマスの大きさ、colors は NIGHT か BRASS。
static func make(height: float, size: int, colors: Array[Color]) -> CPUParticles3D:
	var motes := new()
	motes.amount = AMOUNT * size
	motes.lifetime = LIFETIME
	motes.preprocess = LIFETIME  # 付けたときから、もう立ちのぼっている
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius = 0.34 * size
	motes.position.y = height * 0.3
	motes.direction = Vector3.UP
	motes.spread = 30.0
	motes.gravity = Vector3(0.0, 0.45, 0.0)
	motes.initial_velocity_min = 0.1
	motes.initial_velocity_max = 0.3
	motes.scale_amount_min = 0.7 * size
	motes.scale_amount_max = 1.3 * size
	var ramp := Gradient.new()
	ramp.set_color(0, Color(colors[1], 0.0))
	ramp.add_point(0.2, Color(colors[0], 1.0))
	ramp.add_point(0.6, Color(colors[1], 0.95))
	ramp.set_color(ramp.get_point_count() - 1, Color(colors[1].darkened(0.5), 0.0))
	motes.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * MOTE_SIZE
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.render_priority = 3  # 盤の地面の透ける層（範囲の色など）より後に描く
	var dot := Gradient.new()
	dot.set_color(0, Color.WHITE)
	dot.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = dot
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	material.albedo_texture = texture
	quad.material = material
	motes.mesh = quad
	return motes
