extends "res://tests/base_test.gd"
## 札の顔と、札を使ったときの演出（docs/hand-cards.md の「画面」）: どの札の名前も、どの大きさの札にも収まる。札の顔が飛び、終わると消える（画面に札が残らない）。必殺の札も。
## 飛ぶ間に行き先が動いても（カメラが寄る）、最後は行き先に着く。

const UiTheme := preload("res://game/ui_theme.gd")
const BattleHud := preload("res://game/battle_hud.gd")
const CardFace := preload("res://game/card_face.gd")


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
