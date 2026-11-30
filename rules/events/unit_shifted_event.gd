class_name UnitShiftedEvent
extends BattleEvent
## 駒が変身した（Shift.start_phase。docs/shifters.md）。from_* は変わる前、kind・cell・size は変わったあと（cell は左上）。
##
## max_hp・hp・power・move_range・attack_range は変わったあとの実効値（HP は満ちている）。

var unit_id: int
var side: Unit.Side
var from_kind: UnitKind.Id
var kind: UnitKind.Id
var from_cell: Vector2i
var cell: Vector2i
var from_size: int
var size: int
var max_hp: int
var hp: int
var power: int
var move_range: int
var attack_range: int


func _init(shifted: Unit, before_kind: UnitKind.Id, before_cell: Vector2i, before_size: int) -> void:
	unit_id = shifted.id
	side = shifted.side
	from_kind = before_kind
	kind = shifted.kind
	from_cell = before_cell
	cell = shifted.cell
	from_size = before_size
	size = shifted.size
	max_hp = shifted.max_hp()
	hp = shifted.hp
	power = shifted.power()
	move_range = shifted.move_range()
	attack_range = shifted.attack_range()
