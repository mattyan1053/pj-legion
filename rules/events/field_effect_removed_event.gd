class_name FieldEffectRemovedEvent
extends BattleEvent
## 盤の上の効果が消えた。cells は効果のあったマス。

enum Reason {
	EXPIRED,  ## 残りのターン数が 0 になった（煙幕・聖域）
	DESTROYED,  ## 耐久力が 0 になった（盾）
	UNTIED,  ## 持ち主のフェーズの始めに、ほかの陣営の駒が乗っていて、ほどけた（結び目）
	DISPELLED,  ## 札（撤去）で消された
	REFORMED,  ## 残りのターン数が 0 になり、そこに駒が立ち直った（結び目。続けて UnitSpawnedEvent）
	CRUSHED,  ## 持ち主のフェーズの始めに、ほかの陣営の駒が乗っていて、潰れた（残骸）
	REPAIRED,  ## 持ち主のフェーズの始めに、隣の巻き手が直し、そこに駒が立った（残骸。続けて UnitSpawnedEvent・HealerHealedEvent・巻き手の UnitActedEvent）
}

var effect_id: int
var type: FieldEffect.Type
var cells: Array[Vector2i]
var reason: Reason


func _init(effect: FieldEffect, why: Reason) -> void:
	effect_id = effect.id
	type = effect.type
	cells = effect.cells.duplicate()
	reason = why
