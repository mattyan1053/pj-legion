extends Control
## 初期位置を決める盤の縮図（docs/player-loadout.md の「置けるマス」、docs/story.md の「出撃準備」、docs/battle-view.md の「対戦設定」）。
## 出撃準備の左の縮図と、対戦設定の「初期位置」の窓が使う。
##
## - 盤（map_card.gd）に、置けるマス（Deployment.zone）を陣営の色で縁取り、駒を描く（決める側の駒はアイコン、ほかは点）。
## - 決める側の駒を押すと選ぶ（金の縁）。続けて置けるマスを押すと、そこへ置く（駒がいれば入れ替える）。もう一度押すか右クリックで選ぶのをやめる。
## - 置き方は、本陣からのずれを部隊の並びの順に持つ（MatchSetup.placements。offsets）。reset でいつもの置き方（おまかせ）へ戻す。
## - read_only なら、見せるだけ（部隊も位置も決まっている話）。
## - 選んでいる駒は、大きく描いて金の縁で囲む。マウスを乗せた駒と選んでいる駒には、縮図の上に名前の札を出す
##   （アイコンだけでは誰か分かりにくい。詳しくは横の欄 deploy_note.gd）。

const MapCard := preload("res://game/map_card.gd")
const UnitIcons := preload("res://game/unit_icons.gd")
const Palette := preload("res://game/ui_palette.gd")
const Names := preload("res://game/names.gd")
const KeyNav := preload("res://game/key_nav.gd")

## 置き方が変わった（offsets() で読む）。
signal changed
## 選んでいる駒か、マウスを乗せている駒が替わった（focused_unit() で読む）。
signal focus_changed

## 1 マスの大きさ（縮図の絵の px。表示は control の大きさに合わせて拡げる）。
const IMAGE_CELL := 8
## 作戦図の額: 盤の外へ出す目盛りの長さ（px。5 マスごとに長く）と、四隅の鉤の長さ。額は control の外（入れ物の余白）に描く。
const TICK := 4.0
const TICK_LONG := 7.0
const FRAME_CORNER := 16.0
## 駒の名前の札の文字の大きさと、文字の周りの余白（px）。
const NAME_TAG_FONT := 13
const NAME_TAG_PAD := 4.0

var read_only := false

var _battle: Battle
var _side := Unit.Side.PLAYER1
var _zone: Array[Vector2i] = []
var _defaults: Array[Vector2i] = []
var _cells: Array[Vector2i] = []
var _kinds: Array[UnitKind.Id] = []
## 決める側の駒（部隊の並びの順。_cells と同じ並び）。能力値を読むため。
var _units: Array[Unit] = []
## マウスを乗せているマス（盤の外なら NO_CELL）と、そこにいる駒（_cells の添字。いなければ -1）。
## 駒を動かすとマスの駒が替わるので、置き方が変わるたびに _hover_at から引き直す（_rehover）。
var _hover_at := Deployment.NO_CELL
var _hovered := -1
var _team_colors: Array[Color] = []
var _texture: Texture2D
var _selected := -1
## キーボードで動かしているマス（docs/keyboard.md）。NO_CELL なら、キーで動かしていない。
var _key_cell := Deployment.NO_CELL


func _init() -> void:
	# 画面のキーで選んで Enter で、縮図の中をキーで動かし始める（矢印でマス、Enter で押す、Esc でやめる）。
	set_meta(KeyNav.PRESS, start_keys)


## キーボードで縮図を動かし始める。最初は、決める側の最初の駒のマス。見せるだけの縮図では何もしない。
func start_keys() -> void:
	if read_only or _battle == null:
		return
	_key_cell = _cells[0] if not _cells.is_empty() else Vector2i(_battle.board.size / 2)
	hover_cell(_key_cell)
	queue_redraw()


## キーボードで縮図を動かしているか。
func is_keying() -> bool:
	return _key_cell != Deployment.NO_CELL


## キーボードで動かしているマス（検査用）。
func key_cell() -> Vector2i:
	return _key_cell


## キーボードで動かすのをやめる。
func stop_keys() -> void:
	if _key_cell == Deployment.NO_CELL:
		return
	_key_cell = Deployment.NO_CELL
	hover_cell(Deployment.NO_CELL)
	queue_redraw()


## キーで動かしている間の矢印と Enter（受けたら真）。Esc は持ち主が受ける（駒を選んでいればやめ、なければ stop_keys）。
func key_input(event: InputEvent) -> bool:
	if _key_cell == Deployment.NO_CELL or not (event is InputEventKey and event.pressed):
		return false
	var step := Vector2i.ZERO
	match (event as InputEventKey).physical_keycode:
		KEY_UP:
			step = Vector2i.UP
		KEY_DOWN:
			step = Vector2i.DOWN
		KEY_LEFT:
			step = Vector2i.LEFT
		KEY_RIGHT:
			step = Vector2i.RIGHT
		KEY_ENTER, KEY_KP_ENTER:
			if not event.echo:
				press_cell(_key_cell)
			return true
		KEY_TAB:
			stop_keys()  # ほかのボタンへ移る（Tab は画面の側が受ける）
			return false
		_:
			return false
	var board: Vector2i = _battle.board.size
	_key_cell = (_key_cell + step).clamp(Vector2i.ZERO, board - Vector2i.ONE)
	hover_cell(_key_cell)
	queue_redraw()
	return true


## battle: いまの置き方で作った、始まる前の対戦（MatchSetup.create_battle）。defaults: 人が決めない、いつもの置き方の駒のマス（部隊の並びの順）。
## side: 決める側。scenario_cells: 戦いの定義の初期位置（置けるマスのもと）。
func setup(battle: Battle, side: Unit.Side, defaults: Array[Vector2i], scenario_cells: Array[Vector2i], look: StringName, team_colors: Array[Color]) -> void:
	_battle = battle
	_side = side
	_team_colors = team_colors
	_kinds.clear()
	_cells.clear()
	_units.clear()
	for unit: Unit in battle.units:
		if unit.side == side and unit.kind != UnitKind.Id.KING:
			_kinds.append(unit.kind)
			_cells.append(unit.cell)
			_units.append(unit)
	_defaults = defaults.duplicate()
	_zone = Deployment.zone(battle, side, scenario_cells, _kinds.size())
	_texture = ImageTexture.create_from_image(MapCard.draw(battle.board, look, team_colors, IMAGE_CELL))
	_selected = -1
	_hover_at = Deployment.NO_CELL
	_hovered = -1
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()
	focus_changed.emit()


## いまの置き方（本陣からのずれ。部隊の並びの順）。いつもの置き方と同じなら空（MatchSetup.placements に渡す）。
func offsets() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if _cells == _defaults:
		return result
	var hq := _battle.board.hq_cells[_side]
	for cell in _cells:
		result.append(cell - hq)
	return result


## いつもの置き方（おまかせ）へ戻す。
func reset() -> void:
	_cells = _defaults.duplicate()
	_selected = -1
	_rehover()
	queue_redraw()
	changed.emit()
	focus_changed.emit()


func is_default() -> bool:
	return _cells == _defaults


## 置けるマス・駒のマス（部隊の並びの順）・選んでいる駒（検査用）。
func zone() -> Array[Vector2i]:
	return _zone.duplicate()


func unit_cells() -> Array[Vector2i]:
	return _cells.duplicate()


func selected() -> int:
	return _selected


## 横の欄に出す駒: 選んでいる駒、選んでいなければマウスを乗せている駒。どちらも無ければ null。
func focused_unit() -> Unit:
	var index := _selected if _selected != -1 else _hovered
	return _units[index] if index >= 0 and index < _units.size() else null


## 並びの最初の駒（ふつうは将。駒がいなければ null）。横の欄が、選ぶ前に出す。
func lead_unit() -> Unit:
	return _units[0] if not _units.is_empty() else null


## unit が、いまの縮図の駒か（部隊を替えると、駒は作り直される）。
func has_unit(unit: Unit) -> bool:
	return _units.has(unit)


## 決める側の陣営の色。
func team_color() -> Color:
	return _team_colors[_side] if _side < _team_colors.size() else Palette.TEXT


## マス cell にマウスを乗せる（マウスと同じ。検査用にも）。駒のいないマスなら、乗せている駒は無し。
func hover_cell(cell: Vector2i) -> void:
	_hover_at = cell
	if _rehover():
		queue_redraw()
		focus_changed.emit()


## マウスを乗せているマスの駒を、いまの置き方で引き直す。替わったか。
func _rehover() -> bool:
	var index := _cells.find(_hover_at) if _battle != null and _hover_at != Deployment.NO_CELL else -1
	if index == _hovered:
		return false
	_hovered = index
	return true


## マス cell を押す（マウスと同じ。検査用にも）。
func press_cell(cell: Vector2i) -> void:
	if read_only or _battle == null:
		return
	var index := _cells.find(cell)
	if _selected == -1:
		if index != -1:
			_selected = index
	elif index == _selected:
		_selected = -1
	elif index != -1:
		# ほかの駒と入れ替える。
		_cells[index] = _cells[_selected]
		_cells[_selected] = cell
		_selected = -1
		changed.emit()
	elif _zone.has(cell) and _is_free(cell):
		_cells[_selected] = cell
		_selected = -1
		changed.emit()
	else:
		_selected = -1
	_rehover()
	queue_redraw()
	focus_changed.emit()


## 選ぶのをやめる（やめるものがあれば真）。
func cancel() -> bool:
	if _selected == -1:
		return false
	_selected = -1
	queue_redraw()
	focus_changed.emit()
	return true


## 画面の座標 at（この control の中）のマス。盤の外なら NO_CELL。
func cell_at(at: Vector2) -> Vector2i:
	var rect := _board_rect()
	if not rect.has_point(at) or _battle == null:
		return Deployment.NO_CELL
	var cell_px := rect.size.x / _battle.board.size.x
	return Vector2i(((at - rect.position) / cell_px).floor())


## マス cell の真ん中（この control の中の座標）。検査用。
func cell_center(cell: Vector2i) -> Vector2:
	var rect := _board_rect()
	var cell_px := rect.size.x / _battle.board.size.x
	return rect.position + (Vector2(cell) + Vector2(0.5, 0.5)) * cell_px


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		hover_cell(Deployment.NO_CELL)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if (event as InputEventMouseMotion).relative != Vector2.ZERO:
			stop_keys()  # マウスに持ち替えた
		# 押せるマス（決める側の駒、選んでいる駒の行き先）の上では、指の形のカーソル。
		var at := cell_at(event.position)
		hover_cell(at)
		var pressable := not read_only and _battle != null and (_cells.has(at) or (_selected != -1 and _zone.has(at) and _is_free(at)))
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if pressable else Control.CURSOR_ARROW
		return
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index == MOUSE_BUTTON_LEFT and not read_only:
		var cell := cell_at(event.position)
		if cell != Deployment.NO_CELL:
			press_cell(cell)
			accept_event()
	elif event.button_index == MOUSE_BUTTON_RIGHT and cancel():
		accept_event()


## 空いているマスか（決める側の駒は、いまの置き方の位置で見る。ほかの駒は対戦のまま）。
func _is_free(cell: Vector2i) -> bool:
	if _cells.has(cell):
		return false
	var unit := _battle.unit_at(cell)
	return unit == null or (unit.side == _side and unit.kind != UnitKind.Id.KING)


func _board_rect() -> Rect2:
	if _battle == null:
		return Rect2()
	var board := Vector2(_battle.board.size)
	var cell_px := minf(size.x / board.x, size.y / board.y)
	var drawn := board * cell_px
	return Rect2((size - drawn) / 2.0, drawn)


func _draw() -> void:
	if _battle == null:
		return
	var rect := _board_rect()
	var cell_px := rect.size.x / _battle.board.size.x
	draw_texture_rect(_texture, rect, false)
	_draw_grid(rect, cell_px)
	var color: Color = _team_colors[_side]
	var choosing := _selected != -1
	for cell in _zone:
		var box := Rect2(rect.position + Vector2(cell) * cell_px, Vector2.ONE * cell_px)
		draw_rect(box, Color(color, 0.32 if choosing else 0.2))
		draw_rect(box.grow(-1.0), Color(color.lightened(0.4), 0.9), false, 2.0)
	# 本陣は、陣営の色の旗。
	for side in _battle.board.hq_cells.size():
		_draw_flag(rect.position + (Vector2(_battle.board.hq_cells[side]) + Vector2(0.5, 0.5)) * cell_px, cell_px, _team_colors[side])
	# ほかの駒（相手、中立）は点。大きい魔物（docs/big-monsters.md）は、占めるマス全体を囲む角の丸い札と、真ん中の大きい点。
	for unit: Unit in _battle.units:
		if unit.side == _side or unit.kind == UnitKind.Id.KING:
			continue
		var at := rect.position + (Vector2(unit.cell) + Vector2(0.5, 0.5) * unit.size) * cell_px
		var dot_color: Color = _team_colors[unit.side] if unit.side < _team_colors.size() else Palette.TEXT_DIM
		if unit.size > 1:
			_draw_big(Rect2(rect.position + Vector2(unit.cell) * cell_px, Vector2.ONE * cell_px * unit.size), cell_px, dot_color)
			continue
		draw_circle(at, cell_px * 0.32, Palette.OUTLINE)
		draw_circle(at, cell_px * 0.25, dot_color.lightened(0.2))
		draw_arc(at, cell_px * 0.25, 0.0, TAU, 16, Color(Palette.TEXT, 0.55), 1.0, true)
	# 決める側の駒は、アイコン。選んでいる駒は、ほかより大きく、最後に（上に）描く。
	for i in _cells.size():
		if i != _selected:
			var box := Rect2(rect.position + Vector2(_cells[i]) * cell_px, Vector2.ONE * cell_px).grow(cell_px * 0.15)
			draw_texture_rect(UnitIcons.texture(_kinds[i], _side), box, false)
			if i == _hovered:
				draw_rect(box, Color(Palette.TEXT, 0.8), false, 1.5)
	if _selected != -1:
		var box := Rect2(rect.position + Vector2(_cells[_selected]) * cell_px, Vector2.ONE * cell_px).grow(cell_px * 0.4)
		draw_rect(box.grow(2.0), Color(Palette.OUTLINE, 0.6), true)
		draw_texture_rect(UnitIcons.texture(_kinds[_selected], _side), box, false)
		draw_rect(box.grow(3.0), Color(Palette.ACCENT, 0.35), false, 4.0)
		draw_rect(box.grow(1.0), Palette.ACCENT, false, 2.0)
	if _key_cell != Deployment.NO_CELL:
		# キーで動かしているマス: 金の枠。
		var key_box := Rect2(rect.position + Vector2(_key_cell) * cell_px, Vector2.ONE * cell_px).grow(1.0)
		draw_rect(key_box.grow(1.5), Color(Palette.ACCENT, 0.35), false, 4.0)
		draw_rect(key_box, Palette.ACCENT, false, 2.0)
	_draw_frame(rect, cell_px)
	# 名前の札: マウスを乗せた駒と、選んでいる駒。
	if _hovered >= 0 and _hovered < _cells.size() and _hovered != _selected:
		_draw_name_tag(rect.position + (Vector2(_cells[_hovered]) + Vector2(0.5, 0.0)) * cell_px, cell_px, Names.kind(_kinds[_hovered]), false)
	if _selected >= 0 and _selected < _cells.size():
		_draw_name_tag(rect.position + (Vector2(_cells[_selected]) + Vector2(0.5, 0.0)) * cell_px, cell_px, Names.kind(_kinds[_selected]), true)


## 縮図で大きい札にする駒（決める側でない、大きい魔物）の占めるマス（左上と大きさ。検査用）。
func big_marks() -> Array[Rect2i]:
	var marks: Array[Rect2i] = []
	if _battle == null:
		return marks
	for unit: Unit in _battle.units:
		if unit.side != _side and unit.size > 1:
			marks.append(Rect2i(unit.cell, Vector2i.ONE * unit.size))
	return marks


## 大きい駒の札: 占めるマス box（px）を少し内に寄せた、陣営の色の地と縁、真ん中の点。
func _draw_big(box: Rect2, cell_px: float, color: Color) -> void:
	var inner := box.grow(-cell_px * 0.12)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color, 0.45)
	style.border_color = color.lightened(0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(int(cell_px * 0.35))
	style.shadow_color = Color(Palette.OUTLINE, 0.8)
	style.shadow_size = 2
	draw_style_box(style, inner)
	var at := box.get_center()
	var radius := cell_px * 0.25 * (1.0 + box.size.x / cell_px) * 0.5
	draw_circle(at, radius + cell_px * 0.07, Palette.OUTLINE)
	draw_circle(at, radius, color.lightened(0.2))
	draw_arc(at, radius, 0.0, TAU, 24, Color(Palette.TEXT, 0.55), 1.0, true)


## マスの境の細い線（作戦図の方眼）。地面の色を消さない濃さ。
func _draw_grid(rect: Rect2, cell_px: float) -> void:
	var line := Color(Palette.INK, 0.22)
	for x in range(1, _battle.board.size.x):
		draw_line(rect.position + Vector2(x * cell_px, 0.0), rect.position + Vector2(x * cell_px, rect.size.y), line, 1.0)
	for y in range(1, _battle.board.size.y):
		draw_line(rect.position + Vector2(0.0, y * cell_px), rect.position + Vector2(rect.size.x, y * cell_px), line, 1.0)


## 本陣の旗（竿と、陣営の色の三角の旗）。at はマスの真ん中。
func _draw_flag(at: Vector2, cell_px: float, color: Color) -> void:
	var foot := at + Vector2(-cell_px * 0.22, cell_px * 0.42)
	var top := at + Vector2(-cell_px * 0.22, -cell_px * 0.5)
	var cloth := PackedVector2Array([top, top + Vector2(cell_px * 0.62, cell_px * 0.2), top + Vector2(0.0, cell_px * 0.42)])
	draw_line(foot + Vector2(1.0, 1.0), top + Vector2(1.0, 1.0), Palette.OUTLINE, 3.0)
	draw_colored_polygon(cloth, color.lightened(0.35))
	draw_polyline(cloth + PackedVector2Array([cloth[0]]), Palette.OUTLINE, 1.0, true)
	draw_line(foot, top, Palette.TEXT, 1.5)


## 作戦図の額: 真鍮の縁、四隅の明るい鉤、盤の外の目盛り（1 マスごと。5 マスごとに長く）。ミニマップの額と同じ向き。
func _draw_frame(rect: Rect2, cell_px: float) -> void:
	var outer := rect.grow(1.0)
	draw_rect(outer, Palette.BORDER, false, 2.0)
	var tick := Color(Palette.BORDER_BRIGHT, 0.7)
	for x in range(0, _battle.board.size.x + 1):
		var reach := TICK_LONG if x % 5 == 0 else TICK
		for edge: Array in [[outer.position.y, -1.0], [outer.end.y, 1.0]]:
			var from := Vector2(rect.position.x + x * cell_px, edge[0])
			draw_line(from, from + Vector2(0.0, reach * float(edge[1])), tick, 1.0)
	for y in range(0, _battle.board.size.y + 1):
		var reach := TICK_LONG if y % 5 == 0 else TICK
		for edge: Array in [[outer.position.x, -1.0], [outer.end.x, 1.0]]:
			var from := Vector2(edge[0], rect.position.y + y * cell_px)
			draw_line(from, from + Vector2(reach * float(edge[1]), 0.0), tick, 1.0)
	var corner_reach := minf(FRAME_CORNER, minf(rect.size.x, rect.size.y) / 3.0)
	for corner: Vector2 in [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0)]:
		var at := outer.position + corner * outer.size
		var inward := Vector2(1.0, 1.0) - corner * 2.0
		draw_line(at, at + Vector2(inward.x * corner_reach, 0.0), Palette.BORDER_BRIGHT, 2.0)
		draw_line(at, at + Vector2(0.0, inward.y * corner_reach), Palette.BORDER_BRIGHT, 2.0)


## 駒の名前の札。at はマスの上の辺の真ん中。札はその上に出す（盤の上の端なら、マスの下に）。
func _draw_name_tag(at: Vector2, cell_px: float, text: String, chosen: bool) -> void:
	var font := get_theme_default_font()
	var font_size := NAME_TAG_FONT
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var box_size := text_size + Vector2(NAME_TAG_PAD * 2.0, NAME_TAG_PAD)
	var top := at.y - cell_px * (0.45 if chosen else 0.2) - box_size.y
	if top < 0.0:
		top = at.y + cell_px * (1.45 if chosen else 1.2)
	var left := clampf(at.x - box_size.x / 2.0, 0.0, maxf(size.x - box_size.x, 0.0))
	var box := Rect2(Vector2(left, top), box_size)
	draw_rect(box, Color(Palette.INK, 0.9))
	draw_rect(box, Palette.ACCENT if chosen else Palette.BORDER, false, 1.0)
	var baseline := box.position + Vector2(NAME_TAG_PAD, NAME_TAG_PAD * 0.5 + font.get_ascent(font_size))
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Palette.ACCENT if chosen else Palette.TEXT)
