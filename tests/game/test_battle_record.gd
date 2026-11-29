extends "res://tests/base_test.gd"
## 対戦の記録（game/battle_record.gd。リプレイの元）: 始めの写しに記録した行動を当て直すと、元の対局と同じ終わりになること。
## 控えた CPU どうしの 1 局（tests/support/cpu_game.gd）を使う。

const CpuGame := preload("res://tests/support/cpu_game.gd")
const BattleRecord := preload("res://game/battle_record.gd")


## 対戦の、目に見えるところと決着（比べる用）。
static func shape(battle: Battle) -> Array:
	var units := []
	for unit in battle.units:
		units.append([unit.id, unit.side, unit.kind, unit.cell, unit.hp, unit.max_hp(), unit.level, unit.evolution, unit.acted, Statuses.types_of(unit)])
	return [battle.turn, battle.phase, battle.winner, battle.capture_turns, battle.stronghold_holds, battle.relics, battle.board.barrel_cells, units]


## 遊んだ対局を記録して、元の対局と同じ終わりの記録を返す: [記録, 元の終わりの対戦, 元の出来事の数]。
static func _recorded() -> Array:
	var battle := CpuGame.start()
	var record: RefCounted = BattleRecord.of(battle)
	var counts := [0]
	CpuGame.replay(battle, func(result: ActionResult) -> void: counts[0] += result.events.size(), record.add)
	return [record, battle, counts[0]]


func test_replaying_the_record_ends_like_the_game() -> void:
	var recorded := _recorded()
	var record: RefCounted = recorded[0]
	var ended: Battle = recorded[1]
	assert_true(ended.is_over(), "控えた局は決着している")
	assert_eq(record.size(), CpuGame.actions().size())
	var events := [0]
	var replayed: Battle = record.battle_at(record.size(), func(result: ActionResult) -> void: events[0] += result.events.size())
	assert_eq(shape(replayed), shape(ended), "終わりの盤と決着が元の対局と同じ")
	assert_eq(events[0], recorded[2], "出来事の数も同じ")
	# 何度当て直しても同じ（写しの乱数を進めない）。
	assert_eq(shape(record.battle_at(record.size())), shape(ended))


## 記録は、始めた時点の写し。元の対戦がそのあと進んでも変わらない。
func test_the_record_starts_from_a_copy() -> void:
	var recorded := _recorded()
	var record: RefCounted = recorded[0]
	assert_eq(shape(record.battle_at(0)), shape(CpuGame.start()))


## ターンの頭: そこまで当て直すと、そのターンの始め（先手の番、だれも行動していない）。
func test_turn_heads_are_the_starts_of_turns() -> void:
	var record: RefCounted = _recorded()[0]
	var first: int = record.turn_at(0)
	assert_eq(record.head_of(first), 0)
	assert_true(record.last_turn() > first + 2, "数ターン続く局")
	var previous := 0
	for turn in range(first + 1, record.last_turn() + 1):
		var head: int = record.head_of(turn)
		assert_true(head > previous, "ターン %d の頭は前のターンの頭より後" % turn)
		previous = head
		var at_head: Battle = record.battle_at(head)
		assert_eq(at_head.turn, turn)
		assert_eq(at_head.phase, record.battle_at(0).phase, "ターン %d の頭は先手の番" % turn)
		assert_eq(record.turn_at(head - 1), turn - 1, "頭の 1 つ前は前のターン")
	assert_eq(record.head_of(record.last_turn() + 1), -1, "決着より先のターンは無い")


## 手札が入の局も、記録から当て直せる（山の並びは種から、山切れで混ぜるのは対戦の乱数。番の終わりに捨てる札は行動に入っている。docs/hand-cards.md）。
## 長い検査は、決着まで近く進める。PR ごとの検査は、山切れの起きる頃まで（_replay_cards）。
func test_long_a_game_with_cards_replays_the_same() -> void:
	_replay_cards(240)


func test_a_few_turns_with_cards_replay_the_same() -> void:
	_replay_cards(70)


func _replay_cards(actions: int) -> void:
	var setup := MatchSetup.new()
	setup.battle_seed = 5
	setup.set_cpu(Unit.Side.PLAYER1, UnitKind.Army.MILITARY)
	setup.set_cpu(Unit.Side.PLAYER2, UnitKind.Army.FANTASY)
	setup.rules = [OptionalRules.STRONGHOLD, OptionalRules.HAND]
	var battle := setup.create_battle()
	var record: RefCounted = BattleRecord.of(battle)
	var cpu := CpuPlayer.new()
	for i in actions:
		if battle.is_over():
			break
		var action := cpu.next_action(battle)
		assert_true(battle.apply(action).accepted)
		record.add(action)
	assert_true(battle.turn >= 3, "数ターン進む")
	var replayed: Battle = record.battle_at(record.size())
	assert_eq(shape(replayed), shape(battle), "終わりの盤が同じ")
	assert_eq([replayed.hands, replayed.piles, replayed.discards], [battle.hands, battle.piles, battle.discards], "手札・山・捨て札も同じ")
