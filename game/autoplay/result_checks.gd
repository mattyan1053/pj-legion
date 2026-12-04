extends "res://game/autoplay/autoplay_base.gd"
## 自動の対戦の場面: 決着のあと（リザルトの画面と、リプレイ）。


## リザルトの画面。出そろう前は行き先を選べず、クリックは演出を飛ばすだけ。飛ばすと全部が出て、少しして行き先を選べる。
## 詳しい戦績は畳んであり、ボタンで開け閉めできる。
func _queue_result_scene() -> void:
	var screen: Node = _scene.result_screen()
	_expect(not screen.is_revealed() and screen.enabled_buttons().is_empty(), "出そろう前に、行き先を選べる")
	_expect(_scene.result_title() != "", "リザルトの見出しが出ていない")
	# 決着のあとは、後ろの盤の駒にマウスを乗せても、左下の枠（駒の情報）を出さない（リザルトのボタンに重なる）。
	var survivor: Unit = null
	for unit: Unit in _scene.battle.units:
		survivor = unit
	_scene.hover(survivor.cell)
	_expect(_scene.info_title() == "", "決着のあとに、駒の情報を出している: %s" % _scene.info_title())
	_scene.hover(NO_CELL)
	screen.skip()
	var waited := [0]
	var wait_revealed := func(again: Callable) -> void:
		waited[0] += 1
		if screen.enabled_buttons().is_empty():
			if waited[0] > 600:
				_fail("飛ばしても、リザルトの行き先を選べるようにならない")
				return
			_push_front(again.bind(again))
			return
		_expect(screen.is_revealed(), "行き先を選べるのに、出そろっていない")
		_expect(screen.enabled_buttons().has("マップ選択へ") and not screen.enabled_buttons().has("タイトルへ"), "対戦モードの行き先に「マップ選択へ」が無い（か、「タイトルへ」がある）")
		_expect(screen.stat_lines().size() >= 2 and screen.mvp_text() != "", "戦績か MVP が出ていない")
		_expect(not screen.is_detail_open(), "詳しい戦績が、始めから開いている")
		screen.toggle_detail()
		_expect(screen.is_detail_open(), "詳しい戦績が開かない")
		var shown_side: int = screen.table_side()
		_expect(screen.table_names().size() == _scene.stats.records_of(shown_side as Unit.Side).size(), "詳しい戦績の表に、駒の行が並ばない")
		screen.show_table(1 - shown_side)
		_expect(screen.table_side() == 1 - shown_side and not screen.table_names().is_empty(), "詳しい戦績の表を、もう一方の陣営に切り替えられない")
		screen.toggle_detail()
		_expect(screen.enter_destination() == "マップ選択へ", "対戦モードの決着の画面の Enter がマップ選択へでない: %s" % screen.enter_destination())
		# 戦績の行がいちばん多い（5 行）ときも、行き先のボタンが下の帯にかからない。
		var full := ResultSummary.new()
		full.headline = "VICTORY"
		full.reason = "プレイヤー1（青） の勝ち　敵の大将を倒した"
		full.focus_name = "プレイヤー1（青）"
		full.lines = [["マップ", "結晶の岩山"], ["経過ターン", "23 ターン"], ["敵軍撃破", "5 体"], ["中立撃破", "3 体"], ["聖遺物", "英知の聖遺物・勇気の聖遺物"]]
		full.mvp_name = "シールドトルーパー Lv3"
		screen.present(full)
		# 負けた話の台詞（いちばん多い 3 行、いちばん長い文）も、戦績の左に収まる。
		var remark: Array[BattleCues.Line] = []
		for side: int in [0, 1, 0]:
			remark.append(BattleCues.Line.new(side, "ドーソン", "あ".repeat(Episode.LOST_MAX_CHARS), {"kind": UnitKind.Id.SHIELD_TROOPER, "evolved": true}))
		screen.set_remark(remark)
	var waited_full := [0]
	var wait_full := func(again: Callable) -> void:
		var screen_size: Vector2 = screen.get_viewport_rect().size
		waited_full[0] += 1
		if not screen.is_revealed():
			if waited_full[0] > 600:
				_fail("戦績が 5 行の決着の画面が、出そろわない")
				return
			screen.skip()
			_push_front(again.bind(again))
			return
		var rect: Rect2 = screen.actions_rect()
		_expect(rect.end.y <= screen_size.y - BattleHud.BOTTOM_BAR_HEIGHT and rect.position.x >= 0.0 and rect.end.x <= screen_size.x,
			"戦績が 5 行のとき、決着の画面の行き先のボタンが下の帯にかかるか、画面からはみ出す: %s" % rect)
		var said: Rect2 = screen.remark_rect()
		_expect(screen.remark_texts().size() == 3 and said.position.x >= 0.0 and said.end.x <= screen_size.x / 2.0 - 230.0
			and said.end.y <= screen_size.y - BattleHud.BOTTOM_BAR_HEIGHT,
			"負けたときの台詞の板が、画面からはみ出すか、戦績や下の帯にかかる: %s" % said)
		screen.toggle_detail()
		_expect(not screen.remark_rect().has_area(), "詳しい戦績を開いても、負けたときの台詞の板が表に重なって出ている")
		screen.toggle_detail()
		_expect(screen.remark_rect() == said, "詳しい戦績を閉じても、負けたときの台詞の板が戻らない")
	_scripted.append(wait_revealed.bind(wait_revealed))
	_scripted.append(wait_full.bind(wait_full))


## リプレイの手札の帯が、いま当て直した所（記録の頭から replay_position 個）の、帯に出している側の手札と同じか（巻き戻し・送りで、その時点に戻る）。
func _expect_replay_hand(record: RefCounted, at: String) -> void:
	if not _scene.battle.hand_on or _scene.replay_showing_action():
		return
	var side: int = _scene.replay_hand_side()
	var want: Array[String] = []
	for id: int in Hand.of(record.battle_at(_scene.replay_position()[0]), side as Unit.Side).slice(0, BattleHud.HAND_SLOTS):
		want.append(Names.card(id as Card.Id))
	var got: Array[String] = _scene.hand_texts().filter(func(text: String) -> bool: return text != "")
	_expect(got == want, "リプレイの%sで、手札の帯がその時点の手札でない: %s / %s" % [at, got, want])


## リザルトの「リプレイ」: game の 1 局を頭から見せ直す。帯が出て遊ぶボタンが隠れる、止める・速さ・ターンの頭へ飛ぶ、
## 見ている間は行動できない、終わりまで見せるとリザルトへ戻り、盤が決着したときと同じ（ほかの場面の前に回す。リザルトが出ている間だけ押せる）。
func _queue_replay_scene() -> void:
	var ended := []
	_scripted.append(func() -> void:
		var screen: Node = _scene.result_screen()
		_expect(screen.can_replay(), "対戦モードのリザルトに「リプレイ」が無い")
		ended.append_array([_scene.battle, _scene.view_cells(), _scene.view_hps(), _scene.battle_log.entries.size(), screen.enabled_buttons()])
		var record: RefCounted = _scene.battle_record()
		var replayed: Battle = record.battle_at(record.size())
		_expect(replayed.winner == _scene.battle.winner and replayed.turn == _scene.battle.turn, "記録を当て直しても、同じ決着にならない")
		screen.press_replay()
		await _scene.get_tree().process_frame
		var controls: Array = _scene.replay_controls()
		_expect(_scene.is_replaying() and controls[0], "「リプレイ」でリプレイの帯が出ない")
		_expect(not controls[5], "リプレイの間も、ターン終了のボタンが出ている")
		if _scene.battle.hand_on:
			_expect(_scene.hand_rect().has_area(), "リプレイの間に、手札の帯が出ない")
			_expect(not _scene.hand_usable().has(true), "リプレイの間に、手札の札が押せる")
			_expect(not _scene.hand_rect().intersects(_scene.replay_bar_rect()), "リプレイの帯が手札の帯に重なる")
			_expect_replay_hand(record, "始め")
		_expect(_scene.result_title() == "", "リプレイの間も、リザルトが出ている")
		var sound: Node = _scene.context.sound
		_expect(sound.current_track() == _scene.source.music() and sound.pending_track() == &"",
			"リプレイの間に、その対戦の曲が鳴らない（%s）" % sound.current_track())
		_expect(_scene.battle != ended[0] and _scene.battle.turn == record.turn_at(0), "リプレイが頭から始まらない")
		_expect(_scene.battle.units.size() == record.battle_at(0).units.size(), "リプレイの始めの盤の兵の数が違う")
		_expect(not controls[2] and controls[3], "始めのターンで、前のターンへ飛べる（か、次のターンへ飛べない）: %s" % [controls])
		_expect(not _scene.in_progress(), "リプレイの間に、タイトルへ戻る前の確かめが出る")
		_expect(_scene.playback_spectating(), "リプレイの間に、カメラが動く駒と攻撃を追わない")
		_scene.press_end_turn()  # 見ているだけ（行動はできない）
		_expect(_scene.replay_position()[0] <= 1, "リプレイの間に、ターン終了を受け付けた")
		_scene.set_replay_speed(4)
		_expect(_scene.replay_controls()[4] == 4, "速さを 4 倍にできない")
		# 次のターンの頭へ 2 回飛ぶ（行動を見せている途中でも、見せずに済ませてから飛ぶ）。
		for i in 2:
			_scene.replay_turn(1)
			while _scene.replay_position()[0] != record.head_of(record.turn_at(0) + i + 1) or _scene.battle.turn != record.turn_at(0) + i + 1:
				await _scene.get_tree().process_frame
		_expect(_scene.battle_log.entries.size() > 0, "飛んだ先までのログが無い")
		_expect_replay_hand(record, "次のターンへ 2 回飛んだ先")
		_expect(_scene.replay_controls()[2], "ターン 3 から前のターンへ飛べない")
		# 止めるのは、キーボードだけで（Tab で帯の「一時停止」を選んで Enter。docs/keyboard.md）。
		var pause_text: String = _scene.replay_controls()[1]
		for i in 12:
			var chosen: Control = _scene.replay_keys().current()
			if chosen is Button and (chosen as Button).text == pause_text:
				break
			_feed_key(KEY_TAB)
		_feed_key(KEY_ENTER)
		_expect(_scene.replay_controls()[1] == "再生", "止めても（キーで選んで Enter）、ボタンが「再生」にならない")
		var stopped: int = _scene.replay_position()[0]
		for i in 120:
			await _scene.get_tree().process_frame
		_expect(_scene.replay_position()[0] <= stopped + 1, "止めても、次の行動へ進む")
		_scene.replay_turn(-1)
		while _scene.battle.turn != record.turn_at(0) + 1:
			await _scene.get_tree().process_frame
		_expect(_scene.replay_position()[0] == record.head_of(record.turn_at(0) + 1), "前のターンの頭へ飛ばない")
		_expect(_scene.replay_controls()[1] == "再生", "飛んでも、止めたまま")
		_expect_replay_hand(record, "前のターンへ戻った先")
		if _scene.battle.hand_on:
			# 「相手の手札」: 止めたまま、帯が相手の側の手札に替わり、戻すと元の側に戻る。
			var mine: int = _scene.replay_hand_side()
			_expect(_scene.press_replay_foe_hand(), "リプレイの帯に「相手の手札」が無い")
			_expect(_scene.replay_hand_side() == 1 - mine, "「相手の手札」で、手札の帯が相手の側に替わらない")
			_expect_replay_hand(record, "「相手の手札」")
			_scene.press_replay_foe_hand()
			_expect(_scene.replay_hand_side() == mine, "「相手の手札」を戻しても、元の側に戻らない")
		# 終わりの 1 つ前のターンへ飛んで、終わりまで見せる（終わるとリザルトへ戻る。終わるまで、次の手は待つ）。
		_scene.replay_turn(1)
		while _scene.replay_controls()[3]:
			_scene.replay_turn(1)
			await _scene.get_tree().process_frame
		_expect(_scene.battle.turn == record.last_turn(), "いちばん後のターンへ飛べない")
		# 終わりまで見せ、最後の行動を見せ終えた直後（リザルトへ戻る前の間）に止める。止めている間は戻らず、再生で戻る。
		_scene.set_replay_speed(1)
		_scene.toggle_replay_pause()
		while _scene.is_replaying() and (_scene.replay_position()[0] < record.size() or _scene.replay_showing_action()):
			await _scene.get_tree().process_frame
		_expect(_scene.is_replaying(), "終わりの間に止める前に、リザルトへ戻った")
		_scene.toggle_replay_pause()
		for i in 60:
			await _scene.get_tree().process_frame
		_expect(_scene.is_replaying(), "終わりの間に止めても、リザルトへ戻った")
		_scene.toggle_replay_pause())
	_scripted.append(func() -> void:
		_expect(not _scene.is_replaying() and not _scene.replay_controls()[0], "リプレイが終わっても、帯が残っている")
		_expect(_scene.battle == ended[0] and _scene.battle.is_over(), "リプレイのあと、終えた対戦へ戻らない")
		_expect(_scene.view_cells() == ended[1] and _scene.view_hps() == ended[2], "リプレイのあと、盤の兵が決着したときと違う")
		_expect(_scene.battle_log.entries.size() == ended[3], "リプレイのあと、ログが終えた対戦のものでない")
		_expect(_scene.result_title() != "" and _scene.result_screen().can_replay(), "リプレイのあと、リザルトへ戻らない")
		_expect([&"victory", &"defeat"].has(_scene.context.sound.current_track()), "リプレイからリザルトへ戻っても、決着の曲が鳴らない（%s）" % _scene.context.sound.current_track())
		_expect(_scene.replay_controls()[5], "リプレイのあと、ターン終了のボタンが隠れたまま")
		_expect(not _scene.playback_spectating(), "リプレイのあとも、人の駒をカメラが追う")
		# リプレイして、すぐ「リザルトへ」。
		_scene.result_screen().press_replay()
		_expect(_scene.replay_keys().current() == null, "前のリプレイでキーで選んだ帯のボタンが、次のリプレイでも選ばれたまま（Enter で押してしまう）")
		_scene.stop_replay()
		_expect(not _scene.is_replaying() and _scene.battle == ended[0] and _scene.result_title() != "", "「リザルトへ」で、リザルトへ戻らない")
		# リプレイして、行動を見せている途中に「リザルトへ」（見せ終えてから戻る。戻るまで、次の手は待つ）。
		_scene.result_screen().press_replay()
		while not _scene.replay_showing_action():
			await _scene.get_tree().process_frame
		_scene.stop_replay())
	_scripted.append(func() -> void:
		_expect(not _scene.is_replaying() and _scene.battle == ended[0] and _scene.result_title() != "", "行動の途中の「リザルトへ」で、リザルトへ戻らない")
		_expect(_scene.view_cells() == ended[1] and _scene.view_hps() == ended[2], "行動の途中の「リザルトへ」のあと、盤の兵が決着したときと違う")
		_expect(_scene.battle_log.entries.size() == ended[3], "行動の途中の「リザルトへ」のあと、ログに出来事が足された")
		_expect(_scene.result_screen().enabled_buttons() == ended[4], "リプレイのあと、リザルトの行き先が前と違う: %s" % [_scene.result_screen().enabled_buttons()])
		# 連打: 行動を見せている途中に、飛ぶ・速さ・止める・ログ・「リザルトへ」を同じフレームで何度も押す。
		_scene.result_screen().press_replay()
		while not _scene.replay_showing_action():
			await _scene.get_tree().process_frame
		for i in 4:
			_scene.replay_turn(1)
		_scene.replay_turn(-1)
		for speed: int in [2, 4, 1, 4]:
			_scene.set_replay_speed(speed)
		for i in 3:
			_scene.toggle_replay_pause()
		# ログを開いている間は進まない（時間を止める画面）。閉じると続く。
		_scene.open_log()
		_expect(_scene.log_panel().is_open(), "リプレイの間に、ログが開かない")
		for i in 30:
			await _scene.get_tree().process_frame
		var held: Array[int] = _scene.replay_position()
		for i in 60:
			await _scene.get_tree().process_frame
		_expect(_scene.replay_position() == held, "ログを開いている間も、リプレイが進む")
		_scene.log_panel().close()
		_scene.toggle_replay_pause()  # 3 回押して止めていたのを、再生へ
		var at: int = _scene.replay_position()[0]
		while _scene.is_replaying() and _scene.replay_position()[0] == at:
			await _scene.get_tree().process_frame
		_expect(_scene.is_replaying(), "連打のあと、リプレイが止まった")
		for i in 3:
			_scene.stop_replay()
			_scene.replay_turn(1))
	_scripted.append(func() -> void:
		_expect(not _scene.is_replaying() and _scene.battle == ended[0] and _scene.result_title() != "", "連打のあと、リザルトへ戻らない")
		_expect(_scene.view_cells() == ended[1] and _scene.view_hps() == ended[2] and _scene.battle_log.entries.size() == ended[3], "連打のあと、盤の兵かログが決着したときと違う")
		# リプレイの間にシステムメニューの「対戦設定へ」: リプレイをやめて、終えた対戦の上に開く。そこから次の 1 局を始められる。
		_scene.result_screen().press_replay()
		await _scene.get_tree().process_frame
		_scene.on_menu_item(_scene.SYSTEM_MATCH_SETUP)
		var panel: Node = _scene.setup_panel()
		while not panel.visible and _scene.is_replaying():  # 開かないまま終わりまで見せたら、すぐ下で落ちる
			await _scene.get_tree().process_frame
		_expect(panel.visible and not _scene.is_replaying() and _scene.battle == ended[0], "リプレイの間に「対戦設定へ」を選んでも、設定画面が開かない")
		panel.confirm()
		_scene.hide_notice()
		_expect(_scene.battle != ended[0] and not _scene.battle.is_over() and _scene.battle_record().size() == 0, "リプレイのあとの対戦設定から、新しい 1 局が始まらない")
		_expect(not _scene.is_replaying() and _scene.replay_controls()[5], "リプレイのあとの新しい 1 局で、ターン終了のボタンが出ない"))


## 対戦の場面に、キー code を押したことにする（マウスやキーと同じ道）。
func _feed_key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	_scene.feed_input(key)
