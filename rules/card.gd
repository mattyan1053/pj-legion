class_name Card
extends RefCounted
## 手札の札の種類と、種類ごとの決まり（docs/hand-cards.md）。選べる決まり（OptionalRules.HAND）。
##
## 札は 3 つに分かれる: どの軍も選べる共通の札、軍ごとの札（山に入る札はこの 2 つから）、軍ごとの必殺の札（山に入らず、手もとに別に持つ。1 回きり）。
## どの札が誰の手にあるかは対戦が持つ（Battle.hands・specials）。配る・引く・使うのは Hand。山の中身は部隊が持つ（Deck.cards・specials）。
## ここは種類ごとの定義だけで、状態を持たない。名前と説明の文は game/text/names.csv（鍵は key の名前。game/names.gd）。

enum Id {
	# ---- 共通（どの軍も） ----
	SHOVE,  ## 押し出し。味方と隣り合う敵 1 体を、隣の空いたマスへ 1 マス動かす
	PULL,  ## 引き寄せ。味方の隣にいない敵 1 体を、味方の隣の空いたマス（PULL_RANGE 歩以内）へ動かす
	SWAP,  ## 入れ替え。味方 2 体（SWAP_RANGE 歩以内）の場所を入れ替える
	RETREAT,  ## 退却。味方 1 体を、自分の本陣の隣の空いたマスへ戻す
	SNARE,  ## 足止め。敵 1 体を、相手の次の番に動けなくする（状態の絡み）
	RESTOCK,  ## 補充。札を RESTOCK_DRAW 枚引く
	DISRUPT,  ## 撹乱。相手が最後に手札に入れた札を捨てさせる
	# ---- 連邦（MILITARY） ----
	BARRAGE,  ## 砲撃。味方から BARRAGE_RANGE 歩以内の敵 1 体と、その上下左右の敵に BARRAGE_DAMAGE
	SANDBAG,  ## 土嚢。味方の隣の空いたマスに盾を置き、その隣の味方に構えを付ける
	BLAST,  ## 発破。相手の盾・煙幕・聖域を 1 つ消して、そのマスにいた敵に BLAST_DAMAGE か、起爆樽を 1 つ爆発させる
	ORDERS,  ## 号令。将から ORDERS_RANGE 歩以内にいる、行動を終えた兵 1 体が、もう一度行動できる
	FALL_IN,  ## 整列。味方の兵 1 体を、同じ兵種の味方の隣の空いたマスへ移し、その 2 体に構えを付ける
	SPOTTER,  ## 観測。まだ行動していない味方の後衛 1 体に照準を付ける
	SUPPLY,  ## 補給。捨て札を全部山に戻して混ぜ、SUPPLY_DRAW 枚引く
	# ---- 騎士領（FANTASY） ----
	INTERPOSE,  ## 駆け付け。味方の前衛 1 体を、INTERPOSE_RANGE 歩以内の、ほかの味方の隣の空いたマスへ移す
	WARD,  ## 加護。味方の兵 1 体（将は除く）にバリアを付ける
	RIFT,  ## ほころび。味方から RIFT_RANGE 歩以内の敵の兵 1 体と、その敵から RIFT_RANGE 歩以内の味方の兵 1 体の場所を入れ替える
	CHALLENGE,  ## 名乗り。敵の兵 1 体を、CHALLENGE_RANGE 歩以内の、味方の前衛の隣の空いたマスへ引き寄せる
	MOURN,  ## 弔い。味方を倒した敵 1 体に MOURN_DAMAGE
	STITCH,  ## 縫い留め。敵の兵 1 体と、その上下左右の敵の兵 1 体（攻撃力のいちばん高い兵）を、相手の次の番に動けなくする
	MEDITATE,  ## 瞑想。味方 1 体のスキルのクールダウンを 0 にする
	# ---- 連邦の必殺の札 ----
	ASSAULT,  ## 総員突撃。必殺技の総員突撃（AllOutAssaultUlt）と同じ
	RESERVES,  ## 予備隊。自分の本陣の隣の空いたマスに、シールドトルーパーが 1 体加わる（行動済み）
	BOMBARD,  ## 一斉砲撃。敵の兵（将のほか）全員に BOMBARD_DAMAGE
	RESUPPLY,  ## 大補給。捨て札を全部山に戻して混ぜ、RESUPPLY_DRAW 枚引き、味方全員に構えを付ける
	SECOND_WAVE,  ## 再攻撃命令。行動を終えた兵（将のほか）全員が、もう一度行動できる（反動が付く）
	BLOCKADE,  ## 封鎖。相手の手札を全部捨てさせる
	SUPPRESS,  ## 制圧射撃。スキルを持つ敵全員のクールダウンを SUPPRESS_TURNS 増やす
	# ---- 騎士領の必殺の札 ----
	ERUPTION,  ## 魔力解放。必殺技の魔力解放（ManaEruptionUlt）と同じ
	AEGIS,  ## 聖盾。味方全員にバリアを付ける
	RECALL,  ## 帰還。最後に倒れた味方の兵が、自分の本陣の隣の空いたマスに、HP 1/3 で戻る（行動済み）
	STARFALL,  ## 星落とし。敵 1 体と、その周り 8 マスの敵に STARFALL_DAMAGE
	GREAT_STITCH,  ## 大縫い留め。敵全員（将も）を、相手の次の番に動けなくする
	WARCRY,  ## 鬨の声。味方全員に奮起を付ける（次の自分の番の始めまで）
	SANCTUM,  ## 聖域の砦。自分の将のマスを中心に聖域を置く
}

## 札の相手の選び方。
enum Aim {
	NONE,  ## 相手を選ばない（使うと、すぐ効く）
	UNIT,  ## 駒 1 体を選ぶ
	UNIT_THEN_CELL,  ## 駒 1 体を選び、続けて、その駒を動かす先のマス（入れ替え・ほころびは、相手の駒のマス）を選ぶ
	CELL,  ## マスを 1 つ選ぶ（発破は効果か樽のマス、土嚢・予備隊・帰還は置くマス）
}

## 札の分け方（画面の線の色と、一覧の並び）。
enum Kind {
	COMMON,  ## 共通の札
	ARMY,  ## 軍の札
	SPECIAL,  ## 必殺の札
}

# ---- 調整値 ----

## 部隊の山の枚数（共通と自分の軍の札から、各 1 枚まで）と、必殺の札の枚数（自分の軍の必殺の札から）。
const DECK_SIZE := 7
const SPECIAL_COUNT := 3
## 必殺の札を 1 枚使うのに要る、必殺技のゲージ（100% を Ults.GAUGE_MAX として）。使うと、これだけ減る。
const SPECIAL_COST := 500
## 1 つの番に使える必殺の札の枚数。
const SPECIALS_PER_PHASE := 1
## 引き寄せ・入れ替えで届く歩数。
const PULL_RANGE := 3
const SWAP_RANGE := 3
## 補充で引く枚数。
const RESTOCK_DRAW := 3
## 砲撃の届く歩数（味方のどれかから）とダメージ。
const BARRAGE_RANGE := 5
const BARRAGE_DAMAGE := 4
## 発破で相手の効果を消したとき、そのマスにいた敵が受けるダメージ。
const BLAST_DAMAGE := 4
## 補給で引く枚数。
const SUPPLY_DRAW := 2
## ほころび・名乗りの届く歩数。
const RIFT_RANGE := 2
const CHALLENGE_RANGE := 5
## 弔いのダメージ。
const MOURN_DAMAGE := 3
## 足止め・縫い留めの残りのターン数（相手の番に 1 減り、次の自分の番の始めに外れる。相手の次の番のあいだ動けない）。
const SNARE_TURNS := 2
## 一斉砲撃のダメージ、大補給で引く枚数、制圧射撃で増えるクールダウン、星落としのダメージ。
const BOMBARD_DAMAGE := 6
const RESUPPLY_DRAW := 4
const SUPPRESS_TURNS := 3
const STARFALL_DAMAGE := 5
## 帰還で戻る兵の HP（最大 HP をこれで割る）。
const RECALL_HP_DIVISOR := 3
## 再攻撃命令の反動の残りのターン数（アドレナリン注射と同じ）。
const SECOND_WAVE_FATIGUE := 2
## 駆け付けで動かせる歩数（前衛のいたマスから）。
const INTERPOSE_RANGE := 4
## 号令の届く歩数（自分の将から）。
const ORDERS_RANGE := 3

## 共通の札（どの軍も選べる）。並びは一覧の並び。軍の札と必殺の札は、軍の表（Armies.cards・specials）が持つ。
const COMMON: Array[Id] = [Id.SHOVE, Id.PULL, Id.SWAP, Id.RETREAT, Id.SNARE, Id.RESTOCK, Id.DISRUPT]


## 文の表の鍵（Id の名前の小文字）。
static func key(id: Id) -> StringName:
	return StringName(String(Id.find_key(id)).to_lower())


static func from_key(name: StringName) -> int:
	return Id.get(String(name).to_upper(), -1)


## 軍 army の部隊が山に選べる札（共通 7 と、その軍の 7。並びは一覧の並び）。軍でなければ共通だけ。
static func pool(army: UnitKind.Army) -> Array[int]:
	var ids: Array[int] = []
	ids.assign(COMMON)
	ids.append_array(Armies.cards(army))
	return ids


## 軍 army の必殺の札（7 種）。軍でなければ空。
static func specials_of(army: UnitKind.Army) -> Array[int]:
	return Armies.specials(army)


## どの札も（共通・軍・必殺の順）。
## 軍 army の必殺技と同じ効果の必殺の札（総員突撃・魔力解放。軍の必殺の札の並びの先頭）。軍の札が無ければ -1。
static func ult_card(army: UnitKind.Army) -> int:
	var own := specials_of(army)
	return own[0] if not own.is_empty() else -1


static func all() -> Array[int]:
	var ids: Array[int] = []
	ids.assign(Id.values())
	return ids


static func is_special(id: int) -> bool:
	for army in Armies.all():
		if Armies.specials(army).has(id):
			return true
	return false


## 札の軍（共通の札は NONE）。
static func army_of(id: int) -> UnitKind.Army:
	for army in Armies.all():
		if Armies.cards(army).has(id) or Armies.specials(army).has(id):
			return army
	return UnitKind.Army.NONE


static func kind_of(id: int) -> Kind:
	if is_special(id):
		return Kind.SPECIAL
	return Kind.COMMON if COMMON.has(id) else Kind.ARMY


static func aim(id: Id) -> Aim:
	match id:
		Id.SHOVE, Id.PULL, Id.SWAP, Id.RETREAT, Id.FALL_IN, Id.INTERPOSE, Id.RIFT, Id.CHALLENGE:
			return Aim.UNIT_THEN_CELL
		Id.SNARE, Id.BARRAGE, Id.ORDERS, Id.SPOTTER, Id.WARD, Id.MOURN, Id.STITCH, Id.MEDITATE, Id.STARFALL:
			return Aim.UNIT
		Id.SANDBAG, Id.BLAST, Id.RESERVES, Id.RECALL:
			return Aim.CELL
	return Aim.NONE


## 相手の選び方が「相手の陣営の駒」の札か（味方ではなく）。
static func aims_at_foe(id: Id) -> bool:
	return id in [Id.SHOVE, Id.PULL, Id.SNARE, Id.BARRAGE, Id.RIFT, Id.CHALLENGE, Id.MOURN, Id.STITCH, Id.STARFALL]


## 説明の文に差し込む値。
@warning_ignore("integer_division")
static func summary_args(id: Id) -> Dictionary:
	match id:
		Id.PULL:
			return {"range": PULL_RANGE}
		Id.SWAP:
			return {"range": SWAP_RANGE}
		Id.RESTOCK:
			return {"count": RESTOCK_DRAW}
		Id.BARRAGE:
			return {"range": BARRAGE_RANGE, "damage": BARRAGE_DAMAGE}
		Id.BLAST:
			return {"damage": BLAST_DAMAGE}
		Id.SUPPLY:
			return {"count": SUPPLY_DRAW}
		Id.RIFT:
			return {"range": RIFT_RANGE}
		Id.CHALLENGE:
			return {"range": CHALLENGE_RANGE}
		Id.INTERPOSE:
			return {"range": INTERPOSE_RANGE}
		Id.MOURN:
			return {"damage": MOURN_DAMAGE}
		Id.ORDERS:
			return {"range": ORDERS_RANGE}
		Id.ASSAULT:
			return AllOutAssaultUlt.new().summary_args()
		Id.BOMBARD:
			return {"damage": BOMBARD_DAMAGE}
		Id.RESUPPLY:
			return {"count": RESUPPLY_DRAW}
		Id.SUPPRESS:
			return {"turns": SUPPRESS_TURNS}
		Id.STARFALL:
			return {"damage": STARFALL_DAMAGE}
		Id.WARCRY:
			return {"power": Monsters.RESOLVE_POWER}
	return {}


## 使うと、捨て札にも行かずに無くなる札か（必殺の札）。
static func leaves_game(id: int) -> bool:
	return is_special(id)


## 軍 army の部隊の山 cards が、山として正しいか（DECK_SIZE 枚、どれもその軍の一覧にあり、同じ札が 2 枚無い）。
static func is_deck(cards: Array[int], army: UnitKind.Army) -> bool:
	return _is_pick(cards, pool(army), DECK_SIZE)


## 軍 army の部隊の必殺の札 cards が正しいか（SPECIAL_COUNT 枚、どれもその軍の必殺の札で、同じ札が 2 枚無い）。
static func is_specials(cards: Array[int], army: UnitKind.Army) -> bool:
	return _is_pick(cards, specials_of(army), SPECIAL_COUNT)


static func _is_pick(cards: Array[int], from: Array[int], count: int) -> bool:
	if cards.size() != count:
		return false
	var seen := {}
	for card in cards:
		if not from.has(card) or seen.has(card):
			return false
		seen[card] = true
	return true
