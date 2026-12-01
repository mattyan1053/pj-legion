extends "res://game/battle_screen/screen_input.gd"
## 対戦の場面のキーボードだけの操作（docs/keyboard.md の「対戦」）: 盤のマスを選ぶ枠と、画面のボタン（帯・駒のそばのメニュー・手札）。
## - 矢印: 盤のマスの枠を動かす（画面の上下左右に合わせる。カメラの向きを回しても同じ）。枠が画面の端へ寄ったら、カメラが追う。
##   最初の 1 回は、選んでいる駒か、まだ動いていない味方の駒のマスに出す。マウスを乗せたのと同じに、範囲・予測・マスの説明が出る。
## - Enter: 枠があれば、そのマスを押す（クリックと同じ）。帯のボタンを選んでいれば、それを押す。どちらも無ければ、ターン終了（前から）。
## - Tab / Shift+Tab: 帯・駒のそばのメニュー・手札のボタンを順に選ぶ（key_nav.gd。乗せたときの説明も出る）。
## - Esc: 帯のボタンを選んでいればやめる。戻すもの（選んでいる駒・対象の選択）があれば戻す。枠だけなら枠を消す。何も無ければメニュー（前から）。
## - マウスを動かしたら、枠とボタンの選びをやめる。
## 視点の平行移動は WASD（矢印は枠に使う）。


const KeyNav := preload("res://game/key_nav.gd")
const CardKeys := preload("res://game/card_keys.gd")

## 枠のマスがこの割合より画面の端に寄ったら、カメラを寄せる（上下・左右の両端）。
const KEY_VIEW_EDGE := 0.15

## キーで動かしている盤のマス（無ければ NO_CELL）。
var _key_cell := NO_CELL
## 帯・メニュー・手札のボタンを選ぶ道具（最初のキーで作る）。
var _hud_keys: KeyNav


func _input(event: InputEvent) -> void:
	if CardKeys.is_pointer_move(event):
		_drop_keys()


func _unhandled_input(event: InputEvent) -> void:
	if not _keys_usable() or not (event is InputEventKey and event.pressed):
		super(event)
		return
	var key := event as InputEventKey
	var step := _arrow(key.physical_keycode)
	if step != Vector2.ZERO:
		get_viewport().set_input_as_handled()
		hud_keys().clear()
		move_key_cell(step)
		return
	match key.physical_keycode:
		KEY_TAB:
			get_viewport().set_input_as_handled()
			if _key_cell != NO_CELL:
				hover(NO_CELL)  # ボタンへ移ったら、マウスが帯の上へ行ったのと同じに、盤のマスの説明をやめる（枠のマスは覚えておく）
			hud_keys().input(event)
			return
		KEY_ENTER, KEY_KP_ENTER:
			if key.echo:
				return
			if hud_keys().current() != null:
				get_viewport().set_input_as_handled()
				hud_keys().input(event)
				return
			if _key_cell != NO_CELL:
				get_viewport().set_input_as_handled()
				click_cell(_key_cell)
				return
		KEY_ESCAPE:
			if key.echo:
				return
			if hud_keys().current() != null:
				get_viewport().set_input_as_handled()
				hud_keys().clear()
				return
			if _key_cell != NO_CELL:
				get_viewport().set_input_as_handled()
				if not cancel():
					_drop_keys()
				return
	super(event)


## 盤のマスの枠を、画面の向き way（上が (0, -1)）へ 1 マス動かす。枠が無ければ、出すだけ。
func move_key_cell(way: Vector2) -> void:
	var before := _key_cell
	if _key_cell == NO_CELL:
		_key_cell = _key_start()
	else:
		_key_cell = (_key_cell + board_step(way, _rig.rotation.y)).clamp(Vector2i.ZERO, battle.board.size - Vector2i.ONE)
	hover(_key_cell)
	_board_view.set_key_frame(_key_cell)
	_keep_in_view(_key_cell)
	if _key_cell != before:
		context.play_sound(&"ui_move")


## キーで動かしている盤のマス（無ければ NO_CELL。検査とスクリーンショットの道具用）。
func key_cell() -> Vector2i:
	return _key_cell


## 帯・メニュー・手札のボタンを選ぶ道具（検査とスクリーンショットの道具用にも）。
func hud_keys() -> KeyNav:
	if _hud_keys == null:
		_hud_keys = KeyNav.new(_hud)
		_hud_keys.start = _hud.first_menu_button  # 駒のそばのメニューが出ていれば、その最初の項目から
	return _hud_keys


## 画面の向き way（上が (0, -1)、右が (1, 0)）を、カメラの向き yaw（ラジアン）のときの盤の 1 マスの向きにする。ノードに依存しない。
static func board_step(way: Vector2, yaw: float) -> Vector2i:
	var world := Vector3(way.x, 0.0, way.y).rotated(Vector3.UP, yaw)
	if absf(world.x) >= absf(world.z):
		return Vector2i(signi(roundi(world.x * 1000.0)), 0)
	return Vector2i(0, signi(roundi(world.z * 1000.0)))


## キーで盤を触れる間か（重なる画面・途中の台詞・対戦の始めの知らせ・決着のあとは、前からの受け方のまま）。
func _keys_usable() -> bool:
	return not context.overlays.is_open() and not _talk.is_holding() and not _hud.notice_open() and not battle.is_over() and not _replaying


## 最初に枠を出すマス: 選んでいる駒、見ている駒、マウスの下、まだ動いていない味方の駒、盤の真ん中の順。
func _key_start() -> Vector2i:
	for id: int in [_ui.selected_id, _ui.inspected_id]:
		var unit := battle.unit_by_id(id) if id != 0 else null
		if unit != null:
			return unit.cell
	if _hover_cell != NO_CELL:
		return _hover_cell
	for unit: Unit in battle.units:
		if unit.side == battle.phase and _can_select(unit):
			return unit.cell
	return battle.board.size / 2


## 枠のマスが画面の端（外から KEY_VIEW_EDGE の帯）へ寄ったら、カメラをそこへ寄せる。
func _keep_in_view(cell: Vector2i) -> void:
	var camera: Camera3D = _rig.camera
	var point := BoardView.cell_center(cell)
	var screen := get_viewport().get_visible_rect()
	var edge := screen.size * KEY_VIEW_EDGE
	var inner := screen.grow_individual(-edge.x, -edge.y, -edge.x, -edge.y)
	if camera.is_position_behind(point) or not inner.has_point(camera.unproject_position(point)):
		_rig.focus_on(point)


## 盤を作り直したら（新しい対戦・マップの替え・同じマップで再戦・リプレイ）、前の盤の枠のマスとボタンの選びを持ち越さない
## （持ち越すと、見えない枠のマスを次の Enter が押す。盤が小さくなれば、盤の外のマス）。
func _build_stage() -> void:
	super()
	_drop_keys()


## 枠とボタンの選びをやめる（マウスに持ち替えた、Esc）。
func _drop_keys() -> void:
	if _hud_keys != null:
		_hud_keys.clear()
	if _key_cell != NO_CELL:
		_key_cell = NO_CELL
		hover(NO_CELL)
		_board_view.set_key_frame(NO_CELL)


static func _arrow(code: Key) -> Vector2:
	match code:
		KEY_UP:
			return Vector2.UP
		KEY_DOWN:
			return Vector2.DOWN
		KEY_LEFT:
			return Vector2.LEFT
		KEY_RIGHT:
			return Vector2.RIGHT
	return Vector2.ZERO
