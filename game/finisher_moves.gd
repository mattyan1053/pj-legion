extends RefCounted
## 必殺の見せ場の、技ごとの大きな動き（docs/battle-view.md の「必殺の見せ場」）。見せ場の帯（finisher_cut_in.gd）が退いたあと、
## 効果のイベント（状態が付いた、ダメージ、引いた札など）を見せる前に、技ごとに違う形で盤の上を大きく動かす。
## 鍵は札の種類（Card.Id の必殺の札）。必殺技（手札なし）の総員突撃・魔力解放は、同じ名前の札の鍵で同じ動きを出す（playback_finisher.gd）。
## 素材は使わず、演出の土台（battle_effects.gd の BattleEffects）の形（輪・柱・球・弾・線）と、駒の見た目を少し動かすだけ。
## 出したら待たずに返す（呼ぶ側が TIME 秒待つ）。出したものは、消えたら自分で取り除く。

const BattleEffects := preload("res://game/battle_effects.gd")

## 技の動きの秒数（どの技も、この間に収める）。
const TIME := 0.8
## 形の色: 金（必殺の札の色）、魔力（騎士領の水色）、火（鬨の声・一斉砲撃）、聖（聖盾・聖域・帰還）、糸、封鎖の鉄。
const GOLD := Color("ffd76a")
const MANA := Color("8fe8ff")
const FIRE := Color("ff8a4a")
const HOLY := Color("fff2c0")
const THREAD := Color("e2d2ff")
const IRON := Color("c0c6d0")
## 盤に広がる大きな輪（薄くして、盤を塗りつぶさない）。
const WAVE := Color(GOLD, 0.45)
## 総員突撃で、駒が前へ踏み出す長さ（マス）と秒数。
const LUNGE := 0.45
const LUNGE_TIME := 0.16


## 技の動きに要る盤の様子（playback_finisher.gd が再生の盤から作る）。位置はどれも盤の上の点（足元）。
class Scene:
	extends RefCounted
	var fx: BattleEffects
	## 使った側の陣営の色。
	var color := Color.WHITE
	## 使った側の駒（将を含む）と、相手の駒（中立は除く）の見た目。
	var allies: Array[Node3D] = []
	var foes: Array[Node3D] = []
	## 使った側の駒のうち、もう行動を終えた駒（再攻撃命令）。
	var acted: Array[Node3D] = []
	## 将（いなければ INF）、相手の将、使った側の本陣（無ければ将）、狙ったマス（無ければ INF）。
	var king := Vector3.INF
	var foe_king := Vector3.INF
	var base := Vector3.INF
	var target := Vector3.INF
	## 使った側から相手へ向かう向き（盤の上の水平な単位の向き）。
	var forward := Vector3.FORWARD

	func ally_points() -> Array[Vector3]:
		return _points(allies)

	func foe_points() -> Array[Vector3]:
		return _points(foes)

	func acted_points() -> Array[Vector3]:
		return _points(acted)

	func _points(views: Array[Node3D]) -> Array[Vector3]:
		var result: Array[Vector3] = []
		for view in views:
			if is_instance_valid(view):
				result.append(view.position)
		return result

	## 将（いなければ本陣、それも無ければ味方の真ん中）。
	func leader() -> Vector3:
		if king != Vector3.INF:
			return king
		if base != Vector3.INF:
			return base
		return center(ally_points())

	## 点の真ん中（空なら原点）。
	static func center(points: Array[Vector3]) -> Vector3:
		if points.is_empty():
			return Vector3.ZERO
		var sum := Vector3.ZERO
		for point in points:
			sum += point
		return sum / points.size()


## 技 key の動きで、カメラに収める点（引くときに、これがみな入るように）。
static func focus_points(key: int, scene: Scene) -> Array[Vector3]:
	var points: Array[Vector3] = []
	match key:
		Card.Id.RESERVES, Card.Id.RECALL:
			points = [scene.base if scene.base != Vector3.INF else scene.leader()]
		Card.Id.STARFALL:
			points = [scene.target if scene.target != Vector3.INF else scene.leader()]
		Card.Id.BOMBARD, Card.Id.SUPPRESS, Card.Id.GREAT_STITCH:
			points = scene.foe_points()
		Card.Id.BLOCKADE:
			points = [scene.foe_king if scene.foe_king != Vector3.INF else scene.leader()]
		Card.Id.SANCTUM:
			points = [scene.leader()]
		Card.Id.SECOND_WAVE:
			# 角笛の輪は将から広がる。将を真ん中に置き（味方の真ん中に寄せると、将が手札の欄の下に隠れることがある）、
			# 将を挟んだ向こう側にも同じ点を置いて、光る兵（行動を終えた兵）まで収まる広さに引く。
			var center := scene.leader()
			points = [center]
			for at in scene.acted_points():
				points.append(at)
				points.append(center * 2.0 - at)
		_:
			points = scene.ally_points()
	if points.is_empty():
		points = [scene.leader()]
	return points


## 技 key の動きの効果音（sound_catalog.gd の名前）。形が出る瞬間に鳴らす。
const SOUNDS := {
	Card.Id.ASSAULT: &"hit_slam",
	Card.Id.RESERVES: &"capture",
	Card.Id.BOMBARD: &"explosion",
	Card.Id.RESUPPLY: &"relic",
	Card.Id.SECOND_WAVE: &"phase",
	Card.Id.BLOCKADE: &"blocked",
	Card.Id.SUPPRESS: &"hit_shot",
	Card.Id.ERUPTION: &"skill_holy",
	Card.Id.AEGIS: &"skill_guard",
	Card.Id.RECALL: &"portal",
	Card.Id.STARFALL: &"skill_fire",
	Card.Id.GREAT_STITCH: &"skill_wind",
	Card.Id.WARCRY: &"critical",
	Card.Id.SANCTUM: &"skill_holy",
}


## 技 key の動きを出す（待たずに返す）。
static func play(key: int, scene: Scene) -> void:
	match key:
		Card.Id.ASSAULT:
			_assault(scene)
		Card.Id.ERUPTION:
			_sweep(scene, MANA)
		Card.Id.RESERVES:
			_drums(scene, scene.base if scene.base != Vector3.INF else scene.leader())
		Card.Id.BOMBARD:
			_shells(scene)
		Card.Id.RESUPPLY:
			_supply_rain(scene)
		Card.Id.SECOND_WAVE:
			_horn(scene)
		Card.Id.BLOCKADE:
			_cage(scene)
		Card.Id.SUPPRESS:
			_crossfire(scene)
		Card.Id.AEGIS:
			_dome(scene)
		Card.Id.RECALL:
			_beam(scene)
		Card.Id.STARFALL:
			_star(scene)
		Card.Id.GREAT_STITCH:
			_thread(scene)
		Card.Id.WARCRY:
			_warcry(scene)
		Card.Id.SANCTUM:
			_sanctum(scene)
		_:
			for at in scene.ally_points():
				scene.fx._pillar(at, GOLD, 0.5, 2.4, 0.45)


## 総員突撃: 味方の全員が、一斉に陣営の色に光って、相手のほうへ 1 歩踏み出して戻る。足元から輪が広がり、将から大きな輪。
static func _assault(scene: Scene) -> void:
	var fx := scene.fx
	for view in scene.allies:
		if not is_instance_valid(view):
			continue
		var home := view.position
		fx._pillar(home, scene.color.lightened(0.2), 0.6, 2.8, 0.55)
		fx._ring(home + Vector3(0.0, 0.05, 0.0), scene.color.lightened(0.4), 0.4, 1.9, 0.45)
		var step := fx.create_tween()
		step.tween_property(view, "position", home + scene.forward * LUNGE, LUNGE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		step.tween_interval(0.12)
		step.tween_property(view, "position", home, 0.28).set_ease(Tween.EASE_IN_OUT)
	fx._ring(scene.leader() + Vector3(0.0, 0.06, 0.0), WAVE, 1.0, 12.0, 0.7)


## 魔力解放: 光の壁が、使った側から相手の側へ盤を走り抜け、通った味方が光る。
static func _sweep(scene: Scene, color: Color) -> void:
	var fx := scene.fx
	var points := scene.ally_points()
	points.append_array(scene.foe_points())
	var low := INF
	var high := -INF
	var across_low := INF
	var across_high := -INF
	var side := scene.forward.cross(Vector3.UP).normalized()
	for at in points:
		low = minf(low, at.dot(scene.forward))
		high = maxf(high, at.dot(scene.forward))
		across_low = minf(across_low, at.dot(side))
		across_high = maxf(across_high, at.dot(side))
	if points.is_empty():
		return
	low -= 1.5
	high += 1.5
	var width := across_high - across_low + 4.0
	var middle := side * (across_low + across_high) / 2.0
	var material := fx._material(Color(color, 0.55))
	var wall := Node3D.new()
	fx.add_child(wall)
	wall.look_at_from_position(Vector3.ZERO, scene.forward, Vector3.UP)
	wall.position = middle + scene.forward * low
	var slab: MeshInstance3D = fx._add(BoxMesh.new(), material, Vector3(0.0, 1.0, 0.0), wall)
	slab.scale = Vector3(width, 2.0, 0.12)
	var glow: MeshInstance3D = fx._add(BoxMesh.new(), fx._material(Color(color.lightened(0.5), 0.25)), Vector3(0.0, 0.9, 0.0), wall)
	glow.scale = Vector3(width, 1.8, 0.7)
	var run := TIME * 0.75
	var tween := fx.create_tween()
	tween.tween_property(wall, "position", middle + scene.forward * high, run).set_trans(Tween.TRANS_SINE)
	tween.tween_property(material, "albedo_color:a", 0.0, TIME - run)
	tween.tween_callback(wall.queue_free)
	for at in scene.ally_points():
		var when := clampf((at.dot(scene.forward) - low) / maxf(high - low, 0.01), 0.0, 1.0) * run
		var flare := fx.create_tween()
		flare.tween_interval(when)
		flare.tween_callback(func() -> void:
			fx._burst(at + Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0), color, 1.6, 0.35)
			fx._ring(at + Vector3(0.0, 0.05, 0.0), color, 0.4, 1.8, 0.4))


## 予備隊: 本陣に、太鼓の拍のように金の輪が 3 つ広がり、陣営の色の柱が立つ。
static func _drums(scene: Scene, at: Vector3) -> void:
	var fx := scene.fx
	for i in 3:
		var beat := fx.create_tween()
		beat.tween_interval(0.18 * i)
		beat.tween_callback(func() -> void: fx._ring(at + Vector3(0.0, 0.06, 0.0), GOLD, 0.6, 4.5 + i, 0.45))
	fx._pillar(at, scene.color.lightened(0.25), 0.9, 4.5, 0.75)


## 一斉砲撃: 空から砲弾が、相手の兵へ次々に落ちる（当たったダメージは、続くイベントが見せる）。
static func _shells(scene: Scene) -> void:
	var fx := scene.fx
	var foes := scene.foe_points()
	var back := -scene.forward * 3.0 + Vector3(0.0, 7.0, 0.0)
	for i in foes.size():
		var at := foes[i]
		var delay := minf(0.07 * i, 0.4)
		fx._projectile(at + back, at - Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0), delay, 0.26, FIRE, false)
		var land := fx.create_tween()
		land.tween_interval(delay + 0.26)
		land.tween_callback(func() -> void:
			fx._burst(at + Vector3(0.0, 0.3, 0.0), FIRE, 1.4, 0.3)
			fx._ring(at + Vector3(0.0, 0.05, 0.0), FIRE, 0.4, 2.2, 0.35))


## 大補給: 味方の全員に、空から金の光の粒が降りそそぎ、将から輪が広がる。
static func _supply_rain(scene: Scene) -> void:
	var fx := scene.fx
	for at in scene.ally_points():
		for i in 3:
			var angle := TAU * i / 3.0 + at.x
			var drop := at + Vector3(cos(angle), 0.0, sin(angle)) * 0.35
			fx._projectile(drop + Vector3(0.0, 4.5, 0.0), drop - Vector3(0.0, BattleEffects.BODY_HEIGHT - 0.2, 0.0), 0.1 * i, 0.3, GOLD, false)
	fx._ring(scene.leader() + Vector3(0.0, 0.06, 0.0), WAVE, 1.0, 10.0, 0.7)


## 再攻撃命令: 将から角笛の波（大きな輪が 2 つ）が盤に広がり、行動を終えた兵が金に光る。
static func _horn(scene: Scene) -> void:
	var fx := scene.fx
	var at := scene.leader() + Vector3(0.0, 0.06, 0.0)
	fx._ring(at, Color(scene.color.lightened(0.4), 0.5), 1.0, 14.0, 0.75)
	var second := fx.create_tween()
	second.tween_interval(0.16)
	second.tween_callback(func() -> void: fx._ring(at, WAVE, 1.0, 11.0, 0.6))
	for view in scene.acted:
		if is_instance_valid(view):
			var unit_at := view.position
			var flare := fx.create_tween()
			flare.tween_interval(0.25)
			flare.tween_callback(func() -> void: fx._rise(unit_at, GOLD))


## 封鎖: 相手の将のまわりに、空から鉄の格子が落ちて囲み、輪が締まる。
static func _cage(scene: Scene) -> void:
	var fx := scene.fx
	var at := scene.foe_king if scene.foe_king != Vector3.INF else scene.leader()
	for i in 10:
		var angle := TAU * i / 10.0
		var foot := at + Vector3(cos(angle), 0.0, sin(angle)) * 1.1
		var material := fx._material(IRON)
		var bar: MeshInstance3D = fx._add(fx._bolt(), material, foot + Vector3(0.0, 5.0, 0.0))
		bar.rotation.x = PI / 2.0  # 縦に長い
		bar.scale = Vector3(1.4, 1.4, 2.2)
		var tween := fx.create_tween()
		tween.tween_interval(0.03 * i)
		tween.tween_property(bar, "position:y", foot.y + 1.0, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_interval(0.3)
		tween.tween_property(material, "albedo_color:a", 0.0, 0.2)
		tween.tween_callback(bar.queue_free)
	var cinch := fx.create_tween()
	cinch.tween_interval(0.3)
	cinch.tween_callback(func() -> void: fx._ring(at + Vector3(0.0, 0.08, 0.0), Color("ff6b6b"), 3.2, 1.6, 0.4))


## 制圧射撃: 使った側の兵から相手の兵へ、光の線が次々に走る（十字砲火）。
static func _crossfire(scene: Scene) -> void:
	var fx := scene.fx
	var allies := scene.ally_points()
	var foes := scene.foe_points()
	if allies.is_empty():
		return
	var shots := mini(foes.size() * 2, 14)
	for i in shots:
		var from := allies[i % allies.size()] + Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0)
		var to := foes[i % foes.size()] + Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0)
		var tween := fx.create_tween()
		tween.tween_interval(0.045 * i)
		tween.tween_callback(func() -> void:
			fx._tracer(from, to, GOLD)
			fx._sparks(to, from, GOLD))


## 聖盾: 味方の全体を包む大きな光の円屋根が、地面から膨らんで消える。
static func _dome(scene: Scene) -> void:
	var fx := scene.fx
	var points := scene.ally_points()
	var center := Scene.center(points)
	var radius := 2.0
	for at in points:
		radius = maxf(radius, Vector2(at.x - center.x, at.z - center.z).length() + 1.4)
	var material := fx._material(Color(Color("9fd8ff"), 0.16))
	var dome: MeshInstance3D = fx._add(fx._ball(), material, center)
	dome.scale = Vector3(radius * 2.0, 0.1, radius * 2.0)
	var tween := fx.create_tween()
	tween.tween_property(dome, "scale", Vector3(radius * 2.0, radius * 1.1, radius * 2.0), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_interval(0.2)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.25)
	tween.tween_callback(dome.queue_free)
	fx._ring(center + Vector3(0.0, 0.06, 0.0), Color(HOLY, 0.5), radius * 0.5, radius * 2.2, 0.5)


## 帰還: 本陣へ、空から細い光が降りて地面に届き、光の粒が昇る。
static func _beam(scene: Scene) -> void:
	var fx := scene.fx
	var at := scene.base if scene.base != Vector3.INF else scene.leader()
	var material := fx._material(Color(HOLY, 0.75))
	var beam: MeshInstance3D = fx._add(fx._column(), material, at + Vector3(0.0, 9.0, 0.0))
	beam.scale = Vector3(0.5, 0.1, 0.5)
	var tween := fx.create_tween()
	tween.tween_property(beam, "scale", Vector3(0.5, 9.0, 0.5), 0.25).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(beam, "position:y", at.y + 4.5, 0.25).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		fx._ring(at + Vector3(0.0, 0.06, 0.0), HOLY, 0.5, 4.0, 0.45)
		fx._rise(at, HOLY))
	tween.tween_property(beam, "scale:x", 0.05, 0.4)
	tween.parallel().tween_property(beam, "scale:z", 0.05, 0.4)
	tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.4)
	tween.tween_callback(beam.queue_free)


## 星落とし: 大きな星が空から斜めに尾を引いて落ち、狙ったマスで大きく弾ける。
static func _star(scene: Scene) -> void:
	var fx := scene.fx
	var at := scene.target if scene.target != Vector3.INF else scene.leader()
	var start := at - scene.forward * 5.0 + Vector3(2.0, 9.0, 0.0)
	var material := fx._material(Color("fff6d0"))
	var star: MeshInstance3D = fx._add(fx._ball(), material, start)
	star.scale = Vector3.ONE * 0.8
	var halo: MeshInstance3D = fx._add(fx._ball(), fx._material(Color(Color("c9a6ff"), 0.45)), Vector3.ZERO, star)
	halo.scale = Vector3.ONE * 2.2
	var tween := fx.create_tween()
	tween.tween_property(star, "position", at + Vector3(0.0, 0.3, 0.0), 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		fx._burst(at + Vector3(0.0, 0.5, 0.0), Color("fff6d0"), 4.2, 0.4)
		fx._ring(at + Vector3(0.0, 0.06, 0.0), Color("c9a6ff"), 0.8, 6.5, 0.4)
		fx._ring(at + Vector3(0.0, 0.06, 0.0), GOLD, 0.4, 4.0, 0.35))
	tween.tween_callback(star.queue_free)
	for i in 5:
		var spark_from := start.lerp(at, 0.2 * i) + Vector3(0.0, 0.5, 0.0)
		fx._projectile(spark_from, at, 0.06 * i, 0.4 - 0.06 * i, Color("c9a6ff"), true)


## 大縫い留め: 相手の兵を、画面の左から順に、1 本の光の糸がつないで走る。
static func _thread(scene: Scene) -> void:
	var fx := scene.fx
	var foes := scene.foe_points()
	var camera := fx.get_viewport().get_camera_3d() if fx.is_inside_tree() else null
	foes.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return camera.unproject_position(a).x < camera.unproject_position(b).x if camera != null else a.x < b.x)
	var step := minf(0.09, 0.6 / maxf(foes.size(), 1.0))
	for i in range(1, foes.size()):
		var from := foes[i - 1] + Vector3(0.0, 0.4, 0.0)
		var to := foes[i] + Vector3(0.0, 0.4, 0.0)
		var tween := fx.create_tween()
		tween.tween_interval(step * i)
		tween.tween_callback(func() -> void:
			fx._tracer(from, to, THREAD)
			fx._ring(to - Vector3(0.0, 0.34, 0.0), THREAD, 1.6, 0.6, 0.3))
	if foes.size() == 1:
		fx._ring(foes[0] + Vector3(0.0, 0.06, 0.0), THREAD, 2.0, 0.6, 0.4)


## 鬨の声: 将から火の色の輪が 3 つ続けて広がり、味方の全員の足元から火が立つ。
static func _warcry(scene: Scene) -> void:
	var fx := scene.fx
	var at := scene.leader() + Vector3(0.0, 0.06, 0.0)
	for i in 3:
		var wave := fx.create_tween()
		wave.tween_interval(0.14 * i)
		wave.tween_callback(func() -> void: fx._ring(at, Color(FIRE, 0.5), 1.0, 8.0 + 2.0 * i, 0.5))
	for unit_at in scene.ally_points():
		var flare := fx.create_tween()
		flare.tween_interval(0.3)
		flare.tween_callback(func() -> void: fx._pillar(unit_at, FIRE, 0.45, 2.2, 0.45))


## 聖域の砦: 将の足元に、聖なる大きな円が描かれ、白い柱が立つ。
static func _sanctum(scene: Scene) -> void:
	var fx := scene.fx
	var at := scene.leader()
	fx._ring(at + Vector3(0.0, 0.06, 0.0), HOLY, 0.5, 7.0, 0.7)
	fx._ring(at + Vector3(0.0, 0.08, 0.0), GOLD, 0.3, 4.5, 0.6)
	fx._pillar(at, HOLY, 1.6, 5.0, 0.75)
