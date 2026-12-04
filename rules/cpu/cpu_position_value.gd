extends "res://rules/cpu/cpu_outcome_value.gd"
## CPU の思考の、位置の価値と目標（どこへ向かうか、砲台・拠点、狙う相手と付いていく味方）。


## unit が cell に立って行動を終える価値。目標への近さ、敵の本陣、相手の結び目（踏んでほどく）、次の相手の番に受けうるダメージで決まる。
## ignored_id の敵からの危険は数えない（この行動で倒す相手）。acting は、そこで攻撃・回復する手か。
## _set_goal と _build_threats のあとに呼ぶ。
func _position_value(unit: Unit, cell: Vector2i, ignored_id: int, acting: bool) -> float:
	var steps := _goal_steps[cell.y * _board.size.x + cell.x]
	var value := -_goal_weight * maxi(0, steps - _goal_reach)
	if _stand_off:
		value += STAND_OFF_VALUE * mini(steps, _goal_reach)
	var on_foe_hq := _foe_hq != Board.NO_CELL and Footprint.covers(cell, unit.size, _foe_hq)
	var on_my_hq := _my_hq != Board.NO_CELL and Footprint.covers(cell, unit.size, _my_hq)
	if on_foe_hq and (unit.kind != UnitKind.Id.KING or _lone_king):
		if UnitKind.role(unit.kind) != UnitKind.Role.HEALER:
			value += HQ_VALUE_RAIDER if UnitKind.role(unit.kind) == UnitKind.Role.RAIDER else HQ_VALUE_OTHER
		if unit.cell == cell:
			value += HQ_HOLD_VALUE * _battle.capture_turns[_me]
	if on_my_hq and _hq_in_danger and UnitKind.role(unit.kind) != UnitKind.Role.RAIDER:
		value += HQ_GUARD_VALUE * (1.0 - _bold)
	if on_my_hq and _keeps_hq and unit.kind == UnitKind.Id.KING and not _lone_king and _threat_at(unit, cell, ignored_id) * 2 < unit.hp:
		value += KING_HQ_VALUE
	if not _support.is_empty():
		var apart := _FAR
		for friend_cell in _support:
			apart = mini(apart, Footprint.gap(cell, unit.size, friend_cell, 1))
		value -= ISOLATION_WEIGHT * maxi(0, apart - SUPPORT_DISTANCE)
	value += _battery_pull(unit, cell)
	var stronghold := _board.stronghold_cell
	if stronghold != Board.NO_CELL and Footprint.covers(cell, unit.size, stronghold) and _takes_stronghold and Stronghold.counts(unit) and UnitKind.role(unit.kind) != UnitKind.Role.HEALER:
		value += STRONGHOLD_VALUE
		if unit.cell == cell:
			value += STRONGHOLD_HOLD_VALUE * _battle.stronghold_holds[_me]
	elif _takes_stronghold and not _breaking_stall and Footprint.gap(cell, unit.size, stronghold, 1) <= Stronghold.CONTEST_RADIUS:
		var holder := _battle.unit_at(_board.stronghold_cell)
		if holder != null and holder.side == _foe and Stronghold.counts(holder):
			value += STRONGHOLD_BLOCK_VALUE
	value += _trait_position_value(unit, cell)
	var knot := Monsters.knot_at(_battle, cell)
	if knot != null and knot.side != _me:
		value += KNOT_STEP_VALUE
	value += _wreck_value(unit, cell)
	var threat := _threat_at(unit, cell, ignored_id)
	value -= (_danger_weight if acting else _idle_danger_weight) * threat
	if threat >= unit.hp and not Shift.holds(unit):  # 変わる前の守りがあれば倒れない（docs/shifters.md）
		value -= _lethal_penalty
	return value


## 後衛が砲台（docs/map-objects.md）へ寄る・居座る重み。空いている（か自分が乗っている）砲台で、
## 伸びた射程 + BATTERY_WATCH の中に相手の駒がいるものへ、歩数 BATTERY_STEPS までの所から引かれる。砲台の無い盤では 0。
func _battery_pull(unit: Unit, cell: Vector2i) -> float:
	if _board.battery_cells.is_empty() or UnitKind.role(unit.kind) != UnitKind.Role.REARGUARD:
		return 0.0
	var best := 0.0
	var reach := _unhazed(unit, func() -> int: return unit.attack_range()) - unit.site_range + MapObject.BATTERY_RANGE
	if unit.hazed:
		reach = Seam.hazed_range(reach)
	for battery in _board.battery_cells:
		var holder := _battle.unit_at(battery)
		if holder != null and holder != unit:
			continue
		var steps := _steps_from(battery, unit.size)[cell.y * _board.size.x + cell.x]
		if steps > BATTERY_STEPS:
			continue
		var watched := false
		for other in _battle.units:
			if other.side == _foe and Combat.distance(other.cell, battery) <= reach + BATTERY_WATCH:
				watched = true
				break
		if watched:
			best = maxf(best, BATTERY_VALUE - BATTERY_STEP_COST * steps)
	return best


## unit の目標（どこへ近づきたいか）を決めて、_goal_steps、_goal_reach、役割ごとの重み、_stand_off に置く。
## - 将: 自分の本陣。戦える駒が 1 体も残っていなければ、前衛と同じに敵へ向かう
## - 奇襲: 敵の本陣（敵が乗っていれば、そこを攻撃できるところまで）
## - 前衛・後衛: 自分の本陣の近くに入った敵（侵入者）がいれば、そのいちばん近いもの。いなければ、いちばん近い敵の駒
## - 回復: 近くの減っている味方（減っている割合がいちばん大きいもの）。いなければ、いちばん近い味方の戦う駒
## - 相手の駒が 1 体も残っていない（占拠でしか勝てない話）: 回復と、戦える駒の残っている軍の将のほかは、敵の本陣
func _set_goal(unit: Unit) -> void:
	var role := UnitKind.role(unit.kind)
	_lone_king = unit.kind == UnitKind.Id.KING and not _has_fighters()
	var style: Array = LONE_KING_STYLE if _lone_king else STYLES[role]
	_goal_weight = style[_GOAL]
	_danger_weight = style[_DANGER]
	var bold := clampf(float(_battle.turn - BOLD_FROM_TURN) / (BOLD_BY_TURN - BOLD_FROM_TURN), 0.0, 1.0)
	if _rushing:
		bold = 1.0  # 守り切られる前に、踏み込む
	_bold = bold
	_breaking_stall = false
	_idle_danger_weight = lerpf(style[_IDLE_DANGER], minf(style[_DANGER], style[_IDLE_DANGER]), bold)
	_lethal_penalty = style[_LETHAL]
	_stand_off = role == UnitKind.Role.REARGUARD
	_support = []
	_goal_unit = null
	var goal := _my_hq if _my_hq != Board.NO_CELL else unit.cell
	_goal_reach = 0
	if unit.kind == UnitKind.Id.KING and not _lone_king:
		pass
	elif _holding and role != UnitKind.Role.HEALER:
		# 守る側: 本陣の近くに入った敵だけを追い、ほかは本陣のそばで待つ。
		var enemy := _enemy_to_hold_off(unit)
		if enemy != null:
			_goal_unit = enemy
			goal = enemy.cell
			_goal_reach = unit.attack_range()
		else:
			_goal_reach = CpuWinPlan.HOLD_REACH
	elif (
		_rushing and role != UnitKind.Role.HEALER and _foe_king() != null
		and not (role == UnitKind.Role.RAIDER and _can_raid_hq(unit))
	):
		# 攻める側で、残りのターンが少ない: 敵の将へ向かう。
		_goal_unit = _foe_king()
		goal = _goal_unit.cell
		_goal_reach = unit.attack_range()
	elif role == UnitKind.Role.RAIDER:
		var prey := _prey(unit)
		var boss := _boss_to_hunt(unit)
		if boss == null:
			boss = _boss_to_steal(unit)
		if _can_raid_hq(unit):
			goal = _foe_hq
		elif boss != null:
			_goal_unit = boss
			goal = boss.cell
			_goal_reach = unit.attack_range()
		elif prey != null:
			_goal_unit = prey
			goal = prey.cell
			_goal_reach = unit.attack_range()
			for other in _battle.units:
				if other.side == _me and other != unit and UnitKind.role(other.kind) in SUPPORT_ROLES:
					_support.append(other.cell)
	elif role == UnitKind.Role.HEALER:
		var friend := _friend_to_follow(unit)
		if friend != null:
			_goal_unit = friend
			goal = friend.cell
			_goal_reach = unit.attack_range()
	else:
		var enemy := _enemy_to_chase(unit)
		var boss: Unit = null if _lone_king else _boss_to_hunt(unit)
		if boss == null and role == UnitKind.Role.REARGUARD:
			boss = _boss_to_steal(unit)
		if boss != null:
			_goal_unit = boss
			goal = boss.cell
			_goal_reach = unit.attack_range()
		elif enemy != null:
			_goal_unit = enemy
			goal = enemy.cell
			_goal_reach = unit.attack_range()
	if _takes_stronghold and unit.kind != UnitKind.Id.KING and role != UnitKind.Role.HEALER:
		# 拠点: 待てば相手が確保を進めるので、戦う駒は動くだけの手の危険を、攻撃する手の重さで見る（長引いたときの踏み込みと同じ）。
		# 相手が拠点に乗っていれば、乗っている駒を追う。そうでなければ、受け持ちの 1 体（_choose_stronghold_taker）が拠点へ向かう。
		_choose_stronghold_taker()
		_idle_danger_weight = minf(_danger_weight, _idle_danger_weight)
		var holder := _battle.unit_at(_board.stronghold_cell)
		if holder != null and holder.side == _foe and Stronghold.counts(holder):
			_goal_unit = holder
			goal = holder.cell
			_goal_reach = unit.attack_range()
			_stand_off = false
		elif unit.id == _stronghold_taker:
			_goal_unit = null
			goal = _board.stronghold_cell
			_goal_reach = 0
			_stand_off = false
	# 将は加わらない。ただし、将のいない群れとの中ボスの撃破で勝つ戦いで、戦える駒が残っていなければ、将も中ボスへ（_break_stall）。
	var stalled_king := unit.kind == UnitKind.Id.KING and not (_slays_bosses and _lone_king)
	if _battle.turn >= STALL_TURN and not stalled_king and not _holding and not _rushing:
		goal = _break_stall(unit, role, goal)
	if _foe_hq != Board.NO_CELL and role != UnitKind.Role.HEALER and not _foes_left() and (unit.kind != UnitKind.Id.KING or _lone_king) and not _slays_bosses:
		# 相手の駒が残っていなくても終わらない（占拠でしか勝てない）: 追う敵がいないので、敵の本陣へ向かう。
		# 中ボスの撃破で勝つ戦いは、中ボスへ（_break_stall）。
		_goal_unit = null
		goal = _foe_hq
		_goal_reach = 0
	_goal_steps = _steps_from(goal, unit.size, _goal_unit.size if _goal_unit != null else 1)


## 長引いた（STALL_TURN から）ときの目標。拠点の受け持ちのほかの戦う駒は、敵の将を攻撃できるところまで
## （将のいない群れと、中ボスの撃破で勝つ戦いなら、狩る中ボスを攻撃できるところまで）。
## 戦える駒の残っていない軍の回復役は、敵の本陣（治しても勝てないので、占拠を狙う）。変えなければ goal のまま返す。
## _set_goal の終わり近くで呼ぶ（_goal_reach、_stand_off、_support も置く）。
func _break_stall(unit: Unit, role: UnitKind.Role, goal: Vector2i) -> Vector2i:
	if role == UnitKind.Role.HEALER:
		if _has_fighters() or _foe_hq == Board.NO_CELL:
			return goal
		_goal_reach = 0
		_goal_weight *= STALL_GOAL_RATE
		_goal_unit = null
		return _foe_hq
	var king := _foe_king()
	if king == null and _slays_bosses:
		# 将のいない群れとの、中ボスの撃破で勝つ戦い: 傷んだまま中ボスのそばで待ち続けない。
		king = _boss_to_hunt(unit)
	if king == null:
		return goal
	if _takes_stronghold and _fighter_count() > 1:
		# 拠点の受け持ちは残る。ただし戦う駒がその 1 体だけなら、残しても、拠点の隣で治し合うまま決着しないので、将へ向かう。
		_choose_stronghold_taker()
		if unit.id == _stronghold_taker:
			return goal
	_goal_reach = unit.attack_range()
	_goal_weight *= STALL_GOAL_RATE
	_breaking_stall = true
	_stand_off = false
	_support = []
	_goal_unit = king
	return king.cell


## 守る側の前衛・後衛・奇襲が追う敵: 自分の本陣から CpuWinPlan.HOLD_RADIUS 以内の敵のうち、侵入者を先に、その中でいちばん近いもの。
## いなければ null（本陣のそばで待つ）。
func _enemy_to_hold_off(unit: Unit) -> Unit:
	if _my_hq == Board.NO_CELL:
		return null
	var best: Unit = null
	var best_key := Vector2i(_FAR, _FAR)
	for other in _battle.units:
		if other.side != _foe or Footprint.gap(other.cell, other.size, _my_hq, 1) > CpuWinPlan.HOLD_RADIUS:
			continue
		var intruder := Footprint.gap(other.cell, other.size, _my_hq, 1) <= DEFENSE_RADIUS
		var key := Vector2i(0 if intruder else 1, unit.gap_to(other))
		if key < best_key:
			best = other
			best_key = key
	return best


## 相手の将。いなければ null。
func _foe_king() -> Unit:
	for other in _battle.units:
		if other.side == _foe and other.kind == UnitKind.Id.KING:
			return other
	return null


## 相手の軍の駒（将を含む）が、1 体でも残っているか。
func _foes_left() -> bool:
	for other in _battle.units:
		if other.side == _foe:
			return true
	return false


## 自分の軍の、戦える駒（前衛・後衛・奇襲）の数。
func _fighter_count() -> int:
	var count := 0
	for other in _battle.units:
		if other.side == _me and other.kind != UnitKind.Id.KING and UnitKind.role(other.kind) != UnitKind.Role.HEALER:
			count += 1
	return count


## 自分の軍に、戦える駒（前衛・後衛・奇襲）が残っているか。
func _has_fighters() -> bool:
	for other in _battle.units:
		if other.side == _me and other.kind != UnitKind.Id.KING and UnitKind.role(other.kind) != UnitKind.Role.HEALER:
			return true
	return false


## 奇襲が、敵の本陣へ乗りに行くか。もう乗っているか、本陣が空いていて、RAID_STEPS 歩以内で、
## いまそこに立っても倒されない（危険の見積もりが HP より小さい）とき。_build_threats のあとに呼ぶ。
func _can_raid_hq(unit: Unit) -> bool:
	if _foe_hq == Board.NO_CELL:
		return false
	if unit.covers(_foe_hq):
		return true
	if _battle.unit_at(_foe_hq) != null:
		return false
	if _steps_from(_foe_hq, unit.size)[unit.cell.y * _board.size.x + unit.cell.x] > RAID_STEPS:
		return false
	return _threat_at(unit, _foe_hq, 0) < unit.hp


## 奇襲が狙う敵。やわらかい駒（後衛・回復）を先に、次に奇襲、最後に前衛と将。同じなら、歩数の近いもの。
func _prey(unit: Unit) -> Unit:
	var best: Unit = null
	var best_key := Vector2i(_FAR, _FAR)
	for other in _battle.units:
		if other.side != _foe:
			continue
		var rank := 2
		match UnitKind.role(other.kind):
			UnitKind.Role.REARGUARD, UnitKind.Role.HEALER:
				rank = 0
			UnitKind.Role.RAIDER:
				rank = 1
		# 駒のいるマスは歩数の表で通れるので、そのマスまでの歩数で測る。
		var key := Vector2i(rank, _steps_between(unit, other))
		if key < best_key:
			best = other
			best_key = key
	return best


## 前衛・後衛（と、戦える駒のいなくなった軍の将）が向かう敵（プレイヤーの駒）。侵入者を先に、その中でいちばん近いもの（マンハッタン距離）。
func _enemy_to_chase(unit: Unit) -> Unit:
	var best: Unit = null
	var best_key := Vector2i(_FAR, _FAR)
	for other in _battle.units:
		if other.side != _foe:
			continue
		var intruder := _my_hq != Board.NO_CELL and Footprint.gap(other.cell, other.size, _my_hq, 1) <= DEFENSE_RADIUS
		var key := Vector2i(0 if intruder else 1, unit.gap_to(other) - _poacher_pull(unit, other))
		if key < best_key:
			best = other
			best_key = key
	return best


## 相手が狩っている中ボスのそばの相手の駒（狩りの最中）は、DENY_PULL マスぶん近いものとして追う（取らせない）。
func _poacher_pull(unit: Unit, foe: Unit) -> int:
	_build_hunts()
	for boss_id in _rival_hunts:
		var boss := _battle.unit_by_id(boss_id)
		if foe.gap_to(boss) <= HUNT_RIVAL_RADIUS and unit.gap_to(boss) <= DENY_RADIUS:
			return DENY_PULL
	return 0


## 回復役がついて行く味方。
func _friend_to_follow(unit: Unit) -> Unit:
	var wounded: Unit = null
	var wounded_rate := 1.0
	var nearest: Unit = null
	var nearest_steps := _FAR
	var king: Unit = null
	for other in _battle.units:
		if other.side != _me or other == unit:
			continue
		var steps := _steps_between(unit, other)
		var rate := float(other.hp) / other.max_hp()
		if rate < wounded_rate and steps <= HEALER_SEARCH_STEPS:
			wounded = other
			wounded_rate = rate
		if other.kind == UnitKind.Id.KING:
			king = other
		elif UnitKind.role(other.kind) != UnitKind.Role.HEALER and steps < nearest_steps:
			nearest = other
			nearest_steps = steps
	if wounded != null:
		return wounded
	return nearest if nearest != null else king


## 拠点へ向かう駒（戦う駒 = 前衛・後衛・奇襲のうち、拠点までの歩数がいちばん近いもの。同じなら番号の小さいもの）を決めて _stronghold_taker に置く。
## 自分の駒が拠点に乗っていれば、その駒。1 手を考えるたびに、最初に要ったときに決める。
func _choose_stronghold_taker() -> void:
	if _stronghold_taker != 0:
		return
	_stronghold_taker = -1
	var cell := _board.stronghold_cell
	var holder := _battle.unit_at(cell)
	if holder != null and holder.side == _me and Stronghold.counts(holder):
		_stronghold_taker = holder.id
		return
	var best := _FAR
	for other in _battle.units:
		if other.side != _me or other.kind == UnitKind.Id.KING or UnitKind.role(other.kind) == UnitKind.Role.HEALER:
			continue
		var far := _steps_from(cell, other.size)[other.cell.y * _board.size.x + other.cell.x]
		if far >= 0 and far < best:
			best = far
			_stronghold_taker = other.id


## 軍略（docs/troop-traits.md。docs/cpu-ai.md の「軍略」）で、unit が cell に立って行動を終える価値。
## - 隊列: unit が cell に立ったときに隊列の効く、unit と同じ兵種の駒の数（unit 自身も。_ranked_count）に RANKS_HUDDLE_VALUE を掛けたもの
##   （並びを作れば、隣の味方にも効く。離れれば、残された味方の隊列が切れる。受けうるダメージの見積もりも、隊列のぶんだけ減らして読む）
## - 補給線: HP の減った駒が回復役の隣なら、回復する量（次のターンの始め）に SUPPLY_STAND_VALUE を掛けたもの
## - 誓い: 誓いの相手から OATH_NEAR マス以内なら OATH_NEAR_VALUE（同じ敵を 2 人で攻撃できる所にいる）
## - 守護: パラディンの隣なら GUARD_STAND_VALUE（受けうるダメージの見積もりも、守護のぶんだけ減らして読む）
func _trait_position_value(unit: Unit, cell: Vector2i) -> float:
	match Traits.of_side(_battle, unit.side):
		Traits.Id.RANKS:
			return RANKS_HUDDLE_VALUE * _ranked_count(unit, cell)
		Traits.Id.SUPPLY:
			var missing := unit.max_hp() - unit.hp
			if missing > 0 and Traits.supplier_at(_battle, unit, cell) != null:
				return SUPPLY_STAND_VALUE * mini(missing, Traits.SUPPLY_HEAL)
		Traits.Id.OATH:
			var partner := Traits.partner_of(_battle, unit)
			if partner != null and Combat.distance(partner.cell, cell) <= OATH_NEAR:
				return OATH_NEAR_VALUE
		Traits.Id.GUARD:
			if Traits.guardian_at(_battle, unit, cell) != null:
				return GUARD_STAND_VALUE
	return 0.0


## 隊列: unit が cell に立ったら、unit と、unit と同じ兵種の味方のうち、同じ兵種の味方と隣り合う（隊列の効く）ものの数。
## ほかの味方は、いまのマスにいるものとして数える。
func _ranked_count(unit: Unit, cell: Vector2i) -> int:
	var mates: Array[Unit] = []
	for other in _battle.units:
		if other != unit and other.side == unit.side and other.kind == unit.kind:
			mates.append(other)
	var count := 0
	var beside := false  # unit 自身に効くか
	for mate in mates:
		if Traits.adjacent(mate.cell, cell):
			beside = true
			count += 1
			continue
		for other in mates:
			if other != mate and Traits.adjacent(other.cell, mate.cell):
				count += 1
				break
	return count + (1 if beside else 0)


## 歯車砲 gun が、winder のほかの巻き手に巻かれているか（winder が離れても撃てる）。
func _wound_by_others(gun: Unit, winder: Unit) -> bool:
	for other in _battle.units:
		if other != winder and other != gun and other.side == gun.side and other.has_trait(Evolution.Trait.REPAIRS) \
				and Footprint.gap(other.cell, other.size, gun.cell, gun.size) == 1:
			return true
	return false


## 残骸（docs/machines.md）: 相手の残骸に乗る価値（相手に巻き手がいるとき）と、巻き手が自分の残骸の隣にいる価値（直せる残骸 1 つぶん）、
## 巻き手が、巻かれていない自分の歯車砲の隣にいる価値（GUN_TEND_VALUE）。
func _wreck_value(unit: Unit, cell: Vector2i) -> float:
	var value := 0.0
	var wreck := Monsters.wreck_at(_battle, cell)
	if wreck != null and wreck.side != _me and Monsters.has_repairer(_battle, wreck.side):
		value += WRECK_STEP_VALUE
	if unit.has_trait(Evolution.Trait.REPAIRS):
		for gun in _battle.units:
			if gun.side == _me and gun.has_trait(Evolution.Trait.WOUND_TO_FIRE) and Footprint.gap(cell, unit.size, gun.cell, gun.size) == 1 \
					and not _wound_by_others(gun, unit):
				value += GUN_TEND_VALUE
				break
		for effect in _board.field_effects:
			if effect.type == FieldEffect.Type.WRECK and effect.side == _me and Footprint.gap(cell, unit.size, effect.center, 1) == 1:
				var standing := _battle.unit_at(effect.center)
				if standing == null or standing == unit:
					return value + WRECK_TEND_VALUE
	return value
