class_name CpuCards
extends RefCounted
## CPU の手札（選べる決まり OptionalRules.HAND。docs/hand-cards.md の「CPU」）。札を使うか、番の終わりに何を捨てるか、山に何を選ぶか。
##
## 札ごとの単純な決まりで選ぶ（複製の上で読み比べない）。対戦の状態は変えない。乱数は使わない。
## 見るのは自分の手札と、相手の手札・山・捨て札の枚数だけ（相手の手札の中身と、山の並びは読まない）。
## CpuPlayer が、駒を動かす前（行動の途中の駒がいないとき）に毎回 pick を聞き、全員が動いたら finish を聞く。

# ---- 調整値 ----

## 札の値打ちの順（前ほど高い）。番の終わりに捨てる札は、後ろから選ぶ。山を組むとき（choose_cards）も、この順に選ぶ（その軍の札だけ）。
const RANK: Array[Card.Id] = [
	Card.Id.ORDERS, Card.Id.SNARE, Card.Id.STITCH, Card.Id.PULL, Card.Id.CHALLENGE, Card.Id.RIFT, Card.Id.BARRAGE,
	Card.Id.MOURN, Card.Id.SHOVE, Card.Id.WARD, Card.Id.SPOTTER, Card.Id.MEDITATE, Card.Id.INTERPOSE, Card.Id.SANDBAG,
	Card.Id.RETREAT, Card.Id.FALL_IN, Card.Id.BLAST, Card.Id.RESTOCK, Card.Id.SUPPLY, Card.Id.DISRUPT, Card.Id.SWAP,
]
## 必殺の札の値打ちの順（前ほど高い）。部隊に必殺の札を選ぶとき（choose_specials）、この順に選ぶ。使うときも、この順に見る。
const SPECIAL_RANK: Array[Card.Id] = [
	Card.Id.ASSAULT, Card.Id.BOMBARD, Card.Id.RESERVES, Card.Id.SECOND_WAVE, Card.Id.SUPPRESS, Card.Id.RESUPPLY, Card.Id.BLOCKADE,
	Card.Id.ERUPTION, Card.Id.STARFALL, Card.Id.AEGIS, Card.Id.RECALL, Card.Id.GREAT_STITCH, Card.Id.WARCRY, Card.Id.SANCTUM,
]
## 山が 0 枚の番の始めに選ぶとき（choose_pile）: 将のダメージ 1 の重み（狙われているとき・HP が半分以下のときは掛ける）、
## 再構築で山に戻る札 1 枚の値打ち、引かない側で味方が倒れるときの 1 体の重み。
const KING_WEIGHT := 1.0
const KING_DANGER := 2.5
const REBUILD_CARD_VALUE := 1.5
const FALL_WEIGHT := 12.0
## 退却・入れ替えで逃がす、残りの HP の割合（%）。
const FLEE_HP_PERCENT := 40
## 砲撃・星落とし・一斉砲撃を使う、与えるダメージの合計（倒せる駒がいれば、いつでも使う）。
const BLAST_WORTH := 8
const BIG_BLAST_WORTH := 14
## 大縫い留め・鬨の声・聖盾を使う、効く駒の数。
const MASS_MIN := 3
const _FAR := 9999


## いまのフェーズのプレイヤーが、駒を動かす前に使う札（必殺の札を先に見る）。使わなければ null。返す行動は Battle.can_apply が受け付ける。
## ult_pays は pick_special に渡す（必殺技をいま使うか）。
static func pick(battle: Battle, ult_pays: Callable = func(_id: int) -> bool: return false) -> BattleAction:
	if not Hand.can_play_now(battle):
		return null
	var special := pick_special(battle, ult_pays)
	if special != null:
		return special
	return _first_play(battle, false)


## 全員が動いたあと（CpuPlayer が、フェーズを終える前に聞く）。残った札を使うか、構えるか、捨てる札を選んでフェーズを終える。
static func finish(battle: Battle, ult_pays: Callable = func(_id: int) -> bool: return false) -> BattleAction:
	if not Hand.can_play_now(battle):
		return end_action(battle)
	var special := pick_special(battle, ult_pays, true)
	if special != null:
		return special
	var play := _first_play(battle, true)
	if play != null:
		return play
	if Hand.discards_needed(battle) > 0:
		var brace := _brace(battle)
		if brace != null:
			return brace
	return end_action(battle)


## 番の始めに山が 0 枚のとき、再構築するか（PileChoiceAction）。両方の重さを比べ、軽いほうを選ぶ:
## 再構築 = 将のダメージ（狙われている・HP が半分以下なら重く）- 戻る捨て札の値打ち、引かない = 味方の受けるダメージの合計 + 倒れる味方。
static func choose_pile(battle: Battle) -> PileChoiceAction:
	var me := battle.phase
	var costs := Hand.pile_costs(battle, me)
	var king := Hand._king_of(battle, me)
	var weight := KING_WEIGHT
	if king != null:
		if _threatened(battle, king):
			weight *= KING_DANGER
		if king.hp * 2 <= king.max_hp():
			weight *= KING_DANGER
		if king.hp <= Hand.REBUILD_DAMAGE:
			return PileChoiceAction.new(false)  # 再構築で将が倒れる
	var rebuild := costs[0] * weight - Hand.discards_of(battle, me).size() * REBUILD_CARD_VALUE
	var skip := float(costs[1])
	for unit in battle.units:
		if unit.side == me and unit.kind != UnitKind.Id.KING and unit.hp <= Hand.NO_DRAW_DAMAGE:
			skip += FALL_WEIGHT
	return PileChoiceAction.new(rebuild <= skip)


## フェーズを終える行動。持っていられる枚数を超えたぶんは、値打ちの低い札（RANK の後ろ）から捨てる。
static func end_action(battle: Battle) -> EndPhaseAction:
	var hand := Hand.of(battle, battle.phase)
	hand.sort_custom(func(a: int, b: int) -> bool: return RANK.find(a) > RANK.find(b))
	return EndPhaseAction.new(hand.slice(0, Hand.discards_needed(battle)))


static func _first_play(battle: Battle, spend: bool) -> BattleAction:
	for card: Card.Id in RANK:
		if not Hand.can_play(battle, card):
			continue
		var action := _choose(battle, card, spend)
		if action != null and battle.can_apply(action):
			return action
	return null


## 構え。値打ちのいちばん低い札を捨てて、狙われている味方（将を先に、次に HP の少ない駒）に付ける。
static func _brace(battle: Battle) -> BraceAction:
	var hand := Hand.of(battle, battle.phase)
	if hand.is_empty():
		return null
	hand.sort_custom(func(a: int, b: int) -> bool: return RANK.find(a) > RANK.find(b))
	var best := Board.NO_CELL
	var best_value := -INF
	for cell in Hand.brace_targets(battle):
		var unit := battle.unit_at(cell)
		if not _threatened(battle, unit):
			continue
		var value := (1000.0 if unit.kind == UnitKind.Id.KING else 0.0) - unit.hp
		if value > best_value:
			best = cell
			best_value = value
	if best == Board.NO_CELL:
		return null
	var action := BraceAction.new(hand[0] as Card.Id, best)
	return action if battle.can_apply(action) else null


static func _choose(battle: Battle, card: Card.Id, spend: bool) -> BattleAction:
	var me := battle.phase
	var foe := (1 - me) as Unit.Side
	match card:
		Card.Id.SNARE:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var near := _distance_to_side(battle, unit.cell, me)
				if near > unit.move_range() + unit.attack_range() + (2 if spend else 0):
					return -INF
				return unit.power() - near * 0.5)
		Card.Id.STITCH:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var worth := 0.0
				for caught in Hand.stitched(battle, unit):
					if _distance_to_side(battle, caught.cell, me) <= caught.move_range() + caught.attack_range():
						worth += 1.0 + caught.power() * 0.05
				return worth if worth >= 2.0 or (spend and worth > 0.0) else -INF)
		Card.Id.SHOVE:
			return _shove(battle, spend)
		Card.Id.PULL, Card.Id.CHALLENGE:
			return _pull(battle, card)
		Card.Id.RIFT:
			return _pull(battle, card)
		Card.Id.BARRAGE:
			return _on_best(battle, card, func(unit: Unit) -> float:
				return _blast_worth(battle, Hand.blasted(battle, card, unit), Card.BARRAGE_DAMAGE, BLAST_WORTH if not spend else 1))
		Card.Id.MOURN:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var kills := Card.MOURN_DAMAGE >= unit.hp
				return (100.0 if kills else 0.0) + (20.0 if unit.kind == UnitKind.Id.KING else 0.0) + unit.power())
		Card.Id.ORDERS:
			return _on_best(battle, card, func(unit: Unit) -> float:
				if not _fights(battle, unit) or _distance_to_side(battle, unit.cell, foe) > _reach(unit) + 2:
					return -INF if not spend else 0.0
				return unit.power())
		Card.Id.SPOTTER:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var near := _distance_to_side(battle, unit.cell, foe)
				if near > unit.attack_range() + PrecisionAimSkill.RANGE_BONUS and not spend:
					return -INF
				return -near)
		Card.Id.MEDITATE:
			return _on_best(battle, card, func(unit: Unit) -> float:
				if unit.acted or (unit.skill_cooldown < 2 and not spend):
					return -INF
				return unit.skill_cooldown)
		Card.Id.WARD:
			return _on_best(battle, card, func(unit: Unit) -> float:
				if not _threatened(battle, unit):
					return -INF
				return (100.0 if unit.kind == UnitKind.Id.KING else 0.0) + unit.level * 3 - unit.hp * 0.2)
		Card.Id.RETREAT, Card.Id.SWAP, Card.Id.FALL_IN:
			return _flee(battle, card, spend)
		Card.Id.INTERPOSE:
			return _interpose(battle)
		Card.Id.SANDBAG:
			return _sandbag(battle)
		Card.Id.BLAST:
			return _blast(battle, spend)
		Card.Id.RESTOCK:
			if Hand.pile_left(battle, me) < Card.RESTOCK_DRAW:
				return null  # 山切れを自分から起こさない
			return PlayCardAction.new(card) if Hand.of(battle, me).size() <= 2 or spend else null
		Card.Id.SUPPLY:
			var low := Hand.pile_left(battle, me) <= 1
			return PlayCardAction.new(card) if Hand.discards_of(battle, me).size() >= 2 and (low or spend) else null
		Card.Id.DISRUPT:
			return PlayCardAction.new(card)
	return null


## 必殺の札。使える札を値打ちの順（SPECIAL_RANK）に見て、使いどころなら使う。spend なら、ゲージがいっぱいで捨てるぶんが出るときに、条件をゆるめる。
## ult_pays は、必殺技（総員突撃・魔力解放）を、いま使うか（CpuPlayer の ULT_USES。Ult.Id を受ける）。
static func pick_special(battle: Battle, ult_pays: Callable, spend := false) -> BattleAction:
	if not Hand.can_afford_special(battle):
		return null
	var full := Ults.gauge(battle, battle.phase) >= Ults.GAUGE_MAX
	for card: Card.Id in SPECIAL_RANK:
		if not Hand.can_play(battle, card):
			continue
		var action := _choose_special(battle, card, ult_pays, spend and full)
		if action != null and battle.can_apply(action):
			return action
	return null


static func _choose_special(battle: Battle, card: Card.Id, ult_pays: Callable, spend: bool) -> BattleAction:
	var me := battle.phase
	var foe := (1 - me) as Unit.Side
	match card:
		Card.Id.ASSAULT:
			return PlayCardAction.new(card) if ult_pays.call(Ult.Id.ALL_OUT_ASSAULT) else null
		Card.Id.ERUPTION:
			return PlayCardAction.new(card) if ult_pays.call(Ult.Id.MANA_ERUPTION) else null
		Card.Id.BOMBARD:
			var worth := _blast_worth(battle, Hand._foes(battle, me, false), Card.BOMBARD_DAMAGE, BIG_BLAST_WORTH if not spend else 1)
			return PlayCardAction.new(card) if worth > -INF else null
		Card.Id.STARFALL:
			return _on_best(battle, card, func(unit: Unit) -> float:
				return _blast_worth(battle, Hand.blasted(battle, card, unit), Card.STARFALL_DAMAGE, BIG_BLAST_WORTH if not spend else 1))
		Card.Id.RESERVES, Card.Id.RECALL:
			var mine := _count(battle, me)
			var theirs := _count(battle, foe)
			if mine > theirs and not spend and not _threatened(battle, Hand._king_of(battle, me)):
				return null
			var best := Board.NO_CELL
			var best_value := -INF
			for cell in Hand.targets(battle, card):
				var value := -float(_distance_to_side(battle, cell, foe))
				if value > best_value:
					best = cell
					best_value = value
			return PlayCardAction.new(card, best) if best != Board.NO_CELL else null
		Card.Id.SECOND_WAVE:
			return PlayCardAction.new(card) if Hand._spent(battle, me).size() >= MASS_MIN or (spend and Hand._spent(battle, me).size() > 0) else null
		Card.Id.SUPPRESS:
			var ready := Hand._foes(battle, me, true).filter(func(unit: Unit) -> bool:
				return Skills.of(unit) != null and unit.skill_cooldown <= 1)
			return PlayCardAction.new(card) if ready.size() >= 2 or (spend and not ready.is_empty()) else null
		Card.Id.RESUPPLY:
			var low := Hand.of(battle, me).size() <= 2 and Hand.discards_of(battle, me).size() + Hand.pile_left(battle, me) >= Card.RESUPPLY_DRAW
			return PlayCardAction.new(card) if low or spend else null
		Card.Id.BLOCKADE:
			return PlayCardAction.new(card) if Hand.of(battle, foe).size() >= 3 or spend else null
		Card.Id.AEGIS:
			var exposed := battle.units.filter(func(unit: Unit) -> bool:
				return unit.side == me and not Statuses.has(unit, Status.Type.BARRIER) and _threatened(battle, unit))
			return PlayCardAction.new(card) if exposed.size() >= MASS_MIN or (spend and not exposed.is_empty()) else null
		Card.Id.GREAT_STITCH:
			var near := Hand._foes(battle, me, true).filter(func(unit: Unit) -> bool:
				return not Statuses.has(unit, Status.Type.SNARE) and _distance_to_side(battle, unit.cell, me) <= unit.move_range() + unit.attack_range())
			return PlayCardAction.new(card) if near.size() >= MASS_MIN - 1 or (spend and not near.is_empty()) else null
		Card.Id.WARCRY:
			var ready := battle.units.filter(func(unit: Unit) -> bool:
				return unit.side == me and battle.can_act(unit) and _fights(battle, unit) and _distance_to_side(battle, unit.cell, foe) <= _reach(unit))
			return PlayCardAction.new(card) if ready.size() >= MASS_MIN or (spend and not ready.is_empty()) else null
		Card.Id.SANCTUM:
			var king := Hand._king_of(battle, me)
			var hurt := 0
			for unit in battle.units:
				if unit.side == me and unit.gap_to(king) <= FieldEffects.AREA_RADIUS:
					hurt += unit.max_hp() - unit.hp
			return PlayCardAction.new(card) if hurt >= 20 or spend else null
	return null


## side の将でない駒の数。
static func _count(battle: Battle, side: Unit.Side) -> int:
	var count := 0
	for unit in battle.units:
		if unit.side == side and unit.kind != UnitKind.Id.KING:
			count += 1
	return count


## 駒 victims に damage ずつ当てたときの値打ち（減る HP の合計と、倒せる駒・将）。合計が least に届かず、倒せる駒もいなければ -INF。
static func _blast_worth(_battle: Battle, victims: Array[Unit], damage: int, least: int) -> float:
	var total := 0
	var kills := 0
	var king := false
	for unit in victims:
		total += mini(damage, unit.hp)
		if damage >= unit.hp:
			kills += 1
		if unit.kind == UnitKind.Id.KING:
			king = true
	if total < least and kills == 0:
		return -INF
	return total + kills * 20.0 + (10.0 if king else 0.0)


## 駆け付け。狙われている味方（将を先に、次に HP の少ない駒）の隣に、前衛を移す。その味方の隣に前衛がもういれば移さない。
static func _interpose(battle: Battle) -> PlayCardAction:
	var me := battle.phase
	var foe := (1 - me) as Unit.Side
	var best: PlayCardAction = null
	var best_value := -INF
	for cell in Hand.targets(battle, Card.Id.INTERPOSE):
		var guard := battle.unit_at(cell)
		if _threatened(battle, guard) and guard.hp * 2 < guard.max_hp():
			continue
		for spot in Hand.spots(battle, Card.Id.INTERPOSE, cell):
			for ward in battle.units:
				if ward.side != me or ward == guard or Combat.distance(ward.cell, spot) != 1 or not _threatened(battle, ward):
					continue
				if Combat.distance(ward.cell, cell) == 1:
					continue
				var value := (100.0 if ward.kind == UnitKind.Id.KING else 0.0) - ward.hp - _distance_to_side(battle, spot, foe)
				if value > best_value:
					best = PlayCardAction.new(Card.Id.INTERPOSE, cell, spot)
					best_value = value
	return best


## 土嚢。狙われている味方（将を先に）の隣の、いちばん近い敵の側のマスに盾を置く。
static func _sandbag(battle: Battle) -> PlayCardAction:
	var me := battle.phase
	var foe := (1 - me) as Unit.Side
	var best := Board.NO_CELL
	var best_value := -INF
	for cell in Hand.targets(battle, Card.Id.SANDBAG):
		var value := -INF
		for unit in battle.units:
			if unit.side != me or Combat.distance(unit.cell, cell) != 1:
				continue
			if not _threatened(battle, unit):
				continue  # 土嚢は味方の道もふさぐので、狙われている味方のそばにだけ置く（札を使い切るときも）
			value = maxf(value, (50.0 if unit.kind == UnitKind.Id.KING else 0.0) + (10.0 if UnitKind.role(unit.kind) != UnitKind.Role.VANGUARD else 0.0))
		if value == -INF:
			continue
		value -= _distance_to_side(battle, cell, foe)
		if value > best_value:
			best = cell
			best_value = value
	return PlayCardAction.new(Card.Id.SANDBAG, best) if best != Board.NO_CELL else null


## 発破。敵だけを巻き込む起爆樽があれば爆発させる。無ければ、相手の盾・煙幕・聖域を消す（spend でなければ、味方の近くのものだけ）。
static func _blast(battle: Battle, spend: bool) -> PlayCardAction:
	var me := battle.phase
	var best := Board.NO_CELL
	var best_value := -INF
	for cell in Hand.targets(battle, Card.Id.BLAST):
		var value := 0.0
		if battle.board.object_at(cell) == MapObject.Type.BARREL:
			for victim in MapObject.blast_victims(battle, cell, me):
				var hurt := float(mini(MapObject.BLAST_DAMAGE, victim.hp)) + (30.0 if victim.hp <= MapObject.BLAST_DAMAGE else 0.0)
				value += -hurt * 1.5 if victim.side == me else (hurt if victim.side != Unit.Side.NEUTRAL else 0.0)
			if value <= 0.0:
				continue
		else:
			var effect := Hand.blasted_effect(battle, cell)  # 発破が消すのは、このマスに掛かる最初の 1 つだけ
			if effect != null:
				for unit in battle.units:
					if unit.side == effect.side and effect.cells.has(unit.cell):
						value += mini(Card.BLAST_DAMAGE, unit.hp) + (30.0 if unit.hp <= Card.BLAST_DAMAGE else 0.0)
			if value <= 0.0 and _distance_to_side(battle, cell, me) > 3 and not spend:
				continue
		if value > best_value:
			best = cell
			best_value = value
	return PlayCardAction.new(Card.Id.BLAST, best) if best != Board.NO_CELL else null


## 札 card の相手に選べるマスのうち、value がいちばん高い所に使う行動。どこも -INF なら null。on_cell なら value にマスを渡さない（撤去）。
static func _on_best(battle: Battle, card: Card.Id, value: Callable, on_cell := false) -> PlayCardAction:
	var best := Board.NO_CELL
	var best_value := -INF
	for cell in Hand.targets(battle, card):
		var found: float = value.call(null) if on_cell else value.call(battle.unit_at(cell))
		if found > best_value:
			best = cell
			best_value = found
	return PlayCardAction.new(card, best) if best != Board.NO_CELL else null


## 押し出し。自分の本陣・拠点・回復の泉に乗っている敵をどかす。札を使い切るときは、味方がいちばん多く隣り合うマスへ寄せる。
static func _shove(battle: Battle, spend: bool) -> PlayCardAction:
	var me := battle.phase
	var board := battle.board
	var best: PlayCardAction = null
	var best_value := -INF
	for cell in Hand.targets(battle, Card.Id.SHOVE):
		var sits := board.hq_owner(cell) == me or cell == board.stronghold_cell or board.object_at(cell) == MapObject.Type.SPRING
		if not sits and not spend:
			continue
		for spot in Hand.spots(battle, Card.Id.SHOVE, cell):
			var value := 100.0 if sits else 0.0
			for unit in battle.units:
				if unit.side == me and Combat.distance(unit.cell, spot) == 1:
					value += 1.0
			if board.terrain_at(spot) == Terrain.Type.FOREST:
				value -= 1.0
			if value > best_value:
				best = PlayCardAction.new(Card.Id.SHOVE, cell, spot)
				best_value = value
	return best


## 引き寄せ・名乗り・ほころび。まだ動いていない味方の手が、合わせて HP に届く敵を、手の届くマスへ動かす（将を先に、次に HP の少ない駒）。
static func _pull(battle: Battle, card: Card.Id) -> PlayCardAction:
	var me := battle.phase
	var best: PlayCardAction = null
	var best_value := -INF
	for cell in Hand.targets(battle, card):
		var target := battle.unit_at(cell)
		for spot in Hand.spots(battle, card, cell):
			var power := 0
			for unit in battle.units:
				if unit.cell == spot:
					continue  # ほころびで入れ替わる味方は、敵のいたマスへ行く
				if unit.side == me and battle.can_act(unit) and _fights(battle, unit) and Combat.distance(unit.cell, spot) <= _reach(unit):
					power += unit.power()
			if power < target.hp:
				continue
			var value := (100.0 if target.kind == UnitKind.Id.KING else 0.0) - target.hp
			if card == Card.Id.RIFT:
				value -= _distance_to_side(battle, cell, me)  # 敵のいたマスへ行く味方が、敵の中に入りすぎない
			if value > best_value:
				best = PlayCardAction.new(card, cell, spot)
				best_value = value
	return best


## 退却・入れ替え・整列。狙われていて HP の少ない味方（将は除く）を、本陣のそば（退却）か、狙われていない元気な味方のマス（入れ替え）か、
## 同じ兵種の味方の隣の、敵からいちばん遠いマス（整列）へ。spend なら、HP の割合の条件をゆるめる。
static func _flee(battle: Battle, card: Card.Id, spend := false) -> PlayCardAction:
	var best: PlayCardAction = null
	var best_value := -INF
	for cell in Hand.targets(battle, card):
		var unit := battle.unit_at(cell)
		if unit.kind == UnitKind.Id.KING or not _threatened(battle, unit):
			continue
		if unit.hp * 100 > unit.max_hp() * (FLEE_HP_PERCENT * 2 if spend else FLEE_HP_PERCENT):
			continue
		for spot in Hand.spots(battle, card, cell):
			var value := 0.0
			if card == Card.Id.SWAP:
				var other := battle.unit_at(spot)
				if other.kind == UnitKind.Id.KING or other.hp * 100 < other.max_hp() * 70:
					continue
				value = other.hp
			else:
				value = _distance_to_side(battle, spot, (1 - unit.side) as Unit.Side)
			value += unit.level * 5
			if value > best_value:
				best = PlayCardAction.new(card, cell, spot)
				best_value = value
	return best


## unit が、このあと攻撃に使える駒か。回復役は除く。将は、ほかに戦う駒がいないときだけ。
static func _fights(battle: Battle, unit: Unit) -> bool:
	if UnitKind.role(unit.kind) == UnitKind.Role.HEALER:
		return false
	if unit.kind != UnitKind.Id.KING:
		return true
	for other in battle.units:
		if other.side == unit.side and other.kind != UnitKind.Id.KING and UnitKind.role(other.kind) != UnitKind.Role.HEALER:
			return false
	return true


## unit が動いてから手の届く歩数（移動力 + 動いたあとの射程）。
static func _reach(unit: Unit) -> int:
	return unit.move_range() + Statuses.stat_after_move(unit, Unit.Stat.ATTACK_RANGE)


## cell から、side の駒のいちばん近い駒までの歩数。
static func _distance_to_side(battle: Battle, cell: Vector2i, side: Unit.Side) -> int:
	var near := _FAR
	for unit in battle.units:
		if unit.side == side:
			near = mini(near, Combat.distance(unit.cell, cell))
	return near


## 相手の駒のどれかが、次の番に unit へ手が届きそうか（歩数だけで見る）。
static func _threatened(battle: Battle, unit: Unit) -> bool:
	for foe in battle.units:
		if foe.side == unit.side or foe.side == Unit.Side.NEUTRAL:
			continue
		if Combat.distance(unit.cell, foe.cell) <= foe.move_range() + foe.attack_range():
			return true
	return false


# ---- 山を組む ----


## 部隊 deck の山（Card.DECK_SIZE 枚）を、CPU の決め方で選ぶ。値打ちの順（RANK）に、その軍の一覧にあり、部隊に合う札を選ぶ。
## 部隊の中身だけで決まる（乱数は使わない）。
static func choose_cards(deck: Deck) -> Array[int]:
	var pool := Card.pool(deck.army)
	var cards: Array[int] = []
	for card: Card.Id in RANK:
		if cards.size() >= Card.DECK_SIZE:
			break
		if pool.has(card) and _fits(card, deck):
			cards.append(card)
	return cards


## 部隊 deck の必殺の札（Card.SPECIAL_COUNT 枚）を、CPU の決め方で選ぶ（SPECIAL_RANK の順に、その軍のもの）。
static func choose_specials(deck: Deck) -> Array[int]:
	var own := Card.specials_of(deck.army)
	var cards: Array[int] = []
	for card: Card.Id in SPECIAL_RANK:
		if cards.size() < Card.SPECIAL_COUNT and own.has(card):
			cards.append(card)
	return cards


## 部隊 deck の山を、Card.DECK_SIZE 枚にそろえる。部隊が選んだ札（その軍の一覧にあり、重ならないもの。前から DECK_SIZE 枚まで）を残し、
## 足りないぶんを CPU の決め方（choose_cards の順）で足す。部隊が何も選んでいなければ choose_cards と同じ。
static func fill(deck: Deck) -> Array[int]:
	return _filled(deck.cards, Card.pool(deck.army), choose_cards(deck), Card.DECK_SIZE)


## 部隊 deck の必殺の札を、Card.SPECIAL_COUNT 枚にそろえる（fill と同じ決め方）。
static func fill_specials(deck: Deck) -> Array[int]:
	return _filled(deck.specials, Card.specials_of(deck.army), choose_specials(deck), Card.SPECIAL_COUNT)


## 部隊 deck の山を、選べる札 pool（ストーリーの決まりで解放した札）だけで、Card.DECK_SIZE 枚（pool が少なければ、その枚数）にそろえる。
## 部隊が選んだ札のうち pool にあるものを残し、足りないぶんを CPU の決め方の順（choose_cards の順のうち pool にあるもの）で足す。
static func fill_within(deck: Deck, pool: Array[int]) -> Array[int]:
	var order: Array[int] = []
	for card: Card.Id in RANK:
		if pool.has(card) and _fits(card, deck):
			order.append(card)
	return _filled(deck.cards, pool, order, Card.DECK_SIZE)


## 部隊 deck の必殺の札を、選べる札 pool だけで、Card.SPECIAL_COUNT 枚（pool が少なければ、その枚数）にそろえる（fill_within と同じ決め方）。
static func fill_specials_within(deck: Deck, pool: Array[int]) -> Array[int]:
	var order: Array[int] = []
	for card: Card.Id in SPECIAL_RANK:
		if pool.has(card):
			order.append(card)
	return _filled(deck.specials, pool, order, Card.SPECIAL_COUNT)


static func _filled(chosen: Array[int], pool: Array[int], order: Array[int], count: int) -> Array[int]:
	var cards: Array[int] = []
	for card: int in chosen:
		if cards.size() < count and pool.has(card) and not cards.has(card):
			cards.append(card)
	for card: int in order + pool:
		if cards.size() >= count:
			break
		if not cards.has(card):
			cards.append(card)
	return cards


## 札 card が、部隊 deck に合うか（駒が 4 体より少ない部隊は入れ替えを持たない。後衛のいない部隊は観測を、前衛のいない部隊は駆け付けと名乗りを持たない）。
static func _fits(card: Card.Id, deck: Deck) -> bool:
	match card:
		Card.Id.SWAP:
			return deck.entries.size() >= 4
		Card.Id.SPOTTER:
			return _has_role(deck, UnitKind.Role.REARGUARD)
		Card.Id.INTERPOSE, Card.Id.CHALLENGE:
			return _has_role(deck, UnitKind.Role.VANGUARD)
	return true


static func _has_role(deck: Deck, role: UnitKind.Role) -> bool:
	for entry in deck.entries:
		if UnitKind.role(entry.kind) == role:
			return true
	return false
