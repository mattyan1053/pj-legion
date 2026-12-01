extends PanelContainer
## 決着の画面（result_screen.gd）の戦績の 1 つ: 沈んだ地に真鍮の縁の小さな札に、上に項目の名前（小さく沈めて）、下に大きな数と単位。
## 聖遺物は、数の代わりに聖遺物の印（relic_icon.gd）を並べる。大きさは決まっていて（SIZE）、中身で変わらない。

const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const RelicIcon := preload("res://game/relic_icon.gd")

const SIZE := Vector2(100.0, 78.0)
const CAPTION_FONT := 13
const NUMBER_FONT := 32
const UNIT_FONT := 14

var _caption: Label
var _value: HBoxContainer


func _init(caption: String) -> void:
	custom_minimum_size = SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.7), Color(Palette.BORDER, 0.9), 1, 6, 4.0))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	_caption = _label(CAPTION_FONT, Palette.TEXT_DIM)
	_caption.text = caption
	column.add_child(_caption)
	_value = HBoxContainer.new()
	_value.alignment = BoxContainer.ALIGNMENT_CENTER
	_value.add_theme_constant_override("separation", 3)
	_value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_value.custom_minimum_size.y = NUMBER_FONT + 8.0
	column.add_child(_value)


## 数 number と単位 unit（「17」「ターン」）。color は数の色。
func show_number(number: int, unit: String, color := Palette.TEXT) -> void:
	var big := _label(NUMBER_FONT, color)
	big.text = str(number)
	big.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_value.add_child(big)
	var small := _label(UNIT_FONT, Palette.TEXT_DIM)
	small.text = unit
	small.size_flags_vertical = Control.SIZE_SHRINK_END
	small.custom_minimum_size.y = NUMBER_FONT * 0.95
	small.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_value.add_child(small)


## 聖遺物の印を並べる（乗せると名前）。
func show_relics(relics: Array) -> void:
	for relic: Relics.Id in relics:
		var icon := RelicIcon.new(relic)
		icon.set_lit(true)
		icon.scale = Vector2.ONE
		_value.add_child(icon)


## 数の文字（検査用。聖遺物は空）。
func number_text() -> String:
	return (_value.get_child(0) as Label).text if _value.get_child_count() > 0 and _value.get_child(0) is Label else ""


func _label(font_size: int, color: Color) -> Label:
	var label := UiTheme.outlined_label(font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
