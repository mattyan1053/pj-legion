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

