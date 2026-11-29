extends "res://tests/base_test.gd"
## オプションの画面（game/settings_panel.gd）の枠: 選択肢の数や言葉で、行の右の「初期値に戻す」が動かず、ボタンの言葉が収まる。

const SettingsPanel := preload("res://game/settings_panel.gd")
const Settings := preload("res://game/settings.gd")


func test_reset_buttons_line_up_and_choice_words_fit() -> void:
	var panel := SettingsPanel.new()
	panel.setup(Settings.new())
	await settle(panel)
	var lefts := {}
	for entry: Dictionary in Settings.ITEMS:
		var key: StringName = entry["key"]
		if entry.get("paired", false):
			continue
		lefts[snappedf(panel.row_reset_button(key).global_position.x, 0.5)] = key
		var buttons := panel.row_choice_buttons(key)
		for value: Variant in buttons:
			var button: Button = buttons[value]
			var font := button.get_theme_font("font")
			var words := font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
			var room := button.size.x - button.get_theme_stylebox("normal").get_minimum_size().x
			assert_true(words <= room, "%s の「%s」が収まらない（%.0f > %.0f）" % [key, button.text, words, room])
	assert_eq(lefts.size(), 1, "行ごとに「初期値に戻す」の位置が違う: %s" % [lefts])
	var slider_lefts := {}
	for entry: Dictionary in Settings.ITEMS:
		if entry["kind"] == Settings.Kind.SLIDER:
			slider_lefts[snappedf(panel.row_slider(entry["key"]).global_position.x, 0.5)] = entry["key"]
	assert_eq(slider_lefts.size(), 1, "スライダーの左端が、行でそろっていない: %s" % [slider_lefts])
	panel.free()


## BGM と効果音の音量の行に、消す・戻すのボタン。押すと消え、行が沈む。行の幅も「初期値に戻す」の位置も変えない。
func test_volume_rows_have_a_mute_button() -> void:
	var settings := Settings.new()
	var panel := SettingsPanel.new()
	panel.setup(settings)
	await settle(panel)
	assert_eq(panel.row_mute_button(Settings.MASTER_VOLUME), null, "全体の音量には置かない")
	for pair: Array in [[Settings.MUSIC_VOLUME, Settings.MUSIC_MUTED], [Settings.EFFECTS_VOLUME, Settings.EFFECTS_MUTED]]:
		var mute := panel.row_mute_button(pair[0])
		assert_true(mute != null and mute.get_global_rect().has_area(), "%s に消すボタンが無い" % pair[0])
		var reset_at := panel.row_reset_button(pair[0]).global_position
		var slider_rect := panel.row_slider(pair[0]).get_global_rect()
		assert_true(panel.row_reset_button(pair[0]).disabled)
		mute.emit_signal(&"toggled", true)
		await settle(panel)
		assert_true(settings.value(pair[1]), "押すと消える")
		assert_true(panel.row_slider(pair[0]).modulate.a < 1.0, "消した行は沈む")
		assert_false(panel.row_reset_button(pair[0]).disabled, "消したら、初期値に戻せる")
		assert_eq(panel.row_reset_button(pair[0]).global_position, reset_at, "初期値に戻すが動いた")
		assert_eq(panel.row_slider(pair[0]).get_global_rect(), slider_rect, "スライダーの大きさが変わった")
		panel.row_reset_button(pair[0]).pressed.emit()
		await settle(panel)
		assert_false(settings.value(pair[1]), "初期値に戻すと、消したのも戻る")
		assert_eq(panel.row_slider(pair[0]).modulate.a, 1.0)
	var slider_lefts := {}
	for entry: Dictionary in Settings.ITEMS:
		if entry["kind"] == Settings.Kind.SLIDER:
			slider_lefts[snappedf(panel.row_slider(entry["key"]).global_position.x, 0.5)] = entry["key"]
	assert_eq(slider_lefts.size(), 1, "スライダーの左端が、行でそろっていない: %s" % [slider_lefts])
	panel.free()
