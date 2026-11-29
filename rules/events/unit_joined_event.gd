class_name UnitJoinedEvent
extends UnitSpawnedEvent
## 増援の兵が盤に加わった（Reinforcement。docs/reinforcements.md）。湧いた兵（親）と同じ値に、どの組か・書いたマスを足す。
## 親として読む所（戦績、予測、CPU、再生の盤）は、湧いた兵と同じに扱う。

## 戦いの定義の組の番号（Battle.reinforcements の添字）。
var group: int
## 話が置こうとしたマス（塞がっていて、近い空きマスへずれたなら cell と違う）。
var wanted_cell: Vector2i
var level: int


func _init(joined: Unit, group_index: int, wanted: Vector2i) -> void:
	super(joined)
	group = group_index
	wanted_cell = wanted
	level = joined.level
