extends RefCounted
## 札の絵（docs/hand-cards.md の「画面」）。絵の素材は使わず、線と塗りの形を組んで、札ごとに効果が形で分かる絵を描く。
## 札の顔（game/card_face.gd）の上の大きな枠に描く。札ごとに 1 つ（draw の match）。札を足したら、ここにも 1 つ足す（無ければ爆ぜる星）。
##
## 形の部品: 兵（頭と胴の影）、矢印、爆ぜる星、旗、盾、樽、箱、札、針と糸、輪。色は札の種類の色（tint）に、部品ごとの色を混ぜる。

const Palette := preload("res://game/ui_palette.gd")

const FOE := Color("e06a5a")  ## 敵の兵
const ALLY := Color("8fc7ff")  ## 味方の兵
const FIRE := Color("ffb347")
const STEEL := Color("c9d1dc")
const WOOD := Color("a77b4f")
const SAND := Color("d8c08a")
const THREAD := Color("f0e6ff")
const HOLY := Color("fff2b0")


## 札 card の絵を、canvas の四角 box に描く。tint は札の種類の色。
static func draw(canvas: CanvasItem, card: int, box: Rect2, tint: Color) -> void:
	var c := box.get_center()
	var u := minf(box.size.x, box.size.y) / 10.0  # 絵の単位（枠の短い辺の 1/10）
	match card:
		Card.Id.SHOVE:
			_figure(canvas, c + Vector2(u * 1.8, u * 0.6), u, FOE)
			_arrow(canvas, c + Vector2(-u * 3.6, u * 0.4), c + Vector2(u * 0.2, u * 0.4), u * 0.7, tint)
			_lines(canvas, [c + Vector2(u * 3.4, -u * 1.6), c + Vector2(u * 4.0, -u * 0.6)], STEEL, u * 0.3)
		Card.Id.PULL:
			_figure(canvas, c + Vector2(u * 2.4, u * 0.6), u, FOE)
			_arrow(canvas, c + Vector2(u * 1.0, -u * 0.4), c + Vector2(-u * 3.2, -u * 0.4), u * 0.6, tint)
			_figure(canvas, c + Vector2(-u * 3.2, u * 1.2), u * 0.8, ALLY)
		Card.Id.SWAP:
			_figure(canvas, c + Vector2(-u * 2.6, u * 1.0), u * 0.9, ALLY)
			_figure(canvas, c + Vector2(u * 2.6, u * 1.0), u * 0.9, ALLY.darkened(0.2))
			_curve(canvas, c + Vector2(-u * 2.4, -u * 1.8), c + Vector2(u * 2.4, -u * 1.8), -u * 1.6, tint, u * 0.4, true)
			_curve(canvas, c + Vector2(u * 2.4, u * 3.2), c + Vector2(-u * 2.4, u * 3.2), u * 1.2, tint, u * 0.4, true)
		Card.Id.RETREAT:
			_flag(canvas, c + Vector2(-u * 3.0, u * 3.0), u * 1.2, ALLY)
			_figure(canvas, c + Vector2(u * 2.0, u * 0.8), u * 0.9, ALLY)
			_curve(canvas, c + Vector2(u * 1.6, -u * 1.6), c + Vector2(-u * 1.8, -u * 0.4), -u * 1.8, tint, u * 0.4, true)
		Card.Id.SNARE:
			_figure(canvas, c + Vector2(0, -u * 0.4), u * 1.1, FOE)
			for i in 3:
				var y := c.y + u * (2.2 + i * 0.5)
				canvas.draw_line(Vector2(c.x - u * 2.2, y), Vector2(c.x + u * 2.2, y - u * 0.3), tint, u * 0.3)
		Card.Id.RESTOCK:
			for i in 3:
				_card(canvas, c + Vector2(u * (i - 1) * 1.4, -u * 0.3 + absf(i - 1) * u * 0.4), u, (i - 1) * 0.25, tint)
			_plus(canvas, c + Vector2(u * 3.0, -u * 3.0), u * 1.0, Palette.GOOD)
		Card.Id.DISRUPT:
			_card(canvas, c + Vector2(-u * 0.8, 0), u * 1.1, -0.2, FOE)
			_card(canvas, c + Vector2(u * 0.9, u * 0.3), u * 1.1, 0.25, FOE.darkened(0.2))
			_lines(canvas, [c + Vector2(-u * 0.2, -u * 3.4), c + Vector2(u * 0.3, -u * 1.4), c + Vector2(-u * 0.3, u * 0.6), c + Vector2(u * 0.2, u * 3.0)], Palette.INK, u * 0.5)
		Card.Id.BARRAGE:
			_curve(canvas, c + Vector2(-u * 4.0, u * 3.0), c + Vector2(u * 2.2, u * 0.6), -u * 4.0, Color(STEEL, 0.8), u * 0.25, false)
			_burst(canvas, c + Vector2(u * 2.2, u * 0.8), u * 2.0, FIRE)
			_burst(canvas, c + Vector2(u * 2.2, u * 0.8), u * 1.0, HOLY)
			for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				canvas.draw_circle(c + Vector2(u * 2.2, u * 0.8) + d * u * 2.6, u * 0.35, FIRE)
		Card.Id.SANDBAG:
			for row in 3:
				for col in 3 - row:
					var at := c + Vector2(u * (col - (2 - row) * 0.5) * 2.0, u * (2.6 - row * 1.4))
					_bag(canvas, at, u, SAND.darkened(row * 0.08))
		Card.Id.BLAST:
			_barrel(canvas, c + Vector2(-u * 1.6, u * 1.6), u, WOOD)
			_burst(canvas, c + Vector2(u * 1.2, -u * 1.2), u * 2.4, FIRE)
			_burst(canvas, c + Vector2(u * 1.2, -u * 1.2), u * 1.1, HOLY)
		Card.Id.ORDERS:
			_figure(canvas, c + Vector2(-u * 2.2, u * 0.8), u * 1.1, tint)
			_chevrons(canvas, c + Vector2(-u * 2.2, -u * 2.6), u * 0.8, 2, HOLY)
			_figure(canvas, c + Vector2(u * 2.0, u * 1.4), u * 0.8, ALLY)
			_arrow(canvas, c + Vector2(u * 2.0, -u * 0.4), c + Vector2(u * 2.0, -u * 3.4), u * 0.5, Palette.GOOD)
		Card.Id.FALL_IN:
			for i in 3:
				_figure(canvas, c + Vector2(u * (i - 1) * 2.4, u * 1.0), u * 0.8, ALLY)
			canvas.draw_line(c + Vector2(-u * 3.8, u * 3.6), c + Vector2(u * 3.8, u * 3.6), tint, u * 0.35)
		Card.Id.SPOTTER:
			_scope(canvas, c, u * 2.8, tint)
			_figure(canvas, c + Vector2(0, u * 0.6), u * 0.6, FOE)
		Card.Id.SUPPLY:
			_crate(canvas, c + Vector2(0, u * 1.0), u * 1.4, WOOD)
			_curve(canvas, c + Vector2(-u * 3.0, -u * 1.6), c + Vector2(u * 3.0, -u * 1.6), -u * 2.0, tint, u * 0.4, true)
		Card.Id.INTERPOSE:
			_figure(canvas, c + Vector2(u * 2.4, u * 1.2), u * 0.8, ALLY)
			_shield(canvas, c + Vector2(-u * 0.6, u * 0.6), u * 1.4, tint)
			_curve(canvas, c + Vector2(-u * 4.0, u * 2.6), c + Vector2(-u * 1.6, -u * 1.6), -u * 1.2, Color(tint, 0.7), u * 0.3, true)
		Card.Id.WARD:
			canvas.draw_circle(c, u * 3.6, Color(HOLY, 0.18))
			_shield(canvas, c, u * 2.0, HOLY)
		Card.Id.RIFT:
			_ring(canvas, c, u * 2.6, tint)
			_figure(canvas, c + Vector2(-u * 3.2, u * 1.4), u * 0.7, ALLY)
			_figure(canvas, c + Vector2(u * 3.2, u * 1.4), u * 0.7, FOE)
		Card.Id.CHALLENGE:
			_flag(canvas, c + Vector2(-u * 1.4, u * 3.4), u * 2.0, tint)
			_figure(canvas, c + Vector2(u * 2.6, u * 1.4), u * 0.8, FOE)
			_arrow(canvas, c + Vector2(u * 2.6, -u * 1.0), c + Vector2(u * 0.4, -u * 1.0), u * 0.45, HOLY)
		Card.Id.MOURN:
			_sword(canvas, c + Vector2(0, u * 0.4), u * 1.2, STEEL)
			canvas.draw_circle(c + Vector2(u * 2.6, -u * 2.2), u * 0.6, Color(FOE, 0.9))
			_burst(canvas, c + Vector2(u * 2.6, -u * 2.2), u * 1.4, Color(FIRE, 0.7))
		Card.Id.STITCH:
			_needle(canvas, c + Vector2(u * 1.2, -u * 1.6), u * 1.2, STEEL)
			_curve(canvas, c + Vector2(u * 0.2, -u * 0.6), c + Vector2(-u * 3.4, u * 2.8), u * 2.4, THREAD, u * 0.25, false)
			_figure(canvas, c + Vector2(-u * 1.6, u * 1.8), u * 0.7, FOE)
		Card.Id.MEDITATE:
			_crystal(canvas, c + Vector2(0, u * 0.4), u * 1.6, tint)
			for p: Vector2 in [Vector2(-3, -2.4), Vector2(3, -1.6), Vector2(-2.6, 2.6)]:
				_spark(canvas, c + p * u, u * 0.8, HOLY)
		Card.Id.ASSAULT:
			for i in 3:
				_figure(canvas, c + Vector2(u * (i - 1) * 2.4, u * 2.0), u * 0.7, ALLY)
			_chevrons(canvas, c + Vector2(0, -u * 1.6), u * 1.3, 3, tint)
		Card.Id.RESERVES:
			_flag(canvas, c + Vector2(-u * 2.6, u * 3.2), u * 1.2, ALLY)
			_figure(canvas, c + Vector2(u * 1.0, u * 1.0), u * 1.1, ALLY)
			_shield(canvas, c + Vector2(u * 2.4, u * 1.6), u * 0.8, STEEL)
			_plus(canvas, c + Vector2(u * 3.0, -u * 3.0), u * 1.0, Palette.GOOD)
		Card.Id.BOMBARD:
			for i in 3:
				var hit := c + Vector2(u * (i - 1) * 2.8, u * (1.6 + (i % 2) * 0.8))
				_curve(canvas, hit + Vector2(-u * 2.0, -u * 4.6), hit, -u * 0.8, Color(STEEL, 0.6), u * 0.2, false)
				_burst(canvas, hit, u * 1.4, FIRE)
		Card.Id.RESUPPLY:
			_crate(canvas, c + Vector2(-u * 1.6, u * 2.0), u * 1.1, WOOD)
			_crate(canvas, c + Vector2(u * 1.6, u * 2.0), u * 1.1, WOOD.darkened(0.15))
			_crate(canvas, c + Vector2(0, -u * 0.4), u * 1.1, WOOD.lightened(0.1))
			_plus(canvas, c + Vector2(u * 3.0, -u * 3.0), u * 1.0, Palette.GOOD)
		Card.Id.SECOND_WAVE:
			_figure(canvas, c + Vector2(-u * 1.6, u * 1.2), u * 0.9, ALLY)
			_figure(canvas, c + Vector2(u * 1.6, u * 1.2), u * 0.9, ALLY)
			_curve(canvas, c + Vector2(u * 3.2, -u * 1.0), c + Vector2(-u * 3.2, -u * 1.0), -u * 2.4, tint, u * 0.45, true)
		Card.Id.BLOCKADE:
			_card(canvas, c, u * 1.4, 0.0, FOE)
			canvas.draw_line(c + Vector2(-u * 3.6, -u * 3.0), c + Vector2(u * 3.6, u * 3.0), STEEL, u * 0.6)
			canvas.draw_line(c + Vector2(u * 3.6, -u * 3.0), c + Vector2(-u * 3.6, u * 3.0), STEEL, u * 0.6)
			canvas.draw_rect(Rect2(c - Vector2(u, u * 0.6), Vector2(u * 2.0, u * 1.6)), FIRE)
		Card.Id.SUPPRESS:
			_hourglass(canvas, c, u * 1.6, tint)
			_scope(canvas, c, u * 3.4, Color(FOE, 0.9))
		Card.Id.ERUPTION:
			for i in 12:
				var d := Vector2.UP.rotated(i * TAU / 12.0)
				canvas.draw_line(c + d * u * 1.8, c + d * u * 4.2, Color(tint, 0.8), u * 0.3)
			_crystal(canvas, c, u * 1.8, HOLY)
		Card.Id.AEGIS:
			canvas.draw_arc(c + Vector2(0, u * 3.2), u * 4.2, PI, TAU, 24, HOLY, u * 0.5)
			canvas.draw_circle(c + Vector2(0, u * 1.4), u * 3.6, Color(HOLY, 0.12))
			for i in 3:
				_figure(canvas, c + Vector2(u * (i - 1) * 2.2, u * 1.8), u * 0.65, ALLY)
		Card.Id.RECALL:
			canvas.draw_rect(Rect2(c + Vector2(-u * 1.2, -u * 4.2), Vector2(u * 2.4, u * 8.0)), Color(HOLY, 0.2))
			_figure(canvas, c + Vector2(0, u * 0.6), u * 1.1, Color(ALLY, 0.85))
			canvas.draw_arc(c + Vector2(0, -u * 2.6), u * 1.0, 0.0, TAU, 20, HOLY, u * 0.3)
		Card.Id.STARFALL:
			canvas.draw_line(c + Vector2(-u * 4.2, -u * 4.2), c + Vector2(u * 0.6, u * 0.6), Color(HOLY, 0.5), u * 1.0)
			_star(canvas, c + Vector2(u * 1.0, u * 1.0), u * 2.2, HOLY)
			_burst(canvas, c + Vector2(u * 1.2, u * 2.6), u * 1.6, Color(tint, 0.8))
		Card.Id.GREAT_STITCH:
			_needle(canvas, c + Vector2(0, -u * 2.0), u * 1.4, STEEL)
			for i in 3:
				var at := c + Vector2(u * (i - 1) * 2.6, u * 2.4)
				_curve(canvas, c + Vector2(0, -u * 0.6), at, u * (i - 1) * 0.8, THREAD, u * 0.2, false)
				_figure(canvas, at + Vector2(0, u * 0.2), u * 0.55, FOE)
		Card.Id.WARCRY:
			_figure(canvas, c + Vector2(-u * 2.2, u * 1.0), u * 1.1, ALLY)
			for i in 3:
				canvas.draw_arc(c + Vector2(-u * 1.4, -u * 0.6), u * (1.4 + i * 1.1), -0.7, 0.7, 12, Color(tint, 1.0 - i * 0.25), u * 0.35)
		Card.Id.SANCTUM:
			canvas.draw_rect(Rect2(c + Vector2(-u * 0.9, -u * 4.4), Vector2(u * 1.8, u * 8.0)), Color(HOLY, 0.25))
			_ring(canvas, c + Vector2(0, u * 2.2), u * 3.2, HOLY)
			_plus(canvas, c + Vector2(0, -u * 0.6), u * 1.6, HOLY)
		_:
			_burst(canvas, c, u * 3.0, tint)


# ---- 部品 ----


## 兵の影（頭と胴）。at は足もと寄りの真ん中、s は大きさ。
static func _figure(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-s * 1.1, s * 1.6), at + Vector2(-s * 0.8, -s * 0.2), at + Vector2(s * 0.8, -s * 0.2), at + Vector2(s * 1.1, s * 1.6),
	]), color)
	canvas.draw_circle(at + Vector2(0, -s * 0.9), s * 0.65, color)
	canvas.draw_circle(at + Vector2(-s * 0.2, -s * 1.05), s * 0.18, Color(1, 1, 1, 0.35))


static func _arrow(canvas: CanvasItem, from: Vector2, to: Vector2, w: float, color: Color) -> void:
	var dir := (to - from).normalized()
	var side := dir.orthogonal()
	canvas.draw_line(from, to - dir * w * 1.2, color, w)
	canvas.draw_colored_polygon(PackedVector2Array([to + dir * w * 0.4, to - dir * w * 1.6 + side * w * 1.3, to - dir * w * 1.6 - side * w * 1.3]), color)


## from から to への弧（bend は真ん中の膨らみ）。head なら先に矢じり。
static func _curve(canvas: CanvasItem, from: Vector2, to: Vector2, bend: float, color: Color, w: float, head: bool) -> void:
	var mid := (from + to) / 2.0 + (to - from).normalized().orthogonal() * bend
	var points := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		points.append(from.lerp(mid, t).lerp(mid.lerp(to, t), t))
	canvas.draw_polyline(points, color, w, true)
	if head:
		_arrow(canvas, points[10], to, w, color)


static func _lines(canvas: CanvasItem, points: Array, color: Color, w: float) -> void:
	canvas.draw_polyline(PackedVector2Array(points), color, w, true)


static func _burst(canvas: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 18:
		points.append(at + Vector2.UP.rotated(i * PI / 9.0) * r * (1.0 if i % 2 == 0 else 0.5))
	canvas.draw_colored_polygon(points, color)


static func _star(canvas: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(at + Vector2.UP.rotated(i * PI / 5.0) * r * (1.0 if i % 2 == 0 else 0.42))
	canvas.draw_colored_polygon(points, color)


static func _spark(canvas: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(at + Vector2.UP.rotated(i * PI / 4.0) * r * (1.0 if i % 2 == 0 else 0.22))
	canvas.draw_colored_polygon(points, color)


static func _flag(canvas: CanvasItem, foot: Vector2, s: float, color: Color) -> void:
	canvas.draw_line(foot, foot + Vector2(0, -s * 4.4), STEEL, s * 0.25)
	canvas.draw_colored_polygon(PackedVector2Array([
		foot + Vector2(0, -s * 4.4), foot + Vector2(s * 2.6, -s * 3.8), foot + Vector2(0, -s * 3.0),
	]), color)


static func _shield(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-s * 1.2, -s * 1.3), at + Vector2(s * 1.2, -s * 1.3), at + Vector2(s * 1.1, s * 0.3), at + Vector2(0, s * 1.6), at + Vector2(-s * 1.1, s * 0.3),
	]), color)
	canvas.draw_line(at + Vector2(0, -s * 1.0), at + Vector2(0, s * 1.2), Color(Palette.INK, 0.6), s * 0.2)
	canvas.draw_line(at + Vector2(-s * 0.8, -s * 0.3), at + Vector2(s * 0.8, -s * 0.3), Color(Palette.INK, 0.6), s * 0.2)


static func _card(canvas: CanvasItem, at: Vector2, s: float, tilt: float, color: Color) -> void:
	var corners := [Vector2(-1.3, -1.9), Vector2(1.3, -1.9), Vector2(1.3, 1.9), Vector2(-1.3, 1.9)]
	var points := PackedVector2Array()
	for corner: Vector2 in corners:
		points.append(at + (corner * s).rotated(tilt))
	canvas.draw_colored_polygon(points, Color(Palette.INK, 0.95))
	points.append(points[0])
	canvas.draw_polyline(points, color, s * 0.3, true)
	canvas.draw_circle(at, s * 0.5, Color(color, 0.8))


static func _plus(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_line(at + Vector2(-s, 0), at + Vector2(s, 0), color, s * 0.5)
	canvas.draw_line(at + Vector2(0, -s), at + Vector2(0, s), color, s * 0.5)


static func _bag(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 16:
		var a := i * TAU / 16.0
		points.append(at + Vector2(cos(a) * s * 1.0, sin(a) * s * 0.6))
	canvas.draw_colored_polygon(points, color)
	canvas.draw_line(at + Vector2(-s * 0.5, -s * 0.1), at + Vector2(s * 0.5, -s * 0.1), color.darkened(0.3), s * 0.15)


static func _barrel(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_rect(Rect2(at - Vector2(s * 1.2, s * 1.6), Vector2(s * 2.4, s * 3.2)), color)
	for y: float in [-0.9, 0.9]:
		canvas.draw_line(at + Vector2(-s * 1.2, s * y), at + Vector2(s * 1.2, s * y), STEEL, s * 0.3)


static func _crate(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	var box := Rect2(at - Vector2(s * 1.4, s * 1.1), Vector2(s * 2.8, s * 2.2))
	canvas.draw_rect(box, color)
	canvas.draw_rect(box, color.darkened(0.4), false, s * 0.2)
	canvas.draw_line(box.position, box.end, color.darkened(0.4), s * 0.2)


static func _chevrons(canvas: CanvasItem, at: Vector2, s: float, count: int, color: Color) -> void:
	for i in count:
		var y := at.y + s * (i * 0.9 - (count - 1) * 0.45)
		canvas.draw_polyline(PackedVector2Array([Vector2(at.x - s * 1.6, y + s * 0.6), Vector2(at.x, y - s * 0.3), Vector2(at.x + s * 1.6, y + s * 0.6)]), color, s * 0.45, true)


static func _scope(canvas: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	canvas.draw_arc(at, r, 0.0, TAU, 32, color, r * 0.1, true)
	for angle: float in [0.0, PI * 0.5, PI, PI * 1.5]:
		var d := Vector2.RIGHT.rotated(angle)
		canvas.draw_line(at + d * r * 0.45, at + d * r * 1.2, color, r * 0.09)


static func _ring(canvas: CanvasItem, at: Vector2, r: float, color: Color) -> void:
	canvas.draw_circle(at, r, Color(color, 0.18))
	canvas.draw_arc(at, r, 0.0, TAU, 32, color, r * 0.16, true)
	canvas.draw_arc(at, r * 0.6, 0.0, TAU, 24, Color(color, 0.6), r * 0.08, true)


static func _sword(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -s * 3.4), at + Vector2(s * 0.45, -s * 2.6), at + Vector2(s * 0.35, s * 1.2), at + Vector2(-s * 0.35, s * 1.2), at + Vector2(-s * 0.45, -s * 2.6)]), color)
	canvas.draw_line(at + Vector2(-s * 1.3, s * 1.3), at + Vector2(s * 1.3, s * 1.3), WOOD, s * 0.45)
	canvas.draw_line(at + Vector2(0, s * 1.4), at + Vector2(0, s * 2.6), WOOD, s * 0.4)


static func _needle(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	var dir := Vector2(-1.0, 1.0).normalized()
	canvas.draw_line(at - dir * s * 2.2, at + dir * s * 2.2, color, s * 0.35)
	canvas.draw_arc(at - dir * s * 1.8, s * 0.35, 0.0, TAU, 12, Palette.INK, s * 0.15)


static func _crystal(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -s * 2.0), at + Vector2(s * 1.0, -s * 0.4), at + Vector2(s * 0.6, s * 1.6), at + Vector2(-s * 0.6, s * 1.6), at + Vector2(-s * 1.0, -s * 0.4)]), color)
	canvas.draw_line(at + Vector2(0, -s * 2.0), at + Vector2(0, s * 1.6), Color(1, 1, 1, 0.4), s * 0.15)


static func _hourglass(canvas: CanvasItem, at: Vector2, s: float, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-s, -s * 1.4), at + Vector2(s, -s * 1.4), at, ]), color)
	canvas.draw_colored_polygon(PackedVector2Array([at, at + Vector2(s, s * 1.4), at + Vector2(-s, s * 1.4)]), color.darkened(0.25))
