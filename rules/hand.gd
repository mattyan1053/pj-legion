class_name Hand
extends RefCounted
## 手札（選べる決まり OptionalRules.HAND。docs/hand-cards.md）。札を配る・引く・使う・捨てる処理。
##
## 状態は対戦が持つ（Battle.hand_on、hands、piles、discards、specials、braces）。ここの問い合わせは状態を変えない。
## 状態を変えるのは arm（対戦を作るとき）、start_phase（EndPhaseAction が呼ぶ）、end_phase（EndPhaseAction が呼ぶ）、
## play（PlayCardAction が呼ぶ）、brace（BraceAction が呼ぶ）。
##
## - 山は部隊ごとの 7 枚（Deck.cards）。対戦の種で混ぜる（対戦の乱数 Battle.rng は進めない）
## - 始めに START_CARDS 枚。自分の番の始めに DRAW_PER_PHASE 枚引く
## - 札は、自分の番に何枚でも使える。駒の行動は使わない。行動の途中の駒がいる間は使えない
## - 番の途中は何枚でも持てる。番を終えるとき、KEEP 枚を超えたぶんを選んで捨てる
## - 必殺の札は山に入らず、手もとに別に持つ。ゲージ（Card.SPECIAL_COST）を使って、1 つの番に Card.SPECIALS_PER_PHASE 枚まで。1 回きり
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


## 対戦に手札を付ける（MatchSetup.create_battle が、軍を置いたあとに呼ぶ）。decks はプレイヤーごとの山の中身（Card.Id の並び）、
## specials はプレイヤーごとの必殺の札（山に入れず、手もとに別に持つ）。山を混ぜ、始めの手札を配る。出来事は無い。
static func arm(battle: Battle, decks: Array, battle_seed: int, specials: Array = [[], []]) -> void:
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
		battle.specials[side] = specials[side].duplicate()
		battle.specials_used[side] = []
		battle.specials_played[side] = 0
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


## side のフェーズの始め（EndPhaseAction が、必殺技のゲージのあとに呼ぶ）。構えた数と使った必殺の札の数を戻し、DRAW_PER_PHASE 枚引く。
static func start_phase(battle: Battle, side: Unit.Side) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if not battle.hand_on or side == Unit.Side.NEUTRAL:
		return events
	battle.braces[side] = 0
	battle.specials_played[side] = 0
	if battle.piles[side].is_empty():
		# 山が 0 枚: 捨て札があれば、再構築するかを選ぶまで待つ（choose_pile）。捨て札も無ければ（札が全部手にある）、引けないだけ。
		if not battle.discards[side].is_empty():
			battle.pile_choice = side
			events.append(PileChoiceOfferedEvent.new(side, battle.discards[side].size()))
		return events
	return draw(battle, side, DRAW_PER_PHASE)


## いまのフェーズのプレイヤーが、番を終えるときに持っていられる枚数。
static func keep_of(_battle: Battle, _side: Unit.Side) -> int:
	return KEEP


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


## side のまだ使っていない必殺の札（Card.Id の並び）。
static func specials_of(battle: Battle, side: Unit.Side) -> Array[int]:
	var cards: Array[int] = []
	if battle.hand_on and side < battle.specials.size():
		cards.assign(battle.specials[side])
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


## いまのフェーズのプレイヤーが、いま必殺の札を 1 枚使える元手があるか（ゲージが Card.SPECIAL_COST 以上で、この番にまだ使える）。どの札かは見ない。
static func can_afford_special(battle: Battle) -> bool:
	if not can_play_now(battle):
		return false
	var me := battle.phase
	return Ults.gauge(battle, me) >= Card.SPECIAL_COST and battle.specials_played[me] < Card.SPECIALS_PER_PHASE


## 札 card が、いまのフェーズのプレイヤーの手（必殺の札なら、手もとの必殺の札）にあるか。
static func _holds(battle: Battle, card: Card.Id) -> bool:
	var me := battle.phase
	if Card.is_special(card):
		return battle.specials[me].has(card)
	return battle.hands[me].has(card)


## いまのフェーズのプレイヤーが、札 card をいま使えるか（手にあり、相手に選べるものが 1 つはある。必殺の札は、元手もある）。
static func can_play(battle: Battle, card: Card.Id) -> bool:
	if not can_play_now(battle) or not _holds(battle, card):
		return false
	if Card.is_special(card) and not can_afford_special(battle):
		return false
	if Card.aim(card) != Card.Aim.NONE:
		return not targets(battle, card).is_empty()
	var me := battle.phase
	var foe := _foe(me)
	match card:
		Card.Id.DISRUPT:
			return not battle.hands[foe].is_empty()
		Card.Id.BLOCKADE:
			return not battle.hands[foe].is_empty()
		Card.Id.SUPPLY, Card.Id.RESUPPLY:
			return not battle.discards[me].is_empty() or not battle.piles[me].is_empty()
		Card.Id.RESTOCK:
			return not battle.piles[me].is_empty()
		Card.Id.BOMBARD:
			return not _foes(battle, me, false).is_empty()
		Card.Id.SECOND_WAVE:
			return not _spent(battle, me).is_empty()
		Card.Id.SUPPRESS:
			return _foes(battle, me, true).any(func(unit: Unit) -> bool: return Skills.of(unit) != null)
		Card.Id.AEGIS:
			return battle.units.any(func(unit: Unit) -> bool:
				return unit.side == me and not Statuses.has(unit, Status.Type.BARRIER))
		Card.Id.GREAT_STITCH:
			return _foes(battle, me, true).any(func(unit: Unit) -> bool: return not Statuses.has(unit, Status.Type.SNARE))
		Card.Id.SANCTUM:
			return _king_of(battle, me) != null
	return true


static func _foe(side: Unit.Side) -> Unit.Side:
	return Unit.Side.PLAYER2 if side == Unit.Side.PLAYER1 else Unit.Side.PLAYER1


## side の相手の陣営の駒（with_king でなければ将を除く。中立は含めない）。駒の番号の順。
static func _foes(battle: Battle, side: Unit.Side, with_king: bool) -> Array[Unit]:
	var result: Array[Unit] = []
	for unit in battle.units:
		if unit.side == _foe(side) and (with_king or unit.kind != UnitKind.Id.KING):
			result.append(unit)
	return result


## side の、行動を終えた将でない駒（再攻撃命令）。駒の番号の順。
static func _spent(battle: Battle, side: Unit.Side) -> Array[Unit]:
	var result: Array[Unit] = []
	for unit in battle.units:
		if unit.side == side and unit.kind != UnitKind.Id.KING and unit.acted:
			result.append(unit)
	return result


## いまのフェーズのプレイヤーが、札 card の相手に選べるマス。上の行から、左の列から。相手を選ばない札では空。
## 駒を選ぶ札は、その駒のマス。発破は消せる効果のあるマスと起爆樽のマス、土嚢は盾を置けるマス、予備隊・帰還は兵を置けるマス。
static func targets(battle: Battle, card: Card.Id) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if battle.phase == Unit.Side.NEUTRAL:
		return cells
	var me := battle.phase
	match Card.aim(card):
		Card.Aim.NONE:
			return cells
		Card.Aim.CELL:
			match card:
				Card.Id.BLAST:
					for effect in battle.board.field_effects:
						if _clearable(battle, effect):
							for cell in effect.cells:
								if not cells.has(cell):
									cells.append(cell)
					for cell in battle.board.barrel_cells:
						if not cells.has(cell):
							cells.append(cell)
				Card.Id.SANDBAG:
					for unit in battle.units:
						if unit.side == me:
							for cell in _ring(battle, unit.cell, 1):
								if FieldEffects.can_place_barricade(battle, cell) and not cells.has(cell):
									cells.append(cell)
				Card.Id.RESERVES:
					cells = _landing(battle, me)
				Card.Id.RECALL:
					if not battle.fallen_units[me].is_empty():
						cells = _landing(battle, me)
		_:
			for unit in battle.units:
				if _suits(battle, card, unit):
					cells.append(unit.cell)
	cells.sort_custom(Board.in_reading_order)
	return cells


## side の本陣の隣の、兵を置ける空いたマス（予備隊・帰還）。
static func _landing(battle: Battle, side: Unit.Side) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if side < battle.board.hq_cells.size():
		for cell in _ring(battle, battle.board.hq_cells[side], 1):
			if battle.can_place(cell) and battle.board.hq_owner(cell) == -1:
				cells.append(cell)
	return cells


static func _clearable(battle: Battle, effect: FieldEffect) -> bool:
	return effect.side != battle.phase and effect.side != Unit.Side.NEUTRAL and effect.type in [
		FieldEffect.Type.BARRICADE, FieldEffect.Type.SMOKE, FieldEffect.Type.SANCTUARY,
	]


static func _suits(battle: Battle, card: Card.Id, unit: Unit) -> bool:
	var side := battle.phase
	if Card.aims_at_foe(card):
		if unit.side == side or unit.side == Unit.Side.NEUTRAL:
			return false
	elif unit.side != side:
		return false
	var king := unit.kind == UnitKind.Id.KING
	match card:
		Card.Id.SHOVE:
			return _near_friend(battle, unit.cell, side, 1) and not spots(battle, card, unit.cell).is_empty()
		Card.Id.PULL:
			return not _near_friend(battle, unit.cell, side, 1) and not spots(battle, card, unit.cell).is_empty()
		Card.Id.SWAP, Card.Id.RETREAT, Card.Id.FALL_IN:
			return not unit.is_rooted() and not (card == Card.Id.FALL_IN and king) and not spots(battle, card, unit.cell).is_empty()
		Card.Id.INTERPOSE:
			return UnitKind.role(unit.kind) == UnitKind.Role.VANGUARD and not unit.is_rooted() and not spots(battle, card, unit.cell).is_empty()
		Card.Id.RIFT, Card.Id.CHALLENGE:
			return not king and not spots(battle, card, unit.cell).is_empty()
		Card.Id.SNARE:
			return not Statuses.has(unit, Status.Type.SNARE) and not king
		Card.Id.STITCH:
			return not king and not stitched(battle, unit).is_empty()
		Card.Id.BARRAGE:
			return _near_friend(battle, unit.cell, side, Card.BARRAGE_RANGE)
		Card.Id.ORDERS:
			var own_king := _king_of(battle, side)
			return not king and unit.acted and own_king != null and unit.gap_to(own_king) <= Card.ORDERS_RANGE
		Card.Id.SPOTTER:
			return UnitKind.role(unit.kind) == UnitKind.Role.REARGUARD and not unit.acted and not Statuses.has(unit, Status.Type.AIM)
		Card.Id.WARD:
			return not king and not Statuses.has(unit, Status.Type.BARRIER)
		Card.Id.MOURN:
			return unit.slew_sides & (1 << side) != 0
		Card.Id.MEDITATE:
			return Skills.of(unit) != null and unit.skill_cooldown > 0
		Card.Id.STARFALL:
			return true
	return false


## 縫い留めで動けなくなる駒（target と、その上下左右の敵の兵のうち攻撃力のいちばん高い 1 体。まだ絡みの付いていないもの。駒の番号の順）。
static func stitched(battle: Battle, target: Unit) -> Array[Unit]:
	var result: Array[Unit] = []
	var partner: Unit = null
	for unit in battle.units:
		if unit.side != target.side or unit.kind == UnitKind.Id.KING or Statuses.has(unit, Status.Type.SNARE):
			continue
		if unit == target:
			result.append(unit)
		elif Combat.distance(unit.cell, target.cell) == 1 and (partner == null or unit.power() > partner.power()):
			partner = unit
	if partner != null:
		result.append(partner)
		result.sort_custom(func(a: Unit, b: Unit) -> bool: return a.id < b.id)
	return result


## 砲撃（上下左右）・星落とし（周り 8 マス）で、center の駒といっしょに当たる、center の駒の陣営の駒（center の駒を含む。駒の番号の順）。
static func blasted(battle: Battle, card: Card.Id, center: Unit) -> Array[Unit]:
	var result: Array[Unit] = []
	for unit in battle.units:
		if unit.side != center.side:
			continue
		var dx := absi(unit.cell.x - center.cell.x)
		var dy := absi(unit.cell.y - center.cell.y)
		var near := dx + dy <= 1 if card == Card.Id.BARRAGE else maxi(dx, dy) <= 1
		if near:
			result.append(unit)
	return result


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
## 退却は自分の本陣の隣の、駒が立てる空いたマス。整列は同じ兵種のほかの味方の隣、駆け付けはほかの味方の隣の空いたマス。
## ほころびは RIFT_RANGE 歩以内の味方の兵のマス、名乗りは CHALLENGE_RANGE 歩以内の、味方の前衛の隣の空いたマス。
static func spots(battle: Battle, card: Card.Id, target: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var side := battle.phase
	var mover := battle.unit_at(target)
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
			for unit in battle.units:
				if unit != mover and unit.side == side and not unit.is_rooted():
					if Combat.distance(unit.cell, target) <= Card.SWAP_RANGE:
						cells.append(unit.cell)
		Card.Id.FALL_IN, Card.Id.INTERPOSE:
			for unit in battle.units:
				if unit == mover or unit.side != side or (card == Card.Id.FALL_IN and unit.kind != mover.kind):
					continue
				for cell in _ring(battle, unit.cell, 1):
					if not cells.has(cell) and (card == Card.Id.FALL_IN or Combat.distance(cell, target) <= Card.INTERPOSE_RANGE):
						cells.append(cell)
		Card.Id.RIFT:
			for unit in battle.units:
				if unit.side == side and unit.kind != UnitKind.Id.KING and not unit.is_rooted() and Combat.distance(unit.cell, target) <= Card.RIFT_RANGE:
					cells.append(unit.cell)
		Card.Id.CHALLENGE:
			for unit in battle.units:
				if unit.side != side or UnitKind.role(unit.kind) != UnitKind.Role.VANGUARD:
					continue
				for cell in _ring(battle, unit.cell, 1):
					if Combat.distance(cell, target) <= Card.CHALLENGE_RANGE and not cells.has(cell):
						cells.append(cell)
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
## CardPlayedEvent、札の効果のイベントの順。使った札は、効果のあとに捨て札へ（必殺の札は、ゲージを使って無くなる）。
static func play(battle: Battle, card: Card.Id, target: Vector2i, spot: Vector2i) -> Array[BattleEvent]:
	var me := battle.phase
	var foe := _foe(me)
	if Card.is_special(card):
		battle.specials[me].erase(card)
		battle.specials_used[me].append(card)
		battle.specials_played[me] += 1
		battle.ult_gauge[me] -= Card.SPECIAL_COST
	else:
		battle.hands[me].erase(card)
	var aim := Card.aim(card)
	var unit := battle.unit_at(target) if aim == Card.Aim.UNIT or aim == Card.Aim.UNIT_THEN_CELL else null
	var events: Array[BattleEvent] = [
		CardPlayedEvent.new(me, card, unit.id if unit != null else 0, target, spot, battle.hands[me].size())
	]
	match card:
		Card.Id.SHOVE, Card.Id.PULL, Card.Id.CHALLENGE:
			unit.cell = spot
			events.append(UnitPushedEvent.new(unit.id, target, spot))
			events.append_array(Statuses.displace(unit))
		Card.Id.RETREAT, Card.Id.FALL_IN, Card.Id.INTERPOSE:
			unit.cell = spot
			events.append(UnitTeleportedEvent.new(unit.id, target, spot))
			events.append_array(Statuses.displace(unit))
			if card == Card.Id.FALL_IN:
				# 隊列を組む: 動いた兵と、隣の同じ兵種の味方に構え（受ける攻撃 -Hand.BRACE_GUARD。次の自分の番の始めまで）。
				for friend in battle.units:
					if friend.side == me and friend.kind == unit.kind and (friend == unit or Combat.distance(friend.cell, spot) == 1) and not Statuses.has(friend, Status.Type.BRACE):
						events.append(Statuses.add(friend, Status.Type.BRACE, BRACE_TURNS))
		Card.Id.SWAP, Card.Id.RIFT:
			var other := battle.unit_at(spot)
			unit.cell = spot
			other.cell = target
			events.append(UnitsSwappedEvent.new(unit.id, target, other.id, spot))
			events.append_array(Statuses.displace(unit))
			events.append_array(Statuses.displace(other))
		Card.Id.SNARE:
			events.append(Statuses.add(unit, Status.Type.SNARE, Card.SNARE_TURNS))
		Card.Id.STITCH:
			for caught in stitched(battle, unit):
				events.append(Statuses.add(caught, Status.Type.SNARE, Card.SNARE_TURNS))
		Card.Id.RESTOCK:
			events.append_array(draw(battle, me, Card.RESTOCK_DRAW))
		Card.Id.DISRUPT:
			events.append(_discard(battle, foe, battle.hands[foe].back(), CardDiscardedEvent.Reason.DISRUPTED))
		Card.Id.BLOCKADE:
			for held: int in battle.hands[foe].duplicate():
				events.append(_discard(battle, foe, held, CardDiscardedEvent.Reason.DISRUPTED))
		Card.Id.BARRAGE, Card.Id.STARFALL:
			var amount := Card.BARRAGE_DAMAGE if card == Card.Id.BARRAGE else Card.STARFALL_DAMAGE
			events.append_array(_hurt(battle, me, blasted(battle, card, unit), amount, HandDamagedEvent.Reason.CARD))
		Card.Id.BOMBARD:
			events.append_array(_hurt(battle, me, _foes(battle, me, false), Card.BOMBARD_DAMAGE, HandDamagedEvent.Reason.CARD))
		Card.Id.MOURN:
			var mourned: Array[Unit] = [unit]
			events.append_array(_hurt(battle, me, mourned, Card.MOURN_DAMAGE, HandDamagedEvent.Reason.CARD))
		Card.Id.SANDBAG:
			events.append_array(FieldEffects.place_barricade(battle, me, target))
			for friend in battle.units:
				if friend.side == me and Combat.distance(friend.cell, target) == 1 and not Statuses.has(friend, Status.Type.BRACE):
					events.append(Statuses.add(friend, Status.Type.BRACE, BRACE_TURNS))
		Card.Id.BLAST:
			events.append_array(_blast(battle, target))
		Card.Id.ORDERS:
			unit.reset_action()
			events.append(UnitReactivatedEvent.new(unit.id))
		Card.Id.SECOND_WAVE:
			for spent in _spent(battle, me):
				spent.reset_action()
				events.append(UnitReactivatedEvent.new(spent.id))
				events.append(Statuses.add(spent, Status.Type.FATIGUE, Card.SECOND_WAVE_FATIGUE))
		Card.Id.SPOTTER:
			events.append(Statuses.add(unit, Status.Type.AIM, PrecisionAimSkill.AIM_TURNS))
		Card.Id.SUPPLY, Card.Id.RESUPPLY:
			if not battle.discards[me].is_empty():
				events.append(_reshuffle(battle, me, PileShuffledEvent.Reason.RECYCLE))
			events.append_array(draw(battle, me, Card.SUPPLY_DRAW if card == Card.Id.SUPPLY else Card.RESUPPLY_DRAW))
			if card == Card.Id.RESUPPLY:
				for friend in battle.units:
					if friend.side == me and not Statuses.has(friend, Status.Type.BRACE):
						events.append(Statuses.add(friend, Status.Type.BRACE, BRACE_TURNS))
		Card.Id.WARD:
			events.append(Statuses.add(unit, Status.Type.BARRIER, DivineShieldSkill.BARRIER_TURNS))
		Card.Id.AEGIS:
			for friend in battle.units:
				if friend.side == me and not Statuses.has(friend, Status.Type.BARRIER):
					events.append(Statuses.add(friend, Status.Type.BARRIER, DivineShieldSkill.BARRIER_TURNS))
		Card.Id.MEDITATE:
			unit.skill_cooldown = 0
			events.append(SkillReadyEvent.new(unit.id, Skills.of(unit).id()))
		Card.Id.SUPPRESS:
			for foe_unit in _foes(battle, me, true):
				if Skills.of(foe_unit) != null:
					foe_unit.skill_cooldown += Card.SUPPRESS_TURNS
					events.append(SkillSealedEvent.new(foe_unit.id, foe_unit.skill_cooldown))
		Card.Id.GREAT_STITCH:
			for foe_unit in _foes(battle, me, true):
				if not Statuses.has(foe_unit, Status.Type.SNARE):
					events.append(Statuses.add(foe_unit, Status.Type.SNARE, Card.SNARE_TURNS))
		Card.Id.WARCRY:
			for friend in battle.units:
				if friend.side == me:
					events.append(Statuses.add(friend, Status.Type.RESOLVE, 1))
		Card.Id.ASSAULT:
			events.append_array(AllOutAssaultUlt.new().apply(battle, me))
		Card.Id.ERUPTION:
			events.append_array(ManaEruptionUlt.new().apply(battle, me))
		Card.Id.RESERVES:
			events.append_array(_join(battle, me, UnitKind.Id.SHIELD_TROOPER, 1, target, false))
		Card.Id.RECALL:
			var fallen: Array = battle.fallen_units[me].pop_back()
			events.append_array(_join(battle, me, fallen[0], fallen[1], target, true))
		Card.Id.SANCTUM:
			events.append_array(FieldEffects.place_sanctuary(battle, me, _king_of(battle, me).cell))
	if not Card.leaves_game(card):
		battle.discards[me].append(card)  # 効果のあと（山切れで混ぜる捨て札に、いま使っている札は入らない）
	return events


## 発破: cell の起爆樽を爆発させるか（爆発は周り 8 マスの駒すべてに当たる。起こした駒はいない）、cell に掛かる相手の効果を 1 つ消して、そのマスにいた相手の駒に Card.BLAST_DAMAGE。
static func _blast(battle: Battle, cell: Vector2i) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if battle.board.object_at(cell) == MapObject.Type.BARREL:
		var victims := MapObject.blast_victims(battle, cell, battle.phase)
		var victim_ids: Array[int] = []
		for victim in victims:
			victim_ids.append(victim.id)
		events.append(BarrelExplodedEvent.new(0, cell, MapObject.blast_cells(battle.board, cell), victim_ids))
		battle.board.remove_barrel(cell)
		var after: Array[BattleEvent] = []
		for victim in victims:
			var hit := MapObject.blast_hit(victim)
			after.append_array(hit.apply())
			events.append(ExplosionDamagedEvent.new(cell, hit))
		events.append_array(after)
		for victim in victims:
			if victim.hp == 0 and battle.units.has(victim):
				events.append_array(battle.remove_unit(victim, null))
		return events
	var effect := blasted_effect(battle, cell)
	if effect != null:
		battle.board.remove_field_effect(effect)
		events.append(FieldEffectRemovedEvent.new(effect, FieldEffectRemovedEvent.Reason.DISPELLED))
		var caught: Array[Unit] = []
		for unit in battle.units:
			if unit.side == effect.side and effect.cells.has(unit.cell):
				caught.append(unit)
		events.append_array(_hurt(battle, battle.phase, caught, Card.BLAST_DAMAGE, HandDamagedEvent.Reason.CARD))
	return events


## 発破で cell を選んだとき消える相手の効果（cell に掛かる、消せる効果のうち最初の 1 つ）。無ければ null。CPU の読みも同じものを見る。
static func blasted_effect(battle: Battle, cell: Vector2i) -> FieldEffect:
	for effect in battle.board.field_effects:
		if _clearable(battle, effect) and effect.cells.has(cell):
			return effect
	return null


## 兵 kind（レベル level）を、side の陣営の兵として cell に置く（予備隊・帰還。行動済みで加わる）。half なら HP は最大の 1 / Card.RECALL_HP_DIVISOR。
static func _join(battle: Battle, side: Unit.Side, kind: UnitKind.Id, level: int, cell: Vector2i, half: bool) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	var unit := battle.add_unit(kind, side, cell)
	if unit == null:
		return events
	Growth.grow_to(unit, level)
	if half:
		@warning_ignore("integer_division")
		unit.hp = maxi(1, unit.max_hp() / Card.RECALL_HP_DIVISOR)
	unit.acted = true
	events.append(UnitSpawnedEvent.new(unit))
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
