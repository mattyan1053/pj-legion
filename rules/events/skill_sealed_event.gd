class_name SkillSealedEvent
extends BattleEvent
## 駒のスキルのクールダウンが、札（封印）で増えた（docs/hand-cards.md）。cooldown は増えたあとのクールダウン。

var unit_id: int
var cooldown: int


func _init(sealed_unit_id: int, cooldown_after: int) -> void:
	unit_id = sealed_unit_id
	cooldown = cooldown_after
