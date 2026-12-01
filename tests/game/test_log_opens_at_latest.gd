extends "res://tests/base_test.gd"
## ログ（会話のログ talk_log.gd と、対戦のログ log_panel.gd）は、開いた瞬間にいちばん下（直近の文）を見せる。
## 前の場面・前の会話をさかのぼれる作り（#705）のまま。開き直しても同じ（Issue #46 の 12/1「場面切り替わってログを開いたとき
## 一番遡った状態で出るのは面倒、一番直近の状態で開いてほしい」）。

const TalkLog := preload("res://game/talk_log.gd")
const LogPanel := preload("res://game/log_panel.gd")
const TalkScene := preload("res://game/talk_scene.gd")
const BattleLog := preload("res://game/battle_log.gd")
const OverlayStack := preload("res://game/overlay_stack.gd")
const Maps := preload("res://tests/support/maps.gd")
const Line := TalkScene.Line

## 開いてから、この数のコマのどこでも、いちばん下に居続けること（並べ直しが何コマか遅れても、上へ戻らない）。
const FRAMES := 3


## 会話のログの行: 前の場面の見出しをはさむ、折り返す長さの文。
func _talk_rows(count: int, tag: String) -> Array:
	var rows := []
	for i in count:
		if i % 12 == 0:
			rows.append("%s 場面 %d" % [tag, i / 12])
		rows.append(Line.new(i % 2, "隊長", "%s 行 %d。%s" % [tag, i, "長い台詞で折り返す。".repeat(i % 3)]))
	return rows


func _at_bottom(scroll: ScrollContainer) -> bool:
	var bar := scroll.get_v_scroll_bar()
	return scroll.scroll_vertical >= int(bar.max_value - bar.page) - 1


## 開いてから FRAMES コマ、いちばん下に居続けるか。居なくなったコマの番号（居続ければ -1）。
func _frames_off_bottom(holder: Node, scroll: ScrollContainer) -> int:
	for frame in FRAMES:
		await settle(holder)
		if not _at_bottom(scroll):
			return frame
	return -1


func test_the_talk_log_opens_at_the_latest_line_every_time() -> void:
	var log := TalkLog.new()
	var holder := Node.new()
	await settle(holder)
	holder.add_child(log)
	log.setup(OverlayStack.new())
	# 場面ごとに長くなっていくログ（前の場面をさかのぼれる）を、場面が替わるたびに開く。
	for scene: int in [70]:
		log.open(_talk_rows(scene, "場面替わり %d" % scene))
		assert_eq(await _frames_off_bottom(holder, log._scroll), -1, "%d 行: 開いたら、いちばん下（直近の文）" % scene)
		assert_true(log._scroll.get_v_scroll_bar().max_value > log._scroll.get_v_scroll_bar().page, "%d 行: 送れる長さがある" % scene)
		# さかのぼってから閉じても、開き直すといちばん下。
		log.scroll_to(0)
		await settle(holder)
		await settle(holder)
		log.close()
		log.open(_talk_rows(scene, "場面替わり %d" % scene))
		assert_eq(await _frames_off_bottom(holder, log._scroll), -1, "%d 行: さかのぼって閉じても、開き直すといちばん下" % scene)
		log.close()
	holder.free()


func test_the_battle_log_opens_at_the_latest_line_every_time() -> void:
	var panel := LogPanel.new()
	var holder := Node.new()
	await settle(holder)
	holder.add_child(panel)
	panel.setup([Color.BLUE, Color.RED] as Array[Color], OverlayStack.new())
	var battle := Maps.battle(["......"])
	var book := BattleLog.new(battle)
	book.put_story(_talk_rows(70, "前の会話"))
	for i in 10:
		book.say("隊長", "対戦の途中の台詞 %d。%s" % [i, "折り返す。".repeat(i % 2)], i % 2)
	panel.open(book)
	assert_eq(await _frames_off_bottom(holder, panel._scroll), -1, "開いたら、いちばん下（直近の行）")
	# さかのぼって（古い行を足させて）閉じ、行が増えてから開き直しても、いちばん下。
	panel.scroll_to(0)
	await settle(holder)
	await settle(holder)
	panel.close()
	for i in 5:
		book.say("隊長", "あとの台詞 %d。" % i, 0)
	panel.open(book)
	assert_eq(await _frames_off_bottom(holder, panel._scroll), -1, "さかのぼって閉じても、開き直すといちばん下")
	panel.scroll_to(0)
	await settle(holder)
	panel.close()
	panel.open(book)
	assert_eq(await _frames_off_bottom(holder, panel._scroll), -1, "行が増えていなくても、開き直すといちばん下")
	# 新しい対戦のログ（前の会話が頭にある）を開いても、いちばん下。
	var next := BattleLog.new(battle)
	next.put_story(_talk_rows(80, "次の会話"))
	panel.close()
	panel.open(next)
	assert_eq(await _frames_off_bottom(holder, panel._scroll), -1, "新しいログを開いても、いちばん下")
	panel.close()
	holder.free()



## 会話の場面は、ホイールを上へ回すとログを開く（talk_screen.gd）。開いたホイールの動きの続き（タッチパッドなどで続けて届くホイール）で、
## 開いた途端に遡らない。途切れたあとのホイールでは、ふつうに遡る。
class Opener extends Node:
	var log: Node
	var rows: Array

	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP and not log.is_open():
			get_viewport().set_input_as_handled()
			log.open(rows)


func _wheel_up() -> InputEventMouseButton:
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	wheel.factor = 1.0
	wheel.position = Vector2(640, 360)
	return wheel


func test_the_wheel_that_opened_the_talk_log_does_not_scroll_it_back() -> void:
	var log := TalkLog.new()
	var holder := Opener.new()
	await settle(holder)
	holder.add_child(log)
	log.setup(OverlayStack.new())
	holder.log = log
	holder.rows = _talk_rows(70, "ホイール")
	var viewport := holder.get_viewport()
	viewport.push_input(_wheel_up())  # 開くホイール
	assert_true(log.is_open())
	for i in 8:  # その続き（1 コマに 1 つ）: 飲み込んで、ログの窓へ通さない
		await settle(holder)
		viewport.push_input(_wheel_up())
		assert_true(log._stick, "%d 個目: 開いたホイールの続きを、遡る操作として受けた" % i)
	assert_eq(await _frames_off_bottom(holder, log._scroll), -1, "開いたホイールの続きでは遡らない")
	await holder.get_tree().create_timer(TalkLog.WHEEL_GRACE_MS * 2 / 1000.0).timeout
	viewport.push_input(_wheel_up())
	assert_false(log._stick, "ホイールが途切れたあとのホイールは、遡る操作として受ける")
	log.close()
	holder.free()
