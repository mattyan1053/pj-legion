extends "res://game/battle_hud/hud_info_panel.gd"
## 対戦の画面の手札の帯と必殺の札の欄（選べる決まり OptionalRules.HAND。docs/hand-cards.md の「画面」）。
## 手札の帯: 下の帯のすぐ上、情報の枠の右。帯（決まった大きさ）の真ん中に、持っている札を縦長の札（CardFace）で扇のように少し重ねて並べる
## （空の欄は並べない。札は帯の上の縁から上へはみ出して立つ）。乗せた札は持ち上がって手前に来て、その札の上に名前と効果の 1 文を出す。
## 必殺の札の欄: 画面の右下、下の帯のすぐ上（手札の帯の右）。まだ使っていない札と、使った札（裏）を 3 枚並べる。

const CardLooks := preload("res://game/card_looks.gd")
const CardFace := preload("res://game/card_face.gd")

## 手札の札が押された（index は手札の何枚目か）。
signal card_pressed(index: int)
## 構えのボタンが押された（札を 1 枚捨てて、味方 1 体に構えを付ける。docs/hand-cards.md）。
signal brace_pressed
## 必殺の札が押された（index は手もとの、まだ使っていない必殺の札の何枚目か。docs/hand-cards.md の「必殺の札」）。
signal special_pressed(index: int)

## 構えのボタンの状態（set_hand の brace）。
enum Brace {
	OFF,  ## 押せない（相手の番、この番にもう構えた、手札が無い）
	READY,  ## 押せる
	ON,  ## 押した（捨てる札か、構える兵を選んでいる途中）
}

## 帯と、札 1 枚と、説明の枠の大きさ（px）。枚数や文で変えない。
## 並べる札の数の上限（番の途中は何枚でも持てるが、これより多いぶんは並べない。重なりを詰めて HAND_SLOTS 枚までは並ぶ）。
const HAND_SLOTS := 12
const HAND_CARD_SIZE := Vector2(72.0, 100.0)
const HAND_SIDE_WIDTH := 78.0
const HAND_FAN_WIDTH := 440.0
const HAND_BRACE_WIDTH := 64.0
const HAND_SIZE := Vector2(HAND_SIDE_WIDTH * 2.0 + HAND_FAN_WIDTH + HAND_BRACE_WIDTH + 6.0 * 3.0 + 14.0, 64.0)
## 札が帯の上の縁からはみ出す高さと、乗せた札が持ち上がる高さ・大きくなる割合。札は傾けない（文の点検が、傾いた札の文をはみ出しと見る）。
## 扇の形は、真ん中の札ほど少し上げて出す（端の札は帯の下の縁に立つ。HAND_ARC × 枚数の 2 乗の差）。
const HAND_RISE := HAND_CARD_SIZE.y - HAND_SIZE.y + 8.0
const HAND_LIFT := 26.0
const HAND_LIFT_SCALE := 1.12
const HAND_ARC := 1.2
const HAND_NOTE_SIZE := Vector2(620.0, 84.0)
const HAND_GAP := 6.0
const HAND_FONT := 16
const HAND_FONT_SMALL := 13
## 必殺の札の欄（画面の右下、下の帯のすぐ上。手札の帯の右）。見出し（「必殺 50%」）の下に、縦長の札が SPECIAL_SLOTS 枚（重ねずに横に並ぶ。名前まで読める）。
const SPECIAL_SLOTS := 3
const SPECIAL_CARD_SIZE := Vector2(60.0, 84.0)
const SPECIAL_STEP := SPECIAL_CARD_SIZE.x + 6.0
const SPECIAL_SIZE := Vector2(SPECIAL_CARD_SIZE.x + SPECIAL_STEP * (SPECIAL_SLOTS - 1) + 14.0, SPECIAL_CARD_SIZE.y + 36.0)

var _hand_panel: PanelContainer
var _hand_fan: Control
var _hand_slots: Array[Button] = []
var _hand_faces: Array[CardFace] = []
var _hand_pile: Label
var _hand_foe: Label
var _hand_note: PanelContainer
var _hand_note_title: Label
var _hand_note_state: Label
var _hand_note_body: Label
## 札ごとの中身（set_hand が受け取ったもの）。
var _hand_cards: Array[Dictionary] = []
var _hand_hover := -1
## set_hand に渡された、札のほかの値（乗せたときに描き直す）。
var _hand_args: Array = [0, 0, Unit.Side.PLAYER1, 0, Brace.OFF]
var _hand_brace: Button
var _special_panel: PanelContainer
var _special_fan: Control
var _special_head: Label
var _special_slots: Array[Button] = []
var _special_faces: Array[CardFace] = []
## 必殺の札の欄ごとの中身（set_specials が受け取ったもの。手札の札と同じ形の辞書に、used（使った札。裏で出す））。
var _special_cards: Array[Dictionary] = []
var _special_hover := -1


func _build_hand() -> void:
	_hand_panel = _panel()
	_hand_panel.add_theme_stylebox_override("panel", UiTheme.box(Palette.OVERLAY, Palette.BORDER, 1, UiTheme.CORNER, 7.0))
	_hand_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_hand_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hand_panel.offset_left = INFO_WIDTH + 40.0
	_hand_panel.offset_right = INFO_WIDTH + 40.0
	_hand_panel.offset_top = -BOTTOM_BAR_HEIGHT - HAND_GAP
	_hand_panel.offset_bottom = -BOTTOM_BAR_HEIGHT - HAND_GAP
	_hand_panel.custom_minimum_size = HAND_SIZE
	_hand_panel.visible = false
	Steady.mark(_hand_panel, "battle.hand", Steady.RECT)
	add_child(_hand_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_hand_panel.add_child(row)
	_hand_pile = _hand_side_label(row, Text.t("battle.hand.title"))
	_hand_pile.mouse_filter = Control.MOUSE_FILTER_STOP
	_hand_pile.tooltip_text = Text.t("battle.hand.pile.tooltip", {"draw": Hand.DRAW_PER_PHASE})
	# 札を並べる所。中身で大きさを変えない（札は手で置き、上へはみ出してよい）。
	_hand_fan = Control.new()
	_hand_fan.custom_minimum_size = Vector2(HAND_FAN_WIDTH, HAND_SIZE.y - 14.0)
	_hand_fan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Steady.let_out(_hand_fan)  # 札は帯の上の縁から上へ立つ（わざと枠の外へ出す）
	row.add_child(_hand_fan)
	for index in HAND_SLOTS:
		var slot := _card_button(_hand_fan, HAND_CARD_SIZE)
		slot.pressed.connect(func() -> void: card_pressed.emit(index))
		slot.mouse_entered.connect(_hover_hand.bind(index))
		slot.mouse_exited.connect(_hover_hand.bind(-1))
		_hand_slots.append(slot)
		_hand_faces.append(slot.get_child(0) as CardFace)
	_hand_foe = _hand_side_label(row, "")
	_hand_brace = Button.new()
	_hand_brace.text = Text.t("battle.hand.brace")
	_hand_brace.custom_minimum_size = Vector2(HAND_BRACE_WIDTH, HAND_SIZE.y - 14.0)
	_hand_brace.focus_mode = Control.FOCUS_NONE
	_hand_brace.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_hand_brace.add_theme_font_size_override("font_size", HAND_FONT - 1)
	_hand_brace.tooltip_text = Text.t("battle.hand.brace.tooltip", {"guard": Hand.BRACE_GUARD})
	_hand_brace.pressed.connect(brace_pressed.emit)
	row.add_child(_hand_brace)

	_build_specials()

	_hand_note = _panel(COLOR_PANEL_SOLID)
	_hand_note.custom_minimum_size = HAND_NOTE_SIZE
	_hand_note.size = HAND_NOTE_SIZE
	_hand_note.clip_contents = true
	_hand_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_note.visible = false
	_hand_note.z_index = 5
	Steady.mark(_hand_note, "battle.hand_note", Steady.RECT)
	add_child(_hand_note)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_note.add_child(column)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(head)
	_hand_note_title = _label(17)
	_hand_note_title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_hand_note_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_hand_note_title)
	_hand_note_state = _label(14)
	_hand_note_state.add_theme_color_override("font_color", Palette.WARN)
	head.add_child(_hand_note_state)
	_hand_note_body = _label(15)
	_hand_note_body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_hand_note_body.max_lines_visible = 2
	_hand_note_body.custom_minimum_size = Vector2(HAND_NOTE_SIZE.x - 30.0, 0.0)
	column.add_child(_hand_note_body)


## 札 1 枚の押す所（地も枠も描かない。中の札の顔が描く）。parent に足して返す。子の 0 番目が札の顔。
func _card_button(parent: Control, card_size: Vector2) -> Button:
	var slot := Button.new()
	slot.custom_minimum_size = card_size
	slot.size = card_size
	slot.focus_mode = Control.FOCUS_NONE
	slot.pivot_offset = Vector2(card_size.x / 2.0, card_size.y)
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"focus"]:
		slot.add_theme_stylebox_override(state, empty)
	var face := CardFace.new(card_size)
	slot.add_child(face)
	slot.visible = false
	parent.add_child(slot)
	return slot


## 必殺の札の欄（決まった大きさ。Steady の印 battle.specials）。画面の右下、下の帯のすぐ上。
func _build_specials() -> void:
	_special_panel = _panel()
	_special_panel.add_theme_stylebox_override("panel", UiTheme.box(Palette.OVERLAY, Color(Palette.ACCENT, 0.5), 1, UiTheme.CORNER, 7.0))
	_special_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_special_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_special_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_special_panel.offset_left = -10.0
	_special_panel.offset_right = -10.0
	_special_panel.offset_top = -BOTTOM_BAR_HEIGHT - HAND_GAP
	_special_panel.offset_bottom = -BOTTOM_BAR_HEIGHT - HAND_GAP
	_special_panel.custom_minimum_size = SPECIAL_SIZE
	_special_panel.visible = false
	Steady.mark(_special_panel, "battle.specials", Steady.RECT)
	add_child(_special_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	_special_panel.add_child(column)
	_special_head = _label(HAND_FONT_SMALL)
	_special_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_special_head.add_theme_color_override("font_color", Palette.ACCENT)
	_special_head.mouse_filter = Control.MOUSE_FILTER_STOP
	_special_head.tooltip_text = Text.t("battle.specials.tooltip", {"cost": Card.SPECIAL_COST * 100 / Ults.GAUGE_MAX})
	column.add_child(_special_head)
	_special_fan = Control.new()
	_special_fan.custom_minimum_size = SPECIAL_CARD_SIZE + Vector2(SPECIAL_STEP * (SPECIAL_SLOTS - 1), 0.0)
	_special_fan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Steady.let_out(_special_fan)  # 乗せた札は持ち上がって、欄の上の縁から出る
	column.add_child(_special_fan)
	for index in SPECIAL_SLOTS:
		var slot := _card_button(_special_fan, SPECIAL_CARD_SIZE)
		slot.position = Vector2(SPECIAL_STEP * index, 0.0)
		slot.pressed.connect(func() -> void: special_pressed.emit(_special_index(index)))
		slot.mouse_entered.connect(_hover_special.bind(index))
		slot.mouse_exited.connect(_hover_special.bind(-1))
		_special_slots.append(slot)
		_special_faces.append(slot.get_child(0) as CardFace)


## 必殺の札の欄の index 枚目が、まだ使っていない札の何枚目か（使った札なら -1）。
func _special_index(index: int) -> int:
	var at := 0
	for i in mini(index, _special_cards.size()):
		if not _special_cards[i].get("used", false):
			at += 1
	return at if index < _special_cards.size() and not _special_cards[index].get("used", false) else -1


## 必殺の札の欄を出す。shown が偽なら隠す（手札の無い対戦）。cards は手札の札と同じ形の辞書の列（選んだ順。使った札は used が真）。
## percent は必殺技のゲージの溜まり具合（0〜100）。
func set_specials(shown: bool, cards: Array[Dictionary] = [], percent := 0) -> void:
	_special_panel.visible = shown and not _replay_bar.visible  # リプレイの間は出さない（リプレイの帯と同じ右下に重なる）
	_special_cards = cards
	if not shown:
		return
	_special_head.text = Text.t("battle.specials.head", {"percent": percent})
	_paint_specials()
	_show_hand_note()


func _paint_specials() -> void:
	for index in SPECIAL_SLOTS:
		var slot := _special_slots[index]
		slot.visible = index < _special_cards.size()
		if not slot.visible:
			continue
		var card: Dictionary = _special_cards[index]
		var used: bool = card.get("used", false)
		var hovered := index == _special_hover and not used
		slot.disabled = used or not card["usable"]
		slot.z_index = 2 if hovered else 0
		_lift_face(_special_faces[index], 5.0 if hovered else 0.0, 1.05 if hovered else 1.0)
		_special_faces[index].show_card(card["card"], card["usable"] or used, hovered, card["chosen"],
			Text.t("battle.hand.confirm") if card["confirming"] else "", card["usable"], used)


func _hover_special(index: int) -> void:
	_special_hover = index
	_paint_specials()
	_show_hand_note()


## 必殺の札にマウスを乗せたことにする（-1 で離す）。検査用。
func hover_special(index: int) -> void:
	_hover_special(index)


## 必殺の札の欄: 出ているか、四角、欄ごとの文字（裏・空は空）、押せる欄（検査用）。
func specials_shown() -> bool:
	return _special_panel.visible


func specials_rect() -> Rect2:
	return _special_panel.get_global_rect()


func special_texts() -> Array[String]:
	var texts: Array[String] = []
	for face in _special_faces:
		texts.append(face.text())
	return texts


func special_usable() -> Array[bool]:
	var usable: Array[bool] = []
	for slot in _special_slots:
		usable.append(slot.visible and not slot.disabled)
	return usable


## 必殺の札を押す（クリックと同じ道。index は欄の何枚目か）。押せれば真。検査用。
func press_special_slot(index: int) -> bool:
	if not _special_panel.visible or index < 0 or index >= SPECIAL_SLOTS or not _special_slots[index].visible or _special_slots[index].disabled:
		return false
	_special_slots[index].pressed.emit()
	return true


## 帯の端の欄（左は「手札」と山・捨て札の残り、右は相手の枚数）。幅は決まっている。
func _hand_side_label(row: HBoxContainer, text: String) -> Label:
	var label := _label(HAND_FONT_SMALL)
	label.text = text
	label.custom_minimum_size = Vector2(HAND_SIDE_WIDTH, 0.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	label.clip_text = true
	row.add_child(label)
	return label


## 手札の帯を出す。shown が偽なら隠す（手札の無い対戦）。cards は札ごとの辞書の列（手に入れた順。何枚でも。HAND_SLOTS 枚まで並べる）:
## card（Card.Id）、usable（押せるか）、off（押せない理由の短い文。押せれば空）、chosen（相手を選んでいる途中の札か）、
## confirming（もう一度押すと使う札か）。pile は山の残り、foe は相手の手札の枚数、discards は捨て札の枚数。side は手札の持ち主（帯の縁を、その陣営の色にする）。
## brace は構えのボタンの状態（Brace）。
func set_hand(shown: bool, cards: Array[Dictionary] = [], pile := 0, foe := 0, side := Unit.Side.PLAYER1, discards := 0, brace := Brace.OFF) -> void:
	_hand_panel.visible = shown and not _replay_bar.visible  # リプレイの間は出さない（帯と同じ所に重なり、押せる札も無い）
	(_hand_panel.get_theme_stylebox("panel") as StyleBoxFlat).border_color = _side_color(side).lerp(Palette.BORDER, 0.35)
	bottom_reserved = HAND_SIZE.y + HAND_RISE + HAND_GAP if shown else 0.0
	_ult_panel.offset_top = -BOTTOM_BAR_HEIGHT - 8.0 - bottom_reserved
	_ult_panel.offset_bottom = _ult_panel.offset_top
	_hand_cards = cards
	_hand_args = [pile, foe, side, discards, brace]
	if not shown:
		_hand_note.visible = false
		return
	_hand_pile.text = "%s\n%s" % [Text.t("battle.hand.pile", {"count": pile}), Text.t("battle.hand.discards", {"count": discards})]
	_hand_foe.text = Text.t("battle.hand.foe", {"count": foe})
	_hand_brace.disabled = brace == Brace.OFF
	_hand_brace.set_meta(&"on", brace == Brace.ON)
	_style_hand_slot(_hand_brace, Palette.CHOSEN if brace == Brace.ON else (Palette.RAISED if brace == Brace.READY else Palette.PANEL),
		Palette.ACCENT if brace == Brace.ON else Palette.BORDER, 2 if brace == Brace.ON else 1)
	_paint_hand()
	_show_hand_note()


## 札を扇のように並べる: 帯の真ん中に寄せ、重なりは枚数で詰める。乗せた札は持ち上がって手前に、選んだ札は少し持ち上がる。
func _paint_hand() -> void:
	var count := mini(_hand_cards.size(), HAND_SLOTS)
	var step := HAND_CARD_SIZE.x + 6.0
	if count > 1:
		step = minf(step, (HAND_FAN_WIDTH - HAND_CARD_SIZE.x) / float(count - 1))
	var width := HAND_CARD_SIZE.x + step * maxi(count - 1, 0)
	var left := (HAND_FAN_WIDTH - width) / 2.0
	var base := _hand_fan.custom_minimum_size.y - HAND_CARD_SIZE.y
	for index in HAND_SLOTS:
		var slot := _hand_slots[index]
		slot.visible = index < count
		if not slot.visible:
			continue
		var card: Dictionary = _hand_cards[index]
		var hovered := index == _hand_hover
		var middle := (count - 1) / 2.0
		var lift := HAND_LIFT if hovered else (10.0 if card["chosen"] else 0.0)
		slot.disabled = not card["usable"]
		# 押す所（ボタン）は動かさず、札の顔だけを持ち上げる（ボタンごと動かすと、ポインタが外れて、乗せる・外れるを繰り返す）。
		slot.position = Vector2(left + step * index, base - (middle * middle - (index - middle) * (index - middle)) * HAND_ARC)
		slot.z_index = 3 if hovered else 0
		_lift_face(_hand_faces[index], lift, HAND_LIFT_SCALE if hovered else 1.0)
		_hand_faces[index].show_card(card["card"], card["usable"], hovered and card["usable"], card["chosen"],
			Text.t("battle.hand.confirm") if card["confirming"] else "")


## 札の顔 face を、押す所の中で lift だけ持ち上げ、下の縁の真ん中を軸に grow 倍にする。
func _lift_face(face: CardFace, lift: float, grow: float) -> void:
	face.pivot_offset = Vector2(face.size.x / 2.0, face.size.y)
	face.position = Vector2(0.0, -lift)
	face.scale = Vector2.ONE * grow


## 手札の index 枚目の押す所の四角（乗せても動かない）。検査用。
func hand_card_rect(index: int) -> Rect2:
	return _hand_slots[index].get_global_rect()


func _style_hand_slot(slot: Button, fill: Color, border: Color, width: int) -> void:
	var box := UiTheme.box(fill, border, width, UiTheme.CORNER, 4.0)
	slot.add_theme_stylebox_override("normal", box)
	slot.add_theme_stylebox_override("disabled", box)
	slot.add_theme_stylebox_override("pressed", box)
	var hover := box.duplicate() as StyleBoxFlat
	hover.bg_color = fill.lightened(0.12)
	slot.add_theme_stylebox_override("hover", hover)


func _hover_hand(index: int) -> void:
	_hand_hover = index
	if _hand_panel.visible:
		_paint_hand()
	_show_hand_note()


## 札の説明: マウスを乗せている間だけ、乗せた札の上に出す（相手を選んでいる間は、盤と予測のパネルを隠さない）。必殺の札も同じ枠。
func _show_hand_note() -> void:
	var index := _hand_hover if _hand_hover >= 0 and _hand_hover < mini(_hand_cards.size(), HAND_SLOTS) else -1
	var special := _special_hover if _special_hover >= 0 and _special_hover < _special_cards.size() and _special_panel.visible else -1
	if special >= 0 and _special_cards[special].get("used", false):
		special = -1
	_hand_note.visible = (_hand_panel.visible and index >= 0) or special >= 0
	if not _hand_note.visible:
		return
	var card: Dictionary = _hand_cards[index] if index >= 0 else _special_cards[special]
	CardLooks.show_note(_hand_note_title, _hand_note_body, card["card"])
	_hand_note_state.text = card["off"]
	# 乗せた札の上（画面からはみ出さない）。
	var slot: Control = _hand_slots[index] if index >= 0 else _special_slots[special]
	var at := slot.get_global_rect()
	var screen := screen_size()
	var x := clampf(at.get_center().x - HAND_NOTE_SIZE.x / 2.0, 8.0, screen.x - HAND_NOTE_SIZE.x - 8.0)
	var y := at.position.y - HAND_NOTE_SIZE.y - 14.0 - (HAND_LIFT if index >= 0 else 12.0)
	_hand_note.position = Vector2(x, maxf(TOP_BAR_HEIGHT + 4.0, y))


## 手札の札にマウスを乗せたことにする（-1 で離す）。検査とスクリーンショットの道具用。
func hover_hand(index: int) -> void:
	_hover_hand(index)


## 手札の帯: 出ているか、帯の四角（立っている札の高さも含む）、札ごとの文字、押せる札、説明の枠の文（出ていなければ空）。検査用。
func hand_shown() -> bool:
	return _hand_panel.visible


func hand_rect() -> Rect2:
	var band := _hand_panel.get_global_rect()
	return Rect2(band.position - Vector2(0.0, HAND_RISE), band.size + Vector2(0.0, HAND_RISE))


func hand_texts() -> Array[String]:
	var texts: Array[String] = []
	for index in HAND_SLOTS:
		texts.append(_hand_faces[index].text() if _hand_slots[index].visible else "")
	return texts


func hand_usable() -> Array[bool]:
	var usable: Array[bool] = []
	for slot in _hand_slots:
		usable.append(slot.visible and not slot.disabled)
	return usable


func hand_note_text() -> String:
	if not _hand_note.visible:
		return ""
	return "%s %s %s" % [_hand_note_title.text, _hand_note_state.text, _hand_note_body.text]


## 札の説明の文が、枠の行の数に収まらずに切れているか。検査用。
func hand_note_cut() -> bool:
	return _hand_note_body.get_line_count() > _hand_note_body.max_lines_visible


## 札の説明の枠の四角（出ていなければ空）。検査用。
func hand_note_rect() -> Rect2:
	return _hand_note.get_global_rect() if _hand_note.visible else Rect2()


## 手札の札を押す（クリックと同じ道。index は手札の何枚目か）。押せれば真。検査用。
func press_hand(index: int) -> bool:
	if not _hand_panel.visible or index < 0 or index >= HAND_SLOTS or not _hand_slots[index].visible or _hand_slots[index].disabled:
		return false
	_hand_slots[index].pressed.emit()
	return true


## 構えのボタンが押せるか、押した状態か。検査用。
func brace_state() -> Array[bool]:
	return [not _hand_brace.disabled, bool(_hand_brace.get_meta(&"on", false))]


## リプレイの帯を出す間は、手札の帯と必殺の札の欄を隠す（リプレイの帯と同じ高さに並んで重なり、押せる札も無い。docs/battle-view.md の「リプレイ」）。
func show_replay_bar(shown: bool) -> void:
	super(shown)
	if shown:
		set_hand(false)
		set_specials(false)


# ---- 札を使ったときの演出（docs/hand-cards.md の「画面」の「再生」） ----

## 盤へ飛ぶ札と、必殺の札の見せ場の札の大きさ（px）。
const FLY_SIZE := Vector2(96.0, 134.0)
const SPECIAL_SHOW_SIZE := Vector2(150.0, 210.0)
## 飛ぶ札: 浮かぶ・飛ぶ・弾ける秒数。必殺の札: 開く・見せる・飛ぶ秒数（Engine.time_scale に従う）。
const FLY_RISE := 0.12
const FLY_TRAVEL := 0.3
const FLY_POP := 0.12
const SPECIAL_OPEN := 0.22
const SPECIAL_HOLD := 0.5
const SPECIAL_LEAVE := 0.22


## 画面（論理の大きさ）。
func screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size


## side の札がどこから飛ぶか: 手札の帯がその陣営のものなら帯（必殺の札は必殺の欄）から、相手なら画面の上から。
func card_origin(side: Unit.Side, special: bool) -> Vector2:
	var screen: Vector2 = screen_size()
	if _hand_panel.visible and _hand_args[2] == side:
		var from := _special_panel.get_global_rect() if special and _special_panel.visible else _hand_panel.get_global_rect()
		return from.get_center()
	return Vector2(screen.x * 0.5, TOP_BAR_HEIGHT)


## 札 card の顔を from から飛ばし、target（呼ぶたびに、いまの行き先の画面の点を返す。カメラが動いても追う）で弾けさせる。
## 必殺の札は、画面の真ん中で大きく開いて見せてから飛ぶ。終わったら出る signal を返す。
func fly_card(card: int, from: Vector2, target: Callable) -> Signal:
	var special := Card.is_special(card)
	var face := CardFace.new(SPECIAL_SHOW_SIZE if special else FLY_SIZE)
	face.show_card(card)
	face.pivot_offset = face.size / 2.0
	face.modulate.a = 0.0
	face.z_index = 20
	add_child(face)
	var place := func(point: Vector2) -> void: face.position = point - face.size / 2.0
	place.call(from)
	face.scale = Vector2.ONE * 0.6
	var tween := create_tween()
	if special:
		var middle: Vector2 = screen_size() / 2.0
		tween.set_parallel(true)
		tween.tween_method(place, from, middle, SPECIAL_OPEN).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(face, "scale", Vector2.ONE * 1.15, SPECIAL_OPEN).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.tween_property(face, "modulate:a", 1.0, SPECIAL_OPEN * 0.6)
		tween.chain().tween_property(face, "scale", Vector2.ONE * 1.22, SPECIAL_HOLD)
		tween.chain().tween_method(func(t: float) -> void: place.call(middle.lerp(target.call(), t)), 0.0, 1.0, SPECIAL_LEAVE).set_ease(Tween.EASE_IN)
		tween.tween_property(face, "scale", Vector2.ONE * 0.4, SPECIAL_LEAVE).set_ease(Tween.EASE_IN)
		tween.tween_property(face, "modulate:a", 0.0, SPECIAL_LEAVE).set_ease(Tween.EASE_IN)
	else:
		var rise: Vector2 = from + Vector2(0.0, -40.0 if from.y > screen_size().y * 0.5 else 40.0)
		tween.set_parallel(true)
		tween.tween_method(place, from, rise, FLY_RISE).set_ease(Tween.EASE_OUT)
		tween.tween_property(face, "scale", Vector2.ONE, FLY_RISE)
		tween.tween_property(face, "modulate:a", 1.0, FLY_RISE)
		tween.chain().tween_method(func(t: float) -> void: place.call(rise.lerp(target.call(), t)), 0.0, 1.0, FLY_TRAVEL).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		tween.tween_property(face, "scale", Vector2.ONE * 0.55, FLY_TRAVEL)
		tween.chain().tween_property(face, "scale", Vector2.ONE * 0.85, FLY_POP)
		tween.tween_property(face, "modulate:a", 0.0, FLY_POP)
	tween.chain().tween_callback(face.queue_free)
	return tween.finished
