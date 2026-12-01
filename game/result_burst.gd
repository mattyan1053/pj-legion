extends Control
## 決着の画面の、見出しの後ろの見せ場（result_screen.gd が、光と粒の上・見出しの下に置く）。絵は使わず、ここで描く。
## - 勝ち（lit）: 見出しの真ん中から、ゆっくり回る光の筋と、見出しが止まった瞬間に広がる光の輪とひらめき。
## - 負け: 光の筋は出さない。見出しが落ちて止まった瞬間に、冷たい色の輪が 1 つ広がる。
## どこから出すか（center）と、どこまで出たか（rays・ring）は、決着の画面が段階の時刻で動かす。入力は通す。

## 光の筋の数・1 本の幅（度）・回る速さ（度 / 秒）・真ん中の濃さ。
const RAYS := 14
const RAY_WIDTH := 6.0
const SPIN := 5.0
const RAY_ALPHA := 0.17
## 輪の大きさ（始め・終わりの半径）と太さ（始め・終わり）。
const RING_FROM := 40.0
const RING_TO := 560.0
const RING_WIDTH_FROM := 22.0
const RING_WIDTH_TO := 2.0
## 輪と一緒に出るひらめき（勝ちだけ）の大きさと濃さ。
const FLASH_RADIUS := 300.0
const FLASH_ALPHA := 0.28

## 光の筋と輪の出どころ（この Control の中の位置）。
var center := Vector2.ZERO:
	set(value):
		center = value
		queue_redraw()
## 光の筋の濃さ（0〜1）。
var rays := 0.0:
	set(value):
		rays = value
		queue_redraw()
## 輪の進み（0 = 出る前、1 = 消えた）。
var ring := 1.0:
	set(value):
		ring = value
		queue_redraw()

var _lit := true
var _color := Color.WHITE
var _spin := 0.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## 出し方を決めて、始めの形（筋も輪も無し）にする。lit は勝ち（筋と金の輪）か、負け（冷たい輪だけ）か。color は見出しの色。
func prepare(lit: bool, color: Color) -> void:
	_lit = lit
	_color = color
	_spin = 0.0
	rays = 0.0
	ring = 1.0
	visible = true


## 何も出さない（引き分け）。
func stop() -> void:
	visible = false


func _process(delta: float) -> void:
	if not is_visible_in_tree() or rays <= 0.0:
		return
	_spin = fmod(_spin + SPIN * delta, 360.0)
	queue_redraw()


func _draw() -> void:
	if _lit and rays > 0.0:
		_draw_rays()
	if ring < 1.0:
		_draw_ring()


## 真ん中で濃く、外へ消える細い三角を、等しい間で並べる。
func _draw_rays() -> void:
	var reach := size.length()
	var inner := Color(_color.lightened(0.3), RAY_ALPHA * rays)
	var outer := Color(_color, 0.0)
	var half := deg_to_rad(RAY_WIDTH / 2.0)
	for i in RAYS:
		var angle := deg_to_rad(_spin + 360.0 * i / RAYS)
		var left := center + Vector2.from_angle(angle - half) * reach
		var right := center + Vector2.from_angle(angle + half) * reach
		draw_polygon(PackedVector2Array([center, left, right]), PackedColorArray([inner, outer, outer]))


## 広がって薄くなる輪（勝ちは白っぽい金を 2 重に、負けは見出しの冷たい色を沈めた 1 本）と、勝ちは真ん中のひらめき。
func _draw_ring() -> void:
	var t := 1.0 - pow(1.0 - ring, 3.0)  # 速く出て、ゆっくり止まる
	var fade := 1.0 - ring
	var tone := _color.lightened(0.5) if _lit else _color.darkened(0.2)
	var radius := lerpf(RING_FROM, RING_TO, t)
	draw_arc(center, radius, 0.0, TAU, 96, Color(tone, 0.85 * fade), lerpf(RING_WIDTH_FROM, RING_WIDTH_TO, t), true)
	if _lit:
		draw_arc(center, radius * 0.72, 0.0, TAU, 96, Color(tone, 0.4 * fade), lerpf(RING_WIDTH_FROM, RING_WIDTH_TO, t) * 0.5, true)
		draw_circle(center, FLASH_RADIUS * (0.4 + 0.6 * t), Color(Color.WHITE, FLASH_ALPHA * fade * fade))
