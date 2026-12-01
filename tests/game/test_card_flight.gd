extends "res://tests/base_test.gd"
## 札の顔と、札を使ったときの演出（docs/hand-cards.md の「画面」）: どの札の名前も、どの大きさの札にも収まる。札の顔が飛び、終わると消える（画面に札が残らない）。必殺の札も。
## 飛ぶ間に行き先が動いても（カメラが寄る）、最後は行き先に着く。

const UiTheme := preload("res://game/ui_theme.gd")
const BattleHud := preload("res://game/battle_hud.gd")
const CardFace := preload("res://game/card_face.gd")
const Names := preload("res://game/names.gd")


func _faces(hud: Node) -> Array[Node]:
	return hud.get_children().filter(func(child: Node) -> bool: return child is CardFace)


func test_a_played_card_flies_and_leaves_nothing_behind() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	await settle(hud)
	for card: int in [Card.Id.SHOVE, Card.Id.STARFALL]:
		var goal := [Vector2(100, 100)]
		var seen: Array[Vector2] = []
		var flight: Signal = hud.fly_card(card, Vector2(600, 600), func() -> Vector2:
			goal[0] += Vector2(2, 0)  # 行き先が動く
			return goal[0])
		assert_eq(_faces(hud).size(), 1, "札の顔が出ない: %s" % Card.key(card))
		var face: Control = _faces(hud)[0]
		face.item_rect_changed.connect(func() -> void: seen.append(face.position + face.size / 2.0))
		await flight
		await settle(hud)
		assert_eq(_faces(hud).size(), 0, "飛び終えても札の顔が残る: %s" % Card.key(card))
		assert_true(not seen.is_empty() and seen.back().distance_to(goal[0]) < 8.0, "行き先に着かない: %s %s" % [seen.back() if not seen.is_empty() else null, goal[0]])
	hud.free()


func test_every_card_name_fits_every_card_size() -> void:
	UiTheme.install()
	var CardPileWindow: GDScript = load("res://game/card_pile_window.gd")
	for card_size: Vector2 in [BattleHud.HAND_CARD_SIZE, BattleHud.SPECIAL_CARD_SIZE, BattleHud.FLY_SIZE, CardPileWindow.CARD_SIZE]:
		for card: int in Card.all():
			var face := CardFace.new(card_size)
			face.show_card(card)
			assert_true(face.name_fits(), "札の名前が %s の札に収まらない: %s" % [card_size, Card.key(card)])
			face.free()


## 相手を選ばない札を 1 回押したときの「もう一度押して使用」は、名前の代わりに名前の札に出る。手札の札と必殺の札の大きさで、切れずに収まる。
func test_the_confirm_note_fits_the_hand_and_special_cards() -> void:
	UiTheme.install()
	var Text: GDScript = load("res://game/text.gd")
	for card_size: Vector2 in [BattleHud.HAND_CARD_SIZE, BattleHud.SPECIAL_CARD_SIZE]:
		var face := CardFace.new(card_size)
		face.show_card(Card.Id.RESTOCK, true, false, true, Text.t("battle.hand.confirm"))
		assert_true(face.name_fits(), "「%s」が %s の札に収まらない" % [Text.t("battle.hand.confirm"), card_size])
		face.free()


## 手札の札に乗せると、札の顔は持ち上がるが、押す所（当たり判定）は動かない（動くと、ポインタが外れて、乗せる・外れるを繰り返す）。
func test_hovering_a_hand_card_keeps_its_hitbox_still() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	var cards: Array[Dictionary] = []
	for card: int in [Card.Id.SHOVE, Card.Id.PULL, Card.Id.SNARE]:
		cards.append({"card": card, "usable": true, "off": "", "chosen": false, "confirming": false})
	hud.set_hand(true, cards, 3, 0)
	await settle(hud)
	var before: Rect2 = hud.hand_card_rect(1)
	hud.hover_hand(1)
	await settle(hud)
	assert_eq(hud.hand_card_rect(1), before, "乗せると、押す所が動いた")
	hud.free()


## 札の効果を帯の上で見せる動き（引く・混ぜて戻す・砕ける）は、帯が出ていても（持ち主・相手）、出ていなくても（リプレイ）、終わると何も残さない。
func test_card_moves_on_the_band_leave_nothing_behind() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	var cards: Array[Dictionary] = [{"card": Card.Id.SHOVE, "usable": true, "off": "", "chosen": false, "confirming": false}]
	for shown: bool in [true, false]:
		hud.set_hand(shown, cards, 3, 2, Unit.Side.PLAYER1, 1)
		await settle(hud)
		for side: Unit.Side in [Unit.Side.PLAYER1, Unit.Side.PLAYER2]:
			for move: Callable in [hud.draw_card.bind(side, Card.Id.PULL), hud.recycle_cards.bind(side), hud.shatter_card.bind(side, Card.Id.SNARE)]:
				var done: Signal = move.call()
				assert_true(_faces(hud).size() >= 1, "札が出ない（帯 %s、陣営 %d）" % [shown, side])
				await done
				await settle(hud)
				await settle(hud)
				assert_eq(_faces(hud).size(), 0, "動き終えても札が残る（帯 %s、陣営 %d）" % [shown, side])
				var shards := hud.get_children().filter(func(child: Node) -> bool: return child is Polygon2D)
				assert_eq(shards.size(), 0, "砕けたかけらが残る")
				var screen := Rect2(Vector2.ZERO, hud.screen_size())
				for spot: int in [BattleHud.Spot.PILE, BattleHud.Spot.DISCARD, BattleHud.Spot.HAND]:
					assert_true(screen.has_point(hud.hand_spot(side, spot)), "札の動く先が画面の外: %s" % hud.hand_spot(side, spot))
	hud.free()


## 再生の間、帯の枚数と扇は出来事に合わせて増え減りする: 相手の枚数、持ち主の山・捨て札、扇の札（使った札が抜け、引いた札が入る）。
func test_hand_counts_follow_the_playback() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	var cards: Array[Dictionary] = []
	for card: int in [Card.Id.SHOVE, Card.Id.PULL]:
		cards.append({"card": card, "usable": true, "off": "", "chosen": false, "confirming": false})
	hud.set_hand(true, cards, 3, 4, Unit.Side.PLAYER1, 1)
	await settle(hud)
	assert_eq(hud.band_side(), Unit.Side.PLAYER1)
	hud.hand_counts(Unit.Side.PLAYER2, 3)
	assert_true(hud.hand_side_texts()[1].contains("3"), "相手の枚数が減らない: %s" % [hud.hand_side_texts()])
	hud.hand_counts(Unit.Side.PLAYER1, 5, 1, 0)
	assert_true(hud.hand_side_texts()[0].contains("1") and hud.hand_side_texts()[0].contains("0"), "山・捨て札が変わらない: %s" % [hud.hand_side_texts()])
	hud.fan_take(Card.Id.SHOVE)
	await settle(hud)
	assert_eq(hud.hand_texts().filter(func(text: String) -> bool: return text != ""), [Names.card(Card.Id.PULL)], "使った札が扇に残る")
	hud.fan_put(Card.Id.SNARE)
	await settle(hud)
	assert_eq(hud.hand_texts().filter(func(text: String) -> bool: return text != ""), [Names.card(Card.Id.PULL), Names.card(Card.Id.SNARE)], "引いた札が扇に入らない")
	hud.free()


## 札が飛んでいる間にスキップしても、札の効果の出来事は 1 つずつ、1 度だけ済ませる（数えるのも、再生の盤とログに食わせるのも 1 度）。
func test_skipped_card_effects_settle_once() -> void:
	var Playback: GDScript = load("res://game/battle_playback.gd")
	var ReplayBoard: GDScript = load("res://game/replay_board.gd")
	var board := Board.new(Vector2i(6, 6))
	var battle := Battle.new(board)
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 5))
	var foes: Array[Unit] = []
	for x in 3:
		foes.append(battle.add_unit(UnitKind.Id.SHIELD_TROOPER, Unit.Side.PLAYER2, Vector2i(x + 1, 1)))
	for mixed: bool in [false, true]:
		var playback: Node = Playback.new()
		playback.replay = ReplayBoard.of(battle)
		playback.skipping = true
		var effects: Array[BattleEvent] = []
		for foe in foes:
			effects.append(StatusAppliedEvent.new(foe.id, Status.Type.SNARE, Card.SNARE_TURNS))
		if mixed:
			effects.append(CardDrawnEvent.new(Unit.Side.PLAYER1, Card.Id.SHOVE, 1, 0))
		var use := CardPlayedEvent.new(Unit.Side.PLAYER1, Card.Id.GREAT_STITCH, 0, Board.NO_CELL, Board.NO_CELL, 0)
		await playback._play_card_effects(use, effects)
		assert_eq(playback.played.get(StatusAppliedEvent, 0), foes.size(), "スキップした兵の出来事を二重に数えた（帯の出来事が後に %s）" % mixed)
		assert_eq(playback.played.get(CardDrawnEvent, 0), 1 if mixed else 0)
		playback.free()


func _special_entry(card: int) -> Dictionary:
	return {"card": card, "usable": true, "off": "", "chosen": false, "confirming": false}


## 必殺の札は、見せ場が始まるとき（再生の間）に欄の中で裏返り、欄の後ろへ移る（再生のあとに場面が描き直す並びと同じ）。
func test_a_used_special_flips_when_it_is_played() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	await settle(hud)
	var cards: Array[Dictionary] = [_special_entry(Card.Id.ASSAULT), _special_entry(Card.Id.BOMBARD), _special_entry(Card.Id.RESERVES)]
	hud.set_specials(true, cards, 60, Unit.Side.PLAYER1)
	assert_eq(hud.special_faces_down(), [false, false, false] as Array[bool])
	hud.special_flip(Card.Id.ASSAULT)
	assert_eq(hud.special_faces_down(), [false, false, true] as Array[bool], "使った札が裏にならない（か、後ろへ移らない）")
	hud.special_flip(Card.Id.ASSAULT)  # 2 度目は何もしない
	assert_eq(hud.special_faces_down(), [false, false, true] as Array[bool])
	hud.free()


## ゲージが必殺の札を使える量に届いた瞬間だけ、欄が小さく光り、知らせ（音を鳴らす）が 1 度出る。持ち主が替わったとき・届いたままのときは出ない。
func test_the_special_panel_glows_once_when_the_gauge_reaches_the_cost() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	await settle(hud)
	var told := [0]
	hud.specials_became_ready.connect(func() -> void: told[0] += 1)
	var cards: Array[Dictionary] = [_special_entry(Card.Id.ASSAULT)]
	var cost := Card.SPECIAL_COST * 100 / Ults.GAUGE_MAX
	hud.set_specials(true, cards, cost + 10, Unit.Side.PLAYER1)  # 出したときに届いていても、光らない
	assert_eq(told[0], 0)
	hud.set_specials(true, cards, 0, Unit.Side.PLAYER1)
	hud.set_specials(true, cards, cost - 1, Unit.Side.PLAYER1)
	assert_eq(told[0], 0)
	hud.set_specials(true, cards, cost, Unit.Side.PLAYER1)
	assert_eq(told[0], 1, "届いた瞬間に知らせない")
	assert_true(hud.is_special_ready_cue_shown())
	hud.set_specials(true, cards, cost + 5, Unit.Side.PLAYER1)
	hud.set_specials(true, cards, 0, Unit.Side.PLAYER2)  # 人どうしで、持ち主が替わった
	hud.set_specials(true, cards, cost, Unit.Side.PLAYER1)
	assert_eq(told[0], 1, "届いたまま・持ち主が替わったときに知らせた")
	hud.free()


## 使った必殺の札は、横に縮んで裏になり、縮んだところから広がる（裏返る途中で、いきなり元の幅に戻らない）。
func test_a_flipping_special_opens_from_its_edge() -> void:
	UiTheme.install()
	var hud := BattleHud.new()
	hud.setup([Color.BLUE, Color.RED, Color.GRAY] as Array[Color])
	await settle(hud)
	var cards: Array[Dictionary] = [_special_entry(Card.Id.ASSAULT), _special_entry(Card.Id.BOMBARD)]
	hud.set_specials(true, cards, 60, Unit.Side.PLAYER1)
	hud.special_flip(Card.Id.ASSAULT)
	var face: Control = hud._special_faces[1]
	var widths: Array[float] = []
	# 時間ではなく、裏返りの動きを手で 1 / 100 秒ずつ進めて測る（重い CI ではコマの間が開き、縮み切ったコマを飛ばすため）。
	var tree := Engine.get_main_loop() as SceneTree
	var tweens := tree.get_processed_tweens()
	for tween in tweens:
		tween.pause()
	for i in 40:
		for tween in tweens:
			if tween.is_valid():
				tween.custom_step(0.01)
		widths.append(face.scale.x)
	var narrowest := widths.find(widths.min())
	assert_true(widths.min() < 0.2, "縮まない: %s" % [widths])
	var after := widths.slice(narrowest)
	assert_true(after.size() > 1 and after[1] < 0.9, "裏になったところで、いきなり元の幅に戻った: %s" % [widths])
	assert_true(is_equal_approx(widths.back(), 1.0), "元の幅に戻らない")
	hud.free()
