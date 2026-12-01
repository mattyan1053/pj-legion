extends "res://game/autoplay/autoplay_base.gd"
## 自動の対戦の場面: 盤の上のこと（ポータルと泉、占拠と拠点、樽の引き分け、リザルト、盤の上の効果、スキル、状態、軍略、行動を終えないスキル）。

const Text := preload("res://game/text.gd")


## ポータルを通る移動（ポータルへ歩く → メニューの「転移」→ 残りで続けて歩く）と、その取り消し、回復の泉の回復。
func _queue_portal_and_spring_scene() -> void:
	var board := _small_board(Vector2i(12, 6))
	board.add_portal_pair(Vector2i(1, 1), Vector2i(8, 1))
	board.add_spring(Vector2i(4, 4))
	var battle := Battle.new(board)
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 5))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(11, 0))
	var walker := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 1))
	var bather := battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, Vector2i(4, 4))
	bather.hp -= 20
	board.add_portal_pair(Vector2i(1, 3), Vector2i(9, 3))
	var blocked_walker := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(9, 3))  # 行き先のポータルをふさぐ
	var far := Vector2i(10, 1)  # 歩けば 10 マス。ポータルを通れば移動力 3 で届く。
	var warped: Script = UnitWarpedEvent
	var moved: Script = UnitMovedEvent

	_scripted.append(func() -> void: _scene.start_with(battle, StageLook.CRYSTAL_FOREST, 1))
	# 人の操作のとおり（マウスで駒を選び、ポータルのマスをクリック）: ポータルに止まり、メニューの「転移」で対のポータルへ移る。
	_scripted.append(func() -> void: _click(walker.cell))
	_scripted.append(func() -> void:
		_expect(not _scene.menu_covers_move(), "動く前のメニューが、届くマスを隠した（小さな盤で、外へ出せるのに）")
		var portal_color: Color = _scene.portal_paint_color(Vector2i(1, 1))
		_expect(_scene.painted_color(Vector2i(1, 1)) == portal_color and _scene.painted_color(Vector2i(8, 1)) == portal_color,
			"動ける範囲の塗りに、ポータルの対（入る・出る）が出ていない")
		_click(Vector2i(1, 1)))
	_scripted.append(func() -> void:
		_expect(walker.cell == Vector2i(1, 1), "ポータルのマスに止まらなかった")
		_expect(_scene.menu_ids().has(BattleTexts.MENU_WARP), "ポータルに止まっても、メニューに「転移」が出ない")
		_expect(_scene.painted_color(Vector2i(8, 1)) == _scene.portal_paint_color(Vector2i(1, 1)), "転移の行き先を塗っていない")
		_scene.played.erase(warped)
		_expect(_scene.press_menu(BattleTexts.MENU_WARP), "「転移」を押せない"))
	_scripted.append(func() -> void:
		_expect(walker.cell == Vector2i(8, 1) and _scene.selected_unit() == walker, "「転移」で対のポータルへ移らなかった")
		_expect(_scene.played.get(warped, 0) == 1, "転移を再生しなかった")
		_expect(not _scene.menu_ids().has(BattleTexts.MENU_WARP), "転移したあとも「転移」が出ている")
		_expect(_scene.painted_color(far) == _scene.COLOR_MOVE, "転移のあと、残りの移動力で届くマスを塗っていない")
		_scene.played.erase(moved)
		_scene.click_cell(far))
	_scripted.append(func() -> void:
		_expect(walker.cell == far, "転移のあと、続けて動けなかった")
		_expect(_scene.played.get(moved, 0) == 1, "続きの移動を再生しなかった")
		var last: String = _scene.battle_log.entries[-1].text
		_expect(last.contains("(0, 1) → (10, 1)") and last.contains("ポータル経由"), "ログが、ポータル経由の移動 1 行になっていない: " + last)
		_scene.cancel())
	_scripted.append(func() -> void:
		_expect(walker.cell == Vector2i(0, 1), "転移を取り消して、動く前のマスへ戻らなかった")
		_expect(_scene.painted_color(far) != _scene.COLOR_MOVE, "動く前の範囲を、転移の先まで広げている")
		# 行き先がふさがっているポータル: 止まれるが、「転移」は出ない。
		_click(blocked_walker.cell))
	_scripted.append(func() -> void: _click(Vector2i(1, 3)))
	_scripted.append(func() -> void:
		_expect(blocked_walker.cell == Vector2i(1, 3), "ふさがっているポータルのマスに止まれなかった")
		_expect(not _scene.menu_ids().has(BattleTexts.MENU_WARP), "行き先がふさがっているのに「転移」が出た")
		_scene.cancel())
	_scripted.append(func() -> void: _scene.cancel())
	_scripted.append(func() -> void: _click(walker.cell))
	_scripted.append(func() -> void: _click(Vector2i(1, 1)))
	_scripted.append(func() -> void: _scene.press_menu(BattleTexts.MENU_WARP))
	_scripted.append(func() -> void: _scene.click_cell(far))
	_scripted.append(func() -> void:
		_scene.played.erase(BattlePlayback.NEUTRAL_PHASE_SHOWN)
		_scene.press_wait())
	_scripted.append(_end_turn)
	_scripted.append(_end_turn)
	_scripted.append(func() -> void:
		_expect(battle.turn == 2 and battle.phase == Unit.Side.PLAYER1, "ターンが進まなかった")
		_expect(_scene.played.get(BattlePlayback.NEUTRAL_PHASE_SHOWN, 0) == 0, "中立の駒のいない番の知らせを出した")
		_expect(bather.hp == bather.max_hp() - 20 + MapObject.SPRING_HEAL, "回復の泉で回復しなかった"))


## 敵の本陣に乗ったままターンを終えて、占拠の数を進める。拠点にも駒を乗せておき、確保の数も進める。
func _queue_capture_scene() -> void:
	var board := _small_board(Vector2i(6, 4))
	board.stronghold_cell = Vector2i(2, 2)
	var battle := Battle.new(board)
	for side: Unit.Side in [Unit.Side.PLAYER1, Unit.Side.PLAYER2]:
		battle.win_conditions[side].append(GameWonEvent.Reason.STRONGHOLD_HELD)
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(5, 3))
	var raider := battle.add_unit(UnitKind.Id.COMMANDO, Unit.Side.PLAYER1, Vector2i(3, 0))
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, board.stronghold_cell)

	_scripted.append(func() -> void: _scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(raider.cell))
	_scripted.append(func() -> void: _scene.click_cell(board.hq_cells[Unit.Side.PLAYER2]))
	_scripted.append(func() -> void: _scene.press_wait())
	_scripted.append(_end_turn)
	_scripted.append(func() -> void: _expect(battle.capture_turns[Unit.Side.PLAYER1] == 1, "占拠の数が進まなかった"))
	_scripted.append(func() -> void: _expect(battle.stronghold_holds[Unit.Side.PLAYER1] == 1, "拠点の確保の数が進まなかった"))
	_scripted.append(func() -> void:
		_expect(_scene.stronghold_flag_color() == Palette.TEAM_BLUE, "拠点の旗が確保した陣営の色にならなかった")
		_expect(_scene.stronghold_mark() == "1 / %d" % Stronghold.HOLDS_TO_WIN, "拠点の竿の上の札が確保の数でない: %s" % _scene.stronghold_mark())
		_expect(_scene.stronghold_flag_rate() > 0.0, "確保が進んでも、旗が竿を上らない"))


## 相手の番の始めに、増援の 2 体が加わる（1 体は、置くマスに自分の兵がいて、近い空きマスへずれる）。
## 同じ場面でやり直した対戦でも、加わったときに「〜の増援」の帯を出す（前の対戦で出した組を持ち越さない）。
func _queue_reinforcement_scene() -> void:
	_queue_reinforcement_battle()
	_queue_reinforcement_battle()


func _queue_reinforcement_battle() -> void:
	var battle := Battle.new(_small_board(Vector2i(6, 4)))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(5, 3))
	var blocker := battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, Vector2i(4, 0))
	battle.reinforcements.append(
		Reinforcement.new(Unit.Side.PLAYER2, Moment.Kind.TURN, 1)
			.add(UnitKind.Id.PALADIN, Vector2i(5, 1))
			.add(UnitKind.Id.SORCERER, blocker.cell)
	)
	_scripted.append(func() -> void:
		_scene.start_with(battle, StageLook.GRASSLAND, 1)
		_expect(_scene.announced_joins().is_empty(), "対戦を始めたのに、前の対戦の増援を知らせ済みにしている: %s" % [_scene.announced_joins()])
		_scene.played[UnitJoinedEvent] = 0)  # 再生した数は場面をまたいで数えるので、対戦ごとに数え直す
	_scripted.append(_end_turn)
	_scripted.append(func() -> void:
		_expect(_scene.announced_joins() == [0], "増援の帯を出さなかった: %s" % [_scene.announced_joins()])
		var joined := battle.units.filter(func(unit: Unit) -> bool: return unit.side == Unit.Side.PLAYER2 and unit.kind != UnitKind.Id.KING)
		_expect(joined.size() == 2, "増援が加わらなかった: %d 体" % joined.size())
		_expect(battle.unit_at(Vector2i(5, 1)) != null and battle.unit_at(blocker.cell) == blocker, "増援の置き場所が違う")
		_expect(battle.unit_at(Vector2i(5, 0)) == null, "増援が本陣に降りた")
		_expect(_scene.played.get(UnitJoinedEvent, 0) == 2, "増援の出来事を再生しなかった"))


## 樽を攻撃して爆発させ、両方の将を巻き込んで引き分けにする。
func _queue_barrel_draw_scene() -> void:
	var board := _small_board(Vector2i(7, 5))
	board.add_barrel(Vector2i(3, 2))
	board.add_barrel(Vector2i(0, 0))  # 射程の外。爆発のあとも残る
	var battle := Battle.new(board)
	var king1 := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(2, 2))
	var king2 := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(4, 2))
	king1.hp = 10
	king2.hp = 10
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(3, 4))
	var guard := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(4, 1))
	# 爆発に 5 体を巻き込む（予測のパネルは、駒ごとに 1 行の詰めた形になり、画面に収まる）。
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, Vector2i(2, 3))
	battle.add_unit(UnitKind.Id.COMMANDO, Unit.Side.PLAYER2, Vector2i(4, 3))

	_scripted.append(func() -> void: _scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(sniper.cell))
	_scripted.append(func() -> void:
		_expect(Queries.barrel_targets(battle, sniper) == ([Vector2i(3, 2)] as Array[Vector2i]), "狙える樽が違う")
		_scene.hover(Vector2i(3, 2))
		_expect_forecast(["樽を撃つ", "2 体を倒せる", "引き分け"], "樽")
		_scene.hover(NO_CELL)
		_scene.click_cell(Vector2i(3, 2)))
	_scripted.append(func() -> void:
		_expect(battle.is_draw(), "引き分けにならなかった")
		_expect(_scene.result_title() == "引き分け", "引き分けの結果が出ていない")
		_expect(guard.hp == guard.max_hp() - MapObject.BLAST_DAMAGE, "爆発に巻き込まれなかった")
		_expect(_scene.barrel_view_cells() == ([Vector2i(0, 0)] as Array[Vector2i]), "爆発した樽が画面に残っている"))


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


## 盤の上の効果。ルールの入口（FieldEffects.place_*）で盾・煙幕・聖域を置いて再生し、
## 盾越しには撃てないこと、盾を壊せること、煙幕が離れたところからの攻撃を防ぐこと、聖域の回復と期間の進みを通す。
func _queue_field_effect_scene() -> void:
	var board := _small_board(Vector2i(7, 5))
	var battle := Battle.new(board)
	var king1 := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 4))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(6, 0))
	king1.hp -= 10
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(1, 2))
	var sorcerer := battle.add_unit(UnitKind.Id.SORCERER, Unit.Side.PLAYER1, Vector2i(2, 0))
	var guard := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(5, 2))
	var hidden := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER2, Vector2i(4, 0))
	var wall := Vector2i(3, 2)
	var blocked: Script = SmokeBlockedEvent
	var healed: Script = SanctuaryHealedEvent

	_scripted.append(func() -> void: _scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void:
		var events := FieldEffects.place_barricade(battle, Unit.Side.PLAYER2, wall)
		events.append_array(FieldEffects.place_smoke(battle, Unit.Side.PLAYER2, Vector2i(4, 1)))
		events.append_array(FieldEffects.place_sanctuary(battle, Unit.Side.PLAYER1, Vector2i(1, 3)))
		_expect(events.size() == 3, "盤の上の効果を置けなかった")
		battle.board.barricade_at(wall).durability = 5  # 1 回の攻撃で壊れるように
		_scene.play_events(events))
	_scripted.append(func() -> void: _scene.click_cell(sniper.cell))
	_scripted.append(func() -> void:
		_expect(not Queries.attack_targets(battle, sniper).has(guard), "盾越しに撃てる")
		# 射程の中の、盾の向こうの相手にマウスを乗せると、下の帯に「盾が遮っている」と出る（赤くならない理由）。
		_scene.hover(guard.cell)
		var hint: String = _scene.bottom_cell_text().replace("\n", "")
		_expect(hint == Text.t("battle.cell.shielded"), "盾の向こうの相手に乗せても、遮っていると出ない: %s" % hint)
		_scene.hover(Vector2i(-1, -1))
		_expect(Queries.barricade_targets(battle, sniper) == ([wall] as Array[Vector2i]), "狙える盾が違う")
		# 盾の上の棒は、いまの残りの耐久（置いたあとに減らした 5）。
		var bar: int = _scene.barricade_bar_durability(battle.board.barricade_at(wall).id)
		_expect(bar == 5, "盾の耐久の棒が、残りの耐久と違う: %d" % bar)
		_scene.click_cell(wall))
	_scripted.append(func() -> void:
		_expect(battle.board.barricade_at(wall) == null, "盾が壊れなかった")
		_scene.click_cell(sorcerer.cell))
	_scripted.append(func() -> void:
		_scene.played.erase(blocked)
		_scene.click_cell(hidden.cell))
	_scripted.append(func() -> void:
		_expect(_scene.played.get(blocked, 0) == 1 and hidden.hp == hidden.max_hp(), "煙幕が攻撃を防がなかった")
		_scene.played.erase(healed))
	_scripted.append(_end_turn)
	_scripted.append(_end_turn)
	_scripted.append(func() -> void:
		_expect(battle.turn == 2 and battle.phase == Unit.Side.PLAYER1, "ターンが進まなかった")
		_expect(_scene.played.get(healed, 0) == 1, "聖域で回復しなかった")
		_expect(king1.hp == king1.max_hp() - 10 + FieldEffects.SANCTUARY_HEAL, "聖域の回復量が違う")
		_expect(battle.board.field_effects.size() == 2, "煙幕と聖域が残っていない"))


## スキルのボタンから、対象を選んで使う（盾を置く、聖域を置く、ファイアボールで敵を焼く）。選ぶのをやめる操作と、クールダウンが明けるまで。
func _queue_skill_scene() -> void:
	var board := _small_board(Vector2i(7, 5))
	var battle := Battle.new(board)
	var king1 := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 4))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(6, 0))
	var trooper := battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, Vector2i(2, 2))
	var priest := battle.add_unit(UnitKind.Id.PRIEST, Unit.Side.PLAYER1, Vector2i(1, 3))
	var sorcerer := battle.add_unit(UnitKind.Id.SORCERER, Unit.Side.PLAYER1, Vector2i(1, 1))
	var burned := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(4, 1))
	var damaged: Script = SkillDamagedEvent
	var wall := Vector2i(3, 2)
	var center := Vector2i(1, 4)
	var used: Script = SkillUsedEvent
	var ready: Script = SkillReadyEvent

	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void:
		_scene.click_cell(king1.cell)
		_expect(not _scene.is_skill_enabled(), "スキルの無い駒で、スキルのボタンが押せる")
		_scene.press_skill()
		_expect(not _scene.is_choosing_skill_target(), "スキルの無い駒で、対象を選び始めた")
		_scene.click_cell(trooper.cell))
	_scripted.append(func() -> void:
		_expect(_scene.is_skill_enabled(), "スキルのボタンが押せない")
		_scene.press_skill()
		_expect(_scene.is_choosing_skill_target(), "スキルの対象を選び始めなかった")
		# 対象でないマスを選ぶと、選ぶのをやめる（駒は動かない）。
		_scene.click_cell(Vector2i(5, 2))
		_expect(not _scene.is_choosing_skill_target() and _scene.selected_unit() == trooper, "対象でないマスで、やめなかった")
		_expect(trooper.cell == Vector2i(2, 2) and not trooper.has_moved, "スキルの対象を選ぶ途中のクリックで、駒が動いた")
		_scene.press_skill()
		_scene.cancel()
		_expect(not _scene.is_choosing_skill_target() and _scene.selected_unit() == trooper, "戻す操作で、やめなかった")
		_scene.press_skill()
		_scene.played.erase(used)
		_scene.click_cell(wall))
	_scripted.append(func() -> void:
		_expect(battle.board.barricade_at(wall) != null, "盾を置けなかった")
		_expect(trooper.acted and trooper.skill_cooldown > 0, "スキルを使っても、行動が終わっていない")
		_expect(_scene.played.get(used, 0) == 1, "スキルを再生しなかった")
		_scene.click_cell(trooper.cell)
		_expect(_scene.menu_ids().is_empty(), "行動済みの駒に、メニューが出ている")
		# 動いたあとでも使える。
		_scene.click_cell(priest.cell))
	_scripted.append(func() -> void: _scene.click_cell(Vector2i(2, 3)))
	_scripted.append(func() -> void:
		_scene.press_skill()
		_expect(_scene.is_choosing_skill_target(), "動いたあとに、スキルの対象を選べない")
		_scene.click_cell(center))
	_scripted.append(func() -> void:
		_expect(battle.board.field_effects.size() == 2, "聖域を置けなかった")
		_expect(priest.acted and priest.cell == Vector2i(2, 3), "聖域を置いても、行動が終わっていない")
		_scene.click_cell(sorcerer.cell))
	_scripted.append(func() -> void:
		_scene.press_skill()
		_expect(_scene.is_choosing_skill_target(), "ファイアボールの対象を選び始めなかった")
		_scene.played.erase(damaged)
		_scene.hover(burned.cell)
		_expect_forecast([Names.skill(Skills.of(sorcerer)), Names.unit(burned), "▼ -"], "ファイアボール")
		_scene.hover(NO_CELL)
		_scene.click_cell(burned.cell))
	_scripted.append(func() -> void:
		_expect(burned.hp == burned.max_hp() - FireballSkill.DAMAGE, "ファイアボールが当たらなかった")
		_expect(_scene.played.get(damaged, 0) == 1, "スキルのダメージを再生しなかった")
		_scene.played.erase(ready))
	_scripted.append(_end_turn)
	_scripted.append(_end_turn)
	_scripted.append(func() -> void:
		# 次の自分の番。クールダウンの間は、メニューのスキルの項目が押せず、残りが出る。
		_scene.click_cell(trooper.cell)
		_expect(trooper.skill_cooldown > 0 and not _scene.is_skill_enabled(), "クールダウンの間に、スキルの項目が押せる")
		_expect(_scene.skill_button_text().contains("あと"), "クールダウンの残りが出ていない")
		_expect(_scene.menu_ids() == ([&"skill", &"wait"] as Array[StringName]), "動く前のメニューの項目が違う: %s" % [_scene.menu_ids()]))
	for i in TacticalBarricadeSkill.COOLDOWN * 2 - 2:
		_scripted.append(_end_turn)
	_scripted.append(func() -> void:
		_expect(trooper.skill_cooldown == 0, "クールダウンが明けなかった")
		_expect(_scene.played.get(ready, 0) >= 1, "クールダウンが明けたことを再生しなかった")
		_scene.click_cell(trooper.cell))
	_scripted.append(func() -> void:
		_expect(_scene.is_skill_enabled(), "クールダウンが明けても、スキルのボタンが押せない"))


## 自分に使うスキルと、駒に付く状態。バリアを張って攻撃を防ぎ、構えて、次の番に伸びた射程からクリティカルを当てる。
func _queue_status_scene() -> void:
	var board := _small_board(Vector2i(9, 3))
	var battle := Battle.new(board)
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 2))
	var king2 := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(8, 0))
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER1, Vector2i(2, 1))
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(1, 0))
	var commando := battle.add_unit(UnitKind.Id.COMMANDO, Unit.Side.PLAYER2, Vector2i(3, 1))
	var applied: Script = StatusAppliedEvent
	var removed: Script = StatusRemovedEvent

	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_scene.press_skill()
		_expect(_scene.is_choosing_skill_target(), "自分に使うスキルの対象を選び始めなかった")
		_scene.played.erase(applied)
		_scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(Statuses.has(paladin, Status.Type.BARRIER) and paladin.acted, "バリアを張れなかった")
		_expect(_scene.played.get(applied, 0) == 1, "状態が付いたことを再生しなかった")
		_scene.click_cell(sniper.cell))
	_scripted.append(func() -> void:
		_scene.press_skill()
		_scene.click_cell(sniper.cell))
	_scripted.append(func() -> void:
		_expect(Statuses.has(sniper, Status.Type.AIM), "構えられなかった")
		_end_turn())
	_scripted.append(func() -> void: _scene.click_cell(commando.cell))
	_scripted.append(func() -> void:
		_scene.played.erase(removed)
		_scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(paladin.hp == paladin.max_hp(), "バリアが攻撃を防がなかった")
		_expect(not Statuses.has(paladin, Status.Type.BARRIER), "バリアが残っている")
		_expect(_scene.played.get(removed, 0) == 1, "状態が外れたことを再生しなかった")
		_end_turn())
	_scripted.append(func() -> void: _scene.click_cell(sniper.cell))
	_scripted.append(func() -> void: _scene.click_cell(king2.cell))
	_scripted.append(func() -> void:
		var doubled := sniper.power() * PrecisionAimSkill.CRITICAL_PERCENT / 100
		_expect(king2.hp == king2.max_hp() - doubled, "伸びた射程からのクリティカルが当たらなかった")
		_expect(not Statuses.has(sniper, Status.Type.AIM), "照準が残っている"))


## 軍略（docs/troop-traits.md）。集中砲火の連邦のスナイパーが 1 発当てると、敵の足元に輪が出て、2 人目のスナイパーの攻撃に集中砲火が乗る。
## ターンを終えると、補給線の相手の番の始めに、衛生兵と隣り合う兵が回復する。
func _queue_traits_scene() -> void:
	var board := _small_board(Vector2i(7, 3))
	var battle := Battle.new(board)
	battle.traits = [Traits.Id.FOCUS, Traits.Id.SUPPLY]
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 1))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(6, 0))
	var first := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 0))
	var second := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 2))
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(3, 1))
	paladin.hp = first.power() + Traits.FOCUS_BONUS + 1
	battle.add_unit(UnitKind.Id.MEDIC, Unit.Side.PLAYER2, Vector2i(6, 2))
	var trooper := battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER2, Vector2i(5, 2))
	trooper.hp -= 10
	var triggered: Script = TraitTriggeredEvent
	var supplied: Script = SupplyHealedEvent

	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void:
		_expect(_scene.trait_mark_count() == 0, "まだ誰も攻撃していないのに、軍略の輪が出ている")
		_expect(_scene.trait_pip_ids() == [trooper.id], "補給線の効いている兵（衛生兵の隣）の足元にだけ、印が出るはず: %s" % [_scene.trait_pip_ids()])
		_expect(_scene.trait_link_count() == 0, "隣り合うことで効く軍略で、兵どうしを線で結んでいる")
		_expect(_scene.trait_spot_cells().is_empty(), "駒を選んでいないのに、動けば軍略が効くマスの印が出ている")
		_scene.click_cell(first.cell))
	_scripted.append(func() -> void: _scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(paladin.hp == Traits.FOCUS_BONUS + 1, "1 発目が当たらなかった")
		_expect(_scene.trait_mark_count() == 1, "攻撃された敵の足元に、集中砲火の輪が出ない")
		_expect(_scene.trait_mark_texts() == ["+%d" % Traits.FOCUS_BONUS], "攻撃された敵の頭の上に、集中砲火の札（増える数）が出ない: %s" % [_scene.trait_mark_texts()])
		_expect(_scene.trait_name(0) == Names.troop_trait(Traits.Id.FOCUS) and _scene.trait_name(1) == Names.troop_trait(Traits.Id.SUPPLY), "上の帯に、軍略の名前が出ない")
		_scene.played.erase(triggered)
		_scene.click_cell(second.cell))
	_scripted.append(func() -> void: _scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(not battle.units.has(paladin), "集中砲火で倒せなかった")
		_expect(_scene.played.get(triggered, 0) == 1, "集中砲火を再生しなかった"))
	_scripted.append(_end_turn)  # 後手（補給線）の番の始めに、衛生兵と隣り合う兵が回復する
	_scripted.append(func() -> void:
		_expect(trooper.hp == trooper.max_hp() - 10 + Traits.SUPPLY_HEAL, "補給線で回復しなかった")
		_expect(_scene.played.get(supplied, 0) == 1, "補給線の回復を再生しなかった")
		_scene.click_cell(trooper.cell))
	_scripted.append(func() -> void:
		# 動かす先を選んでいる間は、動いても補給線が効くマス（衛生兵の隣）に印が出る。
		var spots: Array[Vector2i] = _scene.trait_spot_cells()
		_expect(spots.has(Vector2i(6, 1)), "動けば補給線が効くマスに、印が出ない: %s" % [spots])
		_expect(spots.all(func(cell: Vector2i) -> bool: return Traits.adjacent(cell, Vector2i(6, 2))), "補給線の効かないマスに、印が出ている: %s" % [spots])
		_scene.click_cell(trooper.cell))


## 手札（docs/hand-cards.md）。8 枚を重ねて全部並べ、発破で盾を消し、足止めを選んで敵に使い、押し出しを 2 段（敵 → 動かす先）で使い、
## 補給で捨て札を山に戻し、補充で山切れ（捨て札が山に戻り、将がダメージ）を起こし、持っていられる枚数を超えたまま番を終えて捨てる。帯の大きさは、枚数が変わっても同じ。
func _queue_hand_scene() -> void:
	var board := _small_board(Vector2i(7, 3))
	var battle := Battle.new(board)
	var king := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 2))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(6, 0))
	battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(1, 0))
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER1, Vector2i(3, 1))
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(4, 1))
	battle.hand_on = true
	battle.specials = [[Card.Id.SUPPRESS], []]
	battle.ult_gauge = [Ults.GAUGE_MAX, 0]
	battle.hands = [[Card.Id.BLAST, Card.Id.SNARE, Card.Id.SHOVE, Card.Id.SUPPLY, Card.Id.RESTOCK, Card.Id.WARD, Card.Id.MEDITATE, Card.Id.ORDERS], []]
	FieldEffects.place_barricade(battle, Unit.Side.PLAYER2, Vector2i(5, 2))
	battle.piles = [[], []]
	battle.discards = [[Card.Id.PULL], [Card.Id.SNARE]]
	var played: Script = CardPlayedEvent
	var sealed: Script = StatusAppliedEvent
	var suppressed: Script = SkillSealedEvent
	var pushed: Script = UnitPushedEvent
	var shuffled: Script = PileShuffledEvent
	var hurt: Script = HandDamagedEvent
	var offered: Script = PileChoiceOfferedEvent
	var discarded: Script = CardDiscardedEvent
	var frame := [Rect2()]
	# 再生した数は場面をまたいで数えるので、この場面の始めからの数で見る（前の対戦でも札は捨てる）。
	var before := {}
	var seen := func(kind: Script) -> int: return _scene.played.get(kind, 0) - before.get(kind, 0)

	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void:
		for kind: Script in [played, sealed, suppressed, pushed, shuffled, hurt, offered, discarded]:
			before[kind] = _scene.played.get(kind, 0)
		frame[0] = _scene.hand_rect()
		_expect(frame[0].has_area(), "手札の帯が出ない")
		_expect(_scene.hand_texts().slice(0, 2) == [Names.card(Card.Id.BLAST), Names.card(Card.Id.SNARE)], "手札の帯の札が違う: %s" % [_scene.hand_texts()])
		_expect(_scene.hand_usable().slice(0, 2) == [true, true], "使える札が押せない: %s" % [_scene.hand_usable()])
		_expect(_scene.hand_texts().slice(5, 9) == [Names.card(Card.Id.WARD), Names.card(Card.Id.MEDITATE), Names.card(Card.Id.ORDERS), ""], "8 枚の手札が全部並ばない: %s" % [_scene.hand_texts()])
		_scene.hover_hand(1)
		_expect(_scene.hand_note_text().contains(Names.card_summary(Card.Id.SNARE)), "札に乗せても、効果の文が出ない: %s" % _scene.hand_note_text())
		_scene.hover_hand(-1)
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_expect(_scene.chosen_card() == Card.Id.BLAST and _scene.painted_color(Vector2i(5, 2)) != Color.TRANSPARENT, "発破の相手のマスを塗っていない")
		_scene.click_cell(Vector2i(5, 2)))
	_scripted.append(func() -> void:
		_expect(battle.board.field_effects.is_empty(), "発破で盾が消えない")
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_expect(_scene.chosen_card() == Card.Id.SNARE, "札を押しても、相手を選び始めない")
		_expect(_scene.painted_color(paladin.cell) != Color.TRANSPARENT, "札の相手のマスを塗っていない")
		_scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(Statuses.has(paladin, Status.Type.SNARE), "足止めで絡みが付かなかった")
		_expect(seen.call(played) == 2 and seen.call(sealed) == 1, "札を使ったこと・足止めを再生しなかった")
		_expect(_scene.hand_rect() == frame[0], "手札の帯の大きさが、枚数で変わった")
		_scene.press_card(0))
	_scripted.append(func() -> void: _scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(_scene.chosen_card() == Card.Id.SHOVE and _scene.painted_color(Vector2i(4, 0)) != Color.TRANSPARENT, "押し出しの動かす先を塗っていない")
		_scene.click_cell(Vector2i(4, 0)))
	_scripted.append(func() -> void:
		_expect(paladin.cell == Vector2i(4, 0), "押し出しで動かなかった")
		_expect(_scene.view_cells()[paladin.id] == Vector2i(4, 0), "押し出された兵の見た目が、動いていない")
		_expect(seen.call(pushed) == 1, "押し出しを再生しなかった")
		_expect(_scene.special_texts()[0] == Names.card(Card.Id.SUPPRESS) and _scene.special_usable()[0], "必殺の札が出ないか、押せない: %s" % [_scene.special_texts()])
		_expect(_scene.specials_rect().has_area() and not _scene.specials_rect().intersects(frame[0]), "必殺の札の欄が無いか、手札の帯に重なる")
		_scene.press_special(0))
	_scripted.append(func() -> void:
		_scene.pass_confirm_guard()
		_scene.press_special(0))
	_scripted.append(func() -> void:
		_expect(paladin.skill_cooldown == Card.SUPPRESS_TURNS and seen.call(suppressed) == 1, "制圧射撃（必殺の札）でクールダウンが増えないか、再生しなかった")
		_expect(battle.ult_gauge[Unit.Side.PLAYER1] == Ults.GAUGE_MAX - Card.SPECIAL_COST and not _scene.special_usable()[0], "必殺の札でゲージが減らないか、使った札が残った")
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_scene.pass_confirm_guard()
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_expect(seen.call(shuffled) == 1 and Hand.pile_left(battle, Unit.Side.PLAYER1) == 4 - Card.SUPPLY_DRAW, "補給で、捨て札が山に戻らなかった")
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_scene.pass_confirm_guard()
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_expect(Hand.of(battle, Unit.Side.PLAYER1).size() == 5 + Card.SUPPLY_DRAW, "補充で引いていない: %s" % [Hand.of(battle, Unit.Side.PLAYER1)])
		_expect(_scene.hand_rect() == frame[0], "手札の帯の大きさが、枚数で変わった")
		_expect(_scene.brace_state() == ([true, false] as Array[bool]), "構えのボタンが押せない")
		_scene.press_brace())
	_scripted.append(func() -> void:
		_expect(_scene.is_bracing() and _scene.hand_usable()[0], "構えを押しても、捨てる札を選び始めない")
		_scene.press_card(0))
	_scripted.append(func() -> void:
		_expect(_scene.painted_color(king.cell) != Color.TRANSPARENT, "構える兵のマスを塗っていない")
		_scene.hover(king.cell)
		_expect(_scene.forecast_text().contains(Text.t("battle.hand.brace")), "構える兵に乗せても、構えの予測が出ない: %s" % _scene.forecast_text())
		_scene.click_cell(king.cell))
	_scripted.append(func() -> void:
		_expect(Statuses.has(king, Status.Type.BRACE) and seen.call(discarded) == 1, "構えなかった")
		_expect(_scene.brace_state() == ([false, false] as Array[bool]), "この番にもう構えたのに、構えのボタンが押せる")
		_scene.press_end_turn()
		_scene.pass_confirm_guard()
		_scene.press_end_turn()
		# 窓が開いている間は自動の対戦の手が進まない（重なる画面）ので、同じ手の中で選んで決める。
		var window: Control = _scene.discard_window()
		_expect(window.visible and window.count_text() == "0 / %d" % (Card.SUPPLY_DRAW + 1) and not window.can_decide(), "持っていられる枚数を超えて番を終えるのに、捨てる札を選ぶ窓が出ない")
		_expect(window.keep_text().contains(str(Hand.keep_of(battle, Unit.Side.PLAYER1))), "捨てる札を選ぶ窓に、持っていられる枚数が出ない: %s" % window.keep_text())
		for i in Card.SUPPLY_DRAW + 2:
			window.toggle(i)
		_expect(window.picked_cards().size() == Card.SUPPLY_DRAW + 1, "超えたぶんより多く選べる")
		# 次の番の始めに山が 0 枚で、選ぶ窓が開く。窓が開いている間は自動の対戦の手が進まないので、開いたら、その場で確かめて再構築を選ぶ。
		var choice: Control = _scene.pile_window()
		choice.visibility_changed.connect(func() -> void:
			if not choice.visible:
				return
			_expect(battle.pile_choice == Unit.Side.PLAYER2 and seen.call(offered) == 1, "山が 0 枚の知らせを再生しなかった")
			_expect(choice.texts().size() == 2 and choice.texts()[0] != "" and choice.texts()[1] != "", "選ぶ窓に、何が起きるかの文が無い: %s" % [choice.texts()])
			# 番の始めの知らせの帯を、時間を止めた窓の後ろに、止まったまま残さない（開き終えてから見る）。
			(func() -> void:
				_expect(not _scene.is_banner_shown(), "選ぶ窓の後ろに、番の知らせの帯が止まったまま残っている")
				# 窓を開く所と同じコマでシステムメニューが開いていたら、窓はメニューの上に積まず、メニューが閉じてから開く
				# （上に積むと、選ぶまで閉じない窓が Esc を受けて、メニューが Esc で閉じなくなる）。
				choice.close_window()
				_scene.open_system_menu()
				_scene.call(&"_open_pile_choice")
				var menu: Node = _scene.context.system_menu
				_expect(menu.is_open() and not choice.visible and _scene.context.overlays.top() == menu, "メニューが開いているのに、選ぶ窓がその上に開いた")
				_push_key(get_parent(), KEY_ESCAPE)
				_expect(not menu.is_open(), "選ぶ窓を待たせている間に、メニューが Esc で閉じない")
				_expect(choice.visible and _scene.context.overlays.top() == choice, "メニューを閉じても、選ぶ窓が開かない")
				choice.press_rebuild()).call_deferred(), CONNECT_ONE_SHOT)
		window.press_ok())
	var waited := [0]
	var wait_choice := func(again: Callable) -> void:
		waited[0] += 1
		if battle.pile_choice != -1 or seen.call(hurt) == 0:
			if waited[0] < 300:
				_push_front(again.bind(again))
			else:
				_fail("後手の番の始めに山が 0 枚なのに、選ぶ窓が出ない（か、選んでも進まない）")
			return
	_scripted.append(wait_choice.bind(wait_choice))
	_scripted.append(func() -> void:
		_expect(seen.call(discarded) == Card.SUPPLY_DRAW + 2 and Hand.of(battle, Unit.Side.PLAYER1).size() == Hand.KEEP, "番を終えるときに捨てなかった")
		_expect(battle.pile_choice == -1 and seen.call(hurt) >= 1 and seen.call(shuffled) == 2, "再構築しなかった")
		_expect(Hand.of(battle, Unit.Side.PLAYER2) == [Card.Id.SNARE], "再構築した山から引かなかった"))


## 倒れると何か起きる魔物（docs/monsters.md）。スナイパーが骸骨旗手を倒し（隣の骸骨兵が奮起）、もう 1 体がほつれを倒し（結び目が残る）、
## 3 体目が糸喰いを倒す（弾けて、隣の骸骨兵を巻き込む）。4 体目が歯車兵を倒す（残骸が残る。docs/machines.md）。
func _queue_monster_falls_scene() -> void:
	var board := _small_board(Vector2i(8, 3))
	var battle := Battle.new(board)
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 2))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(7, 0))
	var first := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 0))
	var second := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 1))
	var banner := battle.add_unit(UnitKind.Id.SKELETON_BANNER, Unit.Side.PLAYER2, Vector2i(3, 0))
	var skeleton := battle.add_unit(UnitKind.Id.SKELETON, Unit.Side.PLAYER2, Vector2i(4, 0))
	var fray := battle.add_unit(UnitKind.Id.FRAY, Unit.Side.PLAYER2, Vector2i(3, 1))
	var third := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(1, 2))
	var eater := battle.add_unit(UnitKind.Id.EATER, Unit.Side.PLAYER2, Vector2i(5, 2))
	var caught := battle.add_unit(UnitKind.Id.SKELETON, Unit.Side.PLAYER2, Vector2i(6, 1))
	var fourth := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(1, 1))
	var cog := battle.add_unit(UnitKind.Id.COG, Unit.Side.PLAYER2, Vector2i(3, 2))
	cog.hp = 1
	banner.hp = 1
	fray.hp = 1
	eater.hp = 1
	var rally: Script = RallyEvent
	var knot: Script = KnotPlacedEvent
	var burst: Script = BurstEvent
	var wreck: Script = WreckPlacedEvent

	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(first.cell))
	_scripted.append(func() -> void: _scene.click_cell(banner.cell))
	_scripted.append(func() -> void:
		_expect(not battle.units.has(banner), "旗手を倒せなかった")
		_expect(_scene.played.get(rally, 0) == 1, "奮起を再生しなかった")
		_expect(Statuses.has(skeleton, Status.Type.RESOLVE), "隣の骸骨兵に奮起が付かなかった")
		_scene.click_cell(second.cell))
	_scripted.append(func() -> void: _scene.click_cell(fray.cell))
	_scripted.append(func() -> void:
		_expect(not battle.units.has(fray), "ほつれを倒せなかった")
		_expect(_scene.played.get(knot, 0) == 1, "結び目を再生しなかった")
		_expect(Monsters.knot_at(battle, Vector2i(3, 1)) != null, "結び目が残らなかった")
		_scene.click_cell(third.cell))
	_scripted.append(func() -> void: _scene.click_cell(eater.cell))
	_scripted.append(func() -> void:
		_expect(not battle.units.has(eater), "糸喰いを倒せなかった")
		_expect(_scene.played.get(burst, 0) == 1, "弾けたのを再生しなかった")
		_expect(caught.hp == UnitKind.max_hp(UnitKind.Id.SKELETON) - Monsters.BURST_DAMAGE, "隣の骸骨兵が巻き込まれなかった")
		_scene.click_cell(fourth.cell))
	_scripted.append(func() -> void: _scene.click_cell(cog.cell))
	_scripted.append(func() -> void:
		_expect(not battle.units.has(cog), "歯車兵を倒せなかった")
		_expect(_scene.played.get(wreck, 0) == 1, "残骸を再生しなかった")
		_expect(Monsters.wreck_at(battle, Vector2i(3, 2)) != null, "残骸が残らなかった"))


## 変身（docs/shifters.md）。スナイパーが、竜に変わる夜の民の HP を半分の下まで削り、番を終えると、相手の番の始めに 2x2 の竜へ変わる。
func _queue_shift_scene() -> void:
	var battle := Battle.new(_small_board(Vector2i(8, 4)))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(7, 0))
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 1))
	var chief := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(4, 1))
	Shift.prepare(chief, UnitKind.Id.DRAGON, 2)
	chief.hp = chief.max_hp() / 2 + 1
	var shifted: Script = UnitShiftedEvent
	var distance := [0.0]
	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(sniper.cell))
	_scripted.append(func() -> void: _scene.click_cell(chief.cell))
	_scripted.append(func() -> void:
		_expect(Shift.is_due(chief), "削っても兆しが付かなかった")
		_expect(_scene.shift_signed_ids() == [chief.id], "兆しの印が出ていない: %s" % [_scene.shift_signed_ids()])
		distance[0] = _scene.camera_distance()
		_end_turn()
		# 未行動の駒を残して確かめで終えた: 次の番の始めの再生（変身）の間に、確かめの文を残さない。
		_expect(_scene.end_turn_text() == Text.t("battle.hud.end_turn"), "確かめの文が、次の番の再生に残った: %s" % _scene.end_turn_text())
		_expect(_scene.guide_text() == "", "未行動の数の案内が、次の番の再生に残った: %s" % _scene.guide_text()))
	_scripted.append(func() -> void:
		_expect(_scene.played.get(shifted, 0) == 1, "変身を再生しなかった")
		_expect(chief.kind == UnitKind.Id.DRAGON and chief.size == 2, "竜に変わらなかった")
		_expect(_scene.shift_signed_ids().is_empty(), "変わったあとも兆しの印が残っている")
		_expect(is_equal_approx(_scene.camera_distance(), distance[0]), "変身の演出で寄ったカメラが、元の距離へ戻らない: %.1f → %.1f" % [distance[0], _scene.camera_distance()])
		var said := Text.t("battle.log.shifted", {"unit": Names.kind(UnitKind.Id.PALADIN), "kind": Names.kind(UnitKind.Id.DRAGON)})
		_expect(_scene.battle_log.entries.any(func(entry: RefCounted) -> bool: return said in entry.text), "ログに変身の行が無い（%s）" % said))


## 機械の兵の残骸（docs/machines.md）。スナイパーが巻き手の隣の歯車兵を倒すと、残骸に直る兆しが付き、番を終えると、相手の番の始めに直って立つ。
## 巻き手の隣の歯車砲にだけ、巻かれている歯の輪が出る（隣に巻き手のいない砲には出ない）。
func _queue_repair_scene() -> void:
	var battle := Battle.new(_small_board(Vector2i(8, 4)))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(7, 0))
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER1, Vector2i(0, 1))
	var cog := battle.add_unit(UnitKind.Id.COG, Unit.Side.PLAYER2, Vector2i(4, 1))
	var winder := battle.add_unit(UnitKind.Id.WINDER, Unit.Side.PLAYER2, Vector2i(5, 1))
	var wound_gun := battle.add_unit(UnitKind.Id.GEAR_GUN, Unit.Side.PLAYER2, Vector2i(6, 1))
	battle.add_unit(UnitKind.Id.GEAR_GUN, Unit.Side.PLAYER2, Vector2i(7, 3))  # 隣に巻き手がいない（撃てない）
	cog.hp = 1
	var cell := cog.cell
	var spawned: Script = UnitSpawnedEvent
	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(sniper.cell))
	_scripted.append(func() -> void: _scene.click_cell(cell))
	_scripted.append(func() -> void:
		var wreck := Monsters.wreck_at(battle, cell)
		_expect(wreck != null, "残骸が残らなかった")
		_expect(wreck != null and _scene.wreck_signed_ids() == [wreck.id], "直る兆しが出ていない: %s" % [_scene.wreck_signed_ids()])
		_expect(_scene.wound_marked_ids() == [wound_gun.id], "巻かれた歯車砲にだけ歯の輪が出ていない: %s" % [_scene.wound_marked_ids()])
		_end_turn())
	_scripted.append(func() -> void:
		var risen := battle.unit_at(cell)
		_expect(risen != null and risen.kind == UnitKind.Id.COG, "歯車兵が立たなかった")
		_expect(_scene.played.get(spawned, 0) >= 1, "立ったのを再生しなかった")
		_expect(winder.acted, "直した巻き手が行動済みでない")
		_expect(_scene.wreck_signed_ids().is_empty(), "直ったあとも兆しが残っている"))


## 行動の流れを変えるスキル。シャドウステップで敵と入れ替わってから攻撃し、アドレナリン注射で、行動済みの駒をもう一度動かす。
func _queue_extra_action_scene() -> void:
	var board := _small_board(Vector2i(9, 4))
	var battle := Battle.new(board)
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(8, 0))
	var blade := battle.add_unit(UnitKind.Id.SPELLBLADE, Unit.Side.PLAYER1, Vector2i(2, 1))
	# 衛生兵は、入れ替わったあとのパラディンの支配領域を通らずに、スペルブレードの隣へ行ける位置に置く。
	var medic := battle.add_unit(UnitKind.Id.MEDIC, Unit.Side.PLAYER1, Vector2i(3, 3))
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, Unit.Side.PLAYER2, Vector2i(4, 1))
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, Unit.Side.PLAYER2, Vector2i(5, 1))
	var swapped: Script = UnitsSwappedEvent
	var teleported: Script = UnitTeleportedEvent
	var reactivated: Script = UnitReactivatedEvent

	_scripted.append(func() -> void:
		_scene.set_opponent(false)
		_scene.start_with(battle, StageLook.GRASSLAND, 1))
	_scripted.append(func() -> void: _scene.click_cell(blade.cell))
	_scripted.append(func() -> void:
		_scene.press_skill()
		_expect(_scene.is_choosing_skill_target(), "シャドウステップの対象を選び始めなかった")
		_scene.click_cell(paladin.cell))
	_scripted.append(func() -> void:
		_expect(_scene.played.get(swapped, 0) == 1, "入れ替わりを再生しなかった")
		_expect(blade.cell == Vector2i(4, 1) and paladin.cell == Vector2i(2, 1), "入れ替わらなかった")
		_expect(not blade.acted and _scene.selected_unit() == blade, "跳んだあとに、続けて行動できない")
		_expect(not _scene.is_skill_enabled(), "跳んだあとに、スキルのボタンが押せる")
		# 戻す操作では、跳ぶ前には戻れない。
		_scene.cancel()
		_expect(blade.cell == Vector2i(4, 1) and _scene.selected_unit() == blade, "跳んだあとに、取り消せた")
		_expect(not _scene.menu_ids().has(&"undo"), "跳んだあとのメニューに、取り消しが出ている")
		# メニューの「攻撃」から相手を選ぶ。選ぶ途中は「やめる」だけが出て、相手でないマスではやめる。
		_expect(_scene.press_menu(&"attack") and _scene.is_choosing_target(), "メニューの攻撃で、相手を選び始めなかった")
		_expect(_scene.menu_ids() == ([&"back"] as Array[StringName]), "相手を選ぶ途中のメニューが違う")
		_scene.click_cell(Vector2i(8, 3))
		_expect(not _scene.is_choosing_target() and _scene.selected_unit() == blade and not blade.acted, "相手でないマスで、やめなかった")
		_scene.press_menu(&"attack")
		_scene.click_cell(sniper.cell))
	_scripted.append(func() -> void:
		_expect(sniper.hp < sniper.max_hp() or battle.unit_by_id(sniper.id) == null, "跳んだあとに、攻撃できなかった")
		_expect(blade.acted, "攻撃しても、行動が終わっていない")
		_scene.click_cell(medic.cell))
	_scripted.append(func() -> void: _scene.click_cell(Vector2i(4, 2)))
	_scripted.append(func() -> void:
		_expect(_scene.skill_button_text().contains("あと %d 回" % AdrenalineShotSkill.MAX_USES), "残りの回数が出ていない")
		_scene.press_skill()
		_scene.click_cell(blade.cell))
	_scripted.append(func() -> void:
		_expect(_scene.played.get(reactivated, 0) == 1, "もう一度行動できることを再生しなかった")
		_expect(medic.acted and not blade.acted, "アドレナリン注射で、行動前に戻らなかった")
		_scene.click_cell(blade.cell))
	_scripted.append(func() -> void: _scene.click_cell(Vector2i(4, 0)))
	_scripted.append(func() -> void:
		_expect(blade.cell == Vector2i(4, 0), "もう一度の行動で、動けなかった")
		_scene.press_wait())
	_scripted.append(func() -> void:
		_expect(blade.acted, "もう一度の行動が終わらなかった")
		_end_turn())
	_scripted.append(_end_turn)
	for i in ShadowStepSkill.COOLDOWN * 2 - 2:
		_scripted.append(_end_turn)
	_scripted.append(func() -> void: _scene.click_cell(blade.cell))
	_scripted.append(func() -> void:
		_expect(blade.power() == UnitKind.power(UnitKind.Id.SPELLBLADE), "反動が消えていない")
		_scene.press_skill()
		_scene.click_cell(Vector2i(4, 3)))
	_scripted.append(func() -> void:
		_expect(_scene.played.get(teleported, 0) == 1, "跳んだことを再生しなかった")
		_expect(blade.cell == Vector2i(4, 3), "空いたマスへ跳べなかった"))


## 対戦の場面に、キー code を押したことにする（マウスやキーと同じ道）。
func _feed_key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	_scene.feed_input(key)
