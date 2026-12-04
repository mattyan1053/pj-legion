extends "res://game/deck_screen/deck_list.gd"
## 部隊編成の、1 つの部隊を組む画面のうち、駒のほかに選ぶもの: 軍略の欄と誓い、手札の山の欄と必殺の札（docs/troop-traits.md・docs/hand-cards.md・docs/story-hand.md）。
## 欄を組み、押されたら部隊を替える。画面の残り（部隊の並び・雇う欄・持ち物・予算）と組み直しは deck_editor.gd（これを継ぐ）。

const ArmyLook := preload("res://game/army_look.gd")


## 部隊を組む画面を、いまの部隊で組み直す（deck_editor.gd が上書きする）。
func _refresh_editor() -> void:
	pass


## 軍略を id にする（その軍の、決まりで選べる軍略だけ。docs/troop-traits.md）。誓いから替えても、結んだ組は残す（誓いに戻すと、また効く）。
func choose_trait(id: int) -> void:
	if not shows_traits() or not _deck.rules.traits_of(_deck.army).has(id) or _deck.trait_id == id:
		return
	_deck.trait_id = id
	_binding = -1
	_dirty = true
	_refresh_editor()


## 軍略の欄を出す部隊か（選べる軍略がある部隊。ストーリー用の部隊は、軍略を 1 つでも教わってから。docs/story.md の「解放」）。
func shows_traits() -> bool:
	return _deck != null and not _deck.rules.traits_of(_deck.army).is_empty()


## 部隊が対戦で持つ軍略（選べない軍略を選んでいたら、決まりの選び方。DeckRules.trait_for）。
func _held_trait() -> int:
	return _deck.rules.trait_for(_deck)


## 軍略の札の index 番目にマウスを乗せたことにする（-1 で離す。検査とスクリーンショットの道具用）。
func hover_trait_card(index: int) -> void:
	if index < 0:
		_on_trait_card(0, &"exit")
	else:
		_on_trait_card(index, &"enter")


## 軍略の欄の文（検査用。出ていなければ空）。
func trait_text() -> String:
	return Names.troop_trait_text(_trait_shown) if _trait_box.visible else ""


## 誓いを結ぶ操作が出ているか（軍略が誓いの部隊だけ）。
func shows_oaths() -> bool:
	return shows_traits() and _held_trait() == Traits.Id.OATH


## 部隊の index 番目の駒の「誓い」を押した（軍略が誓いの、対戦用の部隊だけ。docs/troop-traits.md）。
## 結んでいれば、ほどく。結んでいなければ、結ぶ相手を選び始める。選んでいる間に、ほかの駒の「誓い」を押すと、2 体を結ぶ（同じ駒なら、やめる）。
func press_oath(index: int) -> void:
	if not shows_oaths() or index < 0 or index >= _deck.entries.size():
		return
	var entry := _deck.entries[index]
	if _binding == -1:
		if _deck.unbind(entry):
			_dirty = true
		elif _deck.oaths.size() < Traits.MAX_OATHS:
			_binding = index
	elif _binding == index:
		_binding = -1
	else:
		if _deck.bind(_deck.entries[_binding], entry):
			_dirty = true
		_binding = -1
	_refresh_editor()


## 誓いで結ぶ相手を選んでいるか（その駒の番号。選んでいなければ -1）。検査用。
func binding_entry() -> int:
	return _binding


## 軍略の札の数と、押せる札の数（検査用）。
func trait_card_counts() -> Vector2i:
	return Vector2i(_trait_buttons.size(), _trait_buttons.filter(func(button: Button) -> bool: return not button.disabled).size())


## 部隊の行の「誓い」のボタン（軍略が誓いの部隊だけ。結んでいれば何組目か。結ぶ相手を選んでいる駒は明るく）。
func _oath_tag(index: int) -> Control:
	var entry := _deck.entries[index]
	var button := _button(TraitText.oath_tag(_deck, entry), 13)
	button.custom_minimum_size = Vector2(OATH_TAG_WIDTH, 50.0)
	button.theme_type_variation = UiTheme.BUTTON_ROW
	var bound := _deck.partner_of(entry) != null
	button.add_theme_color_override("font_color", ArmyLook.color(Traits.army_of(Traits.Id.OATH)).lightened(0.3) if bound or _binding == index else COLOR_DIM)
	button.toggle_mode = true
	button.set_pressed_no_signal(_binding == index)
	button.tooltip_text = TraitText.oath_tooltip(_deck, entry)
	button.pressed.connect(func() -> void: press_oath(index))
	return button


## 軍略の欄（必殺技の欄の下。決まった大きさ）: 見出し「軍略」と札 3 枚（印と名前）、下に選んだ軍略の文（条件 → 効果。2 行まで）
## （札に乗せている間は、その札のもの。札に別のツールチップは付けない）。
func _build_trait_box() -> Control:
	_trait_box = _card()
	_trait_box.custom_minimum_size = Vector2(ROSTER_WIDTH, TRAIT_BOX_HEIGHT)
	_trait_box.clip_contents = true
	Steady.mark(_trait_box, "decks.trait", Steady.RECT)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	_trait_box.add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	column.add_child(row)
	var head := _text(14, COLOR_ACCENT)
	head.add_theme_font_override("font", UiTheme.FONT_BOLD)
	head.text = Text.t("deck.trait.title")
	head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(head)
	_trait_buttons.clear()
	# 軍略の札は、いちばん多い軍の数だけ並べ、欄の幅を等分する（いまは 3 枚。docs/deck-screen.md）。
	for i in maxi(TRAIT_SLOTS, Armies.most_traits()):
		var button := _card_button("", 13)
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(0.0, TRAIT_CARD_HEIGHT)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# 中身は札の内側に収める（名前は札の幅で切る。切れていないことは枠の見張り（steady_probe.gd）が見る）。
		var inside := HBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inside.offset_left = 4.0
		inside.offset_right = -4.0
		inside.add_theme_constant_override("separation", 4)
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(inside)
		var mark := TraitIcon.new(Traits.NONE, TRAIT_MARK_SIDE)
		inside.add_child(mark)
		var name := _text(TRAIT_NAME_FONT, COLOR_TEXT)
		name.add_theme_font_override("font", UiTheme.FONT_BOLD)
		name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name.size_flags_vertical = Control.SIZE_FILL
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name.clip_text = true
		inside.add_child(name)
		button.set_meta(&"mark", mark)
		button.set_meta(&"name", name)
		button.pressed.connect(func() -> void: _on_trait_card(i, &"press"))
		button.mouse_entered.connect(func() -> void: _on_trait_card(i, &"enter"))
		button.mouse_exited.connect(func() -> void: _on_trait_card(i, &"exit"))
		row.add_child(button)
		_trait_buttons.append(button)
	# 文は 1 文（2 行まで）: 条件 → 効果。効果の所は目立つ色。
	_trait_sentence = TraitSentence.new(ROSTER_WIDTH - 24.0, TRAIT_TEXT_FONT, 2, COLOR_TEXT, COLOR_ACCENT)
	column.add_child(_trait_sentence)
	return _trait_box


## 軍略の欄で、切れている・札からはみ出している文（検査用）。札 3 枚それぞれに乗せて、どの軍略の文も見る（終わったら外す）。
## 名前の欄・文の欄の大きさは中身で変わらないので、文を替えるたびに待たなくてよい（はじめに 1 コマ待ってから呼ぶ）。
func trait_cut_texts() -> Array[String]:
	var cut: Array[String] = []
	if not shows_traits():
		return cut
	for i in _trait_buttons.size():
		_on_trait_card(i, &"enter")
		var name: Label = _trait_buttons[i].get_meta(&"name")
		var room := _trait_buttons[i].get_global_rect().grow(0.5)
		if _text_width(name, name.text) > name.size.x + 0.5 or not room.encloses(name.get_global_rect()):
			cut.append(name.text)
		if _trait_sentence.overflows():
			cut.append(_trait_sentence.shown_text())
		_on_trait_card(i, &"exit")
	return cut


## 軍略の札の i 番目が押された・マウスが乗った・離れた。
func _on_trait_card(index: int, what: StringName) -> void:
	var choices := Traits.of_army(_deck.army) if _deck != null else ([] as Array[Traits.Id])
	if index >= choices.size():
		return
	match what:
		&"press":
			choose_trait(choices[index])
			_refresh_traits()  # 同じ札をもう一度押しても、押した形のまま
		&"enter":
			_hover_trait = choices[index]
			_refresh_traits()
		&"exit":
			_hover_trait = Traits.NONE
			_refresh_traits()


## 軍略の欄を、いまの部隊から直す（札の印と名前、選んだ札、文）。
func _refresh_traits() -> void:
	_trait_box.visible = shows_traits()
	if not shows_traits():
		return
	var choices := Traits.of_army(_deck.army)
	for i in _trait_buttons.size():
		var button := _trait_buttons[i]
		var id: int = choices[i] if i < choices.size() else Traits.NONE
		var chosen := id == _held_trait()
		# まだ教わっていない軍略（ストーリー用の部隊）は、札を薄くして押せなくする（持ち物の「未解放」と同じ扱い）。
		button.disabled = not _deck.rules.allows_trait(id)
		(button.get_meta(&"mark") as Control).set(&"trait_id", id)
		(button.get_meta(&"mark") as Control).set(&"dim", not chosen)
		(button.get_meta(&"name") as Label).text = Names.troop_trait(id)
		(button.get_meta(&"name") as Label).add_theme_color_override("font_color", COLOR_TEXT if chosen else COLOR_DIM)
		button.set_pressed_no_signal(chosen)
	var shown := _hover_trait if choices.has(_hover_trait) else _held_trait()
	_trait_sentence.trait_id = shown
	_trait_shown = shown


# ---- 手札の山（対戦用の部隊と、札を解放した物語の部隊。docs/hand-cards.md・docs/story-hand.md） ----


## 部隊の並びの下の、手札の山の欄: 見出し「山」、選んだ枚数、札の名前の並び、窓を開くボタン。大きさは決まっている。
func _build_pile_box() -> Control:
	_pile_box = _card()
	_pile_box.custom_minimum_size = Vector2(TROOP_WIDTH, PILE_BOX_HEIGHT)
	_pile_box.clip_contents = true
	Steady.mark(_pile_box, "decks.pile", Steady.RECT)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	_pile_box.add_child(column)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	column.add_child(head)
	var title := _text(16, COLOR_ACCENT)
	title.add_theme_font_override("font", UiTheme.FONT_BOLD)
	title.text = Text.t("deck.pile.title")
	head.add_child(title)
	_pile_count = _text(16, COLOR_TEXT)
	_pile_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_pile_count)
	var edit := _button(Text.t("deck.pile.edit"), 14)
	edit.custom_minimum_size = Vector2(84.0, 28.0)
	edit.pressed.connect(press_pile)
	head.add_child(edit)
	_pile_names = _text(13, COLOR_DIM)
	_pile_names.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pile_names.max_lines_visible = 2
	_pile_names.custom_minimum_size = Vector2(TROOP_WIDTH - 24.0, 0.0)
	column.add_child(_pile_names)
	return _pile_box


## 必殺技の欄の代わりに、選んだ必殺の札を出すか（対戦用の部隊で、対戦設定の手札が「あり」のとき。手札ありの対戦では、必殺技は必殺の札に替わる）。
func shows_specials() -> bool:
	if shows_pile() and _deck.rules.limits_cards():
		return true  # ストーリー用の部隊は、札を解放した物語だけ山の欄が出る（その物語の手札ありの話は、必殺技が必殺の札に替わる）
	return shows_pile() and context != null and context.match_choice != null and context.match_choice.has_rule(OptionalRules.HAND)


## 必殺の札の並び（見出しと、選んだ札 3 枚の小さな札。押すと山の窓を開く）。
func _specials_row() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var head := _text(14, COLOR_ACCENT)
	head.add_theme_font_override("font", UiTheme.FONT_BOLD)
	head.text = Text.t("deck.specials", {"count": _deck.specials.size(), "max": Card.SPECIAL_COUNT})
	# 見出しは欄の幅に収める（長い見出しで左の列が広がると、右の持ち物の欄の名前が切れる。いまの文は 1 行に収まる）。
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.custom_minimum_size.x = ROSTER_WIDTH - 24.0
	box.add_child(head)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	for i in Card.SPECIAL_COUNT:
		var button := Button.new()
		button.custom_minimum_size = SPECIAL_CARD_SIZE
		button.focus_mode = Control.FOCUS_NONE
		var empty := StyleBoxEmpty.new()
		for state: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"focus"]:
			button.add_theme_stylebox_override(state, empty)
		var face := CardFace.new(SPECIAL_CARD_SIZE)
		button.add_child(face)
		if i < _deck.specials.size():
			face.show_card(_deck.specials[i])
			button.tooltip_text = "%s\n%s" % [Names.card(_deck.specials[i]), Names.card_summary(_deck.specials[i])]
		else:
			# まだ選んでいない欄は裏の札（対戦では、足りないぶんを CPU の決め方で足す）。
			# 裏の色を借りる札。必殺の札をまだ持たない軍（足したばかりの軍）でも、ほかの軍の必殺の札で裏を出す。
			var backs := Card.specials_of(_deck.army)
			var back: int = backs[0] if not backs.is_empty() else Card.all().filter(Card.is_special)[0]
			face.show_card(back, true, false, false, "", false, true)
			button.tooltip_text = Text.t("deck.pile.auto_note")
		button.pressed.connect(press_pile)
		row.add_child(button)
	return box


## 手札の山の欄を出すか（対戦用の部隊と、札を 1 枚でも解放した物語のストーリー用の部隊。docs/story-hand.md）。
func shows_pile() -> bool:
	if _deck == null or _deck.army == UnitKind.Army.NONE:
		return false
	if _deck.rules.limits_cards():
		return not _deck.rules.card_pool(_deck.army).is_empty()
	return _deck.rules.id == DeckRules.versus().id


func _refresh_pile() -> void:
	_pile_box.visible = shows_pile()
	if not _pile_box.visible:
		return
	_pile_count.text = Text.t("deck.pile.count", {
		"count": _deck.cards.size(), "max": Card.DECK_SIZE, "specials": _deck.specials.size(), "special_max": Card.SPECIAL_COUNT,
	})
	var names: Array[String] = []
	for card in _deck.cards + _deck.specials:
		names.append(Names.card(card))
	_pile_names.text = Text.t("deck.pile.auto_note") if names.is_empty() else Text.join_dot(names)


## 山を組む窓を開く。
func press_pile() -> void:
	if not shows_pile() or context.overlays.is_open():
		return
	if _pile_window == null:
		_pile_window = CardPileWindow.new()
		_layer.add_child(_pile_window)
		_pile_window.setup(context.overlays)
		_pile_window.changed.connect(func(_cards: Array[int]) -> void:
			_dirty = true
			_refresh_editor())
	_pile_window.open_for(_deck)


## 山を組む窓（検査用。開いたことが無ければ null）。
func pile_window() -> CardPileWindow:
	return _pile_window


## 手札の山の欄の文（検査用）。出ていなければ空。
func pile_texts() -> Array[String]:
	if not _pile_box.visible:
		return []
	return [_pile_count.text, _pile_names.text]


## 札の名前の並びが、欄の 2 行に収まらずに切れているか（検査用）。
func pile_names_cut() -> bool:
	return _pile_names.get_line_count() > _pile_names.max_lines_visible
