extends "res://tests/base_test.gd"
## 札を使ったときの演出（docs/hand-cards.md の「画面」）: 札の顔が飛び、終わると消える（画面に札が残らない）。必殺の札も。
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
