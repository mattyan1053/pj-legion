extends Control
## 話の扉: 話を始めるとき、場面の切り替えの幕（app.gd の暗転）の上に、話の番号と題、物語の軍の紋を出す。絵は使わず、文字と線と紋で組む。
## 出し方（show_card）と消し方（hide_card）はアプリが、幕が覆っている間に呼ぶ。入力は通す（幕が止める）。

const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const UiTaper := preload("res://game/ui_taper.gd")
const Crest := preload("res://game/crest.gd")

## 出るまで・消えるまでの秒。後ろの大きな紋は、出る間に少し大きいところから縮んで止まる（BACK_FROM 倍）。
const IN_TIME := 0.35
const OUT_TIME := 0.25
const BACK_FROM := 1.12
## 紋の大きさと、後ろに薄く大きく敷く紋の大きさ・濃さ。
const CREST_SIZE := 46.0
const BACK_CREST_SIZE := 360.0
const BACK_CREST_ALPHA := 0.08
## 番号と題の字の大きさ。
const NUMBER_FONT := 20
const TITLE_FONT := 52

var _number: Label
var _title: Label
var _crest: Crest
var _back_crest: Crest
var _column: VBoxContainer
var _tween: Tween


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_back_crest = Crest.new(UnitKind.Army.NONE, BACK_CREST_SIZE)
	_back_crest.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_back_crest.position -= Vector2.ONE * BACK_CREST_SIZE / 2.0
	_back_crest.modulate.a = BACK_CREST_ALPHA
	add_child(_back_crest)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_column = VBoxContainer.new()
	_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_theme_constant_override("separation", 10)
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_column)
	_number = UiTheme.outlined_label(NUMBER_FONT)
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_number.add_theme_color_override("font_color", Palette.ACCENT)
	_column.add_child(_number)
	var rule := HBoxContainer.new()
	rule.alignment = BoxContainer.ALIGNMENT_CENTER
	rule.add_theme_constant_override("separation", 14)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.add_child(UiTaper.new(false, Palette.BORDER_BRIGHT, 160.0))
	_crest = Crest.new(UnitKind.Army.NONE, CREST_SIZE)
	rule.add_child(_crest)
	rule.add_child(UiTaper.new(true, Palette.BORDER_BRIGHT, 160.0))
	_column.add_child(rule)
	_title = UiTheme.outlined_label(TITLE_FONT)
	_title.add_theme_font_override("font", UiTheme.FONT_HEADING)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_constant_override("outline_size", 10)
	_column.add_child(_title)


## 扉を出す。number は「第 7 話」、title は話の題、army は物語の軍（紋と色。軍なしなら紋を出さない）。
func show_card(number: String, title: String, army: UnitKind.Army) -> void:
	_number.text = number
	_title.text = title
	for crest: Crest in [_crest, _back_crest]:
		crest.army = army
		crest.visible = army != UnitKind.Army.NONE
		crest.queue_redraw()
	visible = true
	modulate.a = 0.0
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(self, "modulate:a", 1.0, IN_TIME)
	_back_crest.pivot_offset = _back_crest.size / 2.0
	_tween.tween_property(_back_crest, "scale", Vector2.ONE, IN_TIME * 2.0).from(Vector2.ONE * BACK_FROM) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## 扉を消す（幕が明けるのと一緒に）。
func hide_card() -> void:
	if not visible:
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(self, "modulate:a", 0.0, OUT_TIME)
	_tween.tween_callback(hide)


## 出ている題（出ていなければ空。検査用）。
func shown_title() -> String:
	return _title.text if visible else ""
