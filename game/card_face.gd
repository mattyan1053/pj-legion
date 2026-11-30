extends Control
## 手札の札 1 枚の顔（docs/hand-cards.md の「画面」）。絵は使わず、ここで描く: 地と枠、札ごとの印（glyph）、名前。
## 手札の帯・必殺の札の欄・部隊編成の山の窓・札を使ったときに盤へ飛ぶ札が、同じ顔を使う。大きさは置く側が決め、中身で変えない。
##
## - 枠の色: 共通の札は水色、軍の札はその軍の色、必殺の札は金（二重の枠と、斜めの光の筋）。左上に、軍の札・必殺の札は軍の紋。
## - 印: 札が何をするかの形（動かす矢印、爆ぜる星、盾、結び目、札の束など。CardLooks.glyph_of）。
## - 横長なら印を左・名前を右に、縦長なら印を上・名前を下に置く。
## - 状態: usable が偽なら沈める。lifted（マウスを乗せている）なら縁を明るく、少し持ち上げる。chosen（相手を選んでいる途中）なら金の光の輪。

const CardLooks := preload("res://game/card_looks.gd")
const Names := preload("res://game/names.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Crest := preload("res://game/crest.gd")

## 持ち上げる高さ（px）。
const LIFT := 4.0

var card := -1
var usable := true
var lifted := false
var chosen := false
## 名前の代わりに出す文（「もう一度押して使用」など。空なら札の名前）。
var note := ""

var _name: Label
var _crest: Control


func _init(size_ := Vector2(92.0, 50.0)) -> void:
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
	resized.connect(_layout)


## 札 id を出す（負なら空の欄）。
func show_card(id: int, can_use := true, is_lifted := false, is_chosen := false, replaced := "") -> void:
	card = id
	usable = can_use
	lifted = is_lifted
	chosen = is_chosen
	note = replaced
	if _crest != null:
		_crest.queue_free()
		_crest = null
	if card >= 0 and Card.army_of(card) != UnitKind.Army.NONE:
		_crest = Crest.new(Card.army_of(card), 14.0, CardLooks.card_color(card))
		add_child(_crest)
	_name.text = "" if card < 0 else (note if note != "" else Names.card(card))
	_name.add_theme_color_override("font_color", Palette.ACCENT if card >= 0 and Card.is_special(card) else Palette.TEXT)
	modulate = Color(1, 1, 1, 1.0 if usable or card < 0 else 0.5)
	_layout()
	queue_redraw()


## いま出している文（札の名前か、置き換えた文。空の欄は空）。検査用。
func text() -> String:
	return _name.text


## 並べ方: 横長で名前の入る幅があれば印を左・名前を右（SIDE）、横長で幅が足りなければ印を左上の隅に小さく・名前を幅いっぱい（COMPACT）、縦長なら印を上・名前を下（TALL）。
enum Layout { SIDE, COMPACT, TALL }


func _layout_kind() -> Layout:
	if size.x < size.y * 1.4:
		return Layout.TALL
	return Layout.SIDE if size.x - size.y * 0.62 - 12.0 >= 5.0 * clampf(size.y * 0.34, 13.0, 18.0) else Layout.COMPACT


func _wide() -> bool:
	return _layout_kind() != Layout.TALL


func _layout() -> void:
	if _name == null:
		return
	var lift := -LIFT if lifted else 0.0
	var long := note != ""
	var kind := _layout_kind()
	if kind == Layout.SIDE:
		var glyph := size.y * 0.62
		_name.position = Vector2(glyph + 8.0, lift)
		_name.size = Vector2(size.x - glyph - 12.0, size.y)
		_name.add_theme_font_size_override("font_size", 11 if long else int(clampf(size.y * 0.34, 13.0, 18.0)))
		_name.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY if long else TextServer.AUTOWRAP_OFF
	elif kind == Layout.COMPACT:
		_name.position = Vector2(4.0, size.y * 0.3 + lift)
		_name.size = Vector2(size.x - 8.0, size.y * 0.66)
		_name.add_theme_font_size_override("font_size", 11 if long else 15)
		_name.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY if long else TextServer.AUTOWRAP_OFF
	else:
		_name.position = Vector2(4.0, size.y * 0.68 + lift)
		_name.size = Vector2(size.x - 8.0, size.y * 0.28)
		_name.add_theme_font_size_override("font_size", int(clampf(size.x * 0.13, 13.0, 26.0)))
		_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	if _crest != null:
		var side := clampf(minf(size.x, size.y) * 0.24, 10.0, 26.0)
		_crest.custom_minimum_size = Vector2.ONE * side
		_crest.size = Vector2.ONE * side
		_crest.position = Vector2(size.x - side - 4.0, 3.0 + lift)


func _draw() -> void:
	var lift := Vector2(0.0, -LIFT if lifted else 0.0)
	var rect := Rect2(lift + Vector2(1, 1), size - Vector2(2, 2))
	if card < 0:
		draw_style_box(UiTheme.box(Color(Palette.PANEL, 0.7), Color(Palette.BORDER, 0.45), 1, UiTheme.CORNER), rect)
		return
	var color := CardLooks.card_color(card)
	var special := Card.is_special(card)
	if chosen:
		draw_style_box(UiTheme.box(Color(0, 0, 0, 0), Color(Palette.ACCENT, 0.85), 3, UiTheme.CORNER + 2), rect.grow(1.0))
	var fill := Palette.RAISED.lerp(color, 0.16) if usable else Palette.PANEL
	if special:
		fill = Color("2a1d0c").lerp(Palette.CHOSEN, 0.5)
	var border := color.lightened(0.25) if lifted else color
	draw_style_box(UiTheme.box(fill, border, 2, UiTheme.CORNER), rect)
	# 上の縁の帯（札の種類の色）。必殺の札は、斜めの光の筋と、内側の二重の枠。
	draw_rect(Rect2(rect.position + Vector2(3, 3), Vector2(rect.size.x - 6, 3)), Color(color, 0.9))
	if special:
		var inner := rect.grow(-4.0)
		draw_style_box(UiTheme.box(Color(0, 0, 0, 0), Color(Palette.ACCENT, 0.55), 1, maxi(UiTheme.CORNER - 2, 2)), inner)
		for i in 3:
			var x := inner.position.x + inner.size.x * (0.25 + 0.22 * i)
			var top := Vector2(x, inner.position.y + 2)
			var bottom := Vector2(x - inner.size.y * 0.5, inner.end.y - 2)
			draw_line(top, bottom, Color(Palette.ACCENT, 0.08), 6.0)
	var center: Vector2
	var radius: float
	var kind := _layout_kind()
	if kind == Layout.SIDE:
		radius = size.y * 0.3
		center = lift + Vector2(4.0 + radius + 2.0, size.y * 0.5 + 1.0)
	elif kind == Layout.COMPACT:
		radius = size.y * 0.16
		center = lift + Vector2(6.0 + radius, 8.0 + radius)
	else:
		radius = minf(size.x, size.y) * 0.24
		center = lift + Vector2(size.x * 0.5, size.y * 0.38)
	draw_circle(center, radius, Color(Palette.INK, 0.75))
	draw_arc(center, radius, 0.0, TAU, 32, Color(color, 0.8), maxf(1.5, radius * 0.08), true)
	CardLooks.draw_glyph(self, CardLooks.glyph_of(card), center, radius * 0.68, color.lightened(0.35))
