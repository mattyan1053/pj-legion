extends RefCounted
## 手札の札の見た目の部品（docs/hand-cards.md の「画面」）。対戦の手札の帯、捨てる札の窓、部隊編成の山を組む窓が使う。
## 札の種類の色、札のボタンの枠、札に乗せたときの説明の枠（名前と効果の 1 文）。

const Names := preload("res://game/names.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Steady := preload("res://game/steady.gd")
const ArmyLook := preload("res://game/army_look.gd")


## 札の色（欄の上の線、名前の色）: 共通の札は水色、軍の札はその軍の色、必殺の札は金。
static func card_color(card: int) -> Color:
	return kind_color(Card.kind_of(card), Card.army_of(card))


static func kind_color(kind: Card.Kind, army := UnitKind.Army.NONE) -> Color:
	match kind:
		Card.Kind.COMMON:
			return Palette.INFO
		Card.Kind.ARMY:
			return ArmyLook.color(army) if ArmyLook.has(army) else Palette.GOOD
	return Palette.ACCENT


## 窓の札のボタンに枠 box を付ける（押した・押せない・押したまま乗せたも同じ枠。乗せたときだけ少し明るく）。
static func style_button(button: Button, box: StyleBoxFlat) -> void:
	for state: StringName in [&"normal", &"pressed", &"disabled", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, box)
	var hover := box.duplicate() as StyleBoxFlat
	hover.bg_color = box.bg_color.lightened(0.12)
	button.add_theme_stylebox_override(&"hover", hover)


## 札の説明の枠（決まった大きさ size。Steady の印 mark）。[枠, 名前のラベル, 効果のラベル] を返す。
static func note(size: Vector2, mark: String) -> Array:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.6), Palette.BORDER, 1, UiTheme.CORNER, 8.0))
	panel.custom_minimum_size = size
	panel.clip_contents = true
	Steady.mark(panel, mark, Steady.RECT)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)
	var title := Label.new()
	title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	title.add_theme_font_size_override("font_size", 16)
	column.add_child(title)
	var body := Label.new()
	body.add_theme_font_size_override("font_size", 15)
	body.add_theme_color_override("font_color", Palette.TEXT_DIM)
	body.clip_text = true
	column.add_child(body)
	return [panel, title, body]


## 説明の枠に札 card の名前と効果を出す（card が負なら空にする）。
static func show_note(title: Label, body: Label, card: int) -> void:
	if card < 0:
		title.text = ""
		body.text = ""
		return
	title.text = Names.card(card)
	title.add_theme_color_override("font_color", card_color(card))
	body.text = Names.card_summary(card)


## 札の印（カードの顔の真ん中の形。CardFace が描く）。札が何をするかの形で分ける。
static func glyph_of(card: int) -> StringName:
	match card:
		Card.Id.SHOVE:
			return &"push"
		Card.Id.PULL, Card.Id.CHALLENGE:
			return &"pull"
		Card.Id.SWAP, Card.Id.RIFT:
			return &"swap"
		Card.Id.RETREAT, Card.Id.FALL_IN, Card.Id.INTERPOSE:
			return &"leap"
		Card.Id.SNARE, Card.Id.STITCH, Card.Id.GREAT_STITCH:
			return &"knot"
		Card.Id.RESTOCK, Card.Id.SUPPLY, Card.Id.RESUPPLY:
			return &"draw"
		Card.Id.DISRUPT, Card.Id.BLOCKADE:
			return &"tear"
		Card.Id.SANDBAG:
			return &"wall"
		Card.Id.ORDERS, Card.Id.SECOND_WAVE, Card.Id.ASSAULT, Card.Id.WARCRY:
			return &"chevron"
		Card.Id.SPOTTER, Card.Id.SUPPRESS:
			return &"aim"
		Card.Id.WARD, Card.Id.AEGIS:
			return &"shield"
		Card.Id.MEDITATE, Card.Id.ERUPTION:
			return &"spark"
		Card.Id.RESERVES, Card.Id.RECALL:
			return &"rise"
		Card.Id.SANCTUM:
			return &"ring"
	return &"burst"  # 砲撃・発破・弔い・一斉砲撃・星落とし


## 印 glyph を canvas に描く（中心 center、半径 r、色 color）。線と塗りだけ（絵は使わない）。
static func draw_glyph(canvas: CanvasItem, glyph: StringName, center: Vector2, r: float, color: Color) -> void:
	var w := maxf(1.5, r * 0.16)
	match glyph:
		&"push", &"pull":
			var dir := 1.0 if glyph == &"push" else -1.0
			var tip := center + Vector2(r * 0.8 * dir, 0.0)
			canvas.draw_line(center - Vector2(r * 0.7 * dir, 0.0), tip, color, w)
			canvas.draw_colored_polygon(PackedVector2Array([tip + Vector2(r * 0.25 * dir, 0), tip + Vector2(-r * 0.3 * dir, -r * 0.4), tip + Vector2(-r * 0.3 * dir, r * 0.4)]), color)
			var bar_x := center.x - r * 0.9 * dir
			canvas.draw_line(Vector2(bar_x, center.y - r * 0.6), Vector2(bar_x, center.y + r * 0.6), color, w)
		&"swap":
			for way: float in [-1.0, 1.0]:
				var y := center.y + r * 0.35 * way
				var a := Vector2(center.x - r * 0.75 * way, y)
				var b := Vector2(center.x + r * 0.75 * way, y)
				canvas.draw_line(a, b, color, w)
				canvas.draw_colored_polygon(PackedVector2Array([b + Vector2(r * 0.2 * way, 0), b + Vector2(-r * 0.25 * way, -r * 0.28), b + Vector2(-r * 0.25 * way, r * 0.28)]), color)
		&"leap":
			canvas.draw_arc(center + Vector2(0, r * 0.35), r * 0.8, PI * 1.1, PI * 1.9, 16, color, w)
			var end := center + Vector2(r * 0.8, r * 0.35).rotated(-0.31)
			canvas.draw_colored_polygon(PackedVector2Array([end + Vector2(r * 0.25, r * 0.1), end + Vector2(-r * 0.2, -r * 0.2), end + Vector2(0, r * 0.35)]), color)
			canvas.draw_circle(center + Vector2(-r * 0.75, r * 0.45), r * 0.14, color)
		&"knot":
			canvas.draw_arc(center, r * 0.85, 0.0, TAU, 24, color, w * 0.8)
			canvas.draw_line(center + Vector2(-r, -r) * 0.55, center + Vector2(r, r) * 0.55, color, w)
			canvas.draw_line(center + Vector2(r, -r) * 0.55, center + Vector2(-r, r) * 0.55, color, w)
		&"draw", &"tear":
			for i in 3:
				var offset := Vector2(r * (0.22 * i - 0.3), -r * (0.18 * i - 0.2))
				var card := Rect2(center + offset - Vector2(r * 0.4, r * 0.55), Vector2(r * 0.8, r * 1.1))
				canvas.draw_rect(card, Color(Palette.INK, 0.9))
				canvas.draw_rect(card, color, false, w * 0.6)
			if glyph == &"tear":
				canvas.draw_line(center + Vector2(-r, r * 0.8), center + Vector2(r, -r * 0.8), Palette.DANGER, w * 1.2)
		&"wall":
			for row in 3:
				var y := center.y + r * (0.45 * row - 0.65)
				var shift := r * 0.25 if row % 2 == 1 else 0.0
				for col in 2:
					canvas.draw_rect(Rect2(Vector2(center.x - r * 0.8 + shift + col * r * 0.8, y), Vector2(r * 0.72, r * 0.38)), color, false, w * 0.7)
		&"chevron":
			for i in 3:
				var y := center.y + r * (0.5 - 0.45 * i)
				canvas.draw_polyline(PackedVector2Array([Vector2(center.x - r * 0.7, y + r * 0.25), Vector2(center.x, y - r * 0.15), Vector2(center.x + r * 0.7, y + r * 0.25)]), color, w)
		&"aim":
			canvas.draw_arc(center, r * 0.6, 0.0, TAU, 24, color, w * 0.8)
			for angle: float in [0.0, PI * 0.5, PI, PI * 1.5]:
				var d := Vector2.RIGHT.rotated(angle)
				canvas.draw_line(center + d * r * 0.3, center + d * r * 0.95, color, w * 0.8)
			canvas.draw_circle(center, r * 0.1, color)
		&"shield":
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-r * 0.7, -r * 0.7), center + Vector2(r * 0.7, -r * 0.7), center + Vector2(r * 0.65, r * 0.1), center + Vector2(0, r * 0.9),
				center + Vector2(-r * 0.65, r * 0.1),
			]), Color(color, 0.85))
			canvas.draw_line(center + Vector2(0, -r * 0.55), center + Vector2(0, r * 0.6), Palette.INK, w * 0.8)
		&"spark":
			var points := PackedVector2Array()
			for i in 8:
				var radius := r * (0.95 if i % 2 == 0 else 0.25)
				points.append(center + Vector2.UP.rotated(i * PI / 4.0) * radius)
			canvas.draw_colored_polygon(points, color)
		&"rise":
			canvas.draw_circle(center + Vector2(-r * 0.2, -r * 0.35), r * 0.25, color)
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-r * 0.6, r * 0.75), center + Vector2(-r * 0.5, r * 0.0), center + Vector2(r * 0.1, r * 0.0), center + Vector2(r * 0.2, r * 0.75),
			]), color)
			canvas.draw_line(center + Vector2(r * 0.65, -r * 0.6), center + Vector2(r * 0.65, -r * 0.0), color, w)
			canvas.draw_line(center + Vector2(r * 0.35, -r * 0.3), center + Vector2(r * 0.95, -r * 0.3), color, w)
		&"ring":
			canvas.draw_arc(center, r * 0.85, 0.0, TAU, 24, color, w)
			canvas.draw_line(center + Vector2(0, -r * 0.5), center + Vector2(0, r * 0.5), color, w * 1.2)
			canvas.draw_line(center + Vector2(-r * 0.5, 0), center + Vector2(r * 0.5, 0), color, w * 1.2)
		_:
			var burst := PackedVector2Array()
			for i in 16:
				var radius := r * (1.0 if i % 2 == 0 else 0.45)
				burst.append(center + Vector2.UP.rotated(i * PI / 8.0) * radius)
			canvas.draw_colored_polygon(burst, color)
			canvas.draw_circle(center, r * 0.25, Palette.INK)
