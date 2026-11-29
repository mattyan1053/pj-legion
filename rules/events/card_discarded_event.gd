class_name CardDiscardedEvent
extends BattleEvent
## プレイヤーの手札の札が、使わずに捨て札へ行った（docs/hand-cards.md）。hand_size は捨てたあとの手札の枚数、discard_size は捨て札の枚数。

enum Reason {
	TURN_END,  ## 番を終えるとき、持っていられる枚数を超えていた
	BRACE,  ## 捨てて、味方に構えを付けた（続けて StatusAppliedEvent）
	DISRUPTED,  ## 相手の札（撹乱）で捨てさせられた
	REDRAWN,  ## 札（引き直し）で、引き直すために捨てた
}

var side: Unit.Side
var card: Card.Id
var reason: Reason
var hand_size: int
var discard_size: int


func _init(owner: Unit.Side, dropped: Card.Id, why: Reason, cards_in_hand: int, cards_discarded: int) -> void:
	side = owner
	card = dropped
	reason = why
	hand_size = cards_in_hand
	discard_size = cards_discarded
