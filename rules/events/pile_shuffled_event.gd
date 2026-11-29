class_name PileShuffledEvent
extends BattleEvent
## プレイヤーの捨て札が全部、山に戻って混ぜられた（docs/hand-cards.md）。pile_size は戻したあとの山の枚数。

enum Reason {
	REBUILD,  ## 山が 0 枚の番の始めに、再構築を選んだ（続けて将のダメージ）
	RECYCLE,  ## 札の再編
}

var side: Unit.Side
var pile_size: int
var reason: Reason


func _init(shuffler: Unit.Side, cards_in_pile: int, why: Reason) -> void:
	side = shuffler
	pile_size = cards_in_pile
	reason = why
