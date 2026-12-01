extends "res://tests/base_test.gd"
## 必殺の見せ場（docs/battle-view.md の「必殺の見せ場」）: どの必殺技・必殺の札にも技の動きと音があり、帯の大きさは中身で変わらず、
## 技の名前は帯に収まる。再生では、見せ場の帯 → 技の動き → 効果の順に出て、終わったら黒い帯が上がる。スキップでは見せない。

const UiTheme := preload("res://game/ui_theme.gd")
const BattleHud := preload("res://game/battle_hud.gd")
const BattleEffects := preload("res://game/battle_effects.gd")
const FinisherMoves := preload("res://game/finisher_moves.gd")
const FinisherCutIn := preload("res://game/finisher_cut_in.gd")
const SoundCatalog := preload("res://game/sound_catalog.gd")
const Names := preload("res://game/names.gd")
const OrbitCamera := preload("res://game/orbit_camera.gd")

const COLORS: Array[Color] = [Color.BLUE, Color.RED, Color.GRAY]


func _specials() -> Array[int]:
	var cards: Array[int] = []
	for card in Card.all():
		if Card.is_special(card):
			cards.append(card)
	return cards


## どの必殺の札にも技の動きの音があり、必殺技はどれも同じ名前の札の動きに結び付いている。音は音の表にある。
func test_every_special_and_ult_has_a_move() -> void:
	var Playback: GDScript = load("res://game/battle_playback.gd")
	var cards := _specials()
	assert_eq(cards.size(), 14, "必殺の札の数が変わった（技の動きを足す）")
	for card in cards:
		assert_true(FinisherMoves.SOUNDS.has(card), "技の動きの音が無い: %s" % Card.key(card))
		assert_true(SoundCatalog.EFFECTS.has(FinisherMoves.SOUNDS.get(card, &"")), "音の表に無い: %s" % Card.key(card))
	assert_eq(FinisherMoves.SOUNDS.size(), cards.size())
	for ult: int in Ult.Id.values():
		assert_true(Playback.ULT_MOVES.has(ult), "必殺技に技の動きが無い: %d" % ult)
		assert_true(Card.is_special(Playback.ULT_MOVES.get(ult, -1)), "必殺技の動きが必殺の札でない: %d" % ult)
	assert_true(SoundCatalog.EFFECTS.has(&"finisher"))


## どの技の動きも、味方・相手・将・本陣が揃っていても、何も無くても、止まらずに出て、消えたら何も残さない。
func test_every_move_plays_and_cleans_up() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var stage := Node3D.new()
	tree.root.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.look_at_from_position(Vector3(4, 12, 14), Vector3(4, 0, 4))
	var fx := BattleEffects.new()
	stage.add_child(fx)
	var full := FinisherMoves.Scene.new()
	full.fx = fx
	full.color = Color.BLUE
	for i in 4:
		var ally := Node3D.new()
		ally.position = Vector3(i + 0.5, 0.0, 7.5)
		stage.add_child(ally)
		full.allies.append(ally)
		var foe := Node3D.new()
		foe.position = Vector3(i + 1.5, 0.0, 1.5)
		stage.add_child(foe)
		full.foes.append(foe)
	full.acted = [full.allies[0]]
	full.king = full.allies[0].position
	full.foe_king = full.foes[0].position
	full.base = Vector3(0.5, 0.0, 8.5)
	full.target = full.foes[1].position
	full.forward = Vector3(0, 0, -1)
	var empty := FinisherMoves.Scene.new()
	empty.fx = fx
	await tree.process_frame  # 木に入るのを待つ
	Engine.time_scale = 4.0
	for scene: FinisherMoves.Scene in [full, empty]:
		for card in _specials():
			FinisherMoves.play(card, scene)
			assert_false(FinisherMoves.focus_points(card, scene).is_empty(), "カメラに収める点が無い: %s" % Card.key(card))
	await tree.create_timer(1.6).timeout
	Engine.time_scale = 1.0
	assert_eq(fx.get_child_count(), 0, "技の動きの形が残った")
	for i in full.allies.size():
		assert_true(full.allies[i].position.is_equal_approx(Vector3(i + 0.5, 0.0, 7.5)), "総員突撃で踏み出した駒が戻らない")
	stage.free()



## 再攻撃命令のカメラは、角笛の輪の出る将を真ん中にし、行動を終えた兵まで収める（味方の真ん中に寄せると、将が手札の欄の下に隠れた）。
func test_the_second_wave_frames_the_king_and_the_acted() -> void:
	var scene := FinisherMoves.Scene.new()
	var king := Node3D.new()
	king.position = Vector3(5.5, 0.0, 12.5)
	var far := Node3D.new()
	far.position = Vector3(3.5, 0.0, 2.5)
	scene.allies = [king, far]
	scene.acted = [far]
	scene.king = king.position
	var points := FinisherMoves.focus_points(Card.Id.SECOND_WAVE, scene)
	var low := points[0]
	var high := points[0]
	for at in points:
		low = low.min(at)
		high = high.max(at)
	assert_true(((low + high) / 2.0).is_equal_approx(king.position), "将が真ん中に来ない")
	assert_true(points.has(far.position), "行動を終えた兵が収まらない")
	king.free()
	far.free()

## 見せ場の帯の大きさは、技の名前・札の有無では変わらない。どの技の名前も、帯に切れずに収まる（3 つの画面の大きさ）。
func test_the_band_is_steady_and_every_name_fits() -> void:
	UiTheme.install()
	var cut := FinisherCutIn.new()
	for screen: Vector2 in [Vector2(1280, 720), Vector2(1720, 720), Vector2(2560, 1440)]:
		cut.size = screen
		var names: Array[String] = []
		for card in _specials():
			names.append(Names.card(card))
		for ult: int in Ult.Id.values():
			names.append(Names.ult(Ults.by_id(ult)))
		var band := Rect2()
		for name in names:
			for card: int in [-1, Card.Id.STARFALL]:
				cut.open(name, "プレイヤー2　必殺の札", Color.RED, UnitKind.Army.FANTASY, [UnitKind.Id.KING, 1, false, &""], card)
				await settle(cut)
				if band == Rect2():
					band = cut.band_rect()
				assert_eq(cut.band_rect(), band, "帯の大きさが中身で変わった: %s" % name)
				var title: Label = cut._title
				var font := title.get_theme_font("font")
				var width := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, title.get_theme_font_size("font_size")).x
				assert_true(width <= title.size.x, "%s で技の名前が帯に収まらない: %s（%d > %d）" % [screen, name, width, title.size.x])
				assert_true(title.position.y >= band.position.y and title.position.y + title.size.y <= band.end.y + 1.0, "名前が帯の外: %s" % name)
	cut.free()


func _rig_battle() -> Battle:
	var battle := Battle.new(Board.new(Vector2i(6, 8)))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(2, 7))
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, Vector2i(3, 6))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(2, 0))
	return battle


## 再生の土台（帯と演出の起点と駒の見た目。カメラは rig を渡したときだけ）を作る。sounds に鳴らした音の名前が入る。
func _playback(battle: Battle, sounds: Array, rig: OrbitCamera = null) -> Array:
	var Playback: GDScript = load("res://game/battle_playback.gd")
	var ReplayBoard: GDScript = load("res://game/replay_board.gd")
	var tree := Engine.get_main_loop() as SceneTree
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup(COLORS)
	tree.root.add_child(hud)
	var stage := Node3D.new()
	tree.root.add_child(stage)
	var fx := BattleEffects.new()
	stage.add_child(fx)
	var UnitView: GDScript = load("res://game/unit_view.gd")
	var views := {}
	for unit in battle.units:
		var view: Node3D = UnitView.new()
		stage.add_child(view)
		view.setup(unit.kind, COLORS[unit.side], unit.hp, unit.max_hp())
		view.position = Vector3(unit.cell.x + 0.5, 0.0, unit.cell.y + 0.5)
		views[unit.id] = view
	var playback: Node = Playback.new()
	stage.add_child(playback)
	if rig != null:
		stage.add_child(rig)
	playback.setup(stage, views, rig, hud, fx, null, COLORS, {}, {})
	playback.replay = ReplayBoard.of(battle)
	playback.side_name = func(side: int) -> String: return "P%d" % (side + 1)
	playback.refresh_status = func(_turn: int, _phase: int) -> void: pass
	playback.play_sound = func(name: StringName) -> void: sounds.append(name)
	return [playback, hud, stage]


## 必殺技: 見せ場の帯（将の姿と技の名前）→ 技の動き → 効果の順に出て、終わったら黒い帯が上がる。音は帯・名前・技の動きの順。
func test_an_ult_plays_the_finisher_then_the_effects() -> void:
	var battle := _rig_battle()
	var sounds := []
	var parts := _playback(battle, sounds)
	await (Engine.get_main_loop() as SceneTree).process_frame  # 木に入るのを待つ
	var playback: Node = parts[0]
	var hud: BattleHud = parts[1]
	var cut: FinisherCutIn = hud.finisher()
	var seen := {"band": false, "title": []}
	var watch := func() -> void:
		if cut.is_band_shown():
			seen["band"] = true
			seen["title"] = cut.texts()
			seen["figure"] = cut.shown_figure()
	(Engine.get_main_loop() as SceneTree).process_frame.connect(watch)
	Engine.time_scale = 4.0
	var events: Array[BattleEvent] = [UltUsedEvent.new(Unit.Side.PLAYER1, Ult.Id.ALL_OUT_ASSAULT)]
	for unit in battle.units:
		if unit.side == Unit.Side.PLAYER1:
			events.append(StatusAppliedEvent.new(unit.id, Status.Type.ASSAULT, 1))
	await playback.play_all(events)
	await (Engine.get_main_loop() as SceneTree).create_timer(0.4).timeout
	Engine.time_scale = 1.0
	(Engine.get_main_loop() as SceneTree).process_frame.disconnect(watch)
	assert_true(seen["band"], "見せ場の帯が出ない")
	assert_eq(seen["title"], ["P1　必殺技", Names.ult(Ults.by_id(Ult.Id.ALL_OUT_ASSAULT))])
	assert_eq((seen.get("figure", []) as Array).slice(0, 2), [UnitKind.Id.KING, Unit.Side.PLAYER1], "将の姿が立たない")
	assert_eq(playback.finisher_shown, [Card.Id.ASSAULT] as Array[int])
	assert_eq(playback.played.get(StatusAppliedEvent, 0), 2, "効果を見せない")
	assert_eq(sounds.slice(0, 3), [&"finisher", &"ult", &"hit_slam"], "音の順が違う")
	assert_false(cut.visible, "終わっても黒い帯が残る")
	hud.free()
	parts[2].free()


## 必殺の札も同じ見せ場（帯に札の顔）。相手の番のスキップの間は、見せ場を出さない。
func test_a_special_card_plays_the_finisher_unless_skipped() -> void:
	var battle := _rig_battle()
	for skip: bool in [false, true]:
		var sounds := []
		var parts := _playback(battle, sounds)
		await (Engine.get_main_loop() as SceneTree).process_frame  # 木に入るのを待つ
		var playback: Node = parts[0]
		var hud: BattleHud = parts[1]
		playback.skipping = skip
		Engine.time_scale = 4.0
		var events: Array[BattleEvent] = [CardPlayedEvent.new(Unit.Side.PLAYER2, Card.Id.WARCRY, 0, Board.NO_CELL, Board.NO_CELL, 0)]
		await playback.play_all(events)
		await (Engine.get_main_loop() as SceneTree).create_timer(0.4).timeout
		Engine.time_scale = 1.0
		assert_eq(playback.finisher_shown, [] as Array[int] if skip else [Card.Id.WARCRY] as Array[int], "スキップ %s" % skip)
		assert_eq(sounds.has(&"finisher"), not skip)
		assert_false(hud.finisher().visible, "終わっても黒い帯が残る")
		hud.free()
		parts[2].free()


## 見せ場の間はカメラが寄って引くが、見せ終えたら（相手の番のスキップで途中から飛ばしても）、見せ場の前の距離に戻る。
func test_the_camera_distance_comes_back_after_the_finisher() -> void:
	var battle := _rig_battle()
	var tree := Engine.get_main_loop() as SceneTree
	for skip_after: float in [-1.0, 0.1, 1.4]:  # 飛ばさない / 帯の途中で / 技の動きの途中で
		var rig := OrbitCamera.new()
		var parts := _playback(battle, [], rig)
		await tree.process_frame
		var playback: Node = parts[0]
		rig.zoom_to(20.0)
		var seen := [20.0]
		var events: Array[BattleEvent] = [CardPlayedEvent.new(Unit.Side.PLAYER2, Card.Id.WARCRY, 0, Board.NO_CELL, Board.NO_CELL, 0)]
		for unit in battle.units:
			if unit.side == Unit.Side.PLAYER2:
				events.append(StatusAppliedEvent.new(unit.id, Status.Type.RESOLVE, 1))
		var done := [false]
		var run := func() -> void:
			await playback.play_all(events)
			done[0] = true
		Engine.time_scale = 4.0
		run.call()
		var started := Time.get_ticks_msec()
		var waited := 0.0  # 実の秒（コマの数ではなく時計で測る。コマの速さに依らず、飛ばす所が見せ場の同じ段に来る）
		while not done[0] and waited < 20.0:
			await tree.process_frame
			waited = (Time.get_ticks_msec() - started) / 1000.0
			if not is_equal_approx(rig.target_distance(), 20.0):
				seen.append(rig.target_distance())
			if skip_after >= 0.0 and not playback.skipping and waited * Engine.time_scale >= skip_after:
				playback.skipping = true
		Engine.time_scale = 1.0
		assert_true(done[0], "見せ場が終わらない（飛ばし %s）" % skip_after)
		if skip_after < 0.0:
			assert_true(seen.size() > 1, "見せ場の間にカメラが動かない")
		assert_between(rig.target_distance(), 19.99, 20.01, "カメラの距離が戻らない（飛ばし %s）" % skip_after)
		assert_false(parts[1].finisher().visible, "黒い帯が残る（飛ばし %s）" % skip_after)
		parts[1].free()
		parts[2].free()
