extends "res://tests/base_test.gd"
## キーボードだけで選んで押す（game/key_nav.gd。docs/keyboard.md）と、それを使う画面・窓。

const KeyNav := preload("res://game/key_nav.gd")
const KeyRing := preload("res://game/key_ring.gd")
const AppContext := preload("res://game/app_context.gd")
const SystemMenu := preload("res://game/system_menu.gd")
const Settings := preload("res://game/settings.gd")
const OverlayStack := preload("res://game/overlay_stack.gd")
const ConfirmWindow := preload("res://game/confirm_window.gd")
const CreditsPanel := preload("res://game/credits_panel.gd")
const Story := preload("res://game/story.gd")
const Text := preload("res://game/text.gd")
const StorySteps := preload("res://tests/support/story_steps.gd")


func _key(code: Key, shift := false) -> InputEventKey:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	key.shift_pressed = shift
	return key


func _move() -> InputEventMouseMotion:
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(3.0, 0.0)
	return motion


## 縦に 3 つ、その下に横に 2 つ並べたボタン。
func _grid() -> Array:
	var root := Control.new()
	root.size = Vector2(800.0, 600.0)
	var buttons: Array[Button] = []
	var places := [Vector2(100, 0), Vector2(100, 60), Vector2(100, 120), Vector2(0, 200), Vector2(300, 200)]
	for at: Vector2 in places:
		var button := Button.new()
		button.position = at
		button.size = Vector2(200.0, 40.0)
		root.add_child(button)
		buttons.append(button)
	return [root, buttons]


func test_nearest_goes_the_way_and_prefers_straight_ahead() -> void:
	var rects: Array[Rect2] = [Rect2(100, 0, 200, 40), Rect2(100, 60, 200, 40), Rect2(0, 200, 200, 40), Rect2(300, 200, 200, 40), Rect2(500, 60, 100, 40)]
	assert_eq(KeyNav.nearest(rects, 0, Vector2.DOWN), 1, "下はすぐ下")
	assert_eq(KeyNav.nearest(rects, 1, Vector2.UP), 0)
	assert_eq(KeyNav.nearest(rects, 0, Vector2.UP), -1, "端では止まる")
	assert_eq(KeyNav.nearest(rects, 2, Vector2.RIGHT), 3, "横の行の隣")
	assert_eq(KeyNav.nearest(rects, 1, Vector2.RIGHT), 4, "同じ高さの右")
	assert_eq(KeyNav.nearest(rects, -1, Vector2.RIGHT), -1)


func test_arrows_choose_and_enter_presses() -> void:
	var made := _grid()
	var root: Control = made[0]
	var buttons: Array[Button] = made[1]
	await settle(root)
	var pressed: Array[int] = []
	for i in buttons.size():
		buttons[i].pressed.connect(func() -> void: pressed.append(i))
	var keys := KeyNav.new(root)
	assert_false(keys.input(_key(KEY_ENTER)), "何も選んでいないときの Enter は受けない")
	assert_true(keys.input(_key(KEY_DOWN)))
	assert_eq(buttons.find(keys.current()), 0, "最初の矢印で、読む順の最初")
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	assert_true(buttons.find(keys.current()) in [3, 4], "いちばん下の行へ")
	keys.select(buttons[3])
	keys.input(_key(KEY_RIGHT))
	assert_eq(buttons.find(keys.current()), 4, "同じ行の右（斜め上のものより先）")
	assert_true(keys.input(_key(KEY_ENTER)))
	assert_eq(pressed, [4] as Array[int], "Enter で、選んでいるものを押す")
	keys.input(_key(KEY_TAB))
	assert_eq(buttons.find(keys.current()), 0, "Tab は読む順で、端で回る")
	keys.input(_key(KEY_TAB, true))
	assert_eq(buttons.find(keys.current()), 4)
	root.free()


func test_disabled_hidden_and_skipped_are_not_chosen() -> void:
	var made := _grid()
	var root: Control = made[0]
	var buttons: Array[Button] = made[1]
	buttons[0].disabled = true
	buttons[1].visible = false
	buttons[2].set_meta(KeyNav.SKIP, true)
	buttons[3].mouse_filter = Control.MOUSE_FILTER_IGNORE
	await settle(root)
	var keys := KeyNav.new(root)
	assert_eq(keys.choosable(), [buttons[4]] as Array[Control])
	root.free()


func test_the_chosen_one_is_lit_and_ringed_until_the_mouse_moves() -> void:
	var made := _grid()
	var root: Control = made[0]
	var buttons: Array[Button] = made[1]
	await settle(root)
	var keys := KeyNav.new(root)
	keys.input(_key(KEY_DOWN))
	await settle(root)
	assert_eq(buttons[0].get_theme_stylebox(&"normal"), buttons[0].get_theme_stylebox(&"hover"), "選んだボタンは、乗せたときの見た目")
	var ring: Control = root.find_children("*", "Control", false, false).filter(func(c: Node) -> bool: return c is KeyRing).front()
	assert_true(ring.visible and ring.get_global_rect().encloses(buttons[0].get_global_rect()), "選んだものを枠で囲む")
	keys.input(_move())
	await settle(root)
	assert_eq(keys.current(), null, "マウスを動かしたら、キーでの選びをやめる")
	assert_false(ring.visible)
	assert_false(buttons[0].has_theme_stylebox_override(&"normal"), "見た目を戻す")
	root.free()


func test_a_toggle_and_a_slider() -> void:
	var root := VBoxContainer.new()
	root.size = Vector2(400.0, 200.0)
	var toggle := Button.new()
	toggle.toggle_mode = true
	toggle.custom_minimum_size = Vector2(100, 40)
	root.add_child(toggle)
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = 0.5
	slider.custom_minimum_size = Vector2(200, 30)
	root.add_child(slider)
	await settle(root)
	var keys := KeyNav.new(root)
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_ENTER))
	assert_true(toggle.button_pressed, "トグルは Enter で入・切")
	keys.input(_key(KEY_DOWN))
	assert_eq(keys.current(), slider)
	keys.input(_key(KEY_RIGHT))
	assert_true(slider.value > 0.5, "スライダーは左右で値を動かす")
	root.free()


func test_the_title_menu_by_keys() -> void:
	var context := AppContext.new()
	var screen: Node = preload("res://game/title_screen.gd").new()
	screen.context = context
	await settle(screen)
	var outcomes: Array[StringName] = []
	screen.finished.connect(func(outcome: StringName) -> void: outcomes.append(outcome))
	for button: Node in screen.find_children("*", "Button", true, false):
		(button as Control).modulate.a = 1.0  # 入ったときの動きを待たない
	var keys: KeyNav = screen.keys()
	keys.input(_key(KEY_DOWN))
	assert_eq((keys.current() as Button).text, screen.button_texts()[0], "最初の矢印で「ストーリー」")
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_ENTER))
	assert_eq(outcomes, [&"start"] as Array[StringName], "下へ 1 つで「対戦」")
	screen.free()


func test_the_system_menu_and_its_settings_by_keys() -> void:
	var menu := SystemMenu.new()
	var settings := Settings.new()
	menu.setup(settings, OverlayStack.new())
	await settle(menu)
	menu.open([[SystemMenu.ITEM_RESUME, "戻る", ""], [SystemMenu.ITEM_SETTINGS, "設定", ""], [&"title", "タイトルへ", "終えますか？"]])
	await settle(menu)
	var keys: KeyNav = menu.keys()
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_ENTER))
	assert_eq(menu.confirming(), &"title", "3 つ目の項目で確かめが出る")
	await settle(menu)
	keys.input(_key(KEY_RIGHT))
	keys.input(_key(KEY_RIGHT))
	keys.input(_key(KEY_ENTER))
	assert_false(menu.is_open(), "確かめの右（行き先）で閉じる")
	menu.open([[SystemMenu.ITEM_RESUME, "戻る", ""], [SystemMenu.ITEM_SETTINGS, "設定", ""]])
	await settle(menu)
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_ENTER))
	assert_true(menu.is_settings_open(), "「設定」でオプションの画面")
	await settle(menu)
	var listed := keys.choosable()
	assert_true(listed.size() > 4, "オプションの画面の部品を選べる")
	assert_true(listed.any(func(c: Control) -> bool: return c is HSlider), "音量のスライダーも選べる")
	menu.free()


## 窓（window_base.gd を継ぐもの）が開いている間は、後ろの画面で選んでいるものの金の枠を出さない（同じ層に置いた窓の上に、枠が重なって見えた。
## タイトルのクレジット）。窓を閉じると、選びはそのままで枠が戻る。窓の中で選んだものの枠は出す。
func test_the_ring_hides_behind_an_open_window() -> void:
	var made := _grid()
	var root: Control = made[0]
	var buttons: Array[Button] = made[1]
	await settle(root)
	var keys := KeyNav.new(root)
	keys.input(_key(KEY_DOWN))
	await settle(root)
	var ring: Control = root.find_children("*", "Control", false, false).filter(func(c: Node) -> bool: return c is KeyRing).front()
	assert_true(ring.visible)
	var credits := CreditsPanel.new()
	root.add_child(credits)
	credits.setup(OverlayStack.new())
	credits.open_credits()
	await settle(root)
	assert_false(ring.visible, "窓が開いている間も、後ろの画面の枠が出ている")
	credits.keys().input(_key(KEY_DOWN))
	await settle(root)
	var inner: Array = credits.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is KeyRing)
	assert_true(not inner.is_empty() and (inner.front() as Control).visible, "窓の中で選んだものの枠が出ない")
	# クレジットを開いたまま、同じ層に確かめの窓を重ねる（クレジットの上でウィンドウの × を押したとき）。上の窓の枠だけを出す。
	var confirm := ConfirmWindow.new()
	root.add_child(confirm)
	confirm.ask("終了しますか？", "", "終了", func() -> void: pass)
	confirm.keys().input(_key(KEY_DOWN))
	await settle(root)
	var top_ring: Array = confirm.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is KeyRing)
	assert_true(not top_ring.is_empty() and (top_ring.front() as Control).visible, "あとに開いた窓の枠が、前に開いた窓に隠される")
	assert_false((inner.front() as Control).visible, "あとに開いた窓の下で、前に開いた窓の枠が出ている")
	confirm.close_window()
	await settle(root)
	assert_true((inner.front() as Control).visible, "上の窓を閉じても、下の窓の枠が戻らない")
	credits.close_credits()
	await settle(root)
	assert_eq(keys.current(), buttons[0], "窓を閉じたら、選んでいたものに戻る")
	assert_true(ring.visible, "窓を閉じても、枠が戻らない")
	root.free()


func test_windows_take_keys_when_on_top() -> void:
	var overlays := OverlayStack.new()
	var window := ConfirmWindow.new()
	await settle(window)
	var answers: Array = []
	window.ask("消しますか？", "", "消す", func() -> void: answers.append(true))
	await settle(window)
	window.keys().input(_key(KEY_DOWN))
	window.keys().input(_key(KEY_RIGHT))
	window.keys().input(_key(KEY_ENTER))
	assert_eq(answers, [true], "窓のボタンを選んで押せる")
	var credits := CreditsPanel.new()
	credits.setup(overlays)
	await settle(credits)
	credits.open_credits()
	await settle(credits)
	assert_true(credits.keys().choosable().size() > 0, "クレジットの窓の「閉じる」を選べる")
	window.free()
	credits.free()


## 捨てる札の窓: 札はボタンでマウスを受けないが、キーでは選んで Enter で捨てる札にでき、そろったら「決定」まで行ける。
func test_the_discard_window_by_keys() -> void:
	var window: Control = load("res://game/discard_window.gd").new()
	window.setup(OverlayStack.new())
	await settle(window)
	var cards: Array[int] = []
	for i in 5:
		cards.append(Card.all()[i % Card.all().size()])
	var decided: Array = []
	window.decided.connect(func(chosen: Array[int]) -> void: decided.append(chosen))
	window.open_with(cards, 2, 3)
	await settle(window)
	var keys: KeyNav = window.keys()
	keys.input(_key(KEY_TAB))
	keys.input(_key(KEY_ENTER))
	keys.input(_key(KEY_RIGHT))
	keys.input(_key(KEY_ENTER))
	assert_eq(window.picked_cards().size(), 2, "札を選んで Enter で、捨てる札にする")
	for i in 12:
		var chosen: Control = keys.current()
		if chosen is Button and (chosen as Button).text == Text.t("battle.discard.ok"):
			break
		keys.input(_key(KEY_TAB))
	keys.input(_key(KEY_ENTER))
	assert_eq(decided.size(), 1, "「決定」まで行ける")
	window.free()


## 捨てる札の窓: 札を選ぶ・外すは、マウスでもキーでも、ボタンを押した道（pressed。押した音が鳴る。sound.gd）を通る。
func test_the_discard_window_cards_go_through_pressed() -> void:
	var window: Control = load("res://game/discard_window.gd").new()
	window.setup(OverlayStack.new())
	await settle(window)
	var cards: Array[int] = []
	for i in 4:
		cards.append(Card.all()[i % Card.all().size()])
	window.open_with(cards, 1, 3)
	await settle(window)
	var slot: Button = null
	for found: Node in window.find_children("*", "Button", true, false):
		if (found as Button).has_meta(KeyNav.PRESS):
			slot = found
			break
	var presses: Array[int] = []
	slot.pressed.connect(func() -> void: presses.append(1))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = window.card_rect(0).get_center() - window.row_rect().position
	window._on_row_input(click)
	assert_eq(presses.size(), 1, "クリックで選ぶと pressed を通る")
	assert_eq(window.picked_cards().size(), 1)
	(slot.get_meta(KeyNav.PRESS) as Callable).call()
	assert_eq(presses.size(), 2, "キーで外すと pressed を通る")
	assert_eq(window.picked_cards().size(), 0)
	window.free()


## 一覧の画面（card_picker.gd の use_nav）: カードから下へ行くと、カードの外のボタンも選べる。左右はカードどうし。
func _list_screen(path: String) -> Node:
	var context := AppContext.new()
	var screen: Node = load(path).new()
	screen.context = context
	await settle(screen)
	await settle(screen)
	return screen


func _texts(screen: Node, codes: Array) -> String:
	var keys: KeyNav = screen.keys()
	for code: Key in codes:
		var key := _key(code)
		screen._unhandled_input(key)
	var chosen := keys.current()
	return (chosen as Button).text if chosen is Button else ""


func test_the_campaign_list_reaches_the_deck_tab() -> void:
	var screen := await _list_screen("res://game/campaign_list_screen.gd")
	_texts(screen, [KEY_RIGHT])
	assert_eq(screen.key_choice(), Story.campaigns()[0], "最初の矢印で最初の物語のカード")
	var tab: Node = screen.keys().current()
	_texts(screen, [KEY_DOWN])
	assert_ne(screen.keys().current(), tab)
	assert_true(screen.keys().current().find_children("*", "Label", true, false).any(
		func(l: Node) -> bool: return (l as Label).text == Text.t("setup.edit_deck")), "カードの下で「部隊編成」の帯")
	assert_eq(screen.key_choice(), null, "カードの外を選んだら、カードの選びはやめる")
	assert_eq(_texts(screen, [KEY_DOWN]), Text.t("menu.to_title"), "その下で「タイトルへ戻る」")
	screen.free()


func test_the_episode_list_reaches_its_buttons() -> void:
	var screen := await _list_screen("res://game/episode_list_screen.gd")
	var seen := {}
	for i in 12:
		seen[_texts(screen, [KEY_TAB])] = true
	for label: String in [Text.t("setup.edit_deck"), Text.t("story.episodes.back")]:
		assert_true(seen.has(label), "話の一覧で「%s」を選べる" % label)
	screen.free()


func test_the_slot_list_reaches_copy_and_back() -> void:
	var screen := await _list_screen("res://game/slot_screen.gd")
	var seen := {}
	for i in 12:
		seen[_texts(screen, [KEY_TAB])] = true
	assert_true(seen.has(Text.t("menu.to_title")), "セーブデータ選択で「タイトルへ戻る」を選べる")
	screen.free()


func test_the_map_select_moves_between_rows_and_to_the_deck_button() -> void:
	var screen := await _list_screen("res://game/map_select_screen.gd")
	_texts(screen, [KEY_RIGHT])
	var first: StringName = screen.hovered_field()
	assert_ne(first, &"", "最初の矢印で最初のマップ")
	_texts(screen, [KEY_DOWN])
	assert_ne(screen.hovered_field(), first, "下で次の段のマップ")
	var label := _texts(screen, [KEY_DOWN, KEY_DOWN, KEY_DOWN])
	assert_true(label in [Text.t("setup.edit_deck"), Text.t("menu.to_title")], "いちばん下でボタン")
	_texts(screen, [KEY_ENTER])
	screen.free()


## マップ選択でキーで選んだカードは、キーで選んだものとして覚える（送ってカードがマウスの下へ来ても、選びが替わらない）。
func test_the_map_select_remembers_a_key_choice() -> void:
	var screen := await _list_screen("res://game/map_select_screen.gd")
	_texts(screen, [KEY_RIGHT])
	assert_true(screen.is_choosing_by_key(), "キーで選んだマップを、キーで選んだと覚える")
	screen.free()


## 部隊編成: 一覧の「新規編成」から軍を選び、組む画面で雇う札を Enter で押すと、兵が加わる（キーだけで）。
func test_the_deck_screen_by_keys() -> void:
	var context := AppContext.new()
	context.decks.load_data({"decks": []})
	var screen: Node = preload("res://game/deck_screen.gd").new()
	screen.context = context
	await settle(screen)
	await settle(screen)
	var found := false
	for i in 20:
		screen._unhandled_input(_key(KEY_TAB))
		var chosen: Control = screen.keys().current()
		if chosen is Button and (chosen as Button).text == Text.t("deck.list.new"):
			found = true
			break
	assert_true(found, "一覧の「新規編成」を選べる")
	screen._unhandled_input(_key(KEY_ENTER))
	await settle(screen)
	if screen.is_choosing_army():
		screen._unhandled_input(_key(KEY_RIGHT))
		screen._unhandled_input(_key(KEY_ENTER))
		await settle(screen)
	assert_true(screen.is_editing(), "軍を選んで、組む画面へ")
	var before: int = screen.editing_deck().entries.size()
	screen._unhandled_input(_key(KEY_DOWN))
	var hired := false
	for i in 30:
		var chosen: Control = screen.keys().current()
		if chosen != null and chosen.get_meta(&"sound", &"") == &"deck_hire":
			screen._unhandled_input(_key(KEY_ENTER))
			hired = true
			break
		screen._unhandled_input(_key(KEY_TAB))
	assert_true(hired, "雇う札を選べる")
	assert_eq(screen.editing_deck().entries.size(), before + 1, "Enter で雇う")
	# 部隊の行を Enter で選ぶと、行が作り直される。選んでいたボタンが消えても、次のキーで同じ所のボタンを選び直す（止まらない）。
	await settle(screen)
	var troop: String = screen.troop_row_texts(0)[0]
	var rows: Array = screen.keys().choosable().filter(func(c: Control) -> bool: return c.get_meta(&"row_text", "") == troop)
	assert_eq(rows.size(), 1, "部隊の行を選べる")
	var was: int = screen.selected_entry()
	screen.keys().select(rows[0])
	screen._unhandled_input(_key(KEY_ENTER))
	assert_ne(screen.selected_entry(), was, "部隊の行を Enter で押す（選ぶ・やめる）")
	await settle(screen)
	screen._unhandled_input(_key(KEY_RIGHT))
	assert_true(KeyNav.is_choosable(screen.keys().current()), "作り直したあとも、キーで選び続けられる")
	screen.free()


## 押したボタンが、押した結果で作り直されて消えても、次のキーで、いちばん近い所のボタンを選び直す。
func test_a_rebuilt_button_is_chosen_again() -> void:
	var root := VBoxContainer.new()
	root.size = Vector2(300.0, 200.0)
	var rebuild := func(self_ref: Array) -> void:
		for child in root.get_children():
			if child is Button:
				root.remove_child(child)
				child.queue_free()
		for i in 2:
			var button := Button.new()
			button.custom_minimum_size = Vector2(200, 40)
			button.pressed.connect(func() -> void: (self_ref[0] as Callable).call(self_ref))
			root.add_child(button)
	var holder: Array = [rebuild]
	rebuild.call(holder)
	await settle(root)
	var keys := KeyNav.new(root)
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	var second := keys.current()
	keys.input(_key(KEY_ENTER))
	await settle(root)
	keys.input(_key(KEY_UP))
	assert_true(keys.current() != null and keys.current() != second and keys.current().is_inside_tree(), "消えたボタンの代わりに、作り直した並びから選ぶ")
	assert_eq(root.get_children().filter(func(c: Node) -> bool: return c is Button).find(keys.current()), 0, "同じ所（2 つ目）から上へ")
	# 選んだものが消えたあとでマウスに持ち替えたら、次のキーで消えたものの所を選び直さない（最初から）。
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_ENTER))
	await settle(root)
	keys.clear()
	keys.input(_key(KEY_DOWN))
	assert_eq(root.get_children().filter(func(c: Node) -> bool: return c is Button).find(keys.current()), 0, "やめたあとは、最初のものから")
	root.free()


## 出撃準備: 初期位置の縮図を選んで Enter で、矢印でマスを動かして駒を置き換え、Esc でやめて「出撃」まで（キーだけで）。
func test_the_sortie_screen_by_keys() -> void:
	var episode: RefCounted = null
	for found: RefCounted in Story.all_episodes():
		if found.id == &"ridge_path":
			episode = found
	var context := AppContext.new()
	context.run = context.story.run_now(episode)
	StorySteps.to_sortie(context.run)
	context.scene = Story.SORTIE
	var screen: Node = preload("res://game/sortie_screen.gd").new()
	screen.context = context
	await settle(screen)
	await settle(screen)
	var map: Control = screen.deploy_map()
	var keys: KeyNav = screen.keys()
	assert_true(keys.choosable().has(map), "初期位置の縮図を選べる")
	keys.select(map)
	screen._unhandled_input(_key(KEY_ENTER))
	assert_true(map.is_keying(), "縮図で Enter で、マスを動かし始める")
	var start: Vector2i = map.key_cell()
	screen._unhandled_input(_key(KEY_ENTER))
	assert_eq(map.selected(), 0, "駒のマスで Enter で、駒を選ぶ")
	var moved := false
	for way: Key in [KEY_UP, KEY_RIGHT, KEY_LEFT, KEY_DOWN]:
		screen._unhandled_input(_key(way))
		if map.zone().has(map.key_cell()) and not map.unit_cells().has(map.key_cell()):
			moved = true
			break
		screen._unhandled_input(_key([KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_UP][[KEY_UP, KEY_RIGHT, KEY_LEFT, KEY_DOWN].find(way)]))
	assert_true(moved, "隣の空いた置けるマスへ動かせる")
	screen._unhandled_input(_key(KEY_ENTER))
	assert_ne(map.unit_cells()[0], start, "Enter で、そこへ置く")
	var escape := _key(KEY_ESCAPE)
	screen._input(escape)
	assert_false(map.is_keying(), "Esc で、縮図を動かすのをやめる（画面は戻らない）")
	var outcomes: Array = []
	screen.finished.connect(func(outcome: StringName) -> void: outcomes.append(outcome))
	for i in 40:
		var chosen: Control = keys.current()
		if chosen is Button and (chosen as Button).text == Text.t("sortie.go"):
			screen._unhandled_input(_key(KEY_ENTER))
			break
		screen._unhandled_input(_key(KEY_TAB))
	assert_eq(outcomes.size(), 1, "「出撃」まで行ける")
	screen.free()


## 対戦の盤のマスの枠: 画面の矢印を、カメラの向きに合わせた盤の向きにする。
func test_board_arrows_follow_the_camera() -> void:
	var Keys: GDScript = load("res://game/battle_screen/screen_keys.gd")
	assert_eq(Keys.board_step(Vector2.UP, 0.0), Vector2i(0, -1), "向きが 0 なら、上は盤の上")
	assert_eq(Keys.board_step(Vector2.RIGHT, 0.0), Vector2i(1, 0))
	assert_eq(Keys.board_step(Vector2.UP, PI), Vector2i(0, 1), "反対から見れば、上は盤の下")
	assert_eq(Keys.board_step(Vector2.UP, PI / 2.0), Vector2i(-1, 0), "横から見れば、上は盤の横")
	var up := Keys.board_step(Vector2.UP, PI / 4.0 - 0.01) as Vector2i
	assert_true(absi(up.x) + absi(up.y) == 1, "斜めから見ても、1 マスずつ")


## 盤のマスの枠（game/cell_keys.gd）: 対戦の盤と初期位置の縮図が同じ部品を使う。矢印の向きと、盤の端で止まること。
func test_the_cell_frame_stops_at_the_edge() -> void:
	var CellKeys: GDScript = load("res://game/cell_keys.gd")
	assert_eq(CellKeys.arrow(KEY_UP), Vector2i.UP)
	assert_eq(CellKeys.arrow(KEY_RIGHT), Vector2i.RIGHT)
	assert_eq(CellKeys.arrow(KEY_ENTER), Vector2i.ZERO, "矢印のほかは向きにならない")
	var keys: RefCounted = CellKeys.new()
	assert_false(keys.is_on(), "はじめは枠が無い")
	assert_false(keys.clear(), "無い枠は消えない")
	keys.place(Vector2i(0, 1))
	assert_true(keys.move(Vector2i.UP, Vector2i(3, 3)), "盤の中へは動く")
	assert_false(keys.move(Vector2i.UP, Vector2i(3, 3)), "盤の端で止まる（回らない）")
	assert_false(keys.move(Vector2i.LEFT, Vector2i(3, 3)))
	assert_eq(keys.cell, Vector2i(0, 0))
	assert_true(keys.clear())
	assert_false(keys.is_on())


## 盤のマスの枠を、画面ごとに写しで持たない（game/cell_keys.gd を使う）。
func test_board_cell_frames_use_one_part() -> void:
	for path: String in ["res://game/battle_screen/screen_keys.gd", "res://game/deploy_map.gd"]:
		var code := FileAccess.get_file_as_string(path)
		assert_true(code.contains("CellKeys.new()"), "%s が盤のマスの枠に game/cell_keys.gd を使う" % path)
		assert_false(code.contains("var _key_cell"), "%s が枠のマスを自分で持つ（写し）" % path)


## 初期位置の縮図をキーで動かしている間に、Tab でほかのボタンへ移る・マウスを動かすと、縮図を動かすのをやめる。
func test_the_deploy_map_lets_go_on_tab_and_mouse() -> void:
	var episode: RefCounted = null
	for found: RefCounted in Story.all_episodes():
		if found.id == &"ridge_path":
			episode = found
	var context := AppContext.new()
	context.run = context.story.run_now(episode)
	StorySteps.to_sortie(context.run)
	context.scene = Story.SORTIE
	var screen: Node = preload("res://game/sortie_screen.gd").new()
	screen.context = context
	await settle(screen)
	await settle(screen)
	var map: Control = screen.deploy_map()
	screen.keys().select(map)
	screen._unhandled_input(_key(KEY_ENTER))
	assert_true(map.is_keying())
	screen._unhandled_input(_key(KEY_TAB))
	assert_false(map.is_keying(), "Tab でほかのボタンへ移ったら、縮図を動かすのをやめる")
	assert_ne(screen.keys().current(), map)
	screen.keys().select(map)
	screen._unhandled_input(_key(KEY_ENTER))
	screen._input(_move())
	assert_false(map.is_keying(), "マウスを動かしたら、縮図を動かすのをやめる")
	screen.free()


## 選ぶ先が動いたら、小さい音（moved_sound。アプリが ui_move を入れる）。端で止まって動かなければ鳴らさない。やめたときも鳴らさない。
func test_moving_the_choice_plays_the_move_sound() -> void:
	var made := _grid()
	var root: Control = made[0]
	await settle(root)
	var moves := [0]
	var before := KeyNav.moved_sound
	KeyNav.moved_sound = func() -> void: moves[0] += 1
	var keys := KeyNav.new(root)
	keys.input(_key(KEY_DOWN))
	keys.input(_key(KEY_DOWN))
	assert_eq(moves[0], 2, "選ぶ先が動くたびに鳴る")
	keys.input(_key(KEY_UP))
	keys.input(_key(KEY_UP))
	assert_eq(moves[0], 3, "端で止まったら鳴らさない")
	keys.clear()
	assert_eq(moves[0], 3, "選ぶのをやめたときは鳴らさない")
	KeyNav.moved_sound = before
	root.free()


## 山が 0 枚の窓: キーで操作していれば、開いたときに「再構築」を選んでおき、Enter がそのまま効く（Issue #46 の 12/4）。
## 開いてすぐの Enter は受けない（前の操作の連打で、将が傷む選びが決まらないように）。マウスなら何も選ばず、Enter で決まらない。
func test_the_pile_window_starts_on_rebuild_by_keys() -> void:
	var InputKind := preload("res://game/input_kind.gd")
	var was := InputKind.keys
	for by_keys: bool in [false, true]:
		InputKind.keys = by_keys
		var window: Control = load("res://game/pile_choice_window.gd").new()
		window.setup(OverlayStack.new())
		await settle(window)
		var chosen: Array = []
		window.chosen.connect(func(rebuild: bool) -> void: chosen.append(rebuild))
		window.open_for(4)
		await settle(window)
		var keys: KeyNav = window.keys()
		if not by_keys:
			assert_true(keys.current() == null, "マウスなら、何も選ばない")
			window.get_viewport().push_input(_key(KEY_ENTER))
			assert_eq(chosen, [], "マウスなら、何も選ばずの Enter では決まらない")
		else:
			assert_eq(keys.current(), window.rebuild_button(), "キーなら、開いたときに「再構築」を選んでおく")
			window.get_viewport().push_input(_key(KEY_ENTER))
			assert_eq(chosen, [], "開いてすぐの Enter は受けない")
			window._opened_msec -= int(window.PRESS_GUARD * 1000.0) + 1
			window.get_viewport().push_input(_key(KEY_ENTER))
			assert_eq(chosen, [true], "少し待てば、Enter で「再構築」")
		window.free()
	InputKind.keys = was


## 捨てる札の窓: キーで操作していれば、開いたときに最初の札を選んでおき、Enter で選ぶ。そろったら「決定」へ移り、続けて Enter で決まる。
func test_the_discard_window_starts_on_the_first_card_by_keys() -> void:
	var InputKind := preload("res://game/input_kind.gd")
	var was := InputKind.keys
	InputKind.keys = true
	var window: Control = load("res://game/discard_window.gd").new()
	window.setup(OverlayStack.new())
	await settle(window)
	var cards: Array[int] = []
	for i in 4:
		cards.append(Card.all()[i % Card.all().size()])
	var decided: Array = []
	window.decided.connect(func(chosen: Array[int]) -> void: decided.append(chosen))
	window.open_with(cards, 1, 3)
	await settle(window)
	var keys: KeyNav = window.keys()
	assert_true(keys.current() != null, "キーなら、開いたときに札を選んでおく")
	window.get_viewport().push_input(_key(KEY_ENTER))
	assert_eq(window.picked_cards(), [cards[0]] as Array[int], "Enter で最初の札を選ぶ")
	assert_true(keys.current() is Button and (keys.current() as Button).text == Text.t("battle.discard.ok"), "そろったら「決定」へ移る")
	window.get_viewport().push_input(_key(KEY_ENTER))
	assert_eq(decided.size(), 1, "続けて Enter で決まる")
	window.free()
	InputKind.keys = was
