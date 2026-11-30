class_name HandDamagedEvent
extends UnitDamagedEvent
## 駒が、手札の決まり（docs/hand-cards.md）でダメージを受けた。side は手札の持ち主の陣営、reason はわけ。
## 与えた駒はいない（経験値と、ダメージでの必殺技のゲージは動かない。倒れた兵のぶんのゲージは、ほかの原因と同じにたまる）。

enum Reason {
	REBUILD,  ## 山を再構築した（軽い。将が受ける）。直前に PileShuffledEvent
	NO_DRAW,  ## 山が 0 枚のまま引いた（重い。散る。何も引けない）
	CARD,  ## 札の効果（砲撃・弔い・一斉砲撃・星落とし）
}

var side: Unit.Side
var reason: Reason


func _init(owner: Unit.Side, why: Reason, hit: Hit) -> void:
	side = owner
	reason = why
	_fill(hit)
