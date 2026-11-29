extends "res://game/window_base.gd"
## 部隊の手札の山を組む窓（docs/hand-cards.md の「部隊編成」）。部隊編成の組む画面の「山」の欄から開く。
## 21 種の札を、種類ごと（盤の駒を動かす・手札と山・一手）の 3 列（6・8・7 枚。Card.kind_of）に並べ、押すと山に入れる・外す（7 枚まで。各 1 枚）。
## 札に乗せると、下の枠に名前と効果の 1 文。上に選んだ枚数（「4 / 7」）。「おまかせ」で CPU の決め方の 7 枚（CpuCards.choose_cards）、「決定」で閉じる。
## 窓・札・説明の枠は、決まった大きさ（docs/ui-theme.md の「枠の大きさ」）。

const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")
const HandHud := preload("res://game/battle_hud/hud_hand.gd")

## 窓の板、札 1 枚、説明の枠の大きさ（px）。
const SIZE := Vector2(760.0, 650.0)
const CARD_SIZE := Vector2(220.0, 40.0)
const NOTE_SIZE := Vector2(SIZE.x - 40.0, 64.0)
const COUNT_WIDTH := 120.0
const CARD_FONT := 17
## 列の見出しの鍵（札の種類 -> 文の表の鍵）。
const KIND_KEYS := {
	Card.Kind.BOARD: "deck.pile.kind.board",
	Card.Kind.DECK: "deck.pile.kind.deck",
	Card.Kind.STROKE: "deck.pile.kind.stroke",
}

## 山が変わった（cards は Card.Id の並び。選んだ順）。
signal changed(cards: Array[int])

var _deck: Deck
var _buttons: Dictionary[int, Button] = {}
var _count: Label
var _note_title: Label
var _note_body: Label
var _hover := -1


func setup(overlays: RefCounted) -> void:
	var panel := build_window(overlays, "decks.pile_window", SIZE, 0.5, true)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var head := HBoxContainer.new()
	column.add_child(head)
	var title := Label.new()
	title.theme_type_variation = UiTheme.LABEL_HEADING
	title.add_theme_font_size_override("font_size", 26)
	title.text = Text.t("deck.pile.title")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_count = Label.new()
	_count.add_theme_font_size_override("font_size", 22)
	_count.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_count.custom_minimum_size = Vector2(COUNT_WIDTH, 0.0)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(_count)
	column.add_child(UiTheme.window_rule())
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 14)
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(grid)
	for kind: Card.Kind in Card.Kind.values():
		var lane := VBoxContainer.new()
		lane.add_theme_constant_override("separation", 5)
		grid.add_child(lane)
		var caption := Label.new()
		caption.text = Text.t(KIND_KEYS[kind])
		caption.add_theme_font_size_override("font_size", 15)
		caption.add_theme_color_override("font_color", HandHud.card_color(Card.pool().filter(func(id: int) -> bool: return Card.kind_of(id as Card.Id) == kind)[0]))
		lane.add_child(caption)
		for id: int in Card.pool():
			if Card.kind_of(id as Card.Id) != kind:
				continue
			var button := Button.new()
			button.text = Names.card(id)
			button.toggle_mode = true
			button.focus_mode = Control.FOCUS_NONE
			button.custom_minimum_size = CARD_SIZE
			button.clip_text = true
			button.add_theme_font_size_override("font_size", CARD_FONT)
			button.toggled.connect(func(_on: bool) -> void: toggle(id))
			button.mouse_entered.connect(func() -> void: hover(id))
			button.mouse_exited.connect(func() -> void: hover(-1))
			lane.add_child(button)
			_buttons[id] = button
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.6), Palette.BORDER, 1, UiTheme.CORNER, 8.0))
	note.custom_minimum_size = NOTE_SIZE
	note.clip_contents = true
	Steady.mark(note, "decks.pile_note", Steady.RECT)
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
	var auto := Button.new()
	auto.text = Text.t("deck.pile.auto")
	auto.focus_mode = Control.FOCUS_NONE
	auto.custom_minimum_size = Vector2(180.0, 40.0)
	auto.add_theme_font_size_override("font_size", 17)
	auto.pressed.connect(press_auto)
	footer.add_child(auto)
	var done := Button.new()
	done.text = Text.t("common.ok")
	done.theme_type_variation = UiTheme.BUTTON_PRIMARY
	done.focus_mode = Control.FOCUS_NONE
	done.custom_minimum_size = Vector2(180.0, 40.0)
	done.add_theme_font_size_override("font_size", 17)
	done.pressed.connect(close_window)
	footer.add_child(done)


## 部隊 deck の山を組む窓を開く（deck.cards を直に変える）。
func open_for(deck: Deck) -> void:
	_deck = deck
	_hover = -1
	_refresh()
	visible = true


## 札 id を山に入れる・外す（7 枚あるときは入れない）。
func toggle(id: int) -> void:
	if _deck == null:
		return
	if _deck.cards.has(id):
		_deck.cards.erase(id)
	elif _deck.cards.size() < Card.DECK_SIZE:
		_deck.cards.append(id)
	_refresh()
	changed.emit(_deck.cards)


## CPU の決め方の 7 枚にする。
func press_auto() -> void:
	if _deck == null:
		return
	_deck.cards = CpuCards.choose_cards(_deck)
	_refresh()
	changed.emit(_deck.cards)


func hover(id: int) -> void:
	_hover = id
	_show_note()


func _refresh() -> void:
	var full := _deck.cards.size() >= Card.DECK_SIZE
	_count.text = Text.t("deck.pile.count", {"count": _deck.cards.size(), "max": Card.DECK_SIZE})
	_count.add_theme_color_override("font_color", Palette.ACCENT if full else Palette.TEXT)
	for id: int in _buttons:
		var button := _buttons[id]
		var held := _deck.cards.has(id)
		button.set_pressed_no_signal(held)
		button.disabled = full and not held
		var color := HandHud.card_color(id)
		var box := UiTheme.box(Palette.CHOSEN if held else Palette.PANEL, color if held else Palette.BORDER, 2 if held else 1, UiTheme.CORNER, 6.0)
		for state: StringName in [&"normal", &"pressed", &"disabled", &"hover_pressed"]:
			button.add_theme_stylebox_override(state, box)
		var hover_box := box.duplicate() as StyleBoxFlat
		hover_box.bg_color = box.bg_color.lightened(0.12)
		button.add_theme_stylebox_override(&"hover", hover_box)
	_show_note()


func _show_note() -> void:
	if _hover < 0:
		_note_title.text = ""
		_note_body.text = ""
		return
	_note_title.text = Names.card(_hover)
	_note_title.add_theme_color_override("font_color", HandHud.card_color(_hover))
	_note_body.text = Names.card_summary(_hover)


## 札の効果の文が、説明の枠の幅に収まるか（検査用）。
func note_fits(id: int) -> bool:
	var font := _note_body.get_theme_font(&"font")
	return font.get_string_size(Names.card_summary(id), HORIZONTAL_ALIGNMENT_LEFT, -1, _note_body.get_theme_font_size(&"font_size")).x <= NOTE_SIZE.x - 24.0


## 押せる札（検査用）。
func usable_cards() -> Array[int]:
	var ids: Array[int] = []
	for id: int in _buttons:
		if not _buttons[id].disabled:
			ids.append(id)
	return ids


func count_text() -> String:
	return _count.text


func note_text() -> String:
	return "%s %s" % [_note_title.text, _note_body.text]
