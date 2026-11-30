extends CPUParticles3D
## 兆しの粒: 「次の番の始めに、この駒（この残骸）に何かが起きる」を、文字に頼らずに見せる。体のまわりから小さな光の粒が
## にじみ出て、ゆっくり立ちのぼって消える。足元には何も置かない（軍略の印・状態の輪と喧嘩しない）。
## 変身の兆し（docs/shifters.md。夜色）と、残骸の直る兆し（docs/machines.md。真鍮色）が使う。駒の時間（Engine.time_scale）で動く。

## 夜色（変身）と真鍮色（直る）: [明るい色, 消えぎわの暗い色]。
const NIGHT: Array[Color] = [Color(0.5, 0.3, 0.95), Color(0.16, 0.06, 0.34)]
const BRASS: Array[Color] = [Color(1.0, 0.82, 0.42), Color(0.45, 0.3, 0.1)]
## 1 マスぶんの粒の数と、粒の大きさ・寿命（秒）。
const AMOUNT := 48
const MOTE_SIZE := 0.2
const LIFETIME := 1.8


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
