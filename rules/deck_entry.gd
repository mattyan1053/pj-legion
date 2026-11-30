class_name DeckEntry
extends RefCounted
## 編成（Deck）の中の駒 1 体。種類と、持たせた装備。

var kind: UnitKind.Id
## 持たせた装備。同じものを重ねて持てる。持たせた順に並ぶ。
var equipment: Array[Equipment.Id] = []
## 占めるマスの大きさ（1・2・3。大きい魔物。docs/big-monsters.md）。ストーリーの話の決め打ちの敵だけが 1 でない。
var size := 1
## 変身（docs/shifters.md）: 変わる先の種類（UnitKind.Id。変わらなければ -1）と、変わったあとの大きさ。ストーリーの話の決め打ちの敵だけが持つ。
var shift_kind := -1
var shift_size := 1


func _init(entry_kind: UnitKind.Id) -> void:
	kind = entry_kind


## 装備を 1 個持たせる。持てなければ（数の上限、重ねて持てる数、役割の限り。Equipment.can_add）何もせず false。
func equip(item: Equipment.Id) -> bool:
	if not Equipment.can_add(kind, equipment, item):
		return false
	equipment.append(item)
	return true


## 装備を 1 個外す。持っていなければ何もせず false。
func unequip(item: Equipment.Id) -> bool:
	var index := equipment.rfind(item)
	if index == -1:
		return false
	equipment.remove_at(index)
	return true


## その装備を何個持っているか。
func count(item: Equipment.Id) -> int:
	return equipment.count(item)


## この駒のぶんのコスト（駒のコスト + 装備のコスト）。
func cost() -> int:
	return UnitKind.cost(kind) + Equipment.total_cost(equipment)
