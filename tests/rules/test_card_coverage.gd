extends "res://tests/base_test.gd"
## 手札の札の足し忘れの見張り（docs/hand-cards.md の「札を足すとき」）。
## 札を 1 種足して、選べる兵（Hand._suits）か効果（Hand.play）を書き忘れると、その札は黙って使えないか、使っても何も起きない。
## ここで、全部の札（必殺の札も）に「使える場面」を 1 つずつ置き、その場面で使えて、使うと盤か手札・山のどれかが変わることを見る。
## CPU の札の順（CpuCards.RANK）の足し忘れは、test_hand.gd の test_the_cpu_ranks_every_card_once。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2
const C := Card.Id

const ROWS: Array[String] = [
	"........",
	"........",
	"........",
]


## P1（MILITARY）の番。P1: 将 (0,2)、シールドトルーパー (2,1)。P2（FANTASY）: 将 (7,0)、パラディン (3,1)。手札は入で、P1 の手は card だけ。
func _battle(card: Card.Id) -> Battle:
	var battle := Maps.battle(ROWS)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 2))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(2, 1))
	battle.add_unit(UnitKind.Id.PALADIN, P2, Vector2i(3, 1))
	battle.board.hq_cells = [Vector2i(0, 2), Vector2i(7, 0)]
	battle.armies = [UnitKind.Army.MILITARY, UnitKind.Army.FANTASY]
	battle.hand_on = true
	battle.ult_gauge = [Ults.GAUGE_MAX, 0]
	battle.hands = [[] if Card.is_special(card) else [card], []]
	battle.specials = [[card] if Card.is_special(card) else [], []]
	return battle


## 札 card の使える場面: 盤を整えて、選ぶ相手のマスを返す（相手を選ばない札は Board.NO_CELL）。
## 札を足したら、ここに 1 つ足す（無ければ test_every_card_has_a_scene_where_it_works が落ちる）。
func _scene(card: Card.Id, battle: Battle) -> Vector2i:
	var trooper := battle.unit_at(Vector2i(2, 1))
	var paladin := battle.unit_at(Vector2i(3, 1))
	match card:
		C.SHOVE, C.SNARE, C.BARRAGE, C.STITCH, C.STARFALL:
			return paladin.cell
		C.PULL, C.CHALLENGE:
			paladin.cell = Vector2i(5, 1)
			return paladin.cell
		C.SWAP, C.RETREAT, C.WARD, C.INTERPOSE:
			return trooper.cell
		C.RIFT:
			return paladin.cell
		C.FALL_IN:
			battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(6, 2))
			return trooper.cell
		C.BLAST:
			FieldEffects.place_barricade(battle, P2, Vector2i(5, 1))
			return Vector2i(5, 1)
		C.SANDBAG:
			return Vector2i(2, 0)
		C.RESERVES:
			return Vector2i(0, 1)
		C.RECALL:
			battle.fallen_units[P1].append([UnitKind.Id.SNIPER, 1])
			return Vector2i(0, 1)
		C.RESTOCK:
			battle.piles[P1] = [C.PULL, C.SHOVE]
			return Board.NO_CELL
		C.SUPPLY, C.RESUPPLY:
			battle.discards[P1] = [C.PULL]
			return Board.NO_CELL
		C.DISRUPT, C.BLOCKADE:
			battle.hands[P2] = [C.SNARE]
			return Board.NO_CELL
		C.ORDERS:
			trooper.cell = Vector2i(1, 2)
			trooper.acted = true
			return trooper.cell
		C.SECOND_WAVE:
			trooper.acted = true
			return Board.NO_CELL
		C.SPOTTER:
			return battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 0)).cell
		C.MOURN:
			paladin.slew_sides = 1 << P1
			return paladin.cell
		C.MEDITATE:
			trooper.skill_cooldown = 3
			return trooper.cell
		C.ASSAULT, C.BOMBARD, C.SUPPRESS, C.AEGIS, C.GREAT_STITCH, C.WARCRY, C.SANCTUM:
			return Board.NO_CELL
		C.ERUPTION:
			trooper.skill_cooldown = 3
			return Board.NO_CELL
	return Vector2i(-2, -2)  # 場面が無い


## 札で変わりうるものの写し（使った札そのものが手札から捨て札へ移るのは除く）。
static func _state(battle: Battle, card: Card.Id, played: bool) -> String:
	var hands: Array = [battle.hands[0].duplicate(), battle.hands[1].duplicate()]
	var specials: Array = [battle.specials[0].duplicate(), battle.specials[1].duplicate()]
	var discards: Array = [battle.discards[0].duplicate(), battle.discards[1].duplicate()]
	if played:
		var at: int = discards[P1].rfind(card)
		if at >= 0:
			discards[P1].remove_at(at)
	else:
		hands[P1].erase(card)
		specials[P1].erase(card)
	var units: Array = []
	for unit in battle.units:
		units.append([unit.id, unit.cell, unit.hp, unit.acted, unit.skill_cooldown, unit.statuses.keys()])
	return var_to_str([hands, specials, battle.piles, discards, units, battle.board.field_effects.size()])


func test_every_card_has_a_scene_where_it_works() -> void:
	for card: int in Card.all():
		var name := Card.key(card)
		var battle := _battle(card)
		var target := _scene(card, battle)
		if target == Vector2i(-2, -2):
			assert_true(false, "札 %s の使える場面が無い（_scene に足す）" % name)
			continue
		assert_true(Hand.can_play(battle, card), "札 %s が、使える場面で使えない（Hand._suits・can_play の足し忘れ）" % name)
		var spot := Board.NO_CELL
		if Card.aim(card) == Card.Aim.UNIT_THEN_CELL:
			var spots := Hand.spots(battle, card, target)
			assert_false(spots.is_empty(), "札 %s の動かす先が無い（Hand.spots の足し忘れ）" % name)
			if spots.is_empty():
				continue
			spot = spots[0]
		var before := _state(battle, card, false)
		var result := battle.apply(PlayCardAction.new(card, target, spot))
		assert_true(result.accepted, "札 %s を使えない" % name)
		assert_ne(_state(battle, card, true), before, "札 %s を使っても、何も変わらない（Hand.play の足し忘れ）" % name)
