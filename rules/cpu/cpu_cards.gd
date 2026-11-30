class_name CpuCards
extends RefCounted
## CPU の手札（選べる決まり OptionalRules.HAND。docs/hand-cards.md の「CPU」）。札を使うか、番の終わりに何を捨てるか、山に何を選ぶか。
##
## 札ごとの単純な決まりで選ぶ（複製の上で読み比べない）。対戦の状態は変えない。乱数は使わない。
## 見るのは自分の手札と、相手の手札・山・捨て札の枚数だけ（相手の手札の中身と、山の並びは読まない）。
## CpuPlayer が、駒を動かす前（行動の途中の駒がいないとき）に毎回 pick を聞き、全員が動いたら finish を聞く。

# ---- 調整値 ----

## 札の値打ちの順（前ほど高い）。番の終わりに捨てる札は、後ろから選ぶ。山を組むとき（choose_cards）も、この順に選ぶ。
const RANK: Array[Card.Id] = [
	Card.Id.SNARE, Card.Id.PULL, Card.Id.SHOVE, Card.Id.STRIP, Card.Id.READY, Card.Id.TRAIN, Card.Id.SEAL,
	Card.Id.RETREAT, Card.Id.SAP, Card.Id.SURGE, Card.Id.RESTOCK, Card.Id.DISRUPT, Card.Id.SWAP, Card.Id.CLEAR,
	Card.Id.FLOOD, Card.Id.CLEANSE, Card.Id.KEEP, Card.Id.SALVAGE, Card.Id.RECYCLE, Card.Id.REDRAW, Card.Id.ECHO,
]
## 山が 0 枚の番の始めに選ぶとき（choose_pile）: 将のダメージ 1 の重み（狙われているとき・HP が半分以下のときは掛ける）、
## 再構築で山に戻る札 1 枚の値打ち、引かない側で味方が倒れるときの 1 体の重み。
const KING_WEIGHT := 1.0
const KING_DANGER := 2.5
const REBUILD_CARD_VALUE := 1.5
const FALL_WEIGHT := 12.0
## 退却・入れ替えで逃がす、残りの HP の割合（%）。
const FLEE_HP_PERCENT := 40
## 消沈を使う、相手のゲージ（これ以上たまっていたら）。
const SAP_AT := 700
const _FAR := 9999


## いまのフェーズのプレイヤーが、駒を動かす前に使う札。使わなければ null。返す行動は Battle.can_apply が受け付ける。
static func pick(battle: Battle) -> BattleAction:
	if not Hand.can_play_now(battle):
		return null
	return _first_play(battle, false)


## 全員が動いたあと（CpuPlayer が、フェーズを終える前に聞く）。残った札を使うか、構えるか、捨てる札を選んでフェーズを終える。
static func finish(battle: Battle) -> BattleAction:
	if not Hand.can_play_now(battle):
		return end_action(battle)
	var play := _first_play(battle, true)
	if play != null:
		return play
	var hand := Hand.of(battle, battle.phase)
	if Hand.discards_needed(battle) > 0:
		if hand.has(Card.Id.KEEP) and Hand.can_play(battle, Card.Id.KEEP):
			return PlayCardAction.new(Card.Id.KEEP)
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
		Card.Id.SHOVE:
			return _shove(battle, spend)
		Card.Id.PULL:
			return _pull(battle)
		Card.Id.STRIP:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var worth := 0.0
				if Statuses.has(unit, Status.Type.BARRIER) or Statuses.has(unit, Status.Type.AIM):
					worth += 10.0
				if Statuses.has(unit, Status.Type.ASSAULT):
					worth += 6.0
				if worth == 0.0 and not spend:
					return -INF
				return worth + (5.0 if unit.kind == UnitKind.Id.KING else 0.0))
		Card.Id.READY:
			return _on_best(battle, card, func(unit: Unit) -> float:
				if unit.acted or (unit.skill_cooldown < 2 and not spend):
					return -INF
				return unit.skill_cooldown)
		Card.Id.TRAIN:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var ups := unit.experience + Card.TRAIN_EXPERIENCE >= Growth.EXPERIENCE_PER_LEVEL
				if not ups and not spend:
					return -INF
				return (10.0 if ups else 0.0) + unit.level + (2.0 if not unit.acted else 0.0))
		Card.Id.SEAL:
			return _on_best(battle, card, func(unit: Unit) -> float:
				if unit.skill_cooldown > 0 and not spend:
					return -INF
				var near := _distance_to_side(battle, unit.cell, me)
				if near > unit.move_range() + unit.attack_range() + 3:
					return -INF
				return -unit.skill_cooldown - near * 0.1)
		Card.Id.RETREAT:
			return _flee(battle, card)
		Card.Id.SWAP:
			return _flee(battle, card)
		Card.Id.SAP:
			return PlayCardAction.new(card) if Ults.gauge(battle, foe) >= SAP_AT or spend else null
		Card.Id.SURGE:
			var ready := Ults.gauge(battle, me) + Card.SURGE_GAUGE >= Ults.GAUGE_MAX
			return PlayCardAction.new(card) if ready or spend else null
		Card.Id.RESTOCK:
			if Hand.pile_left(battle, me) < Card.RESTOCK_DRAW:
				return null  # 山切れを自分から起こさない
			return PlayCardAction.new(card) if Hand.of(battle, me).size() <= 2 or spend else null
		Card.Id.DISRUPT:
			return PlayCardAction.new(card)
		Card.Id.FLOOD:
			return PlayCardAction.new(card) if Hand.pile_left(battle, foe) < Card.FLOOD_DRAW else null  # 相手の山切れを起こすときだけ
		Card.Id.CLEAR:
			return _on_best(battle, card, func(_unit: Unit) -> float: return 0.0, true)
		Card.Id.CLEANSE:
			return _on_best(battle, card, func(unit: Unit) -> float:
				if unit.acted and not spend:
					return -INF
				return unit.power())
		Card.Id.KEEP:
			return null  # finish が、捨てる前に使う
		Card.Id.SALVAGE:
			var top: int = Hand.discards_of(battle, me).back()
			return PlayCardAction.new(card) if RANK.find(top) < RANK.find(Card.Id.SALVAGE) else null
		Card.Id.RECYCLE:
			return PlayCardAction.new(card) if Hand.pile_left(battle, me) <= 1 and Hand.discards_of(battle, me).size() >= 3 else null
		Card.Id.REDRAW:
			return PlayCardAction.new(card) if spend and Hand.pile_left(battle, me) >= Hand.of(battle, me).size() - 1 else null
		Card.Id.ECHO:
			return _on_best(battle, card, func(unit: Unit) -> float:
				var damage := Hand.echo_damage(battle, me)
				if damage < unit.hp and damage < 8 and not spend:
					return -INF
				return (100.0 if damage >= unit.hp else 0.0) + (50.0 if unit.kind == UnitKind.Id.KING else 0.0) + mini(damage, unit.hp))
	return null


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


## 引き寄せ。まだ動いていない味方の手が、合わせて HP に届く敵を、手の届くマスへ引き寄せる（将を先に、次に HP の少ない駒）。
static func _pull(battle: Battle) -> PlayCardAction:
	var me := battle.phase
	var best: PlayCardAction = null
	var best_value := -INF
	for cell in Hand.targets(battle, Card.Id.PULL):
		var target := battle.unit_at(cell)
		for spot in Hand.spots(battle, Card.Id.PULL, cell):
			var power := 0
			for unit in battle.units:
				if unit.side == me and battle.can_act(unit) and _fights(battle, unit) and Combat.distance(unit.cell, spot) <= _reach(unit):
					power += unit.power()
			if power < target.hp:
				continue
			var value := (100.0 if target.kind == UnitKind.Id.KING else 0.0) - target.hp
			if value > best_value:
				best = PlayCardAction.new(Card.Id.PULL, cell, spot)
				best_value = value
	return best


## 退却・入れ替え。狙われていて HP の少ない味方（将は除く）を、本陣のそば（退却）か、狙われていない元気な味方のマス（入れ替え）へ。
static func _flee(battle: Battle, card: Card.Id) -> PlayCardAction:
	var best: PlayCardAction = null
	var best_value := -INF
	for cell in Hand.targets(battle, card):
		var unit := battle.unit_at(cell)
		if unit.kind == UnitKind.Id.KING or not _threatened(battle, unit):
			continue
		if unit.hp * 100 > unit.max_hp() * FLEE_HP_PERCENT:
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


## 部隊 deck の山（Card.DECK_SIZE 枚）を、CPU の決め方で選ぶ。値打ちの順（RANK）に、部隊に合わない札を飛ばして選ぶ。
## 部隊の中身だけで決まる（乱数は使わない）。
static func choose_cards(deck: Deck) -> Array[int]:
	var cards: Array[int] = []
	for card: Card.Id in RANK:
		if cards.size() >= Card.DECK_SIZE:
			break
		if _fits(card, deck):
			cards.append(card)
	return cards


## 部隊 deck の山を、Card.DECK_SIZE 枚にそろえる。部隊が選んだ札（一覧にあり、重ならないもの。前から DECK_SIZE 枚まで）を残し、
## 足りないぶんを CPU の決め方（choose_cards の順）で足す。部隊が何も選んでいなければ choose_cards と同じ。
static func fill(deck: Deck) -> Array[int]:
	var cards: Array[int] = []
	for card: int in deck.cards:
		if cards.size() < Card.DECK_SIZE and Card.Id.values().has(card) and not cards.has(card):
			cards.append(card)
	var order: Array[int] = choose_cards(deck)
	for card: int in RANK:
		order.append(card)
	for card: int in order:
		if cards.size() >= Card.DECK_SIZE:
			break
		if not cards.has(card):
			cards.append(card)
	return cards


## 札 card が、部隊 deck に合うか（駒が 4 体より少ない部隊は入れ替えを持たない。温存・回収・再編・引き直しは、CPU の山には入れない）。
static func _fits(card: Card.Id, deck: Deck) -> bool:
	match card:
		Card.Id.SWAP:
			return deck.entries.size() >= 4
		Card.Id.KEEP, Card.Id.SALVAGE, Card.Id.RECYCLE, Card.Id.REDRAW:
			return false
	return true
