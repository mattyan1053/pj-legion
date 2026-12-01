class_name DeckRules
extends RefCounted
## 編成の決まり: どの軍を選べ、それぞれの軍でどの駒を雇え、どの装備を持たせられ、予算はいくつか、何体まで雇えるか（docs/deck-building.md）。
##
## 編成（Deck）と、その検査（Deck.problems）、編成の画面は、決まりを外から受け取る。
## いまある決まりは対戦の決まり（versus()。全員同じ）だけ。後で、ストーリーの進み具合に応じた決まり
## （雇える駒が増えていく）を、ここに足す（Issue #49）。取っておく部隊は、どの決まりで組んだか（id）を持つ。
##
## 決まりは組んだら変えない（読むだけ）。versus() はいつも同じものを返す。

## 対戦の決まりの名前。
const VERSUS := &"versus"

## 決まりの名前（取っておく部隊に書く。by_id で引き直す）。
var id: StringName
## 雇える駒の数の上限（将を除く）。
var max_units: int
## 軍 -> 雇える駒の種類（並びは 前衛・後衛・奇襲・回復）。ここに無い軍は選べない。
var _rosters: Dictionary = {}
## 軍 -> 予算（合計コストの上限）。
var _budgets: Dictionary = {}
## 持たせられる装備の種類（並びは Equipment.Id の順）。
var _items: Array[Equipment.Id] = []
## 編成の画面に並べる装備の種類（持たせられる装備と、まだ持たせられないが、この決まりでいずれ持たせられる装備。並びは Equipment.Id の順）。
var _shown_items: Array[Equipment.Id] = []
## 選べる軍略（Traits.Id。docs/troop-traits.md）。null なら、どの軍の軍略も選べる（対戦の決まり）。
## ストーリーの決まりは、教わった軍略だけ（docs/story.md の「解放」）。
var _traits: Variant = null
## 山と必殺の札に選べる札（Card.Id）。null なら、その軍の札を全部選べる（対戦の決まり）。
## ストーリーの決まりは、解放した札だけ（docs/story-hand.md）。
var _cards: Variant = null

## 対戦の決まりで持たせられる装備。ほかの装備はストーリー専用（docs/player-loadout.md の「装備」）。
const VERSUS_ITEMS: Array[Equipment.Id] = [Equipment.Id.SPEED_BOOTS, Equipment.Id.IRON_SHIELD]

static var _versus: DeckRules


## allowed_items: 持たせられる装備の種類。省けば（null）、どの装備も持たせられる。
## listed_items: 編成の画面に並べる装備の種類（まだ持たせられない装備は「未解放」で並ぶ）。省けば、持たせられる装備だけ。
## 持たせられる装備は、渡さなくても並ぶ。
## allowed_traits: 選べる軍略（Traits.Id の列）。省けば（null）、どの軍略も選べる。
## allowed_cards: 山と必殺の札に選べる札（Card.Id の列）。省けば（null）、その軍の札を全部選べる。
func _init(
	rules_id: StringName, unit_limit: int, rosters: Dictionary, budgets: Dictionary,
	allowed_items: Variant = null, listed_items: Variant = null, allowed_traits: Variant = null,
	allowed_cards: Variant = null,
) -> void:
	id = rules_id
	if allowed_cards != null:
		var picked: Array[int] = []
		picked.assign(allowed_cards)
		_cards = picked
	if allowed_traits != null:
		var chosen: Array[int] = []
		chosen.assign(allowed_traits)
		_traits = chosen
	max_units = unit_limit
	_rosters = rosters
	_budgets = budgets
	for item: Equipment.Id in Equipment.Id.values():
		if allowed_items == null or (allowed_items as Array).has(item):
			_items.append(item)
		if _items.has(item) or (listed_items != null and (listed_items as Array).has(item)):
			_shown_items.append(item)


## 対戦の決まり。軍の表（Armies）の軍ごとに、その軍の兵（Armies.roster）を雇える。予算は軍の表の値（docs/player-loadout.md）。
## 持たせられる装備は VERSUS_ITEMS だけ。
static func versus() -> DeckRules:
	if _versus == null:
		var rosters := {}
		var budgets := {}
		for army in Armies.all():
			rosters[army] = Armies.roster(army)
			budgets[army] = Armies.budget(army)
		_versus = DeckRules.new(VERSUS, Deck.MAX_UNITS, rosters, budgets, VERSUS_ITEMS)
	return _versus


## versus() の控えを捨てる（軍の表を替えたテストが、組み直させる）。
static func forget_versus() -> void:
	_versus = null


## 名前から決まりを引く。知らない名前なら null。
static func by_id(rules_id: StringName) -> DeckRules:
	match rules_id:
		VERSUS:
			return versus()
	return null


## 選べる軍（並びは軍の表の順。表に無い軍は、そのあとに渡された順）。
func armies() -> Array[UnitKind.Army]:
	var result: Array[UnitKind.Army] = []
	for army in Armies.all():
		if _rosters.has(army):
			result.append(army)
	for army: UnitKind.Army in _rosters:
		if not result.has(army):
			result.append(army)
	return result


## その軍で雇える駒の種類。選べない軍なら空。
func roster(army: UnitKind.Army) -> Array[UnitKind.Id]:
	var result: Array[UnitKind.Id] = []
	if _rosters.has(army):
		result.assign(_rosters[army])
	return result


## その軍の予算。選べない軍なら 0。
func budget(army: UnitKind.Army) -> int:
	return _budgets.get(army, 0)


## 持たせられる装備の種類（並びは Equipment.Id の順）。
func items() -> Array[Equipment.Id]:
	return _items.duplicate()


## 編成の画面に並べる装備の種類（並びは Equipment.Id の順）。持たせられない装備は「未解放」で並ぶ。
func shown_items() -> Array[Equipment.Id]:
	return _shown_items.duplicate()


## その装備を持たせられるか。
func allows_item(item: Equipment.Id) -> bool:
	return _items.has(item)


## その軍略を選べるか（その軍の軍略かは見ない）。
func allows_trait(trait_id: int) -> bool:
	return trait_id != Traits.NONE and (_traits == null or (_traits as Array).has(trait_id))


## その軍で選べる軍略（並びは Traits.of_army の順）。
func traits_of(army: UnitKind.Army) -> Array[int]:
	var result: Array[int] = []
	for each: int in Traits.of_army(army):
		if allows_trait(each):
			result.append(each)
	return result


## 部隊 deck が対戦で持つ軍略: 選んだ軍略を選べればそれ、選べなければ、その軍の既定、それも選べなければ、選べる最初の 1 つ。
## どれも選べなければ（軍略をまだ教わっていない）Traits.NONE。
func trait_for(deck: Deck) -> int:
	var choices := traits_of(deck.army)
	if choices.has(deck.trait_id):
		return deck.trait_id
	if choices.has(Traits.default_of(deck.army)):
		return Traits.default_of(deck.army)
	return choices[0] if not choices.is_empty() else Traits.NONE


## その軍で、その種類の駒を雇えるか。
func allows(army: UnitKind.Army, kind: UnitKind.Id) -> bool:
	return _rosters.has(army) and (_rosters[army] as Array).has(kind)


## 選べる札を絞っている決まりか（ストーリーの決まり）。絞っていなければ、その軍の札を全部選べる。
func limits_cards() -> bool:
	return _cards != null


## その札を山か必殺の札に選べるか（その軍の札かは見ない）。
func allows_card(card: int) -> bool:
	return _cards == null or (_cards as Array).has(card)


## その軍で山に選べる札（並びは Card.pool の順）。
func card_pool(army: UnitKind.Army) -> Array[int]:
	return Card.pool(army).filter(allows_card)


## その軍で選べる必殺の札（並びは Card.specials_of の順）。
func special_pool(army: UnitKind.Army) -> Array[int]:
	return Card.specials_of(army).filter(allows_card)
