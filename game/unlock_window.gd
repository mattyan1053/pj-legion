extends CanvasLayer
## 解放の窓（docs/story.md の「解放」）: 話を初めてクリアして増えたもの（新しい兵種・持ち物・軍略・コスト上限）を、
## 1 つ 1 枚の札（絵・種類・名前・要点）で、画面の真ん中に横に並べて見せる。会話の場面（talk_screen.gd）が、知らせの行のところで開く。
## 札の表は要点だけ（1〜2 行）。細かい決まり（スキルの中身、持ち物の特性）は、札にマウスを乗せると札が裏返って読める（右下に「詳細」の印）。
##
## - 開くと、画面を暗くし、見出しが降り、札が左から順に浮かんで、札の上を光が流れる。鐘の音（sound_catalog.gd の unlock）を 1 度。
## - 札は決まった大きさ（CARD_SIZE）で、中身で変わらない。1 度に並べるのは PER_PAGE 枚まで。多ければ、押すたびに次の組へ。
## - クリック・Enter・Space で次へ（最後の組なら閉じる）。右クリックで閉じて、会話の 1 つ前の文へ戻る（back_requested）。
## - 文は会話のログにも残る（知らせの行のまま。ここは見せるだけ）。

const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const UnitFrame := preload("res://game/unit_frame.gd")
const ItemIcon := preload("res://game/item_icon.gd")
const TraitIcon := preload("res://game/trait_icon.gd")
const CostGems := preload("res://game/cost_gems.gd")
const KeyMarks := preload("res://game/key_marks.gd")
const InputKind := preload("res://game/input_kind.gd")
const TextWrap := preload("res://game/text_wrap.gd")
const Steady := preload("res://game/steady.gd")
const EffectParts := preload("res://game/effect_parts.gd")
const TalkScene := preload("res://game/talk_scene.gd")
const DeckText := preload("res://game/deck_text.gd")
const CardFace := preload("res://game/card_face.gd")

## 札の知らせの、表の要点（どの札か。効果は裏）。
const CARD_POINTS := {
	Card.Kind.COMMON: "story.unlock.card.common",
	Card.Kind.ARMY: "story.unlock.card.army",
	Card.Kind.SPECIAL: "story.unlock.card.special",
}

## 見終えた（最後の組で次へ）。
signal finished
## 右クリック: 閉じて、1 つ前の文へ戻ってほしい。
signal back_requested
## 組 lines（知らせの行）を画面に並べた（開いたときと、次の組へ送ったとき）。見せた札を覚えるのに使う（story_unlocks.gd の mark_seen）。
signal page_shown(lines: Array)

## 会話の窓（20 のシステムメニュー）より下、会話の文（talk_screen の層）より上。
const LAYER := 12
const CARD_SIZE := Vector2(272.0, 376.0)
const CARD_GAP := 18.0
const PER_PAGE := 4
const PICTURE := 96.0
const NAME_FONT := 22
const KIND_FONT := 14
const TEXT_FONT := 14
const POINT_FONT := 15
const TEXT_WIDTH := CARD_SIZE.x - 32.0
## 表の要点の行の上限と、裏の詳しい説明の行の上限（これを超える文は、検査が落とす）。
const POINT_LINES := 2
const TEXT_LINES := 9
## 札が裏返る秒数（半分で表と裏が入れ替わる。実時間）。
const FLIP_TIME := 0.18
const SHADE := Color(Palette.INK, 0.72)
const COLOR_GLOW := Color(Palette.ACCENT, 0.0)
## 札が浮かぶ間隔と長さ（秒）。光が流れる長さ（秒）。
const CARD_STAGGER := 0.14
const CARD_RISE := 0.32
const SWEEP_TIME := 0.7

var _overlays: RefCounted
var _sound: Callable
var _instant := false
var _root: Control
var _heading: Label
var _row: HBoxContainer
var _pages: Array = []
var _page := 0
var _cards: Array[Control] = []
var _hint: KeyMarks
## 下の案内をキーの印で出しているか（最後に使った入力が替わったら出し直す）。
var _guide_keys := false
## マウスを乗せて裏返している札（無ければ null）。
var _flipped: Control


## overlays は AppContext.overlays。play_sound は音を鳴らす（名前を受ける）。instant なら動きを省く（検査とスクリーンショット）。
func setup(overlays: RefCounted, play_sound: Callable, instant := false) -> void:
	_overlays = overlays
	_sound = play_sound
	_instant = instant
	layer = LAYER
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.visible = false
	_root.gui_input.connect(_on_input)
	add_child(_root)
	var shade := ColorRect.new()
	shade.color = SHADE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 18)
	center.add_child(column)
	var title_row := HBoxContainer.new()
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 16)
	column.add_child(title_row)
	title_row.add_child(_rule())
	_heading = Label.new()
	_heading.text = Text.t("story.unlock.title")
	_heading.add_theme_font_override("font", UiTheme.FONT_HEADING)
	_heading.add_theme_font_size_override("font_size", 34)
	_heading.add_theme_color_override("font_color", Palette.ACCENT)
	_heading.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	_heading.add_theme_constant_override("outline_size", 8)
	title_row.add_child(_heading)
	title_row.add_child(_rule())
	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", int(CARD_GAP))
	# 並びの幅は、PER_PAGE 枚ぶんで決める（枚数で、見出しと案内が動かない）。
	_row.custom_minimum_size = Vector2(CARD_SIZE.x * PER_PAGE + CARD_GAP * (PER_PAGE - 1), CARD_SIZE.y)
	column.add_child(_row)
	_hint = KeyMarks.new()
	_hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_hint)
	_set_guide()


## 下の案内（「クリック 次へ」）。最後に使った入力がキーなら「Enter 次へ」（input_kind.gd。会話の下の案内と同じ）。
func _set_guide() -> void:
	_guide_keys = InputKind.keys
	_hint.set_parts([KeyMarks.key(Text.t("common.key.enter" if _guide_keys else "common.key.click"), Text.t("talk.guide.next"))])


func _process(_delta: float) -> void:
	if _hint != null and InputKind.keys != _guide_keys:
		_set_guide()


## 知らせの行 lines を見せる（PER_PAGE 枚ずつの組にする）。
func open(lines: Array[TalkScene.Line]) -> void:
	_pages.clear()
	for at in range(0, lines.size(), PER_PAGE):
		_pages.append(lines.slice(at, at + PER_PAGE))
	_page = 0
	_set_guide()
	_root.visible = true
	_overlays.open(self, true)
	_show_page()


func close() -> void:
	if not is_open():
		return
	_root.visible = false
	_overlays.close(self)


## 窓を出したまま場面が捨てられた（システムメニューから話の一覧・タイトルへ戻った）: 重なる画面の積み上げから降ろす（後ろの画面が止まったままにならない）。
func _exit_tree() -> void:
	if _overlays != null:
		_overlays.close(self)


func is_open() -> bool:
	return _root != null and _root.visible


## 次へ（クリック・Enter・Space）: 次の組があれば見せ、無ければ閉じて finished。
func press_next() -> void:
	if not is_open():
		return
	if _page + 1 < _pages.size():
		_page += 1
		_show_page()
		return
	close()
	finished.emit()


## 右クリック: 閉じて、会話の 1 つ前の文へ。
func press_back() -> void:
	if not is_open():
		return
	close()
	back_requested.emit()


## いま並べている札（検査用）。
func cards() -> Array[Control]:
	return _cards


## いま並べている札の、[種類, 名前, 中身] の列（検査用）。
func card_texts() -> Array:
	return _cards.map(func(card: Control) -> Array: return card.get_meta(&"texts"))


## いま見せている組の番号と、組の数（検査用）。
func page() -> int:
	return _page


func page_count() -> int:
	return _pages.size()


func _input(event: InputEvent) -> void:
	if not is_open() or not _overlays.is_top(self):
		return
	if event is InputEventMouseMotion:
		_hover_at(event.position)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				get_viewport().set_input_as_handled()
				press_next()


func _on_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		_root.accept_event()
		press_next()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		_root.accept_event()
		press_back()


func _show_page() -> void:
	_flipped = null
	page_shown.emit(_pages[_page])
	for card in _cards:
		_row.remove_child(card)
		card.queue_free()
	_cards.clear()
	var shown: Array = _pages[_page]
	for line: TalkScene.Line in shown:
		var card := _card(line)
		_row.add_child(card)
		_cards.append(card)
	if _sound.is_valid():
		_sound.call(&"unlock")
	if _instant:
		return
	# 見出しが上から降り、札が左から順に浮かび、光が流れる。
	_heading.modulate.a = 0.0
	var head := create_tween()
	head.tween_property(_heading, "modulate:a", 1.0, 0.25)
	for i in _cards.size():
		var card: Control = _cards[i]
		var face: Control = card.get_meta(&"face")
		face.modulate.a = 0.0
		face.position.y = 26.0
		var rise := card.create_tween().set_parallel()  # 札と一緒に消える（組を替えて札を捨てても、動きが残らない）
		rise.tween_property(face, "modulate:a", 1.0, CARD_RISE).set_delay(CARD_STAGGER * i)
		rise.tween_property(face, "position:y", 0.0, CARD_RISE).set_delay(CARD_STAGGER * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var sweep: Control = card.get_meta(&"sweep")
		sweep.position.x = -sweep.size.x
		sweep.visible = true
		var pass_over := card.create_tween()
		pass_over.tween_interval(CARD_STAGGER * i + CARD_RISE * 0.6)
		pass_over.tween_property(sweep, "position:x", CARD_SIZE.x, SWEEP_TIME).set_trans(Tween.TRANS_SINE)
		pass_over.tween_callback(func() -> void: sweep.visible = false)


## 札 1 枚: 表は、上に種類（「新しい兵」など）、真ん中に絵、名前、下に要点。裏は、種類・名前と、詳しい説明（乗せると裏返る）。金の縁。
func _card(line: TalkScene.Line) -> Control:
	var texts := card_parts(line)
	# 札の場所（大きさの決まった箱）と、その中で浮かぶ面（動きは面だけに付ける。並びが動かない）。
	var slot := Control.new()
	slot.custom_minimum_size = CARD_SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.clip_contents = true
	var face := PanelContainer.new()
	face.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.PANEL, 0.97), Palette.BORDER_BRIGHT, 2, 10, 14.0, 8))
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = CARD_SIZE
	face.pivot_offset = CARD_SIZE / 2.0
	slot.add_child(face)
	Steady.mark(face, "unlock.card")
	var front := VBoxContainer.new()
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.add_theme_constant_override("separation", 8)
	face.add_child(front)
	front.add_child(_kind_label(texts[0]))
	var picture := CenterContainer.new()
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.custom_minimum_size = Vector2(0.0, PICTURE + 8.0)
	picture.add_child(_picture(line))
	front.add_child(picture)
	front.add_child(_name_label(texts[1]))
	front.add_child(UiTheme.window_rule(Palette.BORDER))
	var point := _label(POINT_FONT, Palette.TEXT)
	point.text = TextWrap.fold(texts[2], TEXT_WIDTH, _measure.bind(point))
	point.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	point.size_flags_vertical = Control.SIZE_EXPAND_FILL
	point.clip_text = true
	front.add_child(point)
	var more := _label(KIND_FONT - 2, Palette.TEXT_DIM)
	more.text = Text.t("story.unlock.more") if texts[3] != "" else ""
	more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	front.add_child(more)
	# 裏: 種類と名前、詳しい説明（左寄せ）。
	var back := VBoxContainer.new()
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_theme_constant_override("separation", 8)
	back.visible = false
	face.add_child(back)
	back.add_child(_kind_label(texts[0]))
	back.add_child(_name_label(texts[1]))
	back.add_child(UiTheme.window_rule(Palette.BORDER))
	var body := _label(TEXT_FONT, Palette.TEXT_DIM)
	body.text = TextWrap.fold(texts[3], TEXT_WIDTH, _measure.bind(body))
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.clip_text = true
	back.add_child(body)
	# 光: 札の上を左から右へ流れる、斜めの帯（開いたときに 1 度）。
	var sweep := TextureRect.new()
	sweep.texture = _sweep_texture()
	sweep.stretch_mode = TextureRect.STRETCH_SCALE
	sweep.size = Vector2(CARD_SIZE.x * 0.55, CARD_SIZE.y)
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sweep.visible = false
	Steady.let_out(sweep)
	face.add_child(sweep)
	sweep.top_level = false
	slot.set_meta(&"face", face)
	slot.set_meta(&"front", front)
	slot.set_meta(&"back", back)
	slot.set_meta(&"sweep", sweep)
	slot.set_meta(&"texts", texts)
	slot.set_meta(&"body", body)
	return slot


func _kind_label(text: String) -> Label:
	var kind := _label(KIND_FONT, Palette.ACCENT)
	kind.text = text
	kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return kind


func _name_label(text: String) -> Label:
	var name := _label(NAME_FONT, Palette.TEXT)
	name.add_theme_font_override("font", UiTheme.FONT_HEADING)
	name.text = text
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.clip_text = true
	return name


## 画面の点 at の上の札を裏返す（詳しい説明のある札だけ）。外れた札は表へ戻す。
func _hover_at(at: Vector2) -> void:
	var over: Control = null
	for card in _cards:
		if card.get_global_rect().has_point(at) and (card.get_meta(&"texts") as Array)[3] != "":
			over = card
	if over == _flipped:
		return
	if _flipped != null and is_instance_valid(_flipped):
		_flip(_flipped, false)
	_flipped = over
	if over != null:
		_flip(over, true)


## 札 card を裏（back が真）か表へ返す。面の横幅を縮めて、真ん中で入れ替えて、広げる。
func _flip(card: Control, back: bool) -> void:
	var face: Control = card.get_meta(&"face")
	var turn := card.create_tween()
	turn.set_ignore_time_scale(true)
	if _instant:
		_show_side(card, back)
		return
	EffectParts.flip(turn, face, FLIP_TIME, _show_side.bind(card, back))


func _show_side(card: Control, back: bool) -> void:
	(card.get_meta(&"front") as Control).visible = not back
	(card.get_meta(&"back") as Control).visible = back


## 札 index を裏返したことにする（-1 で全部を表へ。検査とスクリーンショットの道具用）。
func flip_card(index: int) -> void:
	for i in _cards.size():
		_show_side(_cards[i], i == index and (_cards[i].get_meta(&"texts") as Array)[3] != "")


## 札 index が裏を見せているか（検査用）。
func is_flipped(index: int) -> bool:
	return (_cards[index].get_meta(&"back") as Control).visible


## 知らせの行 line の札の [種類, 名前, 要点, 詳しい説明（無ければ空）]。
static func card_parts(line: TalkScene.Line) -> Array:
	if line.unit_kind >= 0:
		var kind := line.unit_kind as UnitKind.Id
		var skill := Skills.of_kind(kind)
		var role := Names.role(UnitKind.role(kind))
		var about := Names.role_summary(UnitKind.role(kind))
		if skill == null:
			return [Text.t("story.unlock.kind.unit"), Names.kind(kind), role, about]
		return [Text.t("story.unlock.kind.unit"), Names.kind(kind), Text.t("story.unlock.unit_point", {"role": role, "skill": Names.skill(skill)}),
			Text.t("story.unlock.unit_text", {"skill": Names.skill(skill), "summary": Names.skill_summary(skill)}) + "\n" + about]
	if line.item >= 0:
		var item := line.item as Equipment.Id
		var traits := DeckText.equipment_traits_text(item)  # 特性の中身（森歩きなら、森をどう歩けるか）
		return [Text.t("story.unlock.kind.item"), Names.item(item), DeckText.equipment_effect(item), traits]
	if line.card >= 0:
		# 札の効果は長いので裏に（表は、どの札か。docs/story-hand.md）。
		var kind := Card.kind_of(line.card)
		return [Text.t("story.unlock.kind.special" if kind == Card.Kind.SPECIAL else "story.unlock.kind.card"), Names.card(line.card),
			Text.t(CARD_POINTS[kind]), Names.card_summary(line.card)]
	if line.troop_trait >= 0:
		return [Text.t("story.unlock.kind.trait"), Names.troop_trait(line.troop_trait), Names.troop_trait_text(line.troop_trait), ""]
	if line.budget >= 0:
		return [Text.t("story.unlock.kind.budget"), Text.t("story.unlock.budget", {"budget": line.budget}),
			Text.t("story.unlock.budget_text", {"more": line.budget_up}), ""]
	return [Text.t("story.unlock.kind.other"), "", line.text, ""]


## 札の絵: 駒は額（役割の印つき）、持ち物・軍略は印、コスト上限は宝石、手札の札は札の顔（手札の帯と同じ）。
func _picture(line: TalkScene.Line) -> Control:
	if line.card >= 0:
		var face := CardFace.new(Vector2(PICTURE * 0.72, PICTURE))
		face.show_card(line.card)
		var center := CenterContainer.new()
		center.custom_minimum_size = Vector2(PICTURE, PICTURE)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		center.add_child(face)
		return center
	if line.unit_kind >= 0:
		var frame := UnitFrame.new(line.unit_kind as UnitKind.Id, 0, PICTURE)
		frame.edge = Palette.BORDER_BRIGHT
		return frame
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.85), Palette.BORDER_BRIGHT, 1, 8, 10.0))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if line.item >= 0:
		holder.add_child(ItemIcon.new(line.item as Equipment.Id, PICTURE - 20.0))
	elif line.troop_trait >= 0:
		holder.add_child(TraitIcon.new(line.troop_trait, PICTURE - 20.0))
	else:
		var gems := CostGems.new(maxi(line.budget_up, 1), 0, 22.0)
		gems.custom_minimum_size = Vector2(PICTURE - 20.0, PICTURE - 20.0)
		holder.add_child(gems)
	return holder


func _rule() -> Control:
	var rule := UiTheme.window_rule(Palette.BORDER_BRIGHT)
	rule.custom_minimum_size.x = 120.0
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return rule


func _label(font_size: int, color: Color) -> Label:
	return UiTheme.colored_label(font_size, color)


static func _measure(text: String, label: Label) -> float:
	var font: Font = label.get_theme_font(&"font")
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x


## 説明 text を、札の幅で折り返したときの行の数（検査用。字の大きさは font_size（既定は裏の TEXT_FONT）、字は本文のフォント）。
static func text_lines(text: String, font_size := TEXT_FONT) -> int:
	var font: Font = UiTheme.FONT_BODY
	return TextWrap.line_count(text, TEXT_WIDTH, func(part: String) -> float: return font.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)


static var _sweep: GradientTexture2D


static func _sweep_texture() -> GradientTexture2D:
	if _sweep == null:
		var gradient := Gradient.new()
		gradient.set_color(0, COLOR_GLOW)
		gradient.set_color(1, COLOR_GLOW)
		gradient.add_point(0.5, Color(Palette.ACCENT, 0.42))
		_sweep = GradientTexture2D.new()
		_sweep.gradient = gradient
		_sweep.fill_from = Vector2(0.0, 0.3)
		_sweep.fill_to = Vector2(1.0, 0.7)
		_sweep.width = 64
		_sweep.height = 64
	return _sweep
