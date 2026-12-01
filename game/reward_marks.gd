extends HBoxContainer
## 話のカード（episode_list_screen.gd）の下の、クリアで増えるものの印の並び。解放の窓（unlock_window.gd）の札の絵と同じ絵柄を小さくしたもの:
## 兵は額、持ち物・軍略は沈んだ地に真鍮の縁の小さな札に印、手札の札は札の顔と「×N」、コストの上限は宝石と「+N」。乗せると名前が出る。
## 並びの両端に、解放の窓の見出しと同じ真鍮の細い線を引く（「クリアで手に入るもの」の帯に見せる。文は置かない）。
## 高さは決まっていて（TILE）、印の数では変わらない。印の並びの幅は、カードに収まる数（MAX_MARKS）まで。

const Names := preload("res://game/names.gd")
const Text := preload("res://game/text.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const UnitFrame := preload("res://game/unit_frame.gd")
const ItemIcon := preload("res://game/item_icon.gd")
const TraitIcon := preload("res://game/trait_icon.gd")
const CostGems := preload("res://game/cost_gems.gd")
const CardFace := preload("res://game/card_face.gd")

## 印 1 つの辺（px）と、印と印の間。
const TILE := 34.0
const GAP := 5
## 1 枚のカードに並べられる印の数（話のファイルの検査が、これを超える話を落とす）。
const MAX_MARKS := 5
## 両端の線の長さの下限（px）。
const RULE_MIN := 14.0

var _marks: HBoxContainer


## episode のクリアで増えるもの。dim なら沈めて（まだ遊べない話）。
func _init(episode: RefCounted, dim := false) -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 8)
	custom_minimum_size.y = TILE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rule())
	_marks = HBoxContainer.new()
	_marks.alignment = BoxContainer.ALIGNMENT_CENTER
	_marks.add_theme_constant_override("separation", GAP)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_marks)
	add_child(_rule())
	for kind: UnitKind.Id in episode.unlock_kinds:
		var frame := UnitFrame.new(kind, 0, TILE)
		frame.edge = Palette.BORDER_BRIGHT
		_add(frame, Names.kind(kind))
	for item: Equipment.Id in episode.unlock_items:
		_add(_plate(ItemIcon.new(item, TILE - 10.0)), Names.item(item))
	for id: int in episode.unlock_traits:
		_add(_plate(TraitIcon.new(id, TILE - 8.0)), Names.troop_trait(id))
	if not episode.unlock_cards.is_empty():
		# 札は何枚でも 1 つの印（札の顔と「×N」。乗せると札の名前の並び。docs/story-hand.md）。
		var card_names: Array[String] = []
		for card: int in episode.unlock_cards:
			card_names.append(Names.card(card))
		_add(_cards(episode.unlock_cards), Text.t("story.episodes.reward_cards", {"names": Text.join_dot(card_names)}))
	if episode.budget_up > 0:
		_add(_budget(episode.budget_up), Text.t("story.episodes.reward_budget", {"amount": episode.budget_up}))
	if dim:
		modulate = Color(0.55, 0.55, 0.55)


## 並べた印の数（検査用）。
static func count_of(episode: RefCounted) -> int:
	return episode.unlock_kinds.size() + episode.unlock_items.size() + episode.unlock_traits.size() + (1 if episode.budget_up > 0 else 0) \
		+ (0 if episode.unlock_cards.is_empty() else 1)


## 並べた印の名前（乗せると出る名前。並びの順。検査用）。
func names() -> Array[String]:
	var out: Array[String] = []
	for mark in _marks.get_children():
		out.append((mark as Control).tooltip_text)
	return out


func _add(mark: Control, name_text: String) -> void:
	mark.tooltip_text = name_text
	mark.mouse_filter = Control.MOUSE_FILTER_PASS
	mark.custom_minimum_size = Vector2(TILE, TILE)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_marks.add_child(mark)


## 持ち物・軍略の印を入れる、小さな札（解放の窓の札の絵の台と同じ: 沈んだ地に明るい真鍮の縁）。
func _plate(icon: Control) -> PanelContainer:
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.INK, 0.85), Palette.BORDER_BRIGHT, 1, 6, 3.0))
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plate.add_child(icon)
	return plate


## 札: 最初の札の顔と、右下に「×N」。
func _cards(cards: Array[int]) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face := CardFace.new(Vector2(TILE * 0.72, TILE))
	face.show_card(cards[0])
	face.position = Vector2(TILE * 0.14, 0.0)
	holder.add_child(face)
	var more := Label.new()
	more.text = "×%d" % cards.size()
	more.add_theme_font_override("font", UiTheme.FONT_BOLD)
	more.add_theme_font_size_override("font_size", 13)
	more.add_theme_color_override("font_color", Palette.ACCENT)
	more.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	more.add_theme_constant_override("outline_size", 4)
	more.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	more.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	more.grow_vertical = Control.GROW_DIRECTION_BEGIN
	more.offset_right = 3.0
	more.offset_bottom = 4.0
	more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(more)
	return holder


## コストの上限: 札に宝石 1 つと、右下に「+N」。
func _budget(amount: int) -> PanelContainer:
	var plate := _plate(CostGems.new(1, 0, 13.0))
	var more := Label.new()
	more.text = "+%d" % amount
	more.add_theme_font_override("font", UiTheme.FONT_BOLD)
	more.add_theme_font_size_override("font_size", 13)
	more.add_theme_color_override("font_color", Palette.ACCENT)
	more.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	more.add_theme_constant_override("outline_size", 4)
	more.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	more.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	more.grow_vertical = Control.GROW_DIRECTION_BEGIN
	more.offset_right = 3.0
	more.offset_bottom = 4.0
	more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(more)
	plate.add_child(holder)
	return plate


func _rule() -> Control:
	var rule := UiTheme.window_rule(Palette.BORDER_BRIGHT)
	rule.custom_minimum_size.x = RULE_MIN
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return rule
