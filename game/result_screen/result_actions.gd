extends "res://game/result_screen/result_table.gd"
## リザルトの画面の行き先のボタン（もう一度・新しいマップ・対戦設定・部隊変更・次へ・抜ける）と、入力の案内。


func _buttons_ready() -> bool:
	return not _buttons.is_empty() and _buttons[0].mouse_filter != Control.MOUSE_FILTER_IGNORE


## 出す行き先を決める（対戦の画面が、渡されたもの（battle_source.gd）に聞いて決める）。
## boards は「新しいマップ」で選べるマップの [鍵, 名前] の列（並びの順にボタンを出す）、setup は「対戦設定へ」、squad は「部隊を選び直す」を出すか。
## 「同じマップで再戦」と、流れの外への行き先（set_leave。既定は「タイトルへ」）は、いつも出す。
func set_destinations(boards: Array[Array], setup: bool, squad := false) -> void:
	while _board_buttons.size() < boards.size():
		var button := _button("", SMALL_WIDTH)
		button.set_meta(&"sound", &"ui_confirm")
		button.mouse_filter = _again_button.mouse_filter
		button.pressed.connect(func() -> void: restart_pressed.emit(button.get_meta(&"field"), true))
		_maps_row.add_child(button)
		_small(button)
		_board_buttons.append(button)
	for index in _board_buttons.size():
		var button := _board_buttons[index]
		button.visible = index < boards.size()
		if button.visible:
			button.set_meta(&"field", boards[index][0])
			button.text = boards[index][1]
	_maps_button.visible = not boards.is_empty()
	_setup_button.visible = setup
	_squad_button.visible = squad
	show_maps(false)


## 「次へ」を出すか（対戦の画面が、渡されたもの（battle_source.gd）に聞いて決める。決着の画面を出すたびに決める）。
## retry は、「次へ」が無いときの Enter を「同じマップで再戦」にするか（偽ならタイトルへ）。
## 「次へ」を出すときは、流れの外への行き先（「話の一覧へ」）を出さない。勝った話の「次へ」の先には、あとの会話と増えたものの知らせがあり、
## 並べると、読まずに一覧へ戻ってしまう（会話は「スキップ」で飛ばせ、読み終えたところでも「話の一覧へ」を選べる。メニューからも出られる）。
func set_continue(shown: bool, retry := false) -> void:
	_continue_button.visible = shown
	_leave_button.visible = not shown
	_enter_retries = retry and not shown
	_mark_enter_button()


## 流れの外への行き先のボタンの文（既定は「タイトルへ」。対戦モードは「マップ選択へ」、ストーリーは「話の一覧へ」。battle_source.gd の leave）。
## 押すと title_pressed（対戦の画面が、その行き先へ進む）。
func set_leave(text: String) -> void:
	_leave_button.text = text
	_mark_enter_button()


## Enter で選ぶボタンを、上の段に 1 つだけ大きく（金の地。右に「Enter」の札）。ほかの行き先は、下の段に小さく 1 列。
## 「新しいマップ」は 1 つのボタンにまとめ、押すと下の段がマップの名前の並びに替わる（show_maps）。
func _mark_enter_button() -> void:
	var target := _continue_button if _continue_button.visible else (_again_button if _enter_retries else _leave_button)
	var order: Array[Button] = [_continue_button, _again_button, _maps_button, _setup_button, _squad_button, _replay_button, _leave_button, _detail_button]
	for button in order:
		var row := _main_row if button == target else _small_row
		if button.get_parent() != row:
			button.get_parent().remove_child(button)
			row.add_child(button)
		row.move_child(button, -1)
		if button == target:
			button.theme_type_variation = UiTheme.BUTTON_PRIMARY
			button.add_theme_font_size_override("font_size", BIG_FONT)
			button.custom_minimum_size = MAIN_SIZE
		else:
			button.theme_type_variation = UiTheme.BUTTON_GHOST if button == _detail_button else &""
			_small(button)
	if _prompt.get_parent() != target:
		_prompt.get_parent().remove_child(_prompt)
		target.add_child(_prompt)
	# ボタンの右の端に、縦は真ん中に留める（ボタンの大きさが決まる前でも、決まったあとでも同じ所）。
	_prompt.anchor_left = 1.0
	_prompt.anchor_right = 1.0
	_prompt.anchor_top = 0.5
	_prompt.anchor_bottom = 0.5
	_prompt.offset_left = -70.0
	_prompt.offset_right = -12.0
	_prompt.offset_top = -11.0
	_prompt.offset_bottom = 11.0


func _small(button: Button) -> void:
	button.add_theme_font_size_override("font_size", SMALL_FONT)
	button.custom_minimum_size = Vector2(SMALL_WIDTH, SMALL_HEIGHT)


## 下の段を、「新しいマップ」のマップの名前の並びにする（偽で、行き先の並びに戻す）。
func show_maps(shown: bool) -> void:
	_maps_row.visible = shown
	_small_row.visible = not shown


## 上の段の（Enter で選ぶ）ボタンの文字と、いま見えている下の段のボタンの文字の並び。検査用。
func main_text() -> String:
	for button in _main_row.get_children():
		if button is Button:
			return button.text
	return ""


func lower_texts() -> Array[String]:
	var texts: Array[String] = []
	for button in (_maps_row if _maps_row.visible else _small_row).get_children():
		if button is Button and button.visible:
			texts.append(button.text)
	return texts


## 下の段が、マップの名前の並びか。検査用。
func is_showing_maps() -> bool:
	return _maps_row.visible


## 流れの外への行き先のボタンを出しているか。検査用。
func can_leave() -> bool:
	return _leave_button.visible


## 流れの外への行き先のボタンの文。検査用。
func leave_text() -> String:
	return _leave_button.text


## 行き先のボタン（上の段と下の段）が画面に占める四角。検査用。
func actions_rect() -> Rect2:
	return _actions.get_global_rect()


## 出そろったあとの Enter で選ぶ行き先の名前（ボタンの文字）。
func enter_destination() -> String:
	if _continue_button.visible:
		return _continue_button.text
	if _enter_retries:
		return _again_button.text
	return _leave_button.text


## 流れの外への行き先のボタン（「話の一覧へ」など）を押す（出していなければ何もしない）。
func press_leave() -> void:
	if _leave_button.visible:
		title_pressed.emit()


## 「同じマップで再戦」を押す。
func press_again() -> void:
	restart_pressed.emit(&"", false)


## 「もう一度見る」を出すか（対戦の画面が、記録を取っているか（対戦モード）で決める。決着の画面を出すたびに決める）。
func set_replay(shown: bool) -> void:
	_replay_button.visible = shown


## 「もう一度見る」を出しているか。検査用。
func can_replay() -> bool:
	return _replay_button.visible


## 「もう一度見る」のボタンが画面に占める四角。検査用。
func replay_button_rect() -> Rect2:
	return _replay_button.get_global_rect()


## 「もう一度見る」を押す（出していなければ何もしない）。
func press_replay() -> void:
	if _replay_button.visible:
		replay_pressed.emit()


## 「次へ」を出しているか。検査用。
func can_continue() -> bool:
	return _continue_button.visible


## 「次へ」を押す（出していなければ何もしない）。
func press_continue() -> void:
	if _continue_button.visible:
		continue_pressed.emit()


## 「対戦設定へ」を出しているか。検査用。
func can_go_to_setup() -> bool:
	return _setup_button.visible


## 「部隊を選び直す」を出しているか。検査用。
func can_choose_squad() -> bool:
	return _squad_button.visible


## 「部隊を選び直す」を押す（出していなければ何もしない）。
func press_choose_squad() -> void:
	if _squad_button.visible:
		squad_pressed.emit()


## 「新しいマップ」で出しているマップの鍵。検査用。
func new_board_fields() -> Array[StringName]:
	var shown: Array[StringName] = []
	for button in _board_buttons:
		if button.visible:
			shown.append(button.get_meta(&"field"))
	return shown


func _set_buttons_enabled(enabled: bool) -> void:
	for button in _buttons:
		button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE


## 理由の行を、見出しのすぐ下に置く（見出しの大きさに合わせる）。
func _place_reason() -> void:
	var height := _headline.size.y * _headline.scale.y
	var top := _headline.position.y + _headline.size.y / 2.0 - height / 2.0
	_reason.position.y = top + height - 6.0


func _build_actions() -> void:
	_actions = VBoxContainer.new()
	_actions.add_theme_constant_override("separation", 8)
	_actions.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_body.add_child(_actions)
	# 上の段は Enter で選ぶ 1 つ、下の段はほかの行き先（_mark_enter_button が振り分ける）。下の段は、高さを空でも変えない。
	_main_row = _row()
	_small_row = _row()
	_maps_row = _row()
	_maps_row.visible = false
	for row: HBoxContainer in [_small_row, _maps_row]:
		row.add_theme_constant_override("separation", 8)
		row.custom_minimum_size.y = SMALL_HEIGHT
	_continue_button = _button(Text.t("result.next"), SMALL_WIDTH)
	_continue_button.set_meta(&"sound", &"ui_confirm")
	_continue_button.pressed.connect(press_continue)
	_continue_button.visible = false
	_again_button = _button(Text.t("result.again"), SMALL_WIDTH)
	_again_button.set_meta(&"sound", &"ui_confirm")
	_again_button.pressed.connect(press_again)
	_maps_button = _button(Text.t("result.new_boards"), SMALL_WIDTH)
	_maps_button.pressed.connect(show_maps.bind(true))
	_maps_button.visible = false
	_setup_button = _button(Text.t("result.setup"), SMALL_WIDTH)
	_setup_button.pressed.connect(setup_pressed.emit)
	_squad_button = _button(Text.t("result.squad"), SMALL_WIDTH)
	_squad_button.pressed.connect(press_choose_squad)
	_squad_button.visible = false
	_replay_button = _button(Text.t("result.replay"), SMALL_WIDTH)
	_replay_button.pressed.connect(press_replay)
	_replay_button.visible = false
	_leave_button = _button(Text.t("result.to_title"), SMALL_WIDTH)
	_leave_button.pressed.connect(title_pressed.emit)
	_detail_button = _button("", SMALL_WIDTH)
	_detail_button.pressed.connect(toggle_detail)
	for button: Button in [_continue_button, _again_button, _maps_button, _setup_button, _squad_button, _replay_button, _leave_button, _detail_button]:
		_small_row.add_child(button)
	# 「新しいマップ」を開いたときの下の段: 戻るボタンと、マップの名前（set_destinations が足す）。
	_maps_back = _button(Text.t("result.boards_back"), SMALL_WIDTH)
	_maps_back.theme_type_variation = UiTheme.BUTTON_GHOST
	_maps_back.pressed.connect(show_maps.bind(false))
	_maps_row.add_child(_maps_back)
	_small(_maps_back)
	# Enter で選ぶボタンの右の、小さな「Enter」の札（明滅する）。
	_prompt = _label(13)
	_prompt.text = Text.t("result.enter_key")
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt.add_theme_color_override("font_color", Color(Palette.TEXT_ON_GOLD, 0.8))
	_prompt.add_theme_constant_override("outline_size", 0)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_row.add_child(_prompt)
	_mark_enter_button()
