extends "res://tests/base_test.gd"
## 先読み（予測・脅威範囲・CPU）と増援（docs/reinforcements.md の「加わる前の兵」）。
## 先読みは対戦の複製の上で行動を試すので、複製の上で増援が加わっても、元の対戦は変わらないこと。
## 脅威範囲と CPU の危険の見積もりは、まだ加わっていない兵を数えないこと。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2

const ROWS: Array[String] = [
	"........",
	"........",
	"........",
	"........",
]


## プレイヤー1 の番。プレイヤー2 の増援（狙撃手。骸骨の右隣）が、次のプレイヤー2 の番の始めに加わる。
func _battle() -> Battle:
	var battle := Maps.battle(ROWS)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(3, 1))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(4, 1))
	battle.reinforcements.append(Reinforcement.new(P2, Moment.Kind.TURN, 1).add(UnitKind.Id.SNIPER, Vector2i(5, 1)))
	return battle


func _unit(battle: Battle, kind: UnitKind.Id) -> Unit:
	for unit in battle.units:
		if unit.kind == kind:
			return unit
	return null


func _joins(events: Array[BattleEvent]) -> int:
	return events.filter(func(e: BattleEvent) -> bool: return e is UnitJoinedEvent).size()


## 予測で番を終える手を読むと、複製の上では増援が加わる（起きることの予測として正しい）。元の対戦には加わらない。
func test_forecasting_the_end_of_a_phase_leaves_the_battle_alone() -> void:
	var battle := _battle()
	var count := battle.units.size()
	var forecast := Forecast.of(battle, EndPhaseAction.new())
	assert_true(forecast.accepted)
	assert_eq(_joins(forecast.events), 1, "番を終える手の予測は、加わる兵も見せる")
	assert_eq(forecast.after.units.size(), count + 1)
	assert_eq(battle.units.size(), count, "予測で、元の対戦に兵が加わった")
	assert_true(battle.joined_groups.is_empty(), "予測で、元の対戦の組が加わった扱いになった")
	assert_eq(_joins(battle.apply(EndPhaseAction.new()).events), 1, "予測のあとも、本物の番の終わりで加わる")


## 攻撃の予測（画面の戦闘予測と CPU が手を比べるときの形）は、番を終えないので増援を起こさない。
func test_forecasting_an_attack_does_not_bring_reinforcements() -> void:
	var battle := _battle()
	var paladin := _unit(battle, UnitKind.Id.PALADIN)
	var skeleton := _unit(battle, UnitKind.Id.SKELETON)
	var forecast := Forecast.of(battle, AttackAction.new(paladin.id, skeleton.id))
	assert_true(forecast.accepted)
	assert_eq(_joins(forecast.events), 0)
	assert_eq(forecast.after.units.size(), battle.units.size() - (1 if forecast.defeated_ids().has(skeleton.id) else 0))


## 脅威範囲（相手の次の番の先読み）は、その番の始めに加わる兵を数えない（射程も、塞ぐマスも）。元の対戦も変えない。
func test_threat_does_not_count_or_bring_the_waiting_group() -> void:
	var battle := _battle()
	var count := battle.units.size()
	var skeleton := _unit(battle, UnitKind.Id.SKELETON)
	var threat := Threat.of(battle, skeleton.id)
	assert_true(threat.stops.has(Vector2i(5, 1)), "まだいない狙撃手の降りるマスを、塞がったマスに数えた")
	var without := _battle()
	without.reinforcements.clear()
	assert_eq(Threat.against(battle, P1).cells(), Threat.against(without, P1).cells(), "まだいない狙撃手を数えた")
	assert_eq(battle.units.size(), count)
	assert_true(battle.joined_groups.is_empty())


## CPU の手と危険の見積もりは、まだいない兵を数えず、元の対戦も変えない。
func test_the_cpu_neither_counts_nor_brings_the_waiting_group() -> void:
	var battle := _battle()
	var king := _unit(battle, UnitKind.Id.KING)
	var cpu := CpuPlayer.new()
	var without := _battle()
	without.reinforcements.clear()
	var waiting := cpu.danger(battle, king.id, king.cell)
	assert_eq(waiting, cpu.danger(without, _unit(without, UnitKind.Id.KING).id, king.cell), "まだいない狙撃手の攻撃を、危険に数えた")
	var present := _battle()
	present.add_unit(UnitKind.Id.SNIPER, P2, Vector2i(0, 0))
	assert_true(cpu.danger(present, _unit(present, UnitKind.Id.KING).id, king.cell) > waiting, "盤にいる狙撃手なら数える（確かめの確かめ）")
	# 番を終えるまで手を打たせても、増援は本物の番の終わりで 1 度だけ加わる。
	for i in 20:
		if battle.phase != P1:
			break
		var action := cpu.next_action(battle)
		assert_true(action != null)
		var events := battle.apply(action).events
		if action is EndPhaseAction:
			assert_eq(_joins(events), 1)
		else:
			assert_eq(_joins(events), 0, "番の途中の手で増援が加わった")
			assert_true(battle.joined_groups.is_empty())
	assert_eq(battle.phase, P2)
	assert_eq(battle.joined_groups, [0] as Array[int])
