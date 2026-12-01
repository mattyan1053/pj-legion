extends "res://game/deck_screen/deck_editor.gd"
## 部隊編成の一覧の組み立てと操作（新しい部隊・編集・複製・名前変更・削除）、新しい部隊の軍の選択。


## 一覧から抜ける: タイトルへ（流れの中なら、流れの次の場面 = 出撃準備へ。寄り道の間に取っておいた部隊を選ぶ）。
func leave() -> void:
	if _detour == null:
		finished.emit(&"back")
		return
	var saved := _library.find(_saved_in_detour)
	if saved != null and saved.playable() and _detour.rules == context.story.campaign.rules_id:
		context.story.choose_squad(_saved_in_detour)
	if saved != null and saved.playable() and _detour.rules == DeckRules.VERSUS and context.match_choice != null:
		context.match_choice.choose_deck(_detour.side, saved.id, saved.deck)
	finished.emit(Run.NEXT)


## 「新しい部隊」。まず軍を選ぶ（選べる軍が 1 つなら、選ばずにその軍で組む画面へ）。
func press_new() -> void:
	var armies := rules.armies()
	if armies.size() == 1:
		choose_new_army(armies[0])
		return
	if armies.is_empty():
		choose_new_army(UnitKind.Army.NONE)
		return
	_list_view.visible = false
	_edit_view.visible = false
	_army_view.visible = true


## 軍のカードの並び row を、縦長の窓で大きく見せる（ARMY_TALL_GROW）。
func _grow_army_row(row: Control) -> void:
	if not is_instance_valid(row) or not row.is_inside_tree():
		return
	var tall := ScreenSize.extra_height(row.get_viewport_rect().size)
	var grow := 1.0 + minf(tall / ScreenSize.base_size().y, ARMY_TALL_GROW)
	row.pivot_offset = row.size / 2.0
	row.scale = Vector2(grow, grow)


## 軍を選ぶカード（検査用）。
func army_card(army: UnitKind.Army) -> Button:
	return _army_cards.get(army)


## 新しい部隊の軍を選ぶ画面を出しているか。
func is_choosing_army() -> bool:
	return _army_view.visible


## 新しい部隊の軍を army にして、空の部隊を組む画面へ。
func choose_new_army(army: UnitKind.Army) -> void:
	if army != UnitKind.Army.NONE and not rules.armies().has(army):
		return
	var deck := Deck.new(army, rules)
	if rules.id == DeckRules.versus().id and army != UnitKind.Army.NONE:
		deck.cards = CpuCards.choose_cards(deck)  # 新しい対戦用の部隊は、CPU の決め方の山から（docs/hand-cards.md）
		deck.specials = CpuCards.choose_specials(deck)
	_open_editor("", _library.default_name(), deck)


## 一覧で選んでいる部隊を組み直す。
func press_edit() -> void:
	var item := _library.find(_list_selected)
	if item != null:
		_open_editor(item.id, item.name, item.deck.copy())


func press_duplicate() -> void:
	var item := _library.duplicate_deck(_list_selected)
	if item != null:
		select_saved(item.id)


func press_rename() -> void:
	var item := _library.find(_list_selected)
	if item == null:
		return
	var id := item.id
	_ask_name(Text.t("deck.name.title"), item.name, func(name: String) -> void: _library.rename(id, name))


## 「消す」。確かめてから消す。
func press_delete() -> void:
	var item := _library.find(_list_selected)
	if item == null:
		return
	var id := item.id
	_confirm(Text.t("deck.delete.confirm", {"name": item.name}), Text.t("deck.list.delete"), func() -> void:
		_library.remove(id)
		_list_selected = "")


func _build_list() -> Control:
	var root := _frame()
	var column := root.get_child(0).get_child(0) as VBoxContainer
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	column.add_child(header)
	header.add_child(_heading(Text.t("deck.title")))
	# どの決まりの一覧か（「対戦用」か物語の名前）は、見出しの横の小さな札。
	var mode_tag := PanelContainer.new()
	mode_tag.theme_type_variation = UiTheme.PANEL_TAG
	mode_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(mode_tag)
	_mode_label = _text(15, COLOR_ACCENT)
	mode_tag.add_child(_mode_label)
	var header_line := Ornament.new(200.0, 12.0)
	header_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header_line.color = Palette.BORDER
	header.add_child(header_line)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 20)
	column.add_child(body)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(400.0, 0.0)
	left.add_theme_constant_override("separation", 8)
	body.add_child(left)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	_list_rows = VBoxContainer.new()
	_list_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_rows.add_theme_constant_override("separation", 6)
	scroll.add_child(_list_rows)
	_list_empty = _text(20, COLOR_DIM)
	_list_empty.text = Text.t("deck.list.empty")
	_list_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_list_rows.add_child(_list_empty)
	var new_button := _button(Text.t("deck.list.new"), 20)
	new_button.custom_minimum_size = Vector2(0.0, 52.0)
	new_button.pressed.connect(press_new)
	left.add_child(new_button)

	var right := _card()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	_list_detail_card = right
	# 選んだ部隊の軍の色の帯と、右下の薄い紋。
	_list_detail_decor = NationDecor.new(UnitKind.Army.NONE, 190.0, 70.0)
	right.add_child(_list_detail_decor)
	var detail := VBoxContainer.new()
	detail.add_theme_constant_override("separation", 8)
	right.add_child(detail)
	var detail_head := HBoxContainer.new()
	detail_head.add_theme_constant_override("separation", 10)
	detail.add_child(detail_head)
	_list_detail_crest = Crest.new(UnitKind.Army.NONE, 40.0)
	_list_detail_crest.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	detail_head.add_child(_list_detail_crest)
	var detail_names := VBoxContainer.new()
	detail_names.add_theme_constant_override("separation", 0)
	detail_names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_head.add_child(detail_names)
	_list_detail_title = _text(24, COLOR_TEXT)
	_list_detail_title.add_theme_font_override("font", UiTheme.FONT_HEADING)
	_list_detail_title.clip_text = true
	_list_detail_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	detail_names.add_child(_list_detail_title)
	var detail_line := HBoxContainer.new()
	detail_line.add_theme_constant_override("separation", 12)
	detail_names.add_child(detail_line)
	# 軍・兵の数・コストの文は決まった幅の欄に入れ、ゲージと軍略の札の位置をどの部隊でもそろえる。
	_list_detail_body = _text(16, COLOR_DIM)
	_list_detail_body.custom_minimum_size = Vector2(LIST_DETAIL_BODY_WIDTH, 0.0)
	_list_detail_body.clip_text = true
	detail_line.add_child(_list_detail_body)
	_list_detail_gauge = CostGems.new(0, 1, 9.0, GAUGE_WIDTH)
	detail_line.add_child(_list_detail_gauge)
	_list_detail_trait = TraitTag.new(24.0, 15)
	detail_line.add_child(_list_detail_trait)
	# 駒の札（将と、雇った駒）。多ければ欄の中で送る。
	var cards_scroll := ScrollContainer.new()
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail.add_child(cards_scroll)
	_list_detail_cards = GridContainer.new()
	_list_detail_cards.columns = LIST_CARD_COLUMNS
	_list_detail_cards.add_theme_constant_override("h_separation", 8)
	_list_detail_cards.add_theme_constant_override("v_separation", 8)
	cards_scroll.add_child(_list_detail_cards)
	_list_detail_issues = _text(16, COLOR_BAD)
	_list_detail_issues.add_theme_stylebox_override("normal", UiTheme.danger_strip_box())
	detail.add_child(_list_detail_issues)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	detail.add_child(actions)
	for spec: Array in [["deck.list.edit", press_edit], ["deck.list.duplicate", press_duplicate], ["deck.list.rename", press_rename], ["deck.list.delete", press_delete]]:
		var button := _button(Text.t(spec[0]), 18)
		button.custom_minimum_size = Vector2(0.0, 46.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(spec[1])
		if spec[1] == press_delete:
			button.theme_type_variation = UiTheme.BUTTON_DANGER
		actions.add_child(button)
		_list_actions.append(button)

	var footer := HBoxContainer.new()
	column.add_child(footer)
	_back_button = _button(Text.t("menu.to_title"), 18)
	_back_button.custom_minimum_size = Vector2(220.0, 46.0)
	_back_button.pressed.connect(leave)
	footer.add_child(_back_button)
	return root


func _build_army_picker() -> Control:
	var root := _frame()
	root.visible = false
	var column := root.get_child(0).get_child(0) as VBoxContainer
	# 見出しは、一覧と同じく明朝の題と、右へ伸びる飾りの線（題だけが左上に浮かないように）。
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	column.add_child(header)
	header.add_child(_heading(Text.t("deck.army.title")))
	var header_line := Ornament.new(200.0, 12.0)
	header_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header_line.color = Palette.BORDER
	header.add_child(header_line)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(center)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	center.add_child(row)
	# 縦長の窓（4:3 なら論理の高さ 960）では、増えた高さに合わせてカードの並びごと大きく見せる（真ん中を軸に）。
	# 入れ物（CenterContainer）は並べ直すたびに大きさの倍率を 1 に戻すので、並べ直したあとに掛け直す（窓の高さもそのときに読む）。
	center.sort_children.connect(func() -> void: _grow_army_row.call_deferred(row))
	# 軍のカードは、2 枚の並びの幅（400 × 2 と間）に収める。軍が 3 つ以上なら、その幅を等分して細くする（docs/deck-screen.md）。
	var armies := Armies.all()
	var card_width := (ARMY_CARD_WIDTH * 2.0 + 24.0 - 24.0 * (armies.size() - 1)) / maxi(2, armies.size())
	# 軍が 3 つ以上でカードが細くなったら、中の額・札の顔も同じ割合で小さくする。
	var shrink := minf(1.0, card_width / ARMY_CARD_WIDTH)
	for army in armies:
		var card := _card_button("", 18)
		card.custom_minimum_size = Vector2(card_width, ARMY_CARD_HEIGHT)
		card.set_meta(&"sound", &"ui_confirm")  # 軍を決めた
		card.pressed.connect(func() -> void: choose_new_army(army))
		Steady.mark(card, "deck.army_card")
		# その国の色の帯と、薄く大きな紋（物語のカードと同じ向き）。
		var decor := NationDecor.new(army, 230.0, 120.0)
		decor.crest_alpha = 0.13
		decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.add_child(decor)
		var inside := VBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 10)
		card.add_child(inside)
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 12)
		inside.add_child(head)
		head.add_child(Crest.new(army, 52.0))
		var head_names := VBoxContainer.new()
		head_names.add_theme_constant_override("separation", 0)
		head.add_child(head_names)
		var army_name := _text(30, Crest.color_of(army).lightened(0.25))
		army_name.add_theme_font_override("font", UiTheme.FONT_HEADING)
		army_name.text = DeckText.army_name(army)
		head_names.add_child(army_name)
		var budget_row := HBoxContainer.new()
		budget_row.add_theme_constant_override("separation", 10)
		head_names.add_child(budget_row)
		var budget := _text(16, COLOR_DIM)
		budget.text = Text.t("deck.army.budget", {"budget": Deck.budget_of(army)})
		budget_row.add_child(budget)
		budget_row.add_child(CostGems.new(Deck.budget_of(army), Deck.budget_of(army), 6.0, 176.0))
		# 軍の顔: 大きな将の額（縁は国の色）と、雇える兵の額（役割の印）。兵の名前は額に乗せると出る。
		var faces := HBoxContainer.new()
		faces.add_theme_constant_override("separation", 14)
		inside.add_child(faces)
		var king := UnitFrame.new(UnitKind.Id.KING, 0, ARMY_KING_FACE * shrink, false)
		king.edge = Crest.color_of(army)
		king.tooltip_text = Names.kind(UnitKind.Id.KING)
		king.set_meta(&"tip", true)
		faces.add_child(king)
		var troops := GridContainer.new()
		troops.columns = 2
		troops.add_theme_constant_override("h_separation", 8)
		troops.add_theme_constant_override("v_separation", 8)
		troops.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		faces.add_child(troops)
		for kind in Deck.roster(army):
			var frame := UnitFrame.new(kind, 0, ARMY_TROOP_FACE * shrink)
			frame.tooltip_text = Text.t("deck.army.unit", {"unit": Names.kind(kind), "role": DeckText.role_name(kind)})
			frame.set_meta(&"tip", true)
			troops.add_child(frame)
		# 軍略 3 つ: 印と名前。乗せると文。
		inside.add_child(UiTheme.section_head(Text.t("deck.army.traits"), 14))
		var traits := HFlowContainer.new()
		traits.add_theme_constant_override("h_separation", 10)
		inside.add_child(traits)
		for id: int in Traits.of_army(army):
			var item := HBoxContainer.new()
			item.add_theme_constant_override("separation", 5)
			item.custom_minimum_size.x = ARMY_TRAIT_WIDTH * shrink
			item.tooltip_text = Names.troop_trait_text(id)
			item.set_meta(&"tip", true)
			traits.add_child(item)
			item.add_child(TraitIcon.new(id, 30.0))
			var trait_name := _text(15, COLOR_TEXT)
			trait_name.text = Names.troop_trait(id)
			item.add_child(trait_name)
		# 手札の軍の札 7 種の顔。乗せると名前と効果。
		inside.add_child(UiTheme.section_head(Text.t("deck.army.cards"), 14))
		var cards := HFlowContainer.new()
		cards.add_theme_constant_override("h_separation", 6)
		inside.add_child(cards)
		for id: int in Armies.cards(army):
			var face := CardFace.new(ARMY_CARD_FACE * shrink)
			face.show_card(id)
			face.tooltip_text = "%s\n%s" % [Names.card(id), Names.card_summary(id)]
			face.set_meta(&"tip", true)
			cards.add_child(face)
		var ult := Ults.of_army(army)
		if ult != null:
			inside.add_child(_ult_lines(Text.t("deck.ult", {"name": Names.ult(ult), "summary": Names.ult_summary(ult)}), 356.0, 15))
		# 中の部品はクリックをカードへ通す（乗せると名前の出るものは、通しながら乗せたことを受ける）。
		for label in inside.find_children("*", "Control", true, false):
			(label as Control).mouse_filter = Control.MOUSE_FILTER_PASS if label.has_meta(&"tip") else Control.MOUSE_FILTER_IGNORE
		row.add_child(card)
		_army_cards[army] = card
	var footer := HBoxContainer.new()
	column.add_child(footer)
	var back := _button(Text.t("common.back"), 18)
	back.custom_minimum_size = Vector2(200.0, 46.0)
	back.pressed.connect(func() -> void: show_list())
	footer.add_child(back)
	return root


# ==== 組む画面 ====
