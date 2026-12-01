extends Control
## 必殺の見せ場の帯（docs/battle-view.md の「必殺の見せ場」）。必殺技（手札なしの対戦とストーリー）と必殺の札（手札ありの対戦）で同じものを使う。
## 画面の上下に黒い帯（締まる）が下り、画面が暗くなり、陣営の色の斜めの帯が左から走り込む。帯の左に将の姿の切り抜き（3D の駒を写す。
## unit_portrait.gd）、右へ技の名前（大きな明朝）と、上に小さく陣営の名前。必殺の札は、帯の右に札の顔が開く。帯の後ろに軍の紋を薄く大きく。
## 帯は流れる光の筋で動いて見える。帯が退いたあとも上下の黒い帯は残り、技の動き（playback_finisher.gd）が終わったら上がる（close）。
## 絵は使わない（形はコードで描く。将の姿は盤の駒と同じ 3D の形）。秒数は Engine.time_scale に従う（CPU の番の速さに合わせて縮む）。
## 大きさは画面の大きさで決まり、中身（技の名前、札の有無）では変わらない。

const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const UnitPortrait := preload("res://game/unit_portrait.gd")
const CardFace := preload("res://game/card_face.gd")
const Crest := preload("res://game/crest.gd")
const Steady := preload("res://game/steady.gd")

## 上下の黒い帯の高さ（画面の高さに対する割合）と、帯の高さ（画面の高さに対する割合と、下限・上限 px）。
const BARS := 0.085
const BAND := 0.3
const BAND_MIN := 170.0
const BAND_MAX := 360.0
## 帯の真ん中の高さ（画面の高さに対する割合。盤の真ん中より少し下。将の頭が帯の上へ出る）。
const BAND_CENTER := 0.54
## 帯の傾き（帯の高さに対する、上の縁と下の縁の横のずれ）。
const SLANT := 0.22
## 暗くする濃さ（帯が出ている間）。
const DIM := 0.5
## 秒数: 黒い帯が下りて帯が走り込む、姿と名前が滑り込む、見せる、帯が退く、黒い帯が上がる。
const OPEN_TIME := 0.16
const SLIDE_TIME := 0.22
const HOLD_TIME := 0.62
const LEAVE_TIME := 0.18
const CLOSE_TIME := 0.22
## 見せ場の帯が出てから退き終わるまでの秒数（技の動きは、このあとに始まる）。
const SHOW_TIME := OPEN_TIME + SLIDE_TIME + HOLD_TIME + LEAVE_TIME
## 帯の上の札の大きさ（帯の高さに対する割合。縦長）。
const CARD_HEIGHT := 0.86
## 光の筋の数と、流れる速さ（帯の幅に対する割合 / 秒）。
const STREAKS := 9
const STREAK_SPEED := 1.6

## 帯が退き終わった（上下の黒い帯は残る）。
signal band_left

var _color := Color.WHITE
var _army := UnitKind.Army.NONE
## 黒い帯の下り具合、暗さ、帯の走り込み具合（0〜1。左から伸びる）、帯の開き具合（縦。退くときに閉じる）、帯の光（出た瞬間）。
var _bars := 0.0
var _dim := 0.0
var _reach := 0.0
var _open := 1.0
var _shine := 0.0
var _time := 0.0
var _tween: Tween
var _portrait: UnitPortrait
var _title: Label
var _caption: Label
var _card: CardFace
var _crest: Crest
## 姿・名前・札の、帯の中の置き場所（滑り込む先）。
var _portrait_at := Vector2.ZERO
var _title_at := Vector2.ZERO
var _card_at := Vector2.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_crest = Crest.new(UnitKind.Army.NONE, 64.0)
	_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_crest)
	_portrait = UnitPortrait.new(Vector2(200.0, 240.0))
	_portrait.framed = false
	_portrait.clip_contents = false
	add_child(_portrait)
	_caption = _make_label(UiTheme.FONT_BODY, Palette.ACCENT)
	_title = _make_label(UiTheme.FONT_HEADING, Palette.TEXT)
	_card = CardFace.new(Vector2(100.0, 140.0))
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)
	resized.connect(_layout)
	Steady.mark(self, "battle.finisher", Steady.RECT)


func _make_label(font: Font, color: Color) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.08, 0.95))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	add_child(label)
	return label


## 見せ場の帯を出す。title は技の名前、caption は上の小さな文（陣営）、color は陣営の色、army は帯の後ろの紋の軍。
## figure は帯の左に立たせる姿 [種類, 陣営, 進化したか, 将の姿]（空なら立たせない）。card は帯の右に開く札（負なら出さない）。
## 帯が退き終わると band_left が出る（上下の黒い帯は close まで残る）。
func open(title: String, caption: String, color: Color, army: UnitKind.Army, figure: Array, card := -1) -> void:
	_color = color
	_army = army
	_title.text = title
	_caption.text = caption
	_portrait.visible = not figure.is_empty()
	if not figure.is_empty():
		_portrait.show_unit(figure[0], figure[1], UnitKind.Army.NONE, figure[2], figure[3])
	_card.visible = card >= 0
	if card >= 0:
		_card.show_card(card)
	_crest.army = army
	_crest.tint = Color(Crest.color_of(army).lightened(0.3), 0.16)
	_crest.visible = army != UnitKind.Army.NONE
	_crest.queue_redraw()
	_layout()
	visible = true
	_time = 0.0
	if _tween != null:
		_tween.kill()
	_set_parts(0.0)
	_open = 1.0
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_method(_set_bars, _bars, 1.0, OPEN_TIME).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_set_dim, 0.0, DIM, OPEN_TIME)
	_tween.tween_method(_set_reach, 0.0, 1.0, OPEN_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.chain().tween_method(_set_parts, 0.0, 1.0, SLIDE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_tween.tween_method(_set_shine, 1.0, 0.0, SLIDE_TIME + 0.2)
	_tween.chain().tween_interval(HOLD_TIME)
	_tween.chain().tween_method(_set_open, 1.0, 0.0, LEAVE_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_method(_set_dim, DIM, 0.0, LEAVE_TIME)
	_tween.chain().tween_callback(band_left.emit)


## 上下の黒い帯を上げて、見せ場を終える。
func close() -> void:
	if not visible:
		return
	if _tween != null:
		_tween.kill()
	_open = 0.0
	_dim = 0.0
	_set_parts(1.0)
	_tween = create_tween()
	_tween.tween_method(_set_bars, _bars, 0.0, CLOSE_TIME).set_ease(Tween.EASE_IN)
	_tween.tween_callback(hide)


## すぐに消す（相手の番のスキップ、場面を抜けたとき）。
func stop() -> void:
	if _tween != null:
		_tween.kill()
	_bars = 0.0
	_dim = 0.0
	_open = 0.0
	visible = false


## 帯（姿と名前）が出ているか。検査用。
func is_band_shown() -> bool:
	return visible and _open > 0.0 and _reach > 0.0


## 上下の黒い帯が出ているか。検査用。
func are_bars_shown() -> bool:
	return visible and _bars > 0.0


## 出している技の名前と上の小さな文。検査用。
func texts() -> Array[String]:
	return [_caption.text, _title.text]


## 立たせている姿（unit_portrait.gd の shown。立たせていなければ空）。検査用。
func shown_figure() -> Array:
	return _portrait.shown() if _portrait.visible else []


## 帯の四角（傾きを含めた外の四角。画面の座標）。
func band_rect() -> Rect2:
	var height := band_height()
	return Rect2(0.0, size.y * BAND_CENTER - height / 2.0, size.x, height)


func band_height() -> float:
	return clampf(size.y * BAND, BAND_MIN, BAND_MAX)


func _layout() -> void:
	var band := band_rect()
	var height := band.size.y
	var figure_size := Vector2(height * 1.0, height * 1.32)
	_portrait.custom_minimum_size = figure_size
	_portrait.size = figure_size
	_portrait_at = Vector2(size.x * 0.06, band.end.y - figure_size.y + height * 0.04)
	var left := _portrait_at.x + figure_size.x + height * 0.1
	var card_size := Vector2(height * CARD_HEIGHT * 0.72, height * CARD_HEIGHT)
	_card.size = card_size
	_card.custom_minimum_size = card_size
	_card.pivot_offset = card_size / 2.0
	_card_at = Vector2(size.x * 0.94 - card_size.x, band.get_center().y - card_size.y / 2.0)
	var right := (_card_at.x - height * 0.15) if _card.visible else size.x * 0.94
	var title_size := clampi(int(height * 0.36), 30, 120)
	_title.add_theme_font_size_override("font_size", title_size)
	_title.add_theme_constant_override("outline_size", maxi(6, title_size / 7))
	_title.size = Vector2(maxf(right - left, 40.0), title_size * 1.4)
	_title_at = Vector2(left, band.get_center().y - _title.size.y / 2.0 + height * 0.08)
	var caption_size := clampi(int(height * 0.13), 14, 44)
	_caption.add_theme_font_size_override("font_size", caption_size)
	_caption.add_theme_constant_override("outline_size", maxi(4, caption_size / 5))
	_caption.size = Vector2(_title.size.x, caption_size * 1.5)
	_caption.position = Vector2(left + height * 0.05, _title_at.y - _caption.size.y * 0.7)
	var crest := height * 1.5
	_crest.size = Vector2(crest, crest)
	_crest.position = Vector2(size.x * 0.62 - crest / 2.0, band.get_center().y - crest / 2.0)
	_set_parts(_parts)


var _parts := 1.0


## 姿・名前・札の滑り込み具合（0 で帯の外、1 で置き場所）。
func _set_parts(t: float) -> void:
	_parts = t
	var slide := (1.0 - t) * size.x * 0.35
	_portrait.position = _portrait_at - Vector2(slide, 0.0)
	_portrait.modulate.a = clampf(t * 1.5, 0.0, 1.0) * _open
	_title.position = _title_at + Vector2(slide, 0.0)
	_title.modulate.a = clampf(t * 1.5, 0.0, 1.0) * _open
	_caption.modulate.a = _title.modulate.a
	_caption.position.x = _title_at.x + slide * 0.6 + band_height() * 0.05
	_card.position = _card_at
	_card.scale = Vector2.ONE * lerpf(0.4, 1.0, clampf(t, 0.0, 1.2))
	_card.rotation = deg_to_rad(lerpf(-24.0, -6.0, clampf(t, 0.0, 1.0)))
	_card.modulate.a = clampf(t * 2.0, 0.0, 1.0) * _open
	_crest.modulate.a = _open * clampf(_reach, 0.0, 1.0)
	queue_redraw()


func _set_bars(t: float) -> void:
	_bars = t
	queue_redraw()


func _set_dim(t: float) -> void:
	_dim = t
	queue_redraw()


func _set_reach(t: float) -> void:
	_reach = t
	_crest.modulate.a = _open * t
	queue_redraw()


func _set_open(t: float) -> void:
	_open = t
	_set_parts(_parts)


func _set_shine(t: float) -> void:
	_shine = t
	queue_redraw()


func _process(delta: float) -> void:
	if visible and _open > 0.0:
		_time += delta
		queue_redraw()


func _draw() -> void:
	if _dim > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.0, 0.02, _dim))
	if _open > 0.0 and _reach > 0.0:
		_draw_band()
	if _bars > 0.0:
		var bar := size.y * BARS * _bars
		var edge := Color(Palette.ACCENT, 0.55 * _bars)
		draw_rect(Rect2(0.0, 0.0, size.x, bar), Color(0.0, 0.0, 0.0, 0.92))
		draw_rect(Rect2(0.0, size.y - bar, size.x, bar), Color(0.0, 0.0, 0.0, 0.92))
		draw_line(Vector2(0.0, bar), Vector2(size.x, bar), edge, 2.0)
		draw_line(Vector2(0.0, size.y - bar), Vector2(size.x, size.y - bar), edge, 2.0)


## 斜めの帯: 左から伸び（_reach）、退くときは縦に閉じる（_open）。地は陣営の色の濃淡、上下の縁は金、流れる光の筋。
func _draw_band() -> void:
	var band := band_rect()
	var center := band.get_center().y
	var half := band.size.y / 2.0 * _open
	var slant := band.size.y * SLANT
	var right := lerpf(-slant, size.x + slant, _reach)
	var top_left := Vector2(-slant, center - half)
	var top_right := Vector2(right, center - half)
	var bottom_right := Vector2(right - slant * _open, center + half)
	var bottom_left := Vector2(-slant * 2.0, center + half)
	var deep := _color.darkened(0.62)
	var mid := _color.darkened(0.2)
	var shape := PackedVector2Array([top_left, top_right, bottom_right, bottom_left])
	draw_polygon(shape, PackedColorArray([Color(mid, 0.94), Color(deep, 0.9), Color(deep, 0.9), Color(_color.darkened(0.4), 0.94)]))
	# 帯の真ん中を横切る淡い光（帯に厚みが出る）。
	var glow := Color(_color.lightened(0.5), 0.16)
	draw_polygon(
		PackedVector2Array([Vector2(top_left.x, center - half * 0.35), Vector2(right, center - half * 0.35), Vector2(right - slant * 0.5 * _open, center + half * 0.05), Vector2(bottom_left.x, center + half * 0.05)]),
		PackedColorArray([Color(glow, 0.0), glow, glow, Color(glow, 0.0)]))
	# 流れる光の筋（左から右へ）。
	for i in STREAKS:
		var lane := center - half * 0.85 + half * 1.7 * (float(i) + 0.5) / STREAKS
		var phase := fposmod(_time * STREAK_SPEED * (0.7 + 0.08 * (i % 4)) + i * 0.37, 1.3) - 0.15
		var x := phase * size.x
		var length := size.x * (0.08 + 0.03 * (i % 3))
		if x - length > right:
			continue
		draw_line(Vector2(x - length, lane), Vector2(minf(x, right), lane), Color(1.0, 1.0, 1.0, 0.1 + 0.05 * (i % 2)), 2.0 if i % 3 == 0 else 1.0)
	var gold := Color(Palette.ACCENT, 0.95)
	draw_line(top_left, top_right, gold, 3.0)
	draw_line(bottom_left, bottom_right, gold, 3.0)
	draw_line(top_left + Vector2(0.0, 7.0), top_right + Vector2(0.0, 7.0), Color(gold, 0.35), 1.0)
	draw_line(bottom_left - Vector2(0.0, 7.0), bottom_right - Vector2(0.0, 7.0), Color(gold, 0.35), 1.0)
	if _shine > 0.0:
		draw_polygon(shape, PackedColorArray([Color(1, 1, 1, 0.45 * _shine), Color(1, 1, 1, 0.1 * _shine), Color(1, 1, 1, 0.1 * _shine), Color(1, 1, 1, 0.45 * _shine)]))
