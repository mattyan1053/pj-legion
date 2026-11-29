class_name BraceAction
extends BattleAction
## いまのフェーズのプレイヤーが、手札の札を 1 枚使わずに捨てて、味方 1 体に構えを付ける（docs/hand-cards.md）。
##
## 駒の行動ではない。1 つの番に Hand.BRACE_PER_PHASE 回まで。行動の途中の駒がいる間はできない。target は構えを付ける味方のマス。

var card: Card.Id
var target: Vector2i


func _init(dropped: Card.Id, at: Vector2i) -> void:
	card = dropped
	target = at


func is_valid(battle: Battle) -> bool:
	return Hand.can_brace(battle, card, target)


func execute(battle: Battle) -> Array[BattleEvent]:
	return Hand.brace(battle, card, target)
