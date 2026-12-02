extends "res://game/battle_screen/screen_overlays.gd"
## 対戦の場面のリプレイ（docs/battle-view.md の「リプレイ」）: 決着の画面の「リプレイ」で、いま終えた 1 局を頭から見せる。
## 対戦の記録（battle_record.gd。始めの写しと、受け付けられた行動の列）を、見えない対戦（battle を差し替える）へ 1 つずつ当て直し、
## 出た出来事をふだんの道（_do。再生・ログ・戦績・上の帯）で見せる。CPU は考えない（記録した行動を流すだけ）。途中の台詞と「対戦ルール」は出さない。
## ターンの頭へ飛ぶときは、記録を頭からそこまで見せずに当て直し、盤を作り直す。終わり（か「リザルトへ」）で、終えた対戦とリザルトの画面へ戻す。


## リプレイの帯を出してから、次の行動を見せるまでの間（秒）。番の知らせと盤を、先に見せる。
const REPLAY_OPEN_TIME := 0.6

## 終えた対戦（リプレイのあと戻す）: [battle, stats, battle_log]。リプレイの間だけ持つ。
var _ended := []
## 出していたリザルトの中身（result_summary.gd）。戻すときに、演出を飛ばして出し直す。
var _ended_summary: RefCounted
## 次に見せる行動の番号（頭から数えて、当て直した行動の数）。
var _replay_index := 0
var _replay_paused := false
## 飛ぶ先（行動の数）。行動を見せている途中に押されたら、その行動を見せずに済ませてから飛ぶ。無ければ -1。
var _replay_target := -1
## 行動を見せている途中に「リザルトへ」を押されたか（見せ終えてから戻す。_replay_loop）。
var _replay_leaving := false


## リプレイを見せる道具の帯のボタンを、キーボードで選ぶ道具（最初のキーで作る）。
var _replay_keys: KeyNav


func _unhandled_input(event: InputEvent) -> void:
	if _replaying and not context.overlays.is_open() and event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_SPACE:
		toggle_replay_pause()
		return
	if _replaying and not context.overlays.is_open() and _replay_key(event):
		get_viewport().set_input_as_handled()
		return
	super(event)


func _input(event: InputEvent) -> void:
	if _replay_keys != null and CardKeys.is_pointer_move(event):
		_replay_keys.clear()
	super(event)


## リプレイの間のキー（docs/keyboard.md）: 矢印・Tab で帯のボタン（前・次のターン、止める、速さ、相手の手札、リザルトへ）を選び、Enter で押す。
## 選んでいる間の Esc は、選ぶのをやめる。受けたら真。
func _replay_key(event: InputEvent) -> bool:
	if not (event is InputEventKey and event.pressed):
		return false
	var keys := replay_keys()
	match (event as InputEventKey).physical_keycode:
		KEY_TAB, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT:
			return keys.input(event)
		KEY_ENTER, KEY_KP_ENTER:
			return keys.current() != null and keys.input(event)
		KEY_ESCAPE:
			if keys.current() != null and not event.echo:
				keys.clear()
				return true
	return false


## リプレイを終えたら、帯のボタンの選びをやめる（次のリプレイで、前に選んだボタンが光ったまま出て、Enter で押されないように）。
func _stop_replay_state() -> void:
	if _replay_keys != null and _replaying:
		_replay_keys.clear()
	super()


## リプレイの帯のボタンを選ぶ道具（検査用にも）。
func replay_keys() -> KeyNav:
	if _replay_keys == null:
		_replay_keys = KeyNav.new(_hud.replay_bar())
	return _replay_keys


## 「リプレイ」を押せるか: 記録を取った対戦が決着して、リザルトの画面が出ているとき。
func can_replay() -> bool:
	return _record != null and battle != null and battle.is_over() and not _replaying and not _ui.busy \
		and _hud.result_screen().shown_summary() != null


## リプレイを見せているか。検査用。
func is_replaying() -> bool:
	return _replaying


## リプレイを始める（決着の画面の「リプレイ」）。
func start_replay() -> void:
	if not can_replay():
		return
	_ended = [battle, stats, battle_log]
	_ended_summary = _hud.result_screen().shown_summary()
	_hud.result_screen().hide_result()
	_replaying = true
	_replay_paused = false
	_replay_leaving = false
	_playback.announce_result = false
	_playback.spectating = true  # どちらの陣営の駒も、CPU の番と同じにカメラが追う
	_replay_foe_hand = false
	_hud.show_replay_bar(true)
	_hud.replay_bar().show_foe_hand(battle.hand_on, false)
	# 決着の曲（か、そのあとの静かな曲）を消し、その対戦の曲を頭から鳴らし直す（同じ曲でも頭から）。終盤の曲も、その時が来たら替わる。
	_climax = false
	context.play_scene_music(&"")
	context.play_scene_music(source.music())
	_seek(0)
	_replay_loop()


## リプレイの帯の「止める」「再生」（Space）。止めると、いま見せている行動を見せ終えたところで止まる。
func toggle_replay_pause() -> void:
	if not _replaying:
		return
	_replay_paused = not _replay_paused
	_show_replay_state()


## リプレイの帯の「相手の手札」: 手札の帯に、相手の側の手札を出す（反省に、両方の手札を見られるように）。止めている間は、すぐ描き直す。
## 行動を見せている途中なら、見せ終えて盤を描き直すときに替える（対戦は行動を当て終えているので、いま描き直すと、
## 再生の続きが引いた札を扇に足して、札が二重に見える）。
func set_replay_foe_hand(on: bool) -> void:
	if not _replaying:
		return
	_replay_foe_hand = on
	if not _ui.busy:
		_refresh_hand(true)


## リプレイの帯の「相手の手札」を押す（クリックと同じ道）。出ていれば真。検査とスクリーンショットの道具用。
func press_replay_foe_hand() -> bool:
	return _hud.replay_bar().press_foe_hand()


## リプレイの帯の四角（出ていなければ空）。検査用。
func replay_bar_rect() -> Rect2:
	return _hud.replay_bar_rect() if _hud.replay_bar_shown() else Rect2()


## 手札の帯に出している側（リプレイの間）。検査用。
func replay_hand_side() -> int:
	return _replay_hand_side()


## リプレイの速さ（1・2・4 倍）。
func set_replay_speed(speed: int) -> void:
	_replay_speed = speed
	_update_time_scale()
	_show_replay_state()


## 前のターン（step = -1）・次のターン（step = 1）の頭へ飛ぶ。始めのターンで前へ飛ぶと、始めのターンの頭へ戻る。
## 記録に無いターン（決着より先）へは飛ばない。
func replay_turn(step: int) -> void:
	var target := _turn_target(step)
	if not _replaying or target < 0:
		return
	if _ui.busy:
		_replay_target = target  # いまの行動を見せずに済ませてから飛ぶ（_replay_loop）
		_playback.skipping = true
	else:
		_seek(target)
		_replay_loop()


## step の向きに飛ぶ先（行動の数）。飛べなければ -1。
func _turn_target(step: int) -> int:
	var at := _replay_index if _replay_target < 0 else _replay_target
	var turn: int = _record.turn_at(at)
	if step > 0:
		return _record.head_of(turn + 1)
	if turn > _record.turn_at(0):
		return _record.head_of(turn - 1)
	return 0 if at > 0 else -1


## リプレイをやめて、終えた対戦とリザルトの画面へ戻る（リプレイの帯の「リザルトへ」、終わりまで見せたとき）。
## 行動を見せている途中なら、その行動を見せずに済ませ、再生が終わってから戻す（再生の続きが、作り直した盤やログに触らないように）。
func stop_replay() -> void:
	if not _replaying:
		return
	if _ui.busy:
		_replay_leaving = true
		_playback.skipping = true
		return
	_replay_leaving = false
	_stop_replay_state()
	battle = _ended[0]
	stats = _ended[1]
	battle_log = _ended[2]
	_ended = []
	_ui.busy = false
	_ui.clear_for_new_battle()
	_build_stage()
	_show_opponent()
	_refresh()
	if _ended_summary != null:
		_hud.result_screen().present(_ended_summary)
		_hud.result_screen().skip()
		_play_result_music(_ended_summary.winner == Unit.Side.NEUTRAL, _ended_summary.winner)  # 決着の曲を鳴らし直す
	_ended_summary = null


## システムメニューの「対戦設定へ」。リプレイの間に選んだら、リプレイをやめて、終えた対戦（リザルトの画面）の上に開く
## （リプレイの間は行動できない間なので、そのままだと、やめるまで開かない）。
func _open_setup_when_ready() -> void:
	if _replaying:
		stop_replay()
		while _replaying:
			await frame_passed
	super()


## 頭から count 個の行動を当て直した対戦に差し替え、盤・上の帯・ログ・戦績を作り直す（見せずに）。
func _seek(count: int) -> void:
	_replay_serial += 1
	_replay_target = -1
	_playback.skipping = false
	var names: Array[String] = []
	for side: Unit.Side in [Unit.Side.PLAYER1, Unit.Side.PLAYER2]:
		names.append(_side_name(side))
	var fresh: Battle = _record.battle_at(0)
	var new_stats := BattleStats.new(fresh)
	var new_log := BattleLog.new(fresh, names)
	_phase_focus.clear()
	var climax := apply_prefix(fresh, _record.actions, count, _climax_kings, func(result: ActionResult, i: int) -> void:
		if not result.accepted:
			push_error("リプレイ: 記録した行動が、当て直すと断られた（%d 個目）" % i)
		new_stats.feed_all(result.events)
		new_log.feed_all(result.events)
		_phase_focus.feed(fresh, result.events))
	battle = fresh
	stats = new_stats
	battle_log = new_log
	_replay_index = count
	_ui.clear_for_new_battle()
	_build_stage()
	_refresh()
	_rig.focus_on(_camera_point(battle.phase))
	_sync_replay_climax(climax)
	_hud.show_phase_banner(Text.t("battle.banner.phase", {"turn": battle.turn, "side": _side_name(battle.phase)}), TEAM_COLORS[battle.phase], battle.phase)
	_update_time_scale()
	_show_replay_state()


## 記録した行動を 1 つずつ見せる。止めている間と、時間を止める画面（メニュー・ログ）を開いている間は待つ。
## 飛んだら（_seek）、古い続きは止まり、新しい続きが走る。終わりまで見せたら、少し置いてリザルトへ戻す。
func _replay_loop() -> void:
	var serial := _replay_serial
	await _playback.after(REPLAY_OPEN_TIME)
	while _replaying and serial == _replay_serial and is_inside_tree():
		if _replay_paused or context.overlays.pauses():
			await get_tree().process_frame
			continue
		if _replay_index >= _record.size():
			await _playback.after(CPU_PAUSE)
			if serial != _replay_serial or not _replaying:
				return
			if _replay_paused:
				continue  # 終わりの間に止めたら、再生を押すまで待ってから戻す
			stop_replay()
			return
		var action: BattleAction = _record.actions[_replay_index]
		var unit: Unit = battle.unit_by_id(action.get(&"unit_id")) if &"unit_id" in action else null
		var idle := action is WaitAction and unit != null and not unit.has_moved
		if unit != null and not unit.has_moved and not idle and not action is EvolveAction:
			_rig.focus_on(_view(unit.id).position)
			await _playback.after(CPU_FOCUS_TIME)
			if serial != _replay_serial:
				return
		_replay_index += 1
		_show_replay_state()
		if not await _do(action):
			push_error("リプレイ: 記録した行動が、当て直すと断られた（%d 個目）" % (_replay_index - 1))
		if serial != _replay_serial or not _replaying:
			return
		if _replay_leaving:
			stop_replay()  # 見せている途中に「リザルトへ」を押された
			return
		if _replay_target >= 0:
			_seek(_replay_target)  # 見せている途中に飛ぶと決めた
			serial = _replay_serial
			await _playback.after(REPLAY_OPEN_TIME)
			continue
		if not (action is MoveAction or action is EndPhaseAction or idle or battle.is_over()):
			await _playback.after(CPU_PAUSE)


## battle（始めの写し）へ、actions の頭から count 個を当て直す。1 つ当てるごとに on_result(結果, 何個目か) を呼ぶ。
## 返すのは、当て直す間に（始めの盤を含めて）終盤の条件（SoundCatalog.climax_reached）を 1 度でも越えたか。
## 対戦の間の曲は、終盤を越えたら戻さない（screen_refresh.gd の _update_climax）ので、飛んだ先の盤だけでなく、そこまでの道で決める
## （将が半分を切ったあと治って半分より上に戻っても、終盤の曲のまま）。
static func apply_prefix(battle: Battle, actions: Array[BattleAction], count: int, kings: Array[int], on_result := Callable()) -> bool:
	var climax := SoundCatalog.climax_reached(battle, kings)
	for i in count:
		var result: ActionResult = battle.apply(actions[i])
		if on_result.is_valid():
			on_result.call(result, i)
		climax = climax or SoundCatalog.climax_reached(battle, kings)
	return climax


## ターンの頭へ飛んだあと、曲を飛んだ先に合わせる（そこまでに終盤を越えていれば終盤の曲、越える前へ戻れば対戦の曲）。
func _sync_replay_climax(reached: bool) -> void:
	if reached == _climax:
		return
	_climax = reached
	context.play_scene_music(source.climax_music() if reached else source.music())


func _show_replay_state() -> void:
	if not _replaying:
		return
	_hud.replay_bar().show_state(_replay_paused, _replay_speed, _turn_target(-1) >= 0, _turn_target(1) >= 0)


## リプレイで、次に見せる行動の番号（当て直した行動の数）と、記録の行動の数。検査用。
func replay_position() -> Array[int]:
	return [_replay_index, _record.size() if _record != null else 0]


## いまの対戦の記録（battle_record.gd。取っていなければ null）。検査用。
func battle_record() -> RefCounted:
	return _record


## リプレイの帯: [出ているか, 止める・再生の文字, 前のターンへ飛べるか, 次のターンへ飛べるか, 選んでいる速さ, ターン終了のボタンが出ているか]。検査用。
func replay_controls() -> Array:
	var bar := _hud.replay_bar()
	var turns := bar.turn_buttons()
	return [_hud.replay_bar_shown(), bar.pause_text(), turns[0], turns[1], bar.chosen_speed(), _hud.end_turn_shown()]


## 記録を、始めの対戦 start と行動の列 actions に差し替える（スクリーンショットの道具用。決着のあとに「リプレイ」の元を渡す）。
func use_record(start: Battle, actions: Array[BattleAction]) -> void:
	_record = BattleRecord.of(start)
	for action in actions:
		_record.add(action)


## 再生が、どちらの陣営の駒もカメラで追うか（リプレイの間だけ真）。検査用。
func playback_spectating() -> bool:
	return _playback.spectating


## リプレイで、行動を見せている途中か。検査用。
func replay_showing_action() -> bool:
	return _replaying and _ui.busy
