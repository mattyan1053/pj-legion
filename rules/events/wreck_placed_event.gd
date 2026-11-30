class_name WreckPlacedEvent
extends FieldEffectPlacedEvent
## 倒れた機械の兵（魔物）が、そのマスに残骸を残した（docs/machines.md）。cells は center の 1 マス。
## 残骸に期間は無い。持ち主のフェーズの始めに、隣に持ち主の巻き手がいれば直って立ち、相手の駒が乗っていれば潰れる。

## 直ったときに立つ駒の種類とレベル（倒れた駒のもの）。
var kind: UnitKind.Id
var level: int


func _init(effect: FieldEffect) -> void:
	_fill(effect)
	kind = effect.wreck_kind as UnitKind.Id
	level = effect.wreck_level
