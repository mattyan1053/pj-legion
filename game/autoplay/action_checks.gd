extends "res://game/autoplay/result_checks.gd"
## 自動の対戦の場面: 駒の行動（スキル、状態、軍略、手札、行動を終えないスキル）。

const Text := preload("res://game/text.gd")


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
