extends "res://tests/base_test.gd"
## 大きい魔物（docs/big-monsters.md）: 2x2・3x3 のマスを占める駒。占めるマス、移動、距離、範囲の当たり、隣り合い、脅威範囲、CPU。

const Maps := preload("res://tests/support/maps.gd")

const P1 := Unit.Side.PLAYER1
const P2 := Unit.Side.PLAYER2

const OPEN: Array[String] = [
	"............",
	"............",
	"............",
	"............",
	"............",
	"............",
	"............",
	"............",
]


func _battle(rows: Array[String] = OPEN) -> Battle:
	return Maps.battle(rows)


func _of_type(events: Array[BattleEvent], script: Script) -> Array:
	return events.filter(func(event: BattleEvent) -> bool: return is_instance_of(event, script))


# ---- 占めるマスと距離 ----


func test_footprint_measures_from_the_nearest_cells() -> void:
	assert_eq(Footprint.cells(Vector2i(2, 3), 2), [Vector2i(2, 3), Vector2i(3, 3), Vector2i(2, 4), Vector2i(3, 4)] as Array[Vector2i])
	assert_eq(Footprint.gap(Vector2i(2, 2), 2, Vector2i(5, 3), 1), 2, "右の辺から 2")
	assert_eq(Footprint.gap(Vector2i(2, 2), 3, Vector2i(0, 0), 1), 4, "左上の角から")
	assert_eq(Footprint.gap(Vector2i(2, 2), 2, Vector2i(3, 3), 1), 0, "重なれば 0")
	assert_eq(Footprint.gap(Vector2i(0, 0), 2, Vector2i(3, 0), 2), 2)
	assert_true(Footprint.touches(Vector2i(2, 2), 2, Vector2i(4, 4), 1), "斜めの角")
	assert_false(Footprint.side_by_side(Vector2i(2, 2), 2, Vector2i(4, 4), 1), "斜めは上下左右の隣でない")
	assert_true(Footprint.side_by_side(Vector2i(2, 2), 2, Vector2i(4, 3), 1))
	assert_false(Footprint.touches(Vector2i(2, 2), 2, Vector2i(3, 3), 1), "重なりは隣でない")
	assert_eq(Footprint.nearest(Vector2i(2, 2), 3, Vector2i(9, 3), 1), Vector2i(4, 3))
	assert_eq(Footprint.nearest(Vector2i(2, 2), 3, Vector2i(0, 0), 1), Vector2i(2, 2))
	assert_eq(Footprint.ring(Vector2i(1, 1), 2).size(), 12)


func test_a_big_monster_fills_its_cells() -> void:
	var battle := _battle()
	var crab := battle.add_unit(UnitKind.Id.CRAB, P2, Vector2i(4, 4), [], 2)
	assert_ne(crab, null)
	for cell: Vector2i in [Vector2i(4, 4), Vector2i(5, 4), Vector2i(4, 5), Vector2i(5, 5)]:
		assert_eq(battle.unit_at(cell), crab)
	assert_eq(battle.unit_at(Vector2i(6, 4)), null)
	assert_eq(battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(5, 5)), null, "占めるマスには置けない")
	assert_eq(battle.add_unit(UnitKind.Id.SHROOM, P2, Vector2i(3, 3), [], 2), null, "重なる大きい駒も置けない")
	assert_eq(battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(0, 0), [], 2), null, "大きくできるのは魔物だけ")
	assert_eq(battle.add_unit(UnitKind.Id.CRAB, P2, Vector2i(11, 0), [], 2), null, "盤からはみ出す")


func test_size_raises_max_hp_and_power() -> void:
	var battle := _battle()
	var small := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(0, 0))
	var big := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(2, 0), [], 2)
	var huge := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(5, 0), [], 3)
	assert_eq(big.max_hp(), small.max_hp() * Footprint.HP_PERCENT_2 / 100)
	assert_eq(huge.max_hp(), small.max_hp() * Footprint.HP_PERCENT_3 / 100)
	assert_eq(big.hp, big.max_hp(), "満ちて始まる")
	assert_eq(big.power(), small.power() + Footprint.POWER_BONUS_2)
	assert_eq(huge.power(), small.power() + Footprint.POWER_BONUS_3)
	assert_eq(big.move_range(), small.move_range(), "移動力と射程は変わらない")
	assert_eq(battle.clone().unit_by_id(huge.id).size, 3, "複製も大きさを持つ")


# ---- 移動 ----


func test_a_big_monster_moves_only_where_all_its_cells_fit() -> void:
	var battle := _battle([
		"........",
		"........",
		"....#...",
		"........",
		"........",
	])
	battle.phase = P2
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(0, 0), [], 2)
	var stops := Movement.reachable(battle, brute)
	assert_true(stops.has(Vector2i(2, 0)))
	assert_false(stops.has(Vector2i(3, 1)), "壁のマスに掛かる")
	assert_false(stops.has(Vector2i(4, 1)), "壁のマスに掛かる")
	assert_false(stops.has(Vector2i(7, 0)), "盤からはみ出す")
	assert_true(battle.apply(MoveAction.new(brute.id, Vector2i(2, 0))).accepted)
	assert_eq(battle.unit_at(Vector2i(3, 1)), brute)
	assert_eq(battle.unit_at(Vector2i(0, 0)), null)


func test_big_monster_steps_cost_the_dearest_cell() -> void:
	var battle := _battle([
		".F......",
		"........",
		"........",
	])
	var bat := battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(2, 0), [], 2)  # 移動力 4
	var stops := Movement.reachable(battle, bat)
	assert_eq(stops.get(Vector2i(1, 0)), 2, "森のマスに掛かる 1 歩は 2")
	assert_eq(stops.get(Vector2i(3, 0)), 1)


func test_enemies_block_and_friends_cannot_be_overlapped() -> void:
	var battle := _battle()
	var spider := battle.add_unit(UnitKind.Id.SPIDER, P2, Vector2i(0, 0), [], 2)
	battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(3, 0))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 3))
	var stops := Movement.reachable(battle, spider)
	assert_false(stops.has(Vector2i(2, 0)), "味方と重なるマスには止まれない")
	assert_true(stops.has(Vector2i(4, 0)), "味方は通り抜けられる")
	assert_false(stops.has(Vector2i(0, 2)), "敵の駒に掛かる")
	assert_false(stops.has(Vector2i(1, 2)), "敵の駒に掛かる")


func test_big_vanguards_hold_a_zoc_around_all_their_cells() -> void:
	var battle := _battle()
	battle.add_unit(UnitKind.Id.CRAB, P2, Vector2i(4, 2), [], 2)
	assert_true(battle.is_in_enemy_zoc(Vector2i(6, 3), P1))
	assert_true(battle.is_in_enemy_zoc(Vector2i(3, 1), P1))
	assert_false(battle.is_in_enemy_zoc(Vector2i(7, 3), P1))
	assert_false(battle.is_in_enemy_zoc(Vector2i(4, 2), P1), "占めるマスは ZOC でない")
	var walled := _battle([
		"........",
		"........",
		"#.######",
		"........",
	])
	walled.add_unit(UnitKind.Id.CRAB, P2, Vector2i(0, 0), [], 2)
	var commando := walled.add_unit(UnitKind.Id.COMMANDO, P1, Vector2i(1, 3))
	var stops := Movement.reachable(walled, commando)
	assert_true(stops.has(Vector2i(1, 2)), "ZOC には入れる")
	assert_false(stops.has(Vector2i(3, 0)), "ZOC で止まり、その先へ進めない")


func test_a_big_monster_stops_in_enemy_zoc() -> void:
	var battle := _battle([
		"..........",
		"..........",
		"..........",
	])
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(0, 0), [], 2)
	brute.growth_bonus[Unit.Stat.MOVE_RANGE] = 5  # 移動力 7
	battle.add_unit(UnitKind.Id.SHIELD_TROOPER, P1, Vector2i(4, 2))
	var stops := Movement.reachable(battle, brute)
	assert_true(stops.has(Vector2i(2, 0)), "下の行の右のマスが敵の ZOC に入る")
	assert_false(stops.has(Vector2i(3, 0)), "ZOC に入ったマスから先へ進めない")
	assert_false(stops.has(Vector2i(6, 0)))


func test_big_monsters_do_not_warp() -> void:
	var battle := _battle([
		"1.......",
		"........",
		".......1",
	])
	var spider := battle.add_unit(UnitKind.Id.SPIDER, P1, Vector2i(0, 0), [], 2)
	assert_false(battle.can_apply(WarpAction.new(spider.id)))
	assert_false(Movement.reachable(battle, spider, false, true).has(Vector2i(6, 1)))


# ---- 射程・攻撃 ----


func test_range_counts_from_the_nearest_cell() -> void:
	var battle := _battle()
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(4, 2), [], 3)
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(4 + 2 + UnitKind.attack_range(UnitKind.Id.SNIPER), 3))
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(7, 4))
	assert_true(Combat.can_attack(battle, sniper, brute), "右の辺から射程ちょうど")
	assert_true(Combat.can_attack(battle, paladin, brute), "隣")
	assert_true(Combat.can_attack(battle, brute, paladin), "大きい駒も、いちばん近いマスから")
	assert_false(Combat.can_attack(battle, brute, sniper))
	sniper.cell += Vector2i.RIGHT
	assert_false(Combat.can_attack(battle, sniper, brute))


func test_a_big_crab_only_turns_away_ranged_attacks() -> void:
	var battle := _battle()
	var crab := battle.add_unit(UnitKind.Id.CRAB, P2, Vector2i(4, 2), [], 2)
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(6, 3))
	var sorcerer := battle.add_unit(UnitKind.Id.SORCERER, P1, Vector2i(6, 1))
	assert_true(Combat.can_attack(battle, paladin, crab), "辺の隣")
	assert_false(Combat.can_attack(battle, sorcerer, crab), "角の斜め隣は離れた所")


func test_forest_counts_on_the_struck_cell() -> void:
	var battle := _battle([
		"......",
		"..F...",
		"......",
		"......",
	])
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(1, 1), [], 2)
	var left := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(0, 2))
	var right := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(3, 1))
	assert_false(Combat.hit(battle, left, brute).forest, "当たるマス（1,2）は平地")
	assert_true(Combat.hit(battle, right, brute).forest, "当たるマス（2,1）は森")


func test_smoke_on_the_far_cell_does_not_stop_a_near_attack_nor_its_experience() -> void:
	var battle := _battle()
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(4, 2), [], 2)
	var smoke := FieldEffect.new(FieldEffect.Type.SMOKE, P2, Vector2i(4, 2), [Vector2i(4, 2)])
	smoke.turns_left = 2
	battle.board.add_field_effect(smoke)
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(5, 6))  # いちばん近いマス（5,3）は煙幕の外
	assert_eq(Combat.hit(battle, sniper, brute).smoke, null)
	assert_eq(Growth.attack_experience(battle, sniper, brute), Growth.HIT_EXPERIENCE)
	var far := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(4, 0))  # いちばん近いマス（4,2）が煙幕の中
	assert_ne(Combat.hit(battle, far, brute).smoke, null)
	assert_eq(Growth.attack_experience(battle, far, brute), 0)


func test_threat_counts_a_shot_that_reaches_any_cell_of_a_big_ally() -> void:
	var battle := _battle()
	battle.phase = P1
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(0, 0), [], 2)  # 移動力 2
	var medic := battle.add_unit(UnitKind.Id.MEDIC, P2, Vector2i(4, 0))  # 射程 1
	medic.growth_bonus[Unit.Stat.MOVE_RANGE] = -10  # 動かない
	# 左上 (2,0) に止まると、右の列 (3,0) に注射が届く（左上には届かない）。そこから、もう一度の移動と攻撃。
	var map := Threat.of(battle, brute.id)
	assert_true(map.has(Vector2i(5, 2)), "注射のあとの、もう一度の行動で届くマス")
	assert_true(brute.size == 2)


# ---- 範囲は 1 回だけ ----


func test_a_fireball_hits_a_big_monster_once() -> void:
	var battle := _battle()
	var sorcerer := battle.add_unit(UnitKind.Id.SORCERER, P1, Vector2i(4, 6))
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(4, 2), [], 3)
	var before := brute.hp
	var center := Vector2i(5, 4)  # 範囲の十字のうち 4 マスが大きい駒に掛かる
	var result := battle.apply(UseSkillAction.new(sorcerer.id, center))
	assert_true(result.accepted)
	assert_eq(brute.hp, before - FireballSkill.DAMAGE)
	assert_eq(_of_type(result.events, SkillDamagedEvent).size(), 1)


func test_a_barrel_blast_hits_a_big_monster_once() -> void:
	var battle := _battle([
		"......",
		"..B...",
		"......",
		"......",
	])
	var sniper := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(2, 3))
	var crab := battle.add_unit(UnitKind.Id.CRAB, P2, Vector2i(3, 0), [], 2)
	var before := crab.hp
	var result := battle.apply(AttackBarrelAction.new(sniper.id, Vector2i(2, 1)))
	assert_true(result.accepted)
	assert_eq(crab.hp, before - MapObject.BLAST_DAMAGE)
	assert_eq(_of_type(result.events, ExplosionDamagedEvent).size(), 1)


func test_a_big_eater_bursts_around_all_its_cells() -> void:
	var battle := _battle()
	var eater := battle.add_unit(UnitKind.Id.EATER, P2, Vector2i(4, 2), [], 2)
	var near := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(6, 4))
	var far := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(7, 4))
	eater.hp = 1
	var paladin := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(3, 2))
	battle.apply(AttackAction.new(paladin.id, eater.id))
	assert_eq(near.hp, near.max_hp() - Monsters.BURST_DAMAGE, "角の斜め隣も巻き込む")
	assert_eq(far.hp, far.max_hp())
	assert_eq(paladin.hp, paladin.max_hp() - Monsters.BURST_DAMAGE)


# ---- 隣り合い ----


func test_ranks_count_a_big_neighbor_on_any_side() -> void:
	var battle := _battle()
	battle.traits[P2] = Traits.Id.RANKS
	var big := battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(2, 2), [], 2)
	var small := battle.add_unit(UnitKind.Id.SKELETON, P2, Vector2i(4, 3))
	assert_true(Traits.ranked_at(battle, small, small.cell), "大きい駒の右の辺の隣")
	assert_true(Traits.ranked_at(battle, big, big.cell))
	small.cell = Vector2i(4, 4)
	assert_false(Traits.ranked_at(battle, small, small.cell), "斜めは隣でない")


func test_spores_of_a_big_shroom_reach_all_around() -> void:
	var battle := _battle()
	battle.add_unit(UnitKind.Id.SHROOM, P2, Vector2i(2, 2), [], 3)
	var near := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(5, 5))
	var far := battle.add_unit(UnitKind.Id.PALADIN, P1, Vector2i(6, 5))
	assert_eq(Monsters.spore_penalty(battle, near), Monsters.SPORE_PENALTY)
	assert_eq(Monsters.spore_penalty(battle, far), 0)


# ---- 脅威範囲・CPU ----


func test_threat_reaches_from_every_cell() -> void:
	var battle := _battle()
	battle.phase = P1
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(4, 2), [], 2)
	brute.growth_bonus[Unit.Stat.MOVE_RANGE] = -2  # 動かない
	var map := Threat.of(battle, brute.id)
	for cell: Vector2i in [Vector2i(3, 2), Vector2i(6, 3), Vector2i(4, 4), Vector2i(5, 1)]:
		assert_true(map.has(cell), "辺の隣 %s" % cell)
	assert_false(map.has(Vector2i(6, 1)), "角の斜めは射程 1 の外")
	assert_false(map.has(Vector2i(7, 2)))


func test_danger_counts_each_enemy_once_for_a_big_unit() -> void:
	var battle := _battle()
	battle.phase = P2
	var big := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(4, 2), [], 2)
	var commando := battle.add_unit(UnitKind.Id.COMMANDO, P1, Vector2i(4, 6))
	var danger := CpuPlayer.new().danger(battle, big.id, big.cell)
	assert_eq(danger, commando.power(), "いくつのマスに届いても 1 体ぶん")


func test_cpu_plays_a_game_with_big_monsters() -> void:
	var rows: Array[String] = []
	for y in 14:
		rows.append("..............")
	var board := Maps.board(rows)
	board.hq_cells = [Vector2i(7, 13), Vector2i(7, 0)] as Array[Vector2i]
	var battle := Battle.new(board, 7)
	battle.add_unit(UnitKind.Id.KING, P1, Vector2i(7, 13))
	battle.add_unit(UnitKind.Id.COMMANDO, P1, Vector2i(6, 11))
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(8, 11))
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(7, 0))
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(3, 2), [], 3)
	var crab := battle.add_unit(UnitKind.Id.CRAB, P2, Vector2i(9, 2), [], 2)
	assert_ne(brute, null)
	assert_ne(crab, null)
	var cpus := [CpuPlayer.new(), CpuPlayer.new()]
	var moved := false
	for i in 400:
		if battle.is_over():
			break
		var action: BattleAction = cpus[battle.phase].next_action(battle)
		var result := battle.apply(action)
		assert_true(result.accepted, "CPU の手が受け付けられる")
		if not result.accepted:
			return
		for event in result.events:
			if event is UnitMovedEvent and (event.unit_id == brute.id or event.unit_id == crab.id):
				moved = true
		for unit in battle.units:
			for other in battle.units:
				if unit != other:
					for cell in unit.cells():
						assert_false(other.covers(cell), "駒が重ならない")
	assert_true(moved, "大きい魔物も動く")


func test_cpu_walks_a_big_monster_around_a_gap_it_cannot_pass() -> void:
	# 幅 1 の隙間（x = 2）は大きい駒には通れない。通れるのは右の端の幅 2 の口（x = 10〜11）だけ。
	var battle := _battle([
		"............",
		"............",
		"............",
		"............",
		"##.#######..",
		"............",
		"............",
		"............",
		"............",
		"............",
	])
	var king := battle.add_unit(UnitKind.Id.KING, P1, Vector2i(2, 8))
	king.growth_bonus[Unit.Stat.MOVE_RANGE] = -10  # 動かない
	battle.add_unit(UnitKind.Id.KING, P2, Vector2i(11, 0))
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(1, 1), [], 2)
	var cpu := CpuPlayer.new()
	for i in 200:
		if battle.is_over() or brute.cell.y >= 5:
			break
		var action: BattleAction = EndPhaseAction.new() if battle.phase == P1 else cpu.next_action(battle)
		assert_true(battle.apply(action).accepted, "手が受け付けられる")
		if battle.turn > 8:
			break
	assert_true(brute.cell.y >= 5, "壁の向こうへ回り込む（隙間の前で止まらない）: %s" % brute.cell)


func test_cpu_steps_measure_a_big_monster_by_its_cells() -> void:
	var battle := _battle([
		"......",
		"......",
		"#.####",
		"......",
	])
	var brute := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(0, 0), [], 2)
	var foe := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(1, 3))
	battle.phase = P2
	var cpu := CpuPlayer.new()
	cpu.danger(battle, brute.id, brute.cell)  # 盤を読ませる
	var small := cpu._steps_from(foe.cell)
	var big := cpu._steps_from(foe.cell, 2)
	assert_eq(small[0 * 6 + 1], 3, "1 マスの駒は隙間を通れる")
	assert_eq(big[0 * 6 + 0], 2, "2x2 は隙間を通れない（行けないので、いちばん近いマスどうしの距離で測る）")
	var around := cpu._steps_from(Vector2i(4, 0), 1, 2)
	assert_eq(around[1 * 6 + 3], 1, "大きい相手（左上 (4, 0) の 2x2）の、いちばん近いマスまでの歩数")


func test_a_neutral_guard_aims_at_the_nearest_cell_of_a_big_monster() -> void:
	var battle := _battle()
	var guard := battle.add_unit(UnitKind.Id.MINION, Unit.Side.NEUTRAL, Vector2i(5, 5))
	guard.home_cell = guard.cell
	var big := battle.add_unit(UnitKind.Id.SKELETON_BRUTE, P2, Vector2i(6, 3), [], 3)  # 右上の 3x3。いちばん近いマスは隣
	battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(5, 7))  # 2 マス先
	assert_eq(Neutral.target_of(battle, guard), big, "体のいちばん近いマスで測る")
	assert_eq(Neutral.destination(battle, guard, big), guard.cell, "もう届くので動かない")
	assert_eq(Neutral.attack_target_of(battle, guard, big), big)


func test_cpu_steps_guide_a_big_monster_toward_a_target_it_cannot_overlap() -> void:
	# 右の部屋（列 10〜13）は、行 3 の幅 1 の通路でしか入れない。2x2 は通路の奥の相手に重なれないが、口までは寄って撃てる。
	var rows: Array[String] = []
	for y in 8:
		rows.append("..........####")
	rows[3] = ".............."
	var battle := _battle(rows)
	battle.phase = P2
	var archer := battle.add_unit(UnitKind.Id.SKELETON_ARCHER, P2, Vector2i(0, 3), [], 2)
	var foe := battle.add_unit(UnitKind.Id.SNIPER, P1, Vector2i(12, 3))
	var cpu := CpuPlayer.new()
	cpu.danger(battle, archer.id, archer.cell)  # 盤を読ませる
	var steps := cpu._steps_from(foe.cell, 2)
	assert_eq(steps[2 * 14 + 8], 3, "通路の口の左上 (8, 2) は、相手との距離 3")
	assert_eq(steps[3 * 14 + 0], 11, "いちばん近いマスどうしの距離")
	assert_true(steps[3 * 14 + 4] < steps[3 * 14 + 0], "近づくほど小さい")
