class_name PileOutDamagedEvent
extends UnitDamagedEvent
## 将が、山切れ（手札の札を引くとき、山が尽きていた。docs/hand-cards.md）でダメージを受けた。side はその将の陣営。
## 直前に、捨て札を山に戻した PileShuffledEvent が来ることがある（捨て札も無ければ来ない）。

var side: Unit.Side


func _init(out_side: Unit.Side, hit: Hit) -> void:
	side = out_side
	_fill(hit)
