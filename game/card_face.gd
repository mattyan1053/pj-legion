extends Control
## 手札の札 1 枚の顔（docs/hand-cards.md の「画面」）。縦長のカード。絵の素材は使わず、ここで描く。
## 手札の帯・必殺の札の欄・部隊編成の山の窓・札を使ったときに盤へ飛ぶ札が、同じ顔を使う。大きさは置く側が決め、中身で変えない。
##
## - 上の大きな枠に札の絵（game/card_art.gd。札ごとに、効果が形で分かる絵）。下に名前の札。
## - 地: 共通の札は水色の細い縦の線、軍の札はその軍の色の斜めの刻みと、絵の枠の隅に軍の紋。必殺の札は金の二重の縁と、絵の後ろの光の筋。
## - 状態: usable が偽なら沈める。lifted（マウスを乗せている）なら縁を明るく。chosen（相手を選んでいる途中・山に入れた）なら金の光の輪。
##   glowing（必殺の札を使える）なら金の光の輪を薄く。face_down なら裏（使った必殺の札）。

const CardLooks := preload("res://game/card_looks.gd")
const CardArt := preload("res://game/card_art.gd")
const Names := preload("res://game/names.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Crest := preload("res://game/crest.gd")

## 絵の枠に重ねて出す文（「もう一度押して使用」など。改行で行を分けて書く）の字の大きさの上限と下限、行の間。
## 名前の札は名前のまま（小さい必殺の札でも、文を名前の札に詰めて字が小さくならないように）。
const NOTE_FONT := 15
const NOTE_FONT_MIN := 11
const NOTE_LINE_SPACING := -4

var card := -1
var usable := true
var lifted := false
var chosen := false
var glowing := false
var face_down := false
## 絵の枠に重ねて出す文（「もう一度押して使用」など。空なら出さない）。
var note := ""

var _name: Label
var _note: Label
var _crest: Control


func _init(size_ := Vector2(72.0, 100.0)) -> void:
	custom_minimum_size = size_
	size = size_
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = Label.new()
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	_name.add_theme_constant_override("outline_size", 4)
	_name.clip_text = true
	add_child(_name)
	_note = Label.new()
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_note.add_theme_color_override("font_color", Palette.ACCENT)
	_note.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	_note.add_theme_constant_override("outline_size", 4)
	_note.add_theme_constant_override("line_spacing", NOTE_LINE_SPACING)
	_note.clip_text = true
	add_child(_note)
	resized.connect(_layout)


## 札 id を出す（負なら出さない）。
func show_card(id: int, can_use := true, is_lifted := false, is_chosen := false, replaced := "", is_ready := false, down := false) -> void:
	card = id
	usable = can_use
	lifted = is_lifted
	chosen = is_chosen
	note = replaced
	glowing = is_ready
	face_down = down
	if _crest != null:
		_crest.queue_free()
		_crest = null
	if card >= 0 and not face_down and note == "" and Card.army_of(card) != UnitKind.Army.NONE:  # 重ねた文の間は、紋を出さない
		_crest = Crest.new(Card.army_of(card), 14.0, Color(CardLooks.card_color(card), 0.9))
		add_child(_crest)
	_name.text = "" if card < 0 or face_down else Names.card(card)
	_note.text = "" if card < 0 or face_down else note
	_note.visible = _note.text != ""
	_name.add_theme_color_override("font_color", Palette.ACCENT if card >= 0 and Card.is_special(card) else Palette.TEXT)
	visible = card >= 0
	modulate = Color(1, 1, 1, 1.0 if usable or face_down else 0.55)
	_layout()
	queue_redraw()


## いま出している文（絵の枠に重ねた文があればそれ、無ければ札の名前。裏や空なら空）。検査用。
func text() -> String:
	if not visible:
		return ""
	return _note.text if _note.visible else _name.text


## 名前が名前の札に 9 以上の字で、重ねた文が絵の枠に NOTE_FONT_MIN 以上の字で、収まっているか。検査用。
func name_fits() -> bool:
	var font_size := _name.get_theme_font_size(&"font_size")
	if font_size < 9 or not _plate_holds(_name.text, font_size, _plate()):
		return false
	if _note.text == "":
		return true
	var note_size := _note.get_theme_font_size(&"font_size")
	return note_size >= NOTE_FONT_MIN and _plate_holds(_note.text, note_size, _art_box())


## text（改行で分けた行）が、font_size の字で名前の札 plate に、幅も高さも収まるか。
func _plate_holds(shown: String, font_size: int, plate: Rect2) -> bool:
	var lines := shown.split("\n")
	var font: Font = UiTheme.FONT_BOLD
	for line in lines:
		if font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > plate.size.x - 4.0:
			return false
	var spacing := NOTE_LINE_SPACING if lines.size() > 1 else 0  # 名前は 1 行なので、行の間が効くのは重ねた文だけ
	return font.get_height(font_size) * lines.size() + spacing * (lines.size() - 1) <= plate.size.y + 2.0


## 名前の札の四角（下の帯）。
func _plate() -> Rect2:
	var h := maxf(18.0, size.y * 0.24)
	return Rect2(Vector2(4.0, size.y - h - 4.0), Vector2(size.x - 8.0, h))


## 絵の枠の四角（上の大きな枠）。
func _art_box() -> Rect2:
	var plate := _plate()
	return Rect2(Vector2(5.0, 6.0), Vector2(size.x - 10.0, plate.position.y - 9.0))


func _layout() -> void:
	if _name == null:
		return
	var plate := _plate()
	_name.position = plate.position
	_name.size = plate.size
	var font_size := int(clampf(size.x * 0.17, 11.0, 26.0))
	# 名前が名前の札に収まるまで、字を小さくする（狭い札でも切れない）。
	while font_size > 8 and not _plate_holds(_name.text, font_size, plate):
		font_size -= 1
	_name.add_theme_font_size_override("font_size", font_size)
	_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	# 重ねた文は、絵の枠に収まるまで字を小さくする（下限 NOTE_FONT_MIN）。
	var art := _art_box()
	_note.position = art.position
	_note.size = art.size
	var note_size := NOTE_FONT
	while note_size > NOTE_FONT_MIN and not _plate_holds(_note.text, note_size, art):
		note_size -= 1
	_note.add_theme_font_size_override("font_size", note_size)
	if _crest != null:
		var side := clampf(size.x * 0.2, 10.0, 30.0)
		_crest.custom_minimum_size = Vector2.ONE * side
		_crest.size = Vector2.ONE * side
		_crest.position = art.position + Vector2(art.size.x - side - 2.0, 2.0)


func _draw() -> void:
	if card < 0:
		return
	var rect := Rect2(Vector2.ZERO, size)
	var color := CardLooks.card_color(card)
	var special := Card.is_special(card)
	if face_down:
		_draw_back(rect, color)
		return
	if chosen or (glowing and usable):
		var glow := Palette.ACCENT if chosen else Color(Palette.ACCENT, 0.6)
		for i in 3:
			draw_style_box(UiTheme.box(Color(0, 0, 0, 0), Color(glow, 0.45 - i * 0.13), 2, UiTheme.CORNER + 3 + i), rect.grow(2.0 + i * 2.0))
	var fill := Color("2b1f0b") if special else Palette.PANEL.lerp(color, 0.12)
	var border := color.lightened(0.3) if lifted else color
	draw_style_box(UiTheme.box(fill, border, 2, UiTheme.CORNER + 1), rect)
	var inner := rect.grow(-4.0)
	if special:
		draw_style_box(UiTheme.box(Color(0, 0, 0, 0), Color(Palette.ACCENT, 0.6), 1, UiTheme.CORNER), inner)
	elif Card.army_of(card) != UnitKind.Army.NONE:
		# 軍の札: 斜めの刻み（地の中に、短い斜めの線を並べる）。
		var step := maxf(6.0, size.x * 0.1)
		var y := inner.position.y + step * 0.5
		while y < inner.end.y:
			var x := inner.position.x + step * 0.5
			while x < inner.end.x - step * 0.4:
				draw_line(Vector2(x, y + step * 0.3), Vector2(x + step * 0.4, y - step * 0.1), Color(color, 0.16), 1.0)
				x += step
			y += step
	else:
		var gap := maxf(6.0, size.x * 0.12)
		var gx := inner.position.x + gap
		while gx < inner.end.x:
			draw_line(Vector2(gx, inner.position.y), Vector2(gx, inner.end.y), Color(color, 0.07), 1.0)
			gx += gap
	var art := _art_box()
	draw_style_box(UiTheme.box(Palette.INK.lerp(color, 0.1), Color(color, 0.55), 1, maxi(UiTheme.CORNER - 1, 2)), art)
	if special:
		var c := art.get_center()
		for i in 10:
			var d := Vector2.UP.rotated(i * TAU / 10.0)
			draw_line(c + d * art.size.x * 0.12, c + d * minf(art.size.x, art.size.y) * 0.48, Color(Palette.ACCENT, 0.14), art.size.x * 0.05)
	CardArt.draw(self, card, art.grow(-2.0), color.lightened(0.15))
	if note != "":
		draw_style_box(UiTheme.box(Color(Palette.INK, 0.82), Color(Palette.ACCENT, 0.7), 1, maxi(UiTheme.CORNER - 1, 2)), art)  # 絵を沈めて、重ねた文を読ませる
	draw_style_box(UiTheme.box(Color(Palette.INK, 0.85), Color(color, 0.5), 1, maxi(UiTheme.CORNER - 2, 2)), _plate())


## 裏（使った必殺の札）: 暗い地に、金の菱形の模様。
func _draw_back(rect: Rect2, color: Color) -> void:
	draw_style_box(UiTheme.box(Color("1a1408"), Color(color, 0.45), 2, UiTheme.CORNER + 1), rect)
	var c := rect.get_center()
	var r := minf(rect.size.x, rect.size.y) * 0.3
	for i in 3:
		var s := r * (1.0 - i * 0.3)
		draw_polyline(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.7, 0), c + Vector2(0, s), c + Vector2(-s * 0.7, 0), c + Vector2(0, -s)]), Color(Palette.ACCENT, 0.25), 1.5, true)
