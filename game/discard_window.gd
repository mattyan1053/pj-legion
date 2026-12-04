extends "res://game/window_base.gd"
## 番を終えるときに、持っていられる枚数を超えた札を選んで捨てる窓（docs/hand-cards.md の「画面」）。
## 対戦の「ターン終了」で、手札が持っていられる枚数（Hand.KEEP。温存で増える）を超えていれば開く。
## 手札の札を、手札の帯と同じ縦長の札で 1 列に並べ（SLOTS 枚まで。多ければ重ねて詰める）、押すと捨てる札に入れる・外す（選んだ札は持ち上がり、赤い「破棄」の帯が付く）。
## ちょうど超えたぶんを選ぶと「決定」が押せ、決めると番を終える。「キャンセル」・右クリック・Esc で、番を終えずに閉じる。
## キーで操作していれば、開いたときに最初の札を選んでおく（金の枠。Enter がそのまま効く）。キーで選んでちょうど超えたぶんがそろったら、「決定」へ移る。
## 下の枠に、乗せた札（無ければ最後に選んだ札、それも無ければ最初の札）の名前と効果の 1 文。窓・札を並べる所・説明の枠は決まった大きさ。

const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")
const CardLooks := preload("res://game/card_looks.gd")
const CardFace := preload("res://game/card_face.gd")

## 窓の板、札 1 枚、札を並べる所、説明の枠の大きさ（px）と、並べられる札の数。
## 札は手札の帯と同じ縦長の札（CardFace）を 1 列に並べ、多ければ重ねて詰める（SLOTS 枚まで。並べる所の幅は変えない）。
const SIZE := Vector2(640.0, 440.0)
const CARD_SIZE := Vector2(96.0, 134.0)
const SLOTS := 10
const ROW_SIZE := Vector2(SIZE.x - 40.0, CARD_SIZE.y + 22.0)
const NOTE_SIZE := Vector2(SIZE.x - 40.0, 62.0)
## 札どうしの間（重ならないとき）と、乗せた札・選んだ札が持ち上がる高さ。
const CARD_GAP := 12.0
const HOVER_LIFT := 12.0
const PICK_LIFT := 20.0

## 捨てる札を決めた（Card.Id の並び）。
signal decided(cards: Array[int])

var _cards: Array[int] = []
var _need := 0
var _picked: Array[int] = []  ## 選んだ札の、手札の並びの添字
var _hover := -1
var _slots: Array[Button] = []
var _faces: Array[CardFace] = []
var _stamps: Array[Label] = []
var _row: Control
var _keep: Label
var _count: Label
var _ok: Button
var _note_title: Label
var _note_body: Label


func setup(overlays: RefCounted) -> void:
	pausing = true
	var panel := build_window(overlays, "battle.discard_window", SIZE, 0.45)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var head := HBoxContainer.new()
	column.add_child(head)
	var title := Label.new()
	title.theme_type_variation = UiTheme.LABEL_HEADING
	title.add_theme_font_size_override("font_size", 24)
	title.text = Text.t("battle.discard.title")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_count = Label.new()
	_count.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_count.add_theme_font_size_override("font_size", 20)
	_count.custom_minimum_size = Vector2(110.0, 0.0)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(_count)
	_keep = Label.new()
	_keep.add_theme_font_size_override("font_size", 15)
	_keep.add_theme_color_override("font_color", Palette.TEXT_DIM)
	column.add_child(_keep)
	column.add_child(UiTheme.window_rule())
	# 札を並べる所。中身で大きさを変えない（札は手で置く）。
	_row = Control.new()
	_row.custom_minimum_size = ROW_SIZE
	# 札が重なるので、乗せる・押すは並べる所が受け、見えている札（いちばん手前に描かれた札。持ち上がった所も）を自分で探す
	# （ボタンの当たり判定の順は描く順と違い、持ち上がった札の顔はマウスを受けない）。
	_row.mouse_filter = Control.MOUSE_FILTER_STOP
	_row.gui_input.connect(_on_row_input)
	_row.mouse_exited.connect(func() -> void: _hover_card(-1))
	Steady.mark(_row, "battle.discard_row", Steady.RECT)
	column.add_child(_row)
	for i in SLOTS:
		var slot := Button.new()
		slot.focus_mode = Control.FOCUS_NONE
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE  # 当たり判定は _card_at
		# 選ぶ・外すは、ボタンを押した道（pressed）を通す。押した音（sound.gd の ui_click）が、ほかの札の窓と同じに鳴る。
		# マウスは並べる所が受けて（_on_row_input）、キーボードでは札を選ぶと乗せたことにし、Enter で（key_nav.gd。マウスはこの札を通らない）。
		slot.pressed.connect(toggle.bind(i))
		slot.set_meta(KeyNav.PRESS, func() -> void:
			if not slot.disabled:
				slot.pressed.emit()
				if _picked.size() == _need and _picked.has(i):
					keys().select(_ok))  # そろったら「決定」へ（Enter を続けて押せば決まる）
		slot.mouse_entered.connect(func() -> void: _hover_card(i))
		slot.mouse_exited.connect(func() -> void:
			if _hover == i:
				_hover_card(-1))
		slot.custom_minimum_size = CARD_SIZE
		slot.size = CARD_SIZE
		var empty := StyleBoxEmpty.new()
		for state: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"focus", &"hover_pressed"]:
			slot.add_theme_stylebox_override(state, empty)
		_row.add_child(slot)
		_slots.append(slot)
		var face := CardFace.new(CARD_SIZE)
		slot.add_child(face)
		_faces.append(face)
		# 選んだ札に重ねる印（赤い帯の「破棄」）。札の真ん中に斜めにせず、名前の札の上に横に置く（名前は読める）。
		var stamp := Label.new()
		stamp.text = Text.t("battle.discard.stamp")
		stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stamp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		stamp.add_theme_font_override("font", UiTheme.FONT_BOLD)
		stamp.add_theme_font_size_override("font_size", 17)
		stamp.add_theme_color_override("font_color", Palette.TEXT)
		stamp.add_theme_color_override("font_outline_color", Palette.OUTLINE)
		stamp.add_theme_constant_override("outline_size", 4)
		var band := UiTheme.box(Color(Palette.DANGER.darkened(0.25), 0.88), Palette.DANGER.lightened(0.3), 1, 3, 0.0)
		stamp.add_theme_stylebox_override("normal", band)
		stamp.position = Vector2(0.0, CARD_SIZE.y * 0.36)
		stamp.size = Vector2(CARD_SIZE.x, 26.0)
		stamp.visible = false
		face.add_child(stamp)
		_stamps.append(stamp)
	var note := CardLooks.note(NOTE_SIZE, "battle.discard_note")
	column.add_child(note[0])
	_note_title = note[1]
	_note_body = note[2]
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 14)
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(footer)
	var cancel := Button.new()
	cancel.text = Text.t("battle.discard.cancel")
	cancel.focus_mode = Control.FOCUS_NONE
	cancel.custom_minimum_size = Vector2(170.0, 40.0)
	cancel.add_theme_font_size_override("font_size", 17)
	cancel.pressed.connect(close_window)
	footer.add_child(cancel)
	_ok = Button.new()
	_ok.text = Text.t("battle.discard.ok")
	_ok.theme_type_variation = UiTheme.BUTTON_PRIMARY
	_ok.focus_mode = Control.FOCUS_NONE
	_ok.custom_minimum_size = Vector2(170.0, 40.0)
	_ok.add_theme_font_size_override("font_size", 17)
	_ok.pressed.connect(press_ok)
	footer.add_child(_ok)


## 手札 cards から need 枚を選ぶ窓を開く（SLOTS 枚より多い手札は、前から SLOTS 枚だけ並べる。選べるのは並べた札だけ）。
## keep は、番を終えるときに持っていられる枚数（見出しの下に出す。なぜ捨てるのかが分かるように）。
func open_with(cards: Array[int], need: int, keep: int) -> void:
	_cards = cards.slice(0, SLOTS)
	_need = need
	_keep.text = Text.t("battle.discard.keep", {"keep": keep})
	_picked = []
	_hover = -1
	_refresh()
	visible = true
	select_if_keys(_slots[0] if not _cards.is_empty() else null)


## 手札の i 枚目を、捨てる札に入れる・外す（need 枚選んでいれば、ほかは入れない）。
func toggle(i: int) -> void:
	if i >= _cards.size():
		return
	if _picked.has(i):
		_picked.erase(i)
	elif _picked.size() < _need:
		_picked.append(i)
	_refresh()


## 決める（ちょうど need 枚を選んでいるときだけ）。
func press_ok() -> void:
	if _picked.size() != _need:
		return
	var chosen: Array[int] = []
	for i in _picked:
		chosen.append(_cards[i])
	close_window()
	decided.emit(chosen)


func _refresh() -> void:
	_count.text = Text.t("battle.discard.count", {"count": _picked.size(), "need": _need})
	_ok.disabled = _picked.size() != _need
	var count := _cards.size()
	var step := CARD_SIZE.x + CARD_GAP
	if count > 1:
		step = minf(step, (ROW_SIZE.x - CARD_SIZE.x) / float(count - 1))
	var left := (ROW_SIZE.x - CARD_SIZE.x - step * maxi(count - 1, 0)) / 2.0
	for i in SLOTS:
		var slot := _slots[i]
		slot.visible = i < count
		if not slot.visible:
			continue
		var picked := _picked.has(i)
		var full := not picked and _picked.size() >= _need
		slot.disabled = full
		slot.position = Vector2(left + step * i, ROW_SIZE.y - CARD_SIZE.y)
		slot.z_index = 2 if i == _hover else 0  # 乗せた札だけ手前に。ほかは並びの順（右の札が手前）。_card_at と同じ順
		var face := _faces[i]
		face.show_card(_cards[i], not full, i == _hover and not full, false)
		face.position = Vector2(0.0, -(PICK_LIFT if picked else (HOVER_LIFT if i == _hover and not full else 0.0)))
		face.modulate = Color(1.0, 0.82, 0.8) if picked else face.modulate
		_stamps[i].visible = picked
	_show_note()


## 説明の枠: 乗せている札、無ければ最後に選んだ札、それも無ければ手札の最初の札（枠を空のまま出さない）。
func _show_note() -> void:
	var shown := _hover
	if shown < 0 or shown >= _cards.size():
		shown = _picked[-1] if not _picked.is_empty() else (0 if not _cards.is_empty() else -1)
	CardLooks.show_note(_note_title, _note_body, _cards[shown] if shown >= 0 else -1)


## 画面の点 point に見えている札（いちばん手前に描かれた札）の添字。無ければ -1。乗せた札がいちばん手前、ほかは右の札ほど手前。
## 札の顔の四角で見る（持ち上がった所も含む）。
func card_at(point: Vector2) -> int:
	var order: Array[int] = []
	if _hover >= 0 and _hover < _cards.size():
		order.append(_hover)
	for i in range(mini(_cards.size(), SLOTS) - 1, -1, -1):
		if i != _hover:
			order.append(i)
	for i in order:
		if _faces[i].get_global_rect().has_point(point):
			return i
	return -1


func _on_row_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null:
		var hit := card_at(_row.get_global_transform() * motion.position)
		if hit != _hover:
			_hover_card(hit)
		return
	var button := event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		var hit := card_at(_row.get_global_transform() * button.position)
		if hit >= 0 and not _slots[hit].disabled:
			_slots[hit].pressed.emit()
		_row.accept_event()


func _hover_card(i: int) -> void:
	_hover = i
	_refresh()


## 札 i に乗せたことにする（-1 で離す）。検査とスクリーンショットの道具用。
func hover(i: int) -> void:
	_hover_card(i)


## 札 i の押す所の四角（画面の座標。並んでいなければ空）。検査用。
func card_rect(i: int) -> Rect2:
	return _slots[i].get_global_rect() if i < _slots.size() and _slots[i].visible else Rect2()


## 札を並べる所の四角と、説明の枠の名前（検査用）。
func row_rect() -> Rect2:
	return _row.get_global_rect()


func note_title() -> String:
	return _note_title.text


## 選んでいる札（Card.Id）と、窓の見出しの数（検査用）。
func picked_cards() -> Array[int]:
	var chosen: Array[int] = []
	for i in _picked:
		chosen.append(_cards[i])
	return chosen


## 見出しの下の、持っていられる枚数の文（検査用）。
func keep_text() -> String:
	return _keep.text


func count_text() -> String:
	return _count.text


func can_decide() -> bool:
	return not _ok.disabled


## 選ぶ枚数（検査用）。
func need_count() -> int:
	return _need
