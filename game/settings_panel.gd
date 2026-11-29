extends PanelContainer
## オプションの画面。settings.gd の ITEMS から、区分ごとに行を作る（項目を足しても、ここは変えなくてよい）。
##
## 値はその場で settings に入れる（すぐ効く）。行ごとに「既定に戻す」、下に「すべて既定に戻す」と「戻る」。
## 閉じる（戻る・右クリック・Esc）のは、持ち主（system_menu.gd）が決める。ここは closed を出すだけ。

const Text := preload("res://game/text.gd")
const Palette := preload("res://game/ui_palette.gd")
const UiTheme := preload("res://game/ui_theme.gd")
const Settings := preload("res://game/settings.gd")
const TextWrap := preload("res://game/text_wrap.gd")
const SpeakerIcon := preload("res://game/speaker_icon.gd")

## 「戻る」が押された。
signal closed


const COLOR_TEXT_DIM := Palette.TEXT_DIM

## 選んでいる選択肢のボタンの色。

## 項目の名前の列の幅と、説明を折り返す幅（px）。
const LABEL_WIDTH := 230.0
const NOTE_WIDTH := 560.0
const CONTROL_WIDTH := 300.0
## スライダーの値（「80%」）の欄の幅（px）。選ぶボタンの並ぶ項目は値を出さないので、この欄のぶんもボタンに回す。
const VALUE_WIDTH := 90.0
## 項目の並ぶ枠の高さの上限（px）。見出し・下のボタン・余白と合わせて、720 の高さに収まる。超えたら縦に送る。
const ROWS_MAX_HEIGHT := 524.0
## 縦に送るときに、送る棒のために足す幅（px）。
const SCROLL_BAR_ROOM := 16.0
## 音量の行の、消す・戻すのボタンの辺（px）と、消しているときの行（スライダーと値）の濃さ。
const MUTE_SIDE := 36.0
const MUTED_ALPHA := 0.35

var settings: Settings
## 項目の名前 -> その行の部品（"control"、"value"、"reset"。消す・戻すのボタンのある行は "mute"（Button）と "icon"（speaker_icon.gd））。
var _rows := {}
var _reset_all: Button
var _scroll: ScrollContainer


func setup(target: Settings) -> void:
	settings = target
	var style := UiTheme.solid_box(20.0)
	add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	add_child(column)

	var title := _label(28)
	title.theme_type_variation = UiTheme.LABEL_HEADING
	title.text = Text.t("settings.title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	column.add_child(UiTheme.window_rule())

	# 項目は、縦に送れる枠に並べる（720 の高さに収まらなければ、ホイールか右の棒で送る。見出しと下のボタンは送らない）。
	var scroll := ScrollContainer.new()
	_scroll = scroll
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	var section := ""
	for entry in Settings.ITEMS:
		if entry.get("paired", false):
			continue  # 音量の行の、消す・戻すのボタン（その行が作る）
		if entry["section"] != section:
			section = entry["section"]
			# 区分の小見出し（金の太字と、右へ伸びる細い線）。
			rows.add_child(UiTheme.section_head(Text.t(section), 17))
		rows.add_child(_build_row(entry))
	var rows_size := rows.get_combined_minimum_size()
	var scrolls := rows_size.y > ROWS_MAX_HEIGHT
	# 送る棒のぶんだけ幅を足す（項目の列を狭めない）。
	scroll.custom_minimum_size = Vector2(rows_size.x + (SCROLL_BAR_ROOM if scrolls else 0.0), minf(rows_size.y, ROWS_MAX_HEIGHT))
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS if scrolls else ScrollContainer.SCROLL_MODE_DISABLED

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	column.add_child(buttons)
	_reset_all = _button(Text.t("settings.reset_all"), 17)
	_reset_all.pressed.connect(settings.reset_all)
	buttons.add_child(_reset_all)
	var back := _button(Text.t("common.back"), 18)
	back.custom_minimum_size = Vector2(200.0, 48.0)
	back.pressed.connect(closed.emit)
	buttons.add_child(back)

	settings.changed.connect(func(_key: StringName) -> void: refresh())
	refresh()


## いまの値を、画面の部品に写す（値を外から変えたときも、これで追いつく）。
## 項目の枠を、いちばん下まで送る（スクリーンショットの道具が、下の区分を見せるため）。
func scroll_to_end() -> void:
	_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


## 項目の枠を、いちばん上へ戻す（スクリーンショットの道具が、前の場面で送った位置を持ち越さないため）。
func scroll_to_top() -> void:
	_scroll.scroll_vertical = 0


func refresh() -> void:
	var any_changed := false
	for key: StringName in _rows:
		var row: Dictionary = _rows[key]
		var entry := Settings.item(key)
		var shown: Variant = settings.value(key)
		var at_default := settings.is_default(key)
		match entry["kind"]:
			Settings.Kind.SLIDER:
				(row["control"] as HSlider).set_value_no_signal(shown)
				if row.has("mute"):
					# 消しているなら、印を × にし、スライダーと値を沈める（音量の値はそのまま）。
					var muted: bool = settings.value(entry["mute"])
					(row["mute"] as Button).set_pressed_no_signal(muted)
					(row["mute"] as Button).tooltip_text = Text.t("settings.unmute" if muted else "settings.mute")
					row["icon"].muted = muted
					(row["control"] as Control).modulate.a = MUTED_ALPHA if muted else 1.0
					(row["value"] as Control).modulate.a = MUTED_ALPHA if muted else 1.0
					at_default = at_default and settings.is_default(entry["mute"])
			Settings.Kind.TOGGLE, Settings.Kind.CHOICE:
				var choices: Dictionary = row["control"]
				for choice_value: Variant in choices:
					(choices[choice_value] as Button).set_pressed_no_signal(choice_value == shown)
		# 選ぶボタンの並ぶ項目は、押されているボタンが値なので、横に値の文字を重ねて出さない。
		(row["value"] as Label).text = Settings.value_text(entry, shown) if entry["kind"] == Settings.Kind.SLIDER else ""
		(row["reset"] as Button).disabled = at_default
		any_changed = any_changed or not at_default
	_reset_all.disabled = not any_changed


func _build_row(entry: Dictionary) -> Control:
	var key: StringName = entry["key"]
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var label := _label(18)
	label.text = Text.t(entry["label"])
	label.custom_minimum_size = Vector2(LABEL_WIDTH, 0.0)
	row.add_child(label)

	var control: Variant
	var extra := {}
	var holder := HBoxContainer.new()
	var slider_row: bool = entry["kind"] == Settings.Kind.SLIDER
	# 枠の大きさは中身で変えない: 選択肢の数や言葉で、行の右の「初期値に戻す」を動かさない。
	# 選ぶボタンの項目は、値の欄のぶんも使う（どちらの行も、同じ幅になる）。
	var row_gap := row.get_theme_constant("separation")
	holder.custom_minimum_size = Vector2(CONTROL_WIDTH if slider_row else CONTROL_WIDTH + VALUE_WIDTH + row_gap, 36.0)
	holder.add_theme_constant_override("separation", 6)
	row.add_child(holder)
	match entry["kind"]:
		Settings.Kind.SLIDER:
			var slider := HSlider.new()
			slider.min_value = entry["min"]
			slider.max_value = entry["max"]
			slider.step = entry["step"]
			slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			slider.custom_minimum_size = Vector2(0.0, 28.0)
			slider.focus_mode = Control.FOCUS_NONE
			slider.value_changed.connect(func(new_value: float) -> void: settings.set_value(key, new_value))
			if entry.has("mute"):
				# 消す・戻すのボタン（スピーカーの印）。スライダーの左に、欄の幅の中で置く（行の幅は変えない）。
				var mute_key: StringName = entry["mute"]
				var mute := Button.new()
				mute.toggle_mode = true
				mute.focus_mode = Control.FOCUS_NONE
				mute.custom_minimum_size = Vector2(MUTE_SIDE, MUTE_SIDE)
				mute.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				mute.toggled.connect(func(on: bool) -> void: settings.set_value(mute_key, on))
				var icon := SpeakerIcon.new()
				icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				icon.offset_left = 7.0
				icon.offset_top = 7.0
				icon.offset_right = -7.0
				icon.offset_bottom = -7.0
				mute.add_child(icon)
				holder.add_child(mute)
				extra = {"mute": mute, "icon": icon}
			else:
				# ボタンの無いスライダーの行も、同じ幅を空けて、スライダーの左端をそろえる。
				var room := Control.new()
				room.custom_minimum_size = Vector2(MUTE_SIDE, 0.0)
				room.mouse_filter = Control.MOUSE_FILTER_IGNORE
				holder.add_child(room)
			holder.add_child(slider)
			control = slider
		Settings.Kind.TOGGLE, Settings.Kind.CHOICE:
			# オン・オフも、選択肢と同じに、押されているほうが分かるボタンを並べる（スイッチの絵は暗い背景で見えにくい）。
			var choices: Array = [[false, "settings.off"], [true, "settings.on"]] if entry["kind"] == Settings.Kind.TOGGLE else entry["choices"]
			var group := ButtonGroup.new()
			var buttons := {}
			for choice: Array in choices:
				var button := _button(Text.t(choice[1]), 16)
				button.toggle_mode = true
				button.button_group = group
				# 押されている（選んでいる）ボタンは、テーマの「選ばれている」の形（金の縁と濃い金の地）になる。
				button.custom_minimum_size = Vector2(0.0, 36.0)
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# 言葉が長くても、ボタンが広がって欄を押し出さない（収まることは test_settings_panel.gd が見る）。
				button.clip_text = true
				var choice_value: Variant = choice[0]
				button.pressed.connect(func() -> void: settings.set_value(key, choice_value))
				holder.add_child(button)
				buttons[choice_value] = button
			control = buttons

	var shown := _label(17)
	shown.custom_minimum_size = Vector2(VALUE_WIDTH, 0.0)
	shown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shown.visible = slider_row
	row.add_child(shown)
	var reset := _button(Text.t("settings.reset"), 15)
	reset.custom_minimum_size = Vector2(110.0, 34.0)
	reset.pressed.connect(func() -> void:
		settings.reset(key)
		if entry.has("mute"):
			settings.reset(entry["mute"]))
	row.add_child(reset)

	var note := _label(14)
	note.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	note.add_theme_constant_override("outline_size", 0)
	box.add_child(note)
	_set_folded(note, Text.t(entry["note"]) if entry.has("note") else "", NOTE_WIDTH)
	_rows[key] = {"control": control, "value": shown, "reset": reset}
	_rows[key].merge(extra)
	return box


## 検査用: 項目 key の行の「初期値に戻す」ボタンと、選ぶボタン（選択肢の値 -> Button。スライダーなら空）。
func row_reset_button(key: StringName) -> Button:
	return _rows[key]["reset"]


## 検査用: 項目 key（音量の行）の消す・戻すのボタン（無ければ null）。
func row_mute_button(key: StringName) -> Button:
	return _rows[key].get("mute")


## 検査用: 項目 key（音量の行）のスライダー。
func row_slider(key: StringName) -> HSlider:
	return _rows[key]["control"] as HSlider


func row_choice_buttons(key: StringName) -> Dictionary:
	var control: Variant = _rows[key]["control"]
	return control if control is Dictionary else {}


func _label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 4)
	return label


func _button(text: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	button.custom_minimum_size = Vector2(150.0, 44.0)
	button.focus_mode = Control.FOCUS_NONE
	return button


## label に、width（px）で折り返した text を出す（text_wrap.gd。日本語の禁則を守る）。
static func _set_folded(label: Label, text: String, width: float) -> void:
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	label.text = TextWrap.fold(text, width, func(character: String) -> float:
		return font.get_string_size(character, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
