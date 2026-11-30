class_name PileChoiceOfferedEvent
extends BattleEvent
## プレイヤーの番の始めに、山が 0 枚だった（docs/hand-cards.md の「山が尽きたとき」）。
## そのプレイヤーが、再構築するか、引かずにペナルティを受けるかを選ぶまで、ほかの行動は待つ（PileChoiceAction）。
## discard_size は、再構築すると山に戻る札の枚数。

var side: Unit.Side
var discard_size: int


func _init(chooser: Unit.Side, discards: int) -> void:
	side = chooser
	discard_size = discards
