class_name Hand
extends RefCounted
## 手札（選べる決まり OptionalRules.HAND。docs/hand-cards.md）。札を配る・引く・使う・捨てる処理。
##
## 状態は対戦が持つ（Battle.hand_on、hands、piles、discards、keep_bonus、braces）。ここの問い合わせは状態を変えない。
## 状態を変えるのは arm（対戦を作るとき）、start_phase（EndPhaseAction が呼ぶ）、end_phase（EndPhaseAction が呼ぶ）、
## play（PlayCardAction が呼ぶ）、brace（BraceAction が呼ぶ）。
##
## - 山は部隊ごとの 7 枚（Deck.cards）。対戦の種で混ぜる（対戦の乱数 Battle.rng は進めない）
## - 始めに START_CARDS 枚。自分の番の始めに DRAW_PER_PHASE 枚引く
## - 札は、自分の番に何枚でも使える。駒の行動は使わない。行動の途中の駒がいる間は使えない
## - 番の途中は何枚でも持てる。番を終えるとき、KEEP 枚（温存で増える）を超えたぶんを選んで捨てる
## - 札を 1 枚捨てて、味方 1 体に構えを付けられる（番に BRACE_PER_PHASE 回）
## - 番の始めに山が 0 枚なら、再構築する（軽いペナルティ）か、引かずに重いペナルティを受けるかを選ぶ（choose_pile）
## - 脅威範囲と CPU の危険の読みは、相手の手札を数えない

# ---- 調整値 ----

## 始めの手札の枚数、自分の番の始めに引く枚数。
const START_CARDS := 3
const DRAW_PER_PHASE := 1
## 番を終えるときに持っていられる枚数。
const KEEP := 3
## 札を捨てて構えを付けられる回数（1 つの番に）と、構えで減る受ける攻撃のダメージ。
const BRACE_PER_PHASE := 1
const BRACE_GUARD := 1
## 構えの残りのターン数（次の自分の番の始めに外れる）。
const BRACE_TURNS := 1
## 番の始めに山が 0 枚のとき（choose_pile）: 再構築を選ぶと将が受けるダメージ（軽い。将に集まる）と、
## 再構築せずに引くと、将のほかの味方の全員が受けるダメージ（重い。散る。何も引けない）。
const REBUILD_DAMAGE := 5
const NO_DRAW_DAMAGE := 3


## 対戦に手札を付ける（MatchSetup.create_battle が、軍を置いたあとに呼ぶ）。decks はプレイヤーごとの山の中身（Card.Id の並び）。
## 山を混ぜ、始めの手札を配る。出来事は無い。
static func arm(battle: Battle, decks: Array, battle_seed: int) -> void:
	battle.hand_on = true
	battle.hand_seed = battle_seed
	for side: Unit.Side in [Unit.Side.PLAYER1, Unit.Side.PLAYER2]:
		var pile: Array[int] = []
		pile.assign(decks[side])
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([&"hand", battle_seed, side])
		_mix(pile, rng)
		battle.piles[side] = pile
		battle.hands[side] = []
		battle.discards[side] = []
		battle.keep_bonus[side] = 0
		battle.braces[side] = 0
		battle.reshuffles[side] = 0
		for i in START_CARDS:
			if not battle.piles[side].is_empty():
				battle.hands[side].append(battle.piles[side].pop_back())


static func _mix(pile: Array, rng: RandomNumberGenerator) -> void:
	for i in range(pile.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: int = pile[i]
		pile[i] = pile[j]
		pile[j] = held


## side が count 枚引く（札の効果で引く・引かせる）。山にあるぶんだけ引き、山が尽きたら、それ以上は引かない（ペナルティも無い）。
## 引いた札ごとに CardDrawnEvent。
static func draw(battle: Battle, side: Unit.Side, count: int) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	for i in count:
		if battle.piles[side].is_empty():
			break
		var card: int = battle.piles[side].pop_back()
		battle.hands[side].append(card)
		events.append(CardDrawnEvent.new(side, card as Card.Id, battle.hands[side].size(), battle.piles[side].size()))
	return events


static func _king_of(battle: Battle, side: Unit.Side) -> Unit:
	for unit in battle.units:
		if unit.side == side and unit.kind == UnitKind.Id.KING:
			return unit
	return null


## 手札を除く捨て札を全部、山に戻して混ぜる。混ぜ方は対戦の種と、その陣営の何度目の再構築かで決まる（対戦の乱数 Battle.rng は進めない）。
static func _reshuffle(battle: Battle, side: Unit.Side, why: PileShuffledEvent.Reason) -> PileShuffledEvent:
	battle.piles[side].append_array(battle.discards[side])
	battle.discards[side] = []
	battle.reshuffles[side] += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([&"rebuild", battle.hand_seed, side, battle.reshuffles[side]])
	_mix(battle.piles[side], rng)
	return PileShuffledEvent.new(side, battle.piles[side].size(), why)


## 番の始めに山が 0 枚だったプレイヤー（Battle.pile_choice）が、山をどうするかを選ぶ（PileChoiceAction）。
## rebuild: 再構築（PileShuffledEvent）、将が REBUILD_DAMAGE（HandDamagedEvent。REBUILD）、DRAW_PER_PHASE 枚引く。
## でなければ: 何も引かず、将のほかの味方の全員が NO_DRAW_DAMAGE（駒の番号の順に HandDamagedEvent。NO_DRAW。同時に当たり、倒れた駒はそのあとに取り除く）。
static func choose_pile(battle: Battle, rebuild: bool) -> Array[BattleEvent]:
	var side := battle.phase
	battle.pile_choice = -1
	var events: Array[BattleEvent] = []
	var victims: Array[Unit] = []
	var amount := NO_DRAW_DAMAGE
	var why := HandDamagedEvent.Reason.NO_DRAW
	if rebuild:
		events.append(_reshuffle(battle, side, PileShuffledEvent.Reason.REBUILD))
		var king := _king_of(battle, side)
		if king != null:
			victims.append(king)
		amount = REBUILD_DAMAGE
		why = HandDamagedEvent.Reason.REBUILD
	else:
		for unit in battle.units:
			if unit.side == side and unit.kind != UnitKind.Id.KING:
				victims.append(unit)
	events.append_array(_hurt(battle, side, victims, amount, why))
	if rebuild and not battle.is_over():
		events.append_array(draw(battle, side, DRAW_PER_PHASE))
	return events


## victims に amount のダメージ（Hit を通す。同時に当たり、倒れた駒はそのあとに取り除く）。
static func _hurt(battle: Battle, side: Unit.Side, victims: Array[Unit], amount: int, why: HandDamagedEvent.Reason) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	var after: Array[BattleEvent] = []
	for victim in victims:
		var hit := Hit.resolve(null, victim, amount, UnitDamagedEvent.Cause.HAND)
		after.append_array(hit.apply())
		events.append(HandDamagedEvent.new(side, why, hit))
	events.append_array(after)
	for victim in victims:
		if victim.hp == 0 and battle.units.has(victim):
			events.append_array(battle.remove_unit(victim, null))
	return events


## 再構築を選んだとき・選ばなかったときに受けるダメージの合計（CPU と画面の窓が読む）。[再構築, 引かない]。
static func pile_costs(battle: Battle, side: Unit.Side) -> Array[int]:
	var spread := 0
	for unit in battle.units:
		if unit.side == side and unit.kind != UnitKind.Id.KING:
			spread += mini(unit.hp, NO_DRAW_DAMAGE)
	var king := _king_of(battle, side)
	return [mini(king.hp, REBUILD_DAMAGE) if king != null else 0, spread]


## side のフェーズの始め（EndPhaseAction が、必殺技のゲージのあとに呼ぶ）。構えた数と温存を戻し、DRAW_PER_PHASE 枚引く。
static func start_phase(battle: Battle, side: Unit.Side) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if not battle.hand_on or side == Unit.Side.NEUTRAL:
		return events
	battle.braces[side] = 0
	battle.keep_bonus[side] = 0
	if battle.piles[side].is_empty():
		# 山が 0 枚: 捨て札があれば、再構築するかを選ぶまで待つ（choose_pile）。捨て札も無ければ（札が全部手にある）、引けないだけ。
		if not battle.discards[side].is_empty():
			battle.pile_choice = side
			events.append(PileChoiceOfferedEvent.new(side, battle.discards[side].size()))
		return events
	return draw(battle, side, DRAW_PER_PHASE)


## いまのフェーズのプレイヤーが、番を終えるときに持っていられる枚数。
static func keep_of(battle: Battle, side: Unit.Side) -> int:
	return KEEP + battle.keep_bonus[side]


## いまのフェーズのプレイヤーが、番を終えるときに捨てる枚数。手札が入でなければ 0。
static func discards_needed(battle: Battle) -> int:
	if not battle.hand_on or battle.phase == Unit.Side.NEUTRAL:
		return 0
	return maxi(0, battle.hands[battle.phase].size() - keep_of(battle, battle.phase))


## 番を終えるときに捨てる札 cards（Card.Id の並び）が、決まりに合うか（ちょうど discards_needed 枚で、どれも手にある）。
static func can_end_with(battle: Battle, cards: Array[int]) -> bool:
	if cards.size() != discards_needed(battle):
		return false
	if cards.is_empty():
		return true
	var left: Array = battle.hands[battle.phase].duplicate()
	for card in cards:
		if not left.has(card):
			return false
		left.erase(card)
	return true


## 番を終えるときに捨てる札（EndPhaseAction が、フェーズを終える前に呼ぶ）。捨てた札ごとに CardDiscardedEvent。
static func end_phase(battle: Battle, cards: Array[int]) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	for card in cards:
		events.append(_discard(battle, battle.phase, card, CardDiscardedEvent.Reason.TURN_END))
	return events


static func _discard(battle: Battle, side: Unit.Side, card: int, why: CardDiscardedEvent.Reason) -> CardDiscardedEvent:
	battle.hands[side].erase(card)
	battle.discards[side].append(card)
	return CardDiscardedEvent.new(side, card as Card.Id, why, battle.hands[side].size(), battle.discards[side].size())


## side の手札（Card.Id の並び。手に入れた順）。
static func of(battle: Battle, side: Unit.Side) -> Array[int]:
	var cards: Array[int] = []
	if battle.hand_on and side < battle.hands.size():
		cards.assign(battle.hands[side])
	return cards


## side の山の残りの枚数。
static func pile_left(battle: Battle, side: Unit.Side) -> int:
	return battle.piles[side].size() if battle.hand_on and side < battle.piles.size() else 0


## side の捨て札（捨てた順。最後がいちばん上）。
static func discards_of(battle: Battle, side: Unit.Side) -> Array[int]:
	var cards: Array[int] = []
	if battle.hand_on and side < battle.discards.size():
		cards.assign(battle.discards[side])
	return cards


## いまのフェーズのプレイヤーが、いま札を使える・捨てられる状態か（どの札かは見ない）。
static func can_play_now(battle: Battle) -> bool:
	if not battle.hand_on or battle.is_over() or battle.phase == Unit.Side.NEUTRAL or battle.pile_choice != -1:
		return false
	return battle.acting_unit_id == 0 and battle.evolving_unit() == null


## いまのフェーズのプレイヤーが、札 card をいま使えるか（手にあり、相手に選べるものが 1 つはある）。
static func can_play(battle: Battle, card: Card.Id) -> bool:
	if not can_play_now(battle) or not battle.hands[battle.phase].has(card):
		return false
	if Card.aim(card) != Card.Aim.NONE:
		return not targets(battle, card).is_empty()
	var me := battle.phase
	var foe := _foe(me)
	match card:
		Card.Id.SALVAGE, Card.Id.RECYCLE:
			return not battle.discards[me].is_empty()
		Card.Id.DISRUPT:
			return not battle.hands[foe].is_empty()
		Card.Id.REDRAW:
			return battle.hands[me].size() > 1
		Card.Id.SURGE:
			return Ults.of(battle, me) != null and Ults.gauge(battle, me) < Ults.GAUGE_MAX
		Card.Id.SAP:
			return Ults.gauge(battle, foe) > 0
	return true


static func _foe(side: Unit.Side) -> Unit.Side:
	return Unit.Side.PLAYER2 if side == Unit.Side.PLAYER1 else Unit.Side.PLAYER1


## いまのフェーズのプレイヤーが、札 card の相手に選べるマス。上の行から、左の列から。相手を選ばない札では空。
## 駒を選ぶ札は、その駒のマス。撤去は、消せる効果のあるマス全部。
static func targets(battle: Battle, card: Card.Id) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if battle.phase == Unit.Side.NEUTRAL:
		return cells
	match Card.aim(card):
		Card.Aim.NONE:
			return cells
		Card.Aim.CELL:
			for effect in battle.board.field_effects:
				if _clearable(battle, effect):
					for cell in effect.cells:
						if not cells.has(cell):
							cells.append(cell)
		_:
			for unit in battle.units:
				if _suits(battle, card, unit):
					cells.append(unit.cell)
	cells.sort_custom(Board.in_reading_order)
	return cells


static func _clearable(battle: Battle, effect: FieldEffect) -> bool:
	return effect.side != battle.phase and effect.side != Unit.Side.NEUTRAL and effect.type in [
		FieldEffect.Type.BARRICADE, FieldEffect.Type.SMOKE, FieldEffect.Type.SANCTUARY,
	]


## 札 card で外す良い状態・悪い状態。
const GOOD_STATUSES: Array[Status.Type] = [
	Status.Type.BARRIER, Status.Type.AIM, Status.Type.ASSAULT, Status.Type.RESOLVE, Status.Type.BRACE,
]
const BAD_STATUSES: Array[Status.Type] = [Status.Type.SNARE, Status.Type.FATIGUE]


static func _has_any(unit: Unit, types: Array[Status.Type]) -> bool:
	for type in types:
		if Statuses.has(unit, type):
			return true
	return false


static func _suits(battle: Battle, card: Card.Id, unit: Unit) -> bool:
	var side := battle.phase
	if Card.aims_at_foe(card):
		if unit.side == side or unit.side == Unit.Side.NEUTRAL:
			return false
	elif unit.side != side:
		return false
	match card:
		Card.Id.SHOVE:
			return _near_friend(battle, unit.cell, side, 1) and not spots(battle, card, unit.cell).is_empty()
		Card.Id.PULL:
			return not _near_friend(battle, unit.cell, side, 1) and not spots(battle, card, unit.cell).is_empty()
		Card.Id.SWAP, Card.Id.RETREAT:
			return not unit.is_rooted() and not spots(battle, card, unit.cell).is_empty()
		Card.Id.SNARE:
			return not Statuses.has(unit, Status.Type.SNARE) and unit.kind != UnitKind.Id.KING
		Card.Id.SEAL:
			return Skills.of(unit) != null
		Card.Id.READY:
			return Skills.of(unit) != null and unit.skill_cooldown > 0
		Card.Id.STRIP:
			return _has_any(unit, GOOD_STATUSES)
		Card.Id.CLEANSE:
			return _has_any(unit, BAD_STATUSES)
		Card.Id.TRAIN:
			return Growth.can_grow(unit) and not unit.evolution_ready
		Card.Id.ECHO:
			return echo_damage(battle, side) > 0
	return false


## 残響のダメージ（いまの捨て札の枚数 × ECHO_DAMAGE）。
static func echo_damage(battle: Battle, side: Unit.Side) -> int:
	return battle.discards[side].size() * Card.ECHO_DAMAGE


## side の駒が、cell から reach 歩以内にいるか。
static func _near_friend(battle: Battle, cell: Vector2i, side: Unit.Side, reach: int) -> bool:
	for unit in battle.units:
		if unit.side == side and unit.cell != cell and Combat.distance(unit.cell, cell) <= reach:
			return true
	return false


static func _open(battle: Battle, cell: Vector2i) -> bool:
	return battle.board.is_walkable(cell) and battle.unit_at(cell) == null


## 駒を動かす札（Card.Aim.UNIT_THEN_CELL）で、target の駒を動かせる先のマス。上の行から、左の列から。ほかの札では空。
## 押し出しは隣の 4 マス、引き寄せは味方の隣の PULL_RANGE 歩以内、入れ替えは SWAP_RANGE 歩以内の味方のマス、
## 退却は自分の本陣の隣の、駒が立てる空いたマス。
static func spots(battle: Battle, card: Card.Id, target: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var side := battle.phase
	match card:
		Card.Id.SHOVE:
			cells = _ring(battle, target, 1)
		Card.Id.PULL:
			for cell in _ring(battle, target, Card.PULL_RANGE):
				if _near_friend(battle, cell, side, 1):
					cells.append(cell)
		Card.Id.RETREAT:
			if side < battle.board.hq_cells.size():
				for cell in _ring(battle, battle.board.hq_cells[side], 1):
					if cell != target:
						cells.append(cell)
		Card.Id.SWAP:
			var mover := battle.unit_at(target)
			for unit in battle.units:
				if unit != mover and unit.side == side and not unit.is_rooted():
					if Combat.distance(unit.cell, target) <= Card.SWAP_RANGE:
						cells.append(unit.cell)
	cells.sort_custom(Board.in_reading_order)
	return cells


## center から reach 歩以内（center は除く）の、駒が立てる空いたマス。
static func _ring(battle: Battle, center: Vector2i, reach: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var steps := absi(dx) + absi(dy)
			var cell := center + Vector2i(dx, dy)
			if steps > 0 and steps <= reach and _open(battle, cell):
				cells.append(cell)
	return cells


## いまのフェーズのプレイヤーが、札 card を target（と spot）に使えるか（PlayCardAction が受け付けるか）。
static func can_play_at(battle: Battle, card: Card.Id, target: Vector2i, spot: Vector2i) -> bool:
	if not can_play(battle, card):
		return false
	match Card.aim(card):
		Card.Aim.NONE:
			return true
		Card.Aim.UNIT, Card.Aim.CELL:
			return targets(battle, card).has(target)
	return targets(battle, card).has(target) and spots(battle, card, target).has(spot)


## いまのフェーズのプレイヤーが札を使う（使えるかどうかは呼ぶ側が確かめる）。起きたことを返す。
## CardPlayedEvent、札の効果のイベントの順。使った札は、効果のあとに捨て札へ（回収・再編は、捨て札にも行かずに無くなる）。
static func play(battle: Battle, card: Card.Id, target: Vector2i, spot: Vector2i) -> Array[BattleEvent]:
	var me := battle.phase
	var foe := _foe(me)
	battle.hands[me].erase(card)
	var aim := Card.aim(card)
	var unit := battle.unit_at(target) if aim == Card.Aim.UNIT or aim == Card.Aim.UNIT_THEN_CELL else null
	var events: Array[BattleEvent] = [
		CardPlayedEvent.new(me, card, unit.id if unit != null else 0, target, spot, battle.hands[me].size())
	]
	match card:
		Card.Id.SHOVE, Card.Id.PULL:
			unit.cell = spot
			events.append(UnitPushedEvent.new(unit.id, target, spot))
			events.append_array(Statuses.displace(unit))
		Card.Id.RETREAT:
			unit.cell = spot
			events.append(UnitTeleportedEvent.new(unit.id, target, spot))
			events.append_array(Statuses.displace(unit))
		Card.Id.SWAP:
			var other := battle.unit_at(spot)
			unit.cell = spot
			other.cell = target
			events.append(UnitsSwappedEvent.new(unit.id, target, other.id, spot))
			events.append_array(Statuses.displace(unit))
			events.append_array(Statuses.displace(other))
		Card.Id.SNARE:
			events.append(Statuses.add(unit, Status.Type.SNARE, Card.SNARE_TURNS))
		Card.Id.CLEAR:
			for effect in battle.board.field_effects:
				if _clearable(battle, effect) and effect.cells.has(target):
					battle.board.remove_field_effect(effect)
					events.append(FieldEffectRemovedEvent.new(effect, FieldEffectRemovedEvent.Reason.DISPELLED))
					break
		Card.Id.RESTOCK:
			events.append_array(draw(battle, me, Card.RESTOCK_DRAW))
		Card.Id.FLOOD:
			events.append_array(draw(battle, foe, Card.FLOOD_DRAW))
		Card.Id.SALVAGE:
			var back: int = battle.discards[me].pop_back()
			battle.hands[me].append(back)
			events.append(CardDrawnEvent.new(me, back as Card.Id, battle.hands[me].size(), battle.piles[me].size(), true))
		Card.Id.DISRUPT:
			events.append(_discard(battle, foe, battle.hands[foe].back(), CardDiscardedEvent.Reason.DISRUPTED))
		Card.Id.REDRAW:
			var count: int = battle.hands[me].size()
			for held: int in battle.hands[me].duplicate():
				events.append(_discard(battle, me, held, CardDiscardedEvent.Reason.REDRAWN))
			events.append_array(draw(battle, me, count))
		Card.Id.RECYCLE:
			events.append(_reshuffle(battle, me, PileShuffledEvent.Reason.RECYCLE))
		Card.Id.ECHO:
			var echo: Array[Unit] = [unit]
			events.append_array(_hurt(battle, me, echo, echo_damage(battle, me), HandDamagedEvent.Reason.ECHO))
		Card.Id.KEEP:
			battle.keep_bonus[me] += Card.KEEP_BONUS
		Card.Id.SEAL:
			unit.skill_cooldown += Card.SEAL_TURNS
			events.append(SkillSealedEvent.new(unit.id, unit.skill_cooldown))
		Card.Id.READY:
			unit.skill_cooldown = 0
			events.append(SkillReadyEvent.new(unit.id, Skills.of(unit).id()))
		Card.Id.STRIP:
			for type in GOOD_STATUSES:
				if Statuses.has(unit, type):
					events.append(Statuses.remove(unit, type, StatusRemovedEvent.Reason.DISPELLED))
		Card.Id.CLEANSE:
			for type in BAD_STATUSES:
				if Statuses.has(unit, type):
					events.append(Statuses.remove(unit, type, StatusRemovedEvent.Reason.DISPELLED))
		Card.Id.SURGE:
			Ults.charge(battle, me, Card.SURGE_GAUGE)
		Card.Id.SAP:
			battle.ult_gauge[foe] = maxi(0, battle.ult_gauge[foe] - Card.SAP_GAUGE)
		Card.Id.TRAIN:
			events.append_array(Growth.gain(unit, Card.TRAIN_EXPERIENCE, ExperienceGainedEvent.Reason.CARD))
	if not Card.leaves_game(card):
		battle.discards[me].append(card)  # 効果のあと（山切れで混ぜる捨て札に、いま使っている札は入らない）
	return events


# ---- 構え（札を捨てる） ----


## いまのフェーズのプレイヤーが、いま構えを選び始められるか（札を使える時で、手札が 1 枚以上あり、この番にまだ構えていない）。
## 画面の「構え」のボタンが、これで押せるかを決める。
static func can_brace_now(battle: Battle) -> bool:
	return can_play_now(battle) and not battle.hands[battle.phase].is_empty() and battle.braces[battle.phase] < BRACE_PER_PHASE


## いまのフェーズのプレイヤーが、札 card を捨てて target の味方に構えを付けられるか（BraceAction が受け付けるか）。
static func can_brace(battle: Battle, card: Card.Id, target: Vector2i) -> bool:
	return can_brace_now(battle) and battle.hands[battle.phase].has(card) and brace_targets(battle).has(target)


## 構えを付けられる味方のマス（構えの付いていない味方。将も）。上の行から、左の列から。
static func brace_targets(battle: Battle) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not battle.hand_on or battle.phase == Unit.Side.NEUTRAL:
		return cells
	for unit in battle.units:
		if unit.side == battle.phase and not Statuses.has(unit, Status.Type.BRACE):
			cells.append(unit.cell)
	cells.sort_custom(Board.in_reading_order)
	return cells


## 札 card を捨てて、target の味方に構えを付ける。CardDiscardedEvent、StatusAppliedEvent の順。
static func brace(battle: Battle, card: Card.Id, target: Vector2i) -> Array[BattleEvent]:
	var me := battle.phase
	battle.braces[me] += 1
	var events: Array[BattleEvent] = [_discard(battle, me, card, CardDiscardedEvent.Reason.BRACE)]
	events.append(Statuses.add(battle.unit_at(target), Status.Type.BRACE, BRACE_TURNS))
	return events


## 構えで減る、unit が受ける攻撃のダメージ（Combat.hit_from が、胞子のあとに引く）。
static func brace_guard(unit: Unit) -> int:
	return BRACE_GUARD if Statuses.has(unit, Status.Type.BRACE) else 0
