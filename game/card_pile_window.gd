extends "res://game/window_base.gd"
## 部隊の手札の山を組む窓（docs/hand-cards.md の「部隊編成」）。部隊編成の組む画面の「山」の欄から開く。
## 部隊の軍の札を、縦長の札で 3 段（共通 7・軍 7・必殺 7。Card.kind_of）に並べ、押すと入れる・外す（山は共通と軍から 7 枚、必殺は 3 枚まで。各 1 枚）。
## 札に乗せると、下の枠に名前と効果の 1 文。上に選んだ枚数（「山 4 / 7　必殺 2 / 3」）。
## 「おまかせ」で CPU の決め方（CpuCards.choose_cards・choose_specials）、「決定」で閉じる。
## 札のボタンは両方の軍のぶんを作っておき、開いた部隊の軍のものだけを見せる。ストーリー用の部隊は、解放した札だけを見せる（docs/story-hand.md）。
## 列の高さは札が無くても変えない（札の数が減っても、見出しと下の枠が動かない）。札は列の真ん中に寄せて並べる。
## 窓・札・説明の枠は、決まった大きさ（docs/ui-theme.md の「枠の大きさ」）。

const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")
const CardLooks := preload("res://game/card_looks.gd")
const CardFace := preload("res://game/card_face.gd")

## 窓の板、札 1 枚、説明の枠の大きさ（px）。
const SIZE := Vector2(760.0, 650.0)
const CARD_SIZE := Vector2(82.0, 108.0)
const CARD_GAP := 10
const NOTE_SIZE := Vector2(SIZE.x - 40.0, 64.0)
const COUNT_WIDTH := 300.0
## 列の見出しの鍵（札の種類 -> 文の表の鍵）。
const KIND_KEYS := {
	Card.Kind.COMMON: "deck.pile.kind.common",
	Card.Kind.ARMY: "deck.pile.kind.army",
	Card.Kind.SPECIAL: "deck.pile.kind.special",
}

## 山か必殺の札が変わった（cards は山の Card.Id の並び。選んだ順。必殺の札は部隊の specials）。
signal changed(cards: Array[int])

var _deck: Deck
var _buttons: Dictionary[int, Button] = {}
var _faces: Dictionary[int, CardFace] = {}
var _count: Label
var _note_title: Label
var _note_body: Label
var _hover := -1
var _captions: Dictionary[int, Label] = {}
## 開いた部隊の軍の札（Card.pool と必殺の札）。
var _own: Array[int] = []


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
	var grid := VBoxContainer.new()
	grid.add_theme_constant_override("separation", 4)
	column.add_child(grid)
	for kind: Card.Kind in Card.Kind.values():
		var caption := Label.new()
		caption.text = Text.t(KIND_KEYS[kind])
		caption.add_theme_font_size_override("font_size", 15)
		caption.add_theme_color_override("font_color", CardLooks.kind_color(kind))
		grid.add_child(caption)
		_captions[kind] = caption
		var lane := HBoxContainer.new()
		lane.add_theme_constant_override("separation", CARD_GAP)
		lane.alignment = BoxContainer.ALIGNMENT_CENTER
		lane.custom_minimum_size = Vector2(0.0, CARD_SIZE.y)  # 見せる札が無くても、列の高さは同じ
		grid.add_child(lane)
		for id: int in Card.all():
			if Card.kind_of(id) != kind:
				continue
			var button := Button.new()
			button.toggle_mode = true
			button.focus_mode = Control.FOCUS_NONE
			button.custom_minimum_size = CARD_SIZE
			button.toggled.connect(func(_on: bool) -> void: toggle(id))
			button.mouse_entered.connect(func() -> void: hover(id))
			button.mouse_exited.connect(func() -> void: hover(-1))
			lane.add_child(button)
			_buttons[id] = button
			var empty := StyleBoxEmpty.new()
			for state: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"hover_pressed", &"focus"]:
				button.add_theme_stylebox_override(state, empty)
			var face := CardFace.new(CARD_SIZE)
			button.add_child(face)
			_faces[id] = face
	var note := CardLooks.note(NOTE_SIZE, "decks.pile_note")
	column.add_child(note[0])
	_note_title = note[1]
	_note_body = note[2]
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


## 部隊 deck の山を組む窓を開く（deck.cards・specials を直に変える）。その軍の札だけを見せる。
func open_for(deck: Deck) -> void:
	_deck = deck
	_hover = -1
	_own.assign(Card.pool(deck.army) + Card.specials_of(deck.army))
	_captions[Card.Kind.ARMY].add_theme_color_override("font_color", CardLooks.kind_color(Card.Kind.ARMY, deck.army))
	_refresh()
	visible = true


## 札 id を入れる・外す（山は 7 枚、必殺は 3 枚あるときは入れない）。
func toggle(id: int) -> void:
	if _deck == null:
		return
	var held := _deck.specials if Card.is_special(id) else _deck.cards
	var most := Card.SPECIAL_COUNT if Card.is_special(id) else Card.DECK_SIZE
	if held.has(id):
		held.erase(id)
	elif held.size() < most and _deck.rules.allows_card(id):
		held.append(id)
	_refresh()
	changed.emit(_deck.cards)


## CPU の決め方の山 7 枚と必殺 3 枚にする（ストーリーの決まりなら、解放した札から。足りなければ、その枚数）。
func press_auto() -> void:
	if _deck == null:
		return
	if _deck.rules.limits_cards():
		var plain := _deck.copy()
		plain.cards = []
		plain.specials = []
		_deck.cards = CpuCards.fill_within(plain, _deck.rules.card_pool(_deck.army))
		_deck.specials = CpuCards.fill_specials_within(plain, _deck.rules.special_pool(_deck.army))
	else:
		_deck.cards = CpuCards.choose_cards(_deck)
		_deck.specials = CpuCards.choose_specials(_deck)
	_refresh()
	changed.emit(_deck.cards)


func hover(id: int) -> void:
	_hover = id
	if _deck != null:
		_refresh()
	else:
		_show_note()


func _refresh() -> void:
	var full := _deck.cards.size() >= Card.DECK_SIZE
	var full_specials := _deck.specials.size() >= Card.SPECIAL_COUNT
	_count.text = Text.t("deck.pile.count", {
		"count": _deck.cards.size(), "max": Card.DECK_SIZE, "specials": _deck.specials.size(), "special_max": Card.SPECIAL_COUNT,
	})
	_count.add_theme_color_override("font_color", Palette.ACCENT if full and full_specials else Palette.TEXT)
	for id: int in _buttons:
		var button := _buttons[id]
		var special := Card.is_special(id)
		var held := (_deck.specials if special else _deck.cards).has(id)
		# ストーリーで、まだ解放していない札は出さない（docs/story-hand.md）。取っておいた山に入っていれば、外せるように出す。
		button.visible = _own.has(id) and (held or _deck.rules.allows_card(id))
		button.set_pressed_no_signal(held)
		button.disabled = (full_specials if special else full) and not held
		_faces[id].show_card(id, true, id == _hover and not button.disabled, held)
		_faces[id].modulate.a = 1.0 if held else (0.6 if not button.disabled else 0.3)  # 山に入れた札だけを明るく
	_show_note()


func _show_note() -> void:
	CardLooks.show_note(_note_title, _note_body, _hover)


## 札の効果の文が、説明の枠の幅に収まるか（検査用）。
func note_fits(id: int) -> bool:
	var font := _note_body.get_theme_font(&"font")
	return font.get_string_size(Names.card_summary(id), HORIZONTAL_ALIGNMENT_LEFT, -1, _note_body.get_theme_font_size(&"font_size")).x <= NOTE_SIZE.x - 24.0


## 押せる札（検査用。見えているものだけ）。
func usable_cards() -> Array[int]:
	var ids: Array[int] = []
	for id: int in _buttons:
		if _buttons[id].visible and not _buttons[id].disabled:
			ids.append(id)
	return ids


func count_text() -> String:
	return _count.text


func note_text() -> String:
	return "%s %s" % [_note_title.text, _note_body.text]
