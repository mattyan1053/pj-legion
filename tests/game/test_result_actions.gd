extends "res://tests/base_test.gd"
## 決着の画面の行き先のボタン（game/result_screen/result_actions.gd）。Enter で選ぶ 1 つを上の段に大きく、ほかは下の段に 1 列。
## 「新しいマップ」は 1 つにまとめ、押すと下の段がマップの名前に替わる。

const ResultScreen := preload("res://game/result_screen.gd")
const Text := preload("res://game/text.gd")

const BOARDS: Array[Array] = [[&"plain", "中央平原"], [&"labyrinth", "迷宮回廊"], [&"twin", "双子結晶"]]


func _screen() -> Control:
	var screen: Control = ResultScreen.new()
	screen.size = Vector2(1024.0, 768.0)
	await settle(screen)
	return screen


func test_versus_puts_the_enter_destination_alone_on_top() -> void:
	var screen := await _screen()
	screen.set_destinations(BOARDS, true)
	screen.set_replay(true)
	screen.set_leave(Text.t("result.to_map_select"))
	screen.set_continue(false)
	screen.visible = true
	await settle(screen)
	assert_eq(screen.main_text(), Text.t("result.to_map_select"))
	var lower: Array[String] = screen.lower_texts()
	assert_eq(lower.slice(0, 4), [Text.t("result.again"), Text.t("result.new_boards"), Text.t("result.setup"), Text.t("result.replay")] as Array[String])
	assert_false(lower.has(Text.t("result.to_map_select")), "Enter の行き先が、下の段にも出ている")
	assert_true(screen.actions_rect().size.x <= 1024.0, "対戦モードの行き先が 4:3 の幅に収まらない: %s" % screen.actions_rect())
	var width: float = screen.actions_rect().size.x
	screen.show_maps(true)
	await settle(screen)
	assert_true(screen.is_showing_maps())
	assert_eq(screen.lower_texts(), [Text.t("result.boards_back"), "中央平原", "迷宮回廊", "双子結晶"] as Array[String])
	assert_true(screen.actions_rect().size.x <= width, "マップの名前の並びが、行き先の並びより広い")
	screen.show_maps(false)
	assert_false(screen.is_showing_maps())
	screen.free()


func test_story_win_and_loss_pick_next_and_retry() -> void:
	var screen := await _screen()
	screen.set_destinations([] as Array[Array], false, true)
	screen.set_leave(Text.t("result.to_episodes"))
	screen.set_continue(true)
	screen.visible = true
	await settle(screen)
	assert_eq(screen.main_text(), Text.t("result.next"))
	assert_false(screen.lower_texts().has(Text.t("result.new_boards")), "話の決着に「新しいマップ」が出ている")
	assert_false(screen.lower_texts().has(Text.t("result.to_episodes")), "「次へ」があるのに「話の一覧へ」が出ている")
	var top: Rect2 = screen.actions_rect()
	screen.set_continue(false, true)
	await settle(screen)
	assert_eq(screen.main_text(), Text.t("result.again"))
	assert_true(screen.lower_texts().has(Text.t("result.to_episodes")))
	assert_eq(screen.actions_rect().position.y, top.position.y, "行き先が替わると、ボタンの段の高さが動く")
	screen.free()


## 戦績の板（result_screen.gd の _build_stats）: 経過ターン・敵軍撃破・中立撃破・聖遺物を札で並べ、数は戦績の行と同じ。
## 札がいちばん多いとき（4 枚）も少ないときも、板の大きさは変わらず、中身がはみ出さない。
func test_stats_board_shows_tiles_and_keeps_its_size() -> void:
	const ResultSummary := preload("res://game/result_summary.gd")
	const SteadyProbe := preload("res://game/steady_probe.gd")
	const StatTile := preload("res://game/stat_tile.gd")
	var Maps := preload("res://tests/support/maps.gd")
	preload("res://game/ui_theme.gd").install()
	var screen := await _screen()
	screen.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	var battle := Maps.battle(["......"])
	battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 0))
	var full := BattleStats.new(battle)
	full.turns = 128
	full.sides[0].kills = 12
	full.sides[0].neutral_kills = 3
	full.sides[0].relics = [Relics.Id.WISDOM, Relics.Id.COURAGE] as Array[Relics.Id]
	var names: Array[String] = ["青", "赤"]
	var sizes: Array[Vector2] = []
	for stats: BattleStats in [full, BattleStats.new(battle)]:
		var summary: RefCounted = ResultSummary.of(stats, false, Unit.Side.PLAYER1, "", true, Unit.Side.PLAYER1, names, "いちばん長い名前のマップ")
		screen.present(summary)
		screen.skip()
		await settle(screen)
		await settle(screen)
		var tiles: Array[Node] = screen.stat_tiles()
		var expected := 2 + (1 if stats.sides[0].neutral_kills > 0 else 0) + (0 if stats.sides[0].relics.is_empty() else 1)
		assert_eq(tiles.size(), expected, "札の数")
		assert_eq((tiles[0] as StatTile).number_text(), str(stats.turns), "経過ターンの数")
		assert_eq((tiles[1] as StatTile).number_text(), str(stats.sides[0].kills), "敵軍撃破の数")
		for tile: Node in tiles:
			assert_eq((tile as Control).size, StatTile.SIZE, "札の大きさ")
			assert_eq(SteadyProbe.spill_of(tile), "", "札の中身がはみ出す")
		sizes.append(screen.stats_board_size())
	assert_eq(sizes[0], sizes[1], "札の数で、戦績の板の大きさが変わる")
	screen.free()


## キーボードだけで（docs/keyboard.md）: 出そろったあと、Tab で下の段の行き先（「新しいマップ」）まで行き、Enter で押せる。
## 出そろう前は選ばない。何も選んでいない Enter は、前からの決まった行き先。
func test_destinations_by_keys() -> void:
	const ResultSummary := preload("res://game/result_summary.gd")
	var Maps := preload("res://tests/support/maps.gd")
	var screen := await _screen()
	screen.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	screen.set_destinations(BOARDS, true)
	screen.set_leave(Text.t("result.to_map_select"))
	screen.set_continue(false)
	var battle := Maps.battle(["......"])
	battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 0))
	var names: Array[String] = ["青", "赤"]
	screen.present(ResultSummary.of(BattleStats.new(battle), false, Unit.Side.PLAYER1, "", true, Unit.Side.PLAYER1, names, "中央平原"))
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	screen._unhandled_input(tab)
	assert_eq(screen.keys().current(), null, "出そろう前は、ボタンを選ばない")
	screen.skip()
	await (Engine.get_main_loop() as SceneTree).create_timer(ResultScreen.SKIP_GUARD + 0.2, true, false, true).timeout  # 飛ばしたあとの押し間違いの守り
	await settle(screen)
	var found := false
	for i in 20:
		screen._unhandled_input(tab)
		var chosen: Control = screen.keys().current()
		if chosen is Button and (chosen as Button).text == Text.t("result.new_boards"):
			found = true
			break
	assert_true(found, "Tab で「新しいマップ」を選べる")
	var enter := InputEventKey.new()
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	screen._unhandled_input(enter)
	assert_true(screen.is_showing_maps(), "Enter で、選んだ「新しいマップ」を押す")
	screen.free()


## キーで選んだ行き先は、決着の画面を閉じたら忘れる（次の決着の画面で、前に選んだボタンが選ばれたまま出て、
## 何も選んでいないつもりの Enter（決まった行き先: 次へ）が、前に選んだもの（同じマップで再戦など）を押してしまわないように）。
func test_a_key_choice_does_not_outlive_the_result() -> void:
	const ResultSummary := preload("res://game/result_summary.gd")
	var Maps := preload("res://tests/support/maps.gd")
	var screen := await _screen()
	screen.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	screen.set_destinations(BOARDS, true)
	screen.set_leave(Text.t("result.to_map_select"))
	screen.set_continue(false)
	var battle := Maps.battle(["......"])
	battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 0))
	var names: Array[String] = ["青", "赤"]
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	screen.present(ResultSummary.of(BattleStats.new(battle), false, Unit.Side.PLAYER1, "", true, Unit.Side.PLAYER1, names, "中央平原"))
	screen.skip()
	await (Engine.get_main_loop() as SceneTree).create_timer(ResultScreen.SKIP_GUARD + 0.2, true, false, true).timeout
	await settle(screen)
	screen._unhandled_input(tab)
	assert_true(screen.keys().current() != null, "Tab でボタンを選べない")
	screen.hide_result()
	screen.present(ResultSummary.of(BattleStats.new(battle), false, Unit.Side.PLAYER1, "", true, Unit.Side.PLAYER1, names, "中央平原"))
	screen.skip()
	await settle(screen)
	assert_eq(screen.keys().current(), null, "前の決着の画面でキーで選んだボタンが、次の決着の画面でも選ばれたまま")
	screen.free()
