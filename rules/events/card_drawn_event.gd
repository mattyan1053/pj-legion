class_name CardDrawnEvent
extends BattleEvent
## プレイヤーが札を 1 枚、手札に入れた（docs/hand-cards.md）。番の始めに引いた、札で引いた・引かされた、捨て札から戻した（from_discard）。
## hand_size は入れたあとの手札の枚数、pile_left は山の残り。

var side: Unit.Side
var card: Card.Id
var hand_size: int
var pile_left: int
var from_discard: bool


func _init(drawer: Unit.Side, drawn: Card.Id, cards_in_hand: int, cards_in_pile: int, salvaged := false) -> void:
	side = drawer
	card = drawn
	hand_size = cards_in_hand
	pile_left = cards_in_pile
	from_discard = salvaged
