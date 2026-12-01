extends RefCounted
## 演出の部品: 横に消える帯、帯を横切る光、上下の黒い帯、札の裏返し。画面ごとの演出（知らせの帯 banner_band.gd、
## 対戦設定の帯 versus_banner.gd、必殺の見せ場 finisher_cut_in.gd、カットシーン talk_screen.gd、解放の窓 unlock_window.gd、
## 手札の必殺の札 hud_card_moves.gd）が同じ描き方を使う。調子をそろえて変えるときは、ここを変える。
## 描く部品は、描く先（CanvasItem の _draw の中）を受け取る。絵は使わない。


## 横の点 xs（左から右でも、右から左でもよい）で色 colors に移る、top から bottom までの帯。
## 点の間ごとに 1 つの四角で、色は横にだけ変わる（帯の地、縁の線、両端へ消える帯）。
static func strip(item: CanvasItem, xs: Array[float], colors: Array[Color], top: float, bottom: float) -> void:
	for i in xs.size() - 1:
		item.draw_polygon(
			PackedVector2Array([Vector2(xs[i], top), Vector2(xs[i + 1], top), Vector2(xs[i + 1], bottom), Vector2(xs[i], bottom)]),
			PackedColorArray([colors[i], colors[i + 1], colors[i + 1], colors[i]]))


## 帯を斜めに横切る光: 真ん中 x が bright、左右へ width / 2 で消える平行四辺形。上の縁は lean だけ右、下の縁は lean だけ左へずれる。
static func sweep(item: CanvasItem, x: float, width: float, top: float, bottom: float, lean: float, bright: Color) -> void:
	var clear := Color(bright, 0.0)
	for piece: Array in [[x - width / 2.0, x, clear, bright], [x, x + width / 2.0, bright, clear]]:
		var a: float = piece[0]
		var b: float = piece[1]
		item.draw_polygon(
			PackedVector2Array([Vector2(a + lean, top), Vector2(b + lean, top), Vector2(b - lean, bottom), Vector2(a - lean, bottom)]),
			PackedColorArray([piece[2], piece[3], piece[3], piece[2]]))


## 上下の黒い帯（カットシーン・必殺の見せ場）: area の上と下に、高さ height の帯 fill。edge の色があれば、内側の縁に線。
static func letterbox(item: CanvasItem, area: Vector2, height: float, fill: Color, edge := Color(0.0, 0.0, 0.0, 0.0), edge_width := 2.0) -> void:
	for rect in letterbox_rects(area, height):
		item.draw_rect(rect, fill)
	if edge.a > 0.0:
		item.draw_line(Vector2(0.0, height), Vector2(area.x, height), edge, edge_width)
		item.draw_line(Vector2(0.0, area.y - height), Vector2(area.x, area.y - height), edge, edge_width)


## 上下の黒い帯の四角（上、下）。
static func letterbox_rects(area: Vector2, height: float) -> Array[Rect2]:
	return [Rect2(0.0, 0.0, area.x, height), Rect2(0.0, area.y - height, area.x, height)]


## 札 face を裏返す動きを tween に積む: 横幅を縮め、真ん中で turned を呼んで（面を入れ替える）、広げる。
static func flip(tween: Tween, face: Control, time: float, turned: Callable) -> void:
	tween.tween_property(face, "scale:x", 0.0, time / 2.0).set_ease(Tween.EASE_IN)
	tween.tween_callback(turned)
	tween.tween_property(face, "scale:x", 1.0, time / 2.0).set_ease(Tween.EASE_OUT)


## 上下の黒い帯を、親いっぱいに広げた Control で出す（自分で描かない画面が使う）。
class Letterbox:
	extends Control
	const EffectParts := preload("res://game/effect_parts.gd")
	## 帯の高さ（px）と色。
	var bar_height := 0.0
	var fill := Color.BLACK

	func _init(height: float, color: Color) -> void:
		bar_height = height
		fill = color
		anchor_right = 1.0
		anchor_bottom = 1.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		EffectParts.letterbox(self, size, bar_height, fill)

	## 上と下の帯が画面に占める四角（検査用）。
	func bar_rects() -> Array[Rect2]:
		var rects: Array[Rect2] = []
		for rect in EffectParts.letterbox_rects(size, bar_height):
			rects.append(Rect2(get_global_rect().position + rect.position, rect.size))
		return rects
