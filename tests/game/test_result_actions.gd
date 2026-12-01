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
