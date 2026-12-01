extends Node
## 部隊編成の場面（game/deck_screen.gd）の土台: 読み込み、調整値、部品の変数と、部品を作る道具（札・見出し・ボタン・折り返し）、確かめと名前の入力の窓。
## 画面ごとのファイル（deck_*.gd）は、これを継いで順に積み重なる（deck_screen.gd が最後）。


const Text := preload("res://game/text.gd")
const DeckDetour := preload("res://game/deck_detour.gd")
const CardKeys := preload("res://game/card_keys.gd")
const Names := preload("res://game/names.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const WindowBase := preload("res://game/window_base.gd")
const AppContext := preload("res://game/app_context.gd")
const Backdrop := preload("res://game/backdrop.gd")
const ScreenSize := preload("res://game/screen_size.gd")
const DeckLibrary := preload("res://game/deck_library.gd")
const DeckText := preload("res://game/deck_text.gd")
const TextWrap := preload("res://game/text_wrap.gd")
const Story := preload("res://game/story.gd")
const Run := preload("res://game/run.gd")
const UnitCard := preload("res://game/unit_card.gd")
const ItemIcon := preload("res://game/item_icon.gd")
const Crest := preload("res://game/crest.gd")
const NationDecor := preload("res://game/nation_decor.gd")
const UnitFrame := preload("res://game/unit_frame.gd")
const RoleMark := preload("res://game/role_mark.gd")
const CostGems := preload("res://game/cost_gems.gd")
const StatsRow := preload("res://game/stats_row.gd")
const UnitDetail := preload("res://game/unit_detail.gd")
const UnitSummary := preload("res://game/unit_summary.gd")
const Steady := preload("res://game/steady.gd")
const UnitSheet := preload("res://game/unit_sheet.gd")
const Ornament := preload("res://game/ui_ornament.gd")
const TraitText := preload("res://game/trait_text.gd")
const TraitIcon := preload("res://game/trait_icon.gd")
const TraitTag := preload("res://game/trait_tag.gd")
const TraitSentence := preload("res://game/trait_sentence.gd")
const CardPileWindow := preload("res://game/card_pile_window.gd")
const CardFace := preload("res://game/card_face.gd")
## 必殺技の欄に並べる、必殺の札の小さな札の大きさ（手札ありの対戦用の部隊。docs/hand-cards.md の「部隊編成」）。
const SPECIAL_CARD_SIZE := Vector2(44.0, 60.0)


## 「タイトルへ戻る」で &"back"（流れの中なら Run.NEXT）。
signal finished(outcome: StringName)


## 色は UI のテーマの役割の色（ui_palette.gd）を引く。枠と札の形は UI のテーマ（ui_theme.gd）が当たる。
const COLOR_TEXT := Palette.TEXT
const COLOR_DIM := Palette.TEXT_DIM
const COLOR_BAD := Palette.DANGER
const COLOR_ACCENT := Palette.ACCENT
## 画面の上に空ける高さ（px）。右上のシステムメニューのボタンを、ほかの場面と同じく背景の上に置く（枠に埋もれないように）。
const TOP_ROOM := 52.0
## 詳しい中身の欄の、文を折り返す幅（px）。
const DETAIL_WIDTH := 400.0
## 組む画面の右の列: 駒の札の高さの下限（額と能力値の頭 + 文が 5 行ほど）、札と持ち物の欄の間、持ち物の欄の送れる部分の高さの下限（px）。
const DETAIL_MIN_HEIGHT := 200.0
const RIGHT_GAP := 10
const EQUIP_MIN_HEIGHT := 80.0
const ROSTER_WIDTH := 320.0
## 雇った・持たせたときの行の手応え: 光る色（白より明るい真鍮）、弾む大きさ、戻るまでの秒。
const POP_GLOW := Color(1.55, 1.4, 1.05)
const POP_SCALE := 1.06
const POP_TIME := 0.32
## 新しい部隊の軍を選ぶ場面の、軍のカードの幅（2 枚のとき。軍が増えたら、2 枚ぶんの幅を等分する）。
const ARMY_CARD_WIDTH := 400.0
## 軍を選ぶカードの高さと、中の将の額・兵の額・軍略の 1 つの幅・札の顔の大きさ。
const ARMY_CARD_HEIGHT := 480.0
const ARMY_KING_FACE := 120.0
const ARMY_TROOP_FACE := 56.0
const ARMY_TRAIT_WIDTH := 112.0
const ARMY_CARD_FACE := Vector2(42.0, 58.0)
## 縦長の窓で、軍のカードの並びを大きく見せる割合の上限（増えた高さ ÷ 720 まで。4:3 なら 0.25 で、1.25 倍）。
const ARMY_TALL_GROW := 0.25
## 雇える兵の札の高さ（下に必殺技と軍略の欄を収めるため、720 の高さで 4 枚がこれ）。
const ROSTER_CARD_HEIGHT := 63.0
## 雇う欄の数の下限と、札の間（px。雇う欄の列の separation）。欄が多ければ、4 枚ぶんの高さを等分する（roster_card_height）。
const ROSTER_SLOTS := 4
const ROSTER_GAP := 6
## 軍略の札の数の下限（軍略が多い軍があれば、その数だけ並べて欄の幅を等分する）。
const TRAIT_SLOTS := 3
const TROOP_WIDTH := 420.0
## 軍略の欄の高さ（px）と、文の行数の上限（折り返した行も数える）。札の高さと、札の印の大きさ。
## 一覧で選んだ部隊の「軍・兵の数・コスト」の文の欄の幅（いちばん長い文が入る。ゲージと軍略の札の位置をそろえる）。
const LIST_DETAIL_BODY_WIDTH := 262.0
const TRAIT_BOX_HEIGHT := 96.0
## 手札の山の欄の高さ（見出しの行と、札の名前の 2 行）。
const PILE_BOX_HEIGHT := 84.0
const TRAIT_CARD_HEIGHT := 32.0
## 軍略の札の印と名前の字の大きさ。札 3 枚が欄の幅を分けるので、いちばん長い名前（「集中砲火」）が札に収まる大きさ。
const TRAIT_MARK_SIDE := 24.0
const TRAIT_NAME_FONT := 12
## 軍略の欄の文の字の大きさ。
const TRAIT_TEXT_FONT := 13
## 部隊の行の、誓いのボタン（軍略が誓いの部隊だけ）の幅（px）。
const OATH_TAG_WIDTH := 64.0
## 一覧の右の、駒の札を並べる数（1 行）。
const LIST_CARD_COLUMNS := 3
## コストの目盛り（宝石の並び）の幅（px）。コスト上限が大きくても、この幅に詰めて収める。
const GAUGE_WIDTH := 236.0
## 画面の幅の上限（論理の px）。横長の画面では、これより広げずに真ん中に置く（docs/screen-size.md）。
const MAX_WIDTH := 1560.0


## 組む画面で使う決まり（雇える駒、予算、数の上限）。切り替え（set_mode）で変わる。
var rules: DeckRules = DeckRules.versus()
## 一覧の切り替え: 対戦用（DeckRules.VERSUS）か、物語ごとのストーリー用（物語の RULES_ID）。名前は modes() と mode_name()。
var context: AppContext


var _library: DeckLibrary
var _char_widths := {}


# ---- 一覧 ----
var _list_view: Control
var _list_rows: VBoxContainer
var _list_empty: Label
var _list_detail_title: Label
var _list_detail_body: Label
var _list_detail_trait: TraitTag
var _list_detail_crest: Crest
var _list_detail_gauge: CostGems
var _list_detail_decor: NationDecor
var _list_detail_cards: GridContainer
var _list_detail_card: Control
var _list_detail_issues: Label
var _list_actions: Array[Button] = []
var _list_selected := ""
## 一覧の見出しの横の、どの決まりの一覧か（「対戦用」か物語の名前）。切り替えのボタンは置かない（寄り道で開くので、決まりは開いたもとが決める）。
var _mode_label: Label
var _back_button: Button
## 流れの中で置かれたときに渡されたもの（deck_detour.gd。決まりの名前、戻るボタンの文字、対戦用なら組む側）。流れの外なら null。
var _detour: DeckDetour
## 寄り道の間に、最後に取っておいた部隊の id。
var _saved_in_detour := ""


# ---- 軍の選択（新しい部隊） ----
var _army_view: Control
var _army_cards := {}


# ---- 組む画面 ----
var _edit_view: Control
## 組み直している部隊の id（新しく組んでいるなら空）。
var _editing_id := ""
var _deck: Deck
var _deck_name := ""
var _dirty := false
var _selected := -1
## 誓い（軍略）で結ぶ相手を選んでいる駒の番号（部隊の並びの添字）。選んでいなければ -1。
var _binding := -1
## 軍略の欄（対戦用の部隊だけ。必殺技の欄の下。決まった大きさ）: 札 3 枚と、選んだ（乗せた）軍略の文。
var _trait_box: PanelContainer
var _trait_buttons: Array[Button] = []
var _trait_sentence: TraitSentence
## 文の欄に出している軍略。
var _trait_shown := Traits.NONE
## 軍略の札にマウスを乗せている軍略（無ければ Traits.NONE。文の欄に、その軍略の文を出す）。
var _hover_trait := Traits.NONE
## マウスを乗せている雇える駒（無ければ -1）。
var _hover_kind := -1
var _name_label: Label
var _army_label: Label
var _army_crest: Crest
var _edit_decor: NationDecor
var _budget_gauge: CostGems
var _budget_label: Label
var _count_label: Label
var _issues_label: Label
var _roster_buttons := {}
var _ult_box: VBoxContainer
var _troop_rows: VBoxContainer
var _detail_card: PanelContainer
var _detail_summary: UnitSummary
var _detail_open: Button
var _unit_detail: UnitDetail
## 手札の山の欄（対戦用の部隊だけ。docs/hand-cards.md）と、山を組む窓。
var _pile_box: PanelContainer
var _pile_count: Label
var _pile_names: Label
var _pile_window: CardPileWindow
var _layer: CanvasLayer
var _equip_box: PanelContainer
var _equip_scroll: ScrollContainer
var _equip_list: VBoxContainer
var _right: VBoxContainer
var _equip_title: Label
var _equip_rows := {}
var _save_button: Button


# ---- 確かめと名前の入力 ----
var _dialog: Control
var _dialog_text: Label
var _dialog_rule: Control
var _dialog_input: LineEdit
var _dialog_ok: Button
var _dialog_action: Callable


static func _text_width(label: Label, text: String) -> float:
	return label.get_theme_font(&"font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x


# ==== 確かめと名前の入力 ====


func is_dialog_open() -> bool:
	return _dialog.visible


## 確かめ・名前の入力の「決める」。
func accept_dialog() -> void:
	if not _dialog.visible:
		return
	var action := _dialog_action
	var input := _dialog_input.text
	var asking_name := _dialog_input.visible
	close_dialog()
	if asking_name:
		action.call(input)
	else:
		action.call()


func close_dialog() -> void:
	_dialog.visible = false
	_dialog_input.release_focus()


## 名前の入力に入っている文字（検査用に、書き換えもできる）。
func set_dialog_input(text: String) -> void:
	_dialog_input.text = text


func _confirm(text: String, ok_text: String, action: Callable) -> void:
	_dialog_text.text = text
	_dialog_ok.text = ok_text
	_dialog_ok.theme_type_variation = UiTheme.BUTTON_DANGER  # 確かめるのは、元に戻せないこと（消す）
	_dialog_rule.set(&"color", Palette.DANGER)
	_dialog_input.visible = false
	_dialog_action = action
	_dialog.visible = true


func _ask_name(title: String, current: String, action: Callable) -> void:
	_dialog_text.text = Text.t("deck.name.prompt", {"title": title, "max": DeckLibrary.MAX_NAME_LENGTH})
	_dialog_ok.text = Text.t("deck.dialog.ok")
	_dialog_ok.theme_type_variation = UiTheme.BUTTON_PRIMARY
	_dialog_rule.set(&"color", Palette.BORDER)
	_dialog_input.visible = true
	_dialog_input.text = current
	_dialog_action = action
	_dialog.visible = true
	_dialog_input.grab_focus()
	_dialog_input.select_all()


func _build_dialog() -> Control:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	var center := WindowBase.add_shell(overlay)
	var panel := PanelContainer.new()
	panel.theme_type_variation = UiTheme.PANEL_SOLID
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	column.custom_minimum_size = Vector2(460.0, 0.0)
	panel.add_child(column)
	# 見出し（何を確かめるか）と、その下の飾りの線（消す確かめは危険の色、名前の入力は枠の真鍮）。
	_dialog_text = _text(20, COLOR_TEXT)
	UiTheme.style_window_title(_dialog_text, 20)
	column.add_child(_dialog_text)
	_dialog_rule = UiTheme.window_rule()
	column.add_child(_dialog_rule)
	_dialog_input = LineEdit.new()
	_dialog_input.max_length = DeckLibrary.MAX_NAME_LENGTH
	_dialog_input.add_theme_font_size_override("font_size", 20)
	_dialog_input.custom_minimum_size = Vector2(0.0, 44.0)
	_dialog_input.context_menu_enabled = false
	_dialog_input.text_submitted.connect(func(_submitted: String) -> void: accept_dialog())
	column.add_child(_dialog_input)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	column.add_child(buttons)
	var cancel := _button(Text.t("deck.dialog.cancel"), 18)
	cancel.custom_minimum_size = Vector2(180.0, 46.0)
	cancel.pressed.connect(close_dialog)
	buttons.add_child(cancel)
	_dialog_ok = _button(Text.t("deck.dialog.ok"), 18)
	_dialog_ok.custom_minimum_size = Vector2(180.0, 46.0)
	_dialog_ok.pressed.connect(accept_dialog)
	buttons.add_child(_dialog_ok)
	return overlay


# ==== 部品 ====


## 画面いっぱいの枠（外側の余白 + 中の縦の並び）。root.get_child(0).get_child(0) が縦の並び。
func _frame() -> Control:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# 横長の画面では、横に広げすぎない（項目と説明が離れて読みにくくなる。docs/screen-size.md）。
	ScreenSize.cap(margin, Vector2(MAX_WIDTH, INF))
	for side: String in ["left", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	margin.add_theme_constant_override("margin_top", int(TOP_ROOM))
	var panel := PanelContainer.new()
	panel.theme_type_variation = UiTheme.PANEL_SOLID
	margin.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	return margin


## 枠の中の区切り（UI のテーマの札）。
func _card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = UiTheme.PANEL_CARD
	return panel


## 欄の小見出し（金の太字と、右へ伸びる細い線）。
func _caption(text: String) -> Control:
	return UiTheme.section_head(text, 15)


## 画面の見出し（明朝）。
func _heading(text: String) -> Label:
	var label := Label.new()
	label.theme_type_variation = UiTheme.LABEL_HEADING
	label.add_theme_font_size_override("font_size", 26)
	label.text = text
	return label


## 必殺技の文（「必殺技: 名前」と説明）。1 行目を小見出しの色、説明を補足の色で、幅 width に折り返して出す。
func _ult_lines(text: String, width: float, font_size: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var parts := text.split("\n", true, 1)
	var head := _text(font_size, COLOR_ACCENT)
	head.add_theme_font_override("font", UiTheme.FONT_BOLD)
	_fold(head, parts[0], width)
	box.add_child(head)
	if parts.size() > 1:
		var body := _text(font_size, COLOR_DIM)
		_fold(body, parts[1], width)
		box.add_child(body)
	return box


## 雇える駒の札の中身を作る（額、名前、役割とコスト、能力値の欄、右上にコストの宝石）。中身は _show_roster_unit が入れる。
func _fill_roster_button(button: Button) -> void:
	var inside := HBoxContainer.new()
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.offset_left = 8.0
	inside.offset_right = -10.0
	inside.add_theme_constant_override("separation", 10)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(inside)
	var frame := UnitFrame.new(UnitKind.Id.KING, 0, 48.0)
	inside.add_child(frame)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 1)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(lines)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(top)
	var head := _text(14, COLOR_TEXT)
	head.add_theme_font_override("font", UiTheme.FONT_BOLD)
	head.clip_text = true
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(head)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 0)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(bottom)
	var stats := StatsRow.new("", 13, 48.0)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(stats)
	var gems := CostGems.new(0, 0, 7.0, 58.0)
	bottom.add_child(gems)
	button.set_meta(&"inside", inside)
	button.set_meta(&"parts", [frame, head, gems, stats])


## 雇える駒の札に、kind の駒を出す。文は「名前　役割　コスト N」と能力値の 2 行（deck.edit.roster_unit）を、行ごとに分けて置く。
func _show_roster_unit(button: Button, kind: UnitKind.Id) -> void:
	var text := Text.t("deck.edit.roster_unit", {"unit": Names.kind(kind), "role": DeckText.role_name(kind), "cost": UnitKind.cost(kind), "stats": DeckText.stats_line(kind)})
	button.set_meta(&"row_text", text)
	var parts: Array = button.get_meta(&"parts")
	var split := text.split("\n", true, 1)
	(parts[0] as UnitFrame).set_kind(kind)
	(parts[1] as Label).text = split[0]
	(parts[2] as CostGems).count = UnitKind.cost(kind)
	(parts[3] as StatsRow).set_line(split[1] if split.size() > 1 else "")


func _text(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## 札の形のボタン（雇える駒、部隊の駒、一覧の部隊、軍）。UI のテーマのカード（乗ると金の縁）。
func _card_button(text: String, font_size: int) -> Button:
	var button := _button(text, font_size)
	button.theme_type_variation = UiTheme.BUTTON_CARD
	return button


func _button(text: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	return button


func _fold(label: Label, text: String, width: float) -> void:
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	label.text = TextWrap.fold(text, width, func(character: String) -> float:
		var key := "%d:%s" % [font_size, character]
		if not _char_widths.has(key):
			_char_widths[key] = font.get_string_size(character, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		return _char_widths[key])
