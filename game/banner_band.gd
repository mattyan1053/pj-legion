extends Control
## 画面の中央の知らせの帯（番の切り替わり、聖遺物、拠点）。画面の幅いっぱいに、真ん中が濃く、両端へ消える帯を描き、
## 上と下の縁に細い線を引く。文字は、上に重ねる Label（label）。絵は使わない。
##
## 出すとき（play）は、帯が上下に開き、文字が横から滑り込む。消えるまでの長さは、開く動きを足しても変えない（待ち時間を増やさない）。
## 強い知らせ（strong。拠点の占拠が近い）は、帯を高くし、縁の線を金にする。
## 番の知らせ（army を渡す）は、文字の左右にその軍の紋（crest.gd）を立て、開いたあとに光が帯を左から右へ 1 度横切る。

const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Crest := preload("res://game/crest.gd")

## 帯の高さ（ふつう・強い知らせ）。
const HEIGHT := 84.0
const HEIGHT_STRONG := 108.0
## 帯の地の濃さ（真ん中）と、陣営の色を混ぜる割合。
const FILL_ALPHA := 0.82
const TINT := 0.38
## 開くまで・出ている間・消えるまでの秒数。
const OPEN_TIME := 0.16
const HOLD_TIME := 0.9
const FADE_TIME := 0.5
## 文字が滑り込む距離。
const SLIDE := 36.0
## 番の知らせの紋の大きさと、文字との間。紋は小さいところから回りながら開く（CREST_TIME）。
const CREST_SIZE := 54.0
const CREST_GAP := 22.0
const CREST_TIME := 0.32
## 横切る光: 開き終えてから SWEEP_TIME 秒で左の端から右の端へ。幅と濃さ。
const SWEEP_TIME := 0.5
const SWEEP_WIDTH := 140.0
const SWEEP_ALPHA := 0.3

var label: Label
## 番の知らせの、文字の左右の紋。
var _crests: Array[Crest] = []
## 横切る光の位置（0 = 左の端、1 = 右の端。外なら描かない）。
var _sweep := -1.0
var _color := Color.WHITE
var _strong := false
## 帯の開き具合（0〜1）。
var _open := 1.0
var _tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", UiTheme.FONT_HEADING)
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	for i in 2:
		var crest := Crest.new(UnitKind.Army.NONE, CREST_SIZE)
		crest.visible = false
		add_child(crest)
		_crests.append(crest)
	resized.connect(_place_label)


## text を color（陣営の色など）の帯で出す。army を渡すと、番の知らせとして、文字の左右にその軍の紋を立てて光を横切らせる。
func play(text: String, color: Color, strong := false, army := UnitKind.Army.NONE) -> void:
	_color = color
	_strong = strong
	custom_minimum_size.y = HEIGHT_STRONG if strong else HEIGHT  # 高さは最小の大きさで決める（横の端に留めた帯の size は、直に決めない）
	label.text = text
	label.add_theme_font_size_override("font_size", 46 if strong else 40)
	label.add_theme_color_override("font_color", Palette.ACCENT if strong else color.lightened(0.62))
	var crested := army != UnitKind.Army.NONE
	for crest in _crests:
		crest.army = army
		crest.visible = crested
		crest.queue_redraw()
	_sweep = -1.0
	_place_label()
	modulate.a = 1.0
	visible = true
	if _tween != null:
		_tween.kill()
	_set_open(0.0)
	_tween = create_tween()
	_tween.tween_method(_set_open, 0.0, 1.0, OPEN_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if crested:
		# 紋が回りながら開き、光が帯を横切る（帯が出ている長さは変えない）。
		for i in _crests.size():
			var turn := -0.5 if i == 0 else 0.5
			_tween.parallel().tween_property(_crests[i], "scale", Vector2.ONE, CREST_TIME).from(Vector2.ONE * 0.4) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_tween.parallel().tween_property(_crests[i], "rotation", 0.0, CREST_TIME).from(turn) \
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_method(_set_sweep, 0.0, 1.0, SWEEP_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_interval(maxf(HOLD_TIME - maxf(OPEN_TIME, CREST_TIME) - SWEEP_TIME, 0.0))
	else:
		_tween.tween_interval(HOLD_TIME - OPEN_TIME)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(hide)


## すぐに消す。
func stop() -> void:
	if _tween != null:
		_tween.kill()
	visible = false


func _set_open(value: float) -> void:
	_open = value
	label.modulate.a = value
	label.position.x = (1.0 - value) * -SLIDE
	for crest in _crests:
		crest.modulate.a = value
	queue_redraw()


func _set_sweep(value: float) -> void:
	_sweep = value if value < 1.0 else -1.0
	queue_redraw()


func _place_label() -> void:
	label.size = size
	label.position = Vector2((1.0 - _open) * -SLIDE, 0.0)
	# 紋は、文字の左右に、文字の幅に合わせて置く（帯の大きさは変えない）。
	var font := label.get_theme_font(&"font")
	var text_width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x
	for i in _crests.size():
		var crest := _crests[i]
		crest.size = Vector2.ONE * CREST_SIZE
		crest.pivot_offset = crest.size / 2.0
		var side := -1.0 if i == 0 else 1.0
		var x := size.x / 2.0 + side * (text_width / 2.0 + CREST_GAP + CREST_SIZE / 2.0)
		crest.position = Vector2(x - CREST_SIZE / 2.0, (size.y - CREST_SIZE) / 2.0)
		crest.modulate.a = _open


func _draw() -> void:
	var half := size.y / 2.0 * _open
	if half <= 0.5:
		return
	var middle := size.y / 2.0
	var fill := Color(Palette.INK.lerp(_color, TINT), FILL_ALPHA)
	var clear := Color(fill, 0.0)
	var line := Palette.ACCENT if _strong else _color.lightened(0.45)
	var line_clear := Color(line, 0.0)
	# 横に 4 つに分けて、両端へ消える。
	var stops: Array[float] = [0.0, 0.22, 0.78, 1.0]
	var fills: Array[Color] = [clear, fill, fill, clear]
	var lines: Array[Color] = [line_clear, line, line, line_clear]
	for i in 3:
		var left := size.x * stops[i]
		var right := size.x * stops[i + 1]
		draw_polygon(
			PackedVector2Array([Vector2(left, middle - half), Vector2(right, middle - half), Vector2(right, middle + half), Vector2(left, middle + half)]),
			PackedColorArray([fills[i], fills[i + 1], fills[i + 1], fills[i]]))
		for edge: float in [middle - half, middle + half - 2.0]:
			draw_polygon(
				PackedVector2Array([Vector2(left, edge), Vector2(right, edge), Vector2(right, edge + 2.0), Vector2(left, edge + 2.0)]),
				PackedColorArray([lines[i], lines[i + 1], lines[i + 1], lines[i]]))
		if _strong:
			# 強い知らせは、縁の内側にもう 1 本、細い線。
			for edge: float in [middle - half + 6.0, middle + half - 7.0]:
				draw_polygon(
					PackedVector2Array([Vector2(left, edge), Vector2(right, edge), Vector2(right, edge + 1.0), Vector2(left, edge + 1.0)]),
					PackedColorArray([Color(lines[i], lines[i].a * 0.6), Color(lines[i + 1], lines[i + 1].a * 0.6), Color(lines[i + 1], lines[i + 1].a * 0.6), Color(lines[i], lines[i].a * 0.6)]))
	if _sweep >= 0.0:
		_draw_sweep(middle, half)


## 帯を斜めに横切る光（真ん中が明るく、左右へ消える平行四辺形）。帯の両端ほど薄い。
func _draw_sweep(middle: float, half: float) -> void:
	var x := lerpf(-SWEEP_WIDTH, size.x + SWEEP_WIDTH, _sweep)
	var lean := half * 0.6
	var edge_fade := clampf(minf(x, size.x - x) / (size.x * 0.22), 0.0, 1.0)
	var bright := Color(Color.WHITE, SWEEP_ALPHA * edge_fade)
	var clear := Color(Color.WHITE, 0.0)
	var top := middle - half
	var bottom := middle + half
	for piece: Array in [[x - SWEEP_WIDTH / 2.0, x, clear, bright], [x, x + SWEEP_WIDTH / 2.0, bright, clear]]:
		var a: float = piece[0]
		var b: float = piece[1]
		draw_polygon(
			PackedVector2Array([Vector2(a + lean, top), Vector2(b + lean, top), Vector2(b - lean, bottom), Vector2(a - lean, bottom)]),
			PackedColorArray([piece[2], piece[3], piece[3], piece[2]]))
