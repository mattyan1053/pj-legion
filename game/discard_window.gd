extends "res://game/window_base.gd"
## 番を終えるときに、持っていられる枚数を超えた札を選んで捨てる窓（docs/hand-cards.md の「画面」）。
## 対戦の「ターン終了」で、手札が持っていられる枚数（Hand.KEEP。温存で増える）を超えていれば開く。
## 手札の札を並べ（SLOTS 枚まで。2 段）、押すと捨てる札に入れる・外す。ちょうど超えたぶんを選ぶと「決定」が押せ、決めると番を終える。
## 「キャンセル」・右クリック・Esc で、番を終えずに閉じる。札に乗せると、下の枠に名前と効果の 1 文。窓・札・説明の枠は決まった大きさ。

const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")
const HandHud := preload("res://game/battle_hud/hud_hand.gd")

## 窓の板、札 1 枚、説明の枠の大きさ（px）と、並べられる札の数（5 枚ずつ 2 段）。
const SIZE := Vector2(640.0, 360.0)
const CARD_SIZE := Vector2(110.0, 48.0)
const SLOTS := 10
const ROW := 5
const NOTE_SIZE := Vector2(SIZE.x - 40.0, 62.0)

## 捨てる札を決めた（Card.Id の並び）。
signal decided(cards: Array[int])

var _cards: Array[int] = []
var _need := 0
var _picked: Array[int] = []  ## 選んだ札の、手札の並びの添字
var _slots: Array[Button] = []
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
	column.add_child(UiTheme.window_rule())
	var grid := GridContainer.new()
	grid.columns = ROW
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i in SLOTS:
		var slot := Button.new()
		slot.toggle_mode = true
		slot.focus_mode = Control.FOCUS_NONE
		slot.clip_text = true
		slot.custom_minimum_size = CARD_SIZE
		slot.add_theme_font_override("font", UiTheme.FONT_BOLD)
		slot.add_theme_font_size_override("font_size", 16)
		slot.toggled.connect(func(_on: bool) -> void: toggle(i))
		slot.mouse_entered.connect(func() -> void: _show_note(i))
		slot.mouse_exited.connect(func() -> void: _show_note(-1))
		grid.add_child(slot)
		_slots.append(slot)
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.6), Palette.BORDER, 1, UiTheme.CORNER, 8.0))
	note.custom_minimum_size = NOTE_SIZE
	note.clip_contents = true
	Steady.mark(note, "battle.discard_note", Steady.RECT)
	column.add_child(note)
	var note_column := VBoxContainer.new()
	note_column.add_theme_constant_override("separation", 2)
	note.add_child(note_column)
	_note_title = Label.new()
	_note_title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_note_title.add_theme_font_size_override("font_size", 16)
	note_column.add_child(_note_title)
	_note_body = Label.new()
	_note_body.add_theme_font_size_override("font_size", 15)
	_note_body.add_theme_color_override("font_color", Palette.TEXT_DIM)
	_note_body.clip_text = true
	note_column.add_child(_note_body)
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
func open_with(cards: Array[int], need: int) -> void:
	_cards = cards.slice(0, SLOTS)
	_need = need
	_picked = []
	_show_note(-1)
	_refresh()
	visible = true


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
	for i in SLOTS:
		var slot := _slots[i]
		slot.visible = true
		if i >= _cards.size():
			slot.text = ""
			slot.disabled = true
			slot.set_pressed_no_signal(false)
			slot.modulate.a = 0.0
			continue
		slot.modulate.a = 1.0
		var picked := _picked.has(i)
		slot.text = Names.card(_cards[i])
		slot.set_pressed_no_signal(picked)
		slot.disabled = not picked and _picked.size() >= _need
		var color := HandHud.card_color(_cards[i])
		var box := UiTheme.box(Palette.DANGER.darkened(0.55) if picked else Palette.PANEL, Palette.DANGER if picked else color.darkened(0.2), 2 if picked else 1, UiTheme.CORNER, 6.0)
		for state: StringName in [&"normal", &"pressed", &"disabled", &"hover_pressed"]:
			slot.add_theme_stylebox_override(state, box)
		var hover := box.duplicate() as StyleBoxFlat
		hover.bg_color = box.bg_color.lightened(0.12)
		slot.add_theme_stylebox_override(&"hover", hover)


func _show_note(i: int) -> void:
	if i < 0 or i >= _cards.size():
		_note_title.text = ""
		_note_body.text = ""
		return
	_note_title.text = Names.card(_cards[i])
	_note_title.add_theme_color_override("font_color", HandHud.card_color(_cards[i]))
	_note_body.text = Names.card_summary(_cards[i])


## 選んでいる札（Card.Id）と、窓の見出しの数（検査用）。
func picked_cards() -> Array[int]:
	var chosen: Array[int] = []
	for i in _picked:
		chosen.append(_cards[i])
	return chosen


func count_text() -> String:
	return _count.text


func can_decide() -> bool:
	return not _ok.disabled
