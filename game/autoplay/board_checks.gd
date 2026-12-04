extends "res://game/autoplay/action_checks.gd"
## 自動の対戦の場面: 盤の上のこと（ポータルと泉、占拠と拠点、増援、樽の引き分け、盤の上の効果、倒れると何か起きる魔物、変身、機械の兵の残骸）。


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
