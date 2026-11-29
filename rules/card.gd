class_name Card
extends RefCounted
## 手札の札の種類と、種類ごとの決まり（docs/hand-cards.md）。選べる決まり（OptionalRules.HAND）。
##
## 札は 1 回きりの効果。軍略・スキル・必殺技と役が重ならない、札でしかできないこと（盤の駒を動かす・手札と山を動かす・1 回きりの大きな一手）。
## どの札が誰の手にあるかは対戦が持つ（Battle.hands）。配る・引く・使うのは Hand。山の中身は部隊が持つ（Deck.cards）。
## ここは種類ごとの定義だけで、状態を持たない。名前と説明の文は game/text/names.csv（鍵は key の名前。game/names.gd）。
## 札は軍で分けない（どの軍の部隊も、21 種の同じ一覧から選ぶ）。

enum Id {
	# ---- 盤の駒を動かす ----
	SHOVE,  ## 押し出し。味方と隣り合う敵 1 体を、隣の空いたマスへ 1 マス動かす
	PULL,  ## 引き寄せ。味方から PULL_RANGE 歩以内の敵 1 体を、味方の隣の空いたマスへ動かす
	SWAP,  ## 入れ替え。味方 2 体（SWAP_RANGE 歩以内）の場所を入れ替える
	RETREAT,  ## 退却。味方 1 体を、自分の本陣の隣の空いたマスへ戻す
	SNARE,  ## 足止め。敵 1 体を、相手の次の番の終わりまで動けなくする（状態の絡み）
	CLEAR,  ## 撤去。相手の盾・煙幕・聖域を 1 つ消す
	# ---- 手札と山を動かす ----
	RESTOCK,  ## 補充。札を RESTOCK_DRAW 枚引く
	FLOOD,  ## 押し付け。相手に札を FLOOD_DRAW 枚引かせる（相手の山が減り、相手の手札が増える）
	SALVAGE,  ## 回収。自分の捨て札のいちばん上を手札に戻す
	DISRUPT,  ## 撹乱。相手が最後に手札に入れた札を捨てさせる
	REDRAW,  ## 引き直し。ほかの手札を全部捨てて、同じ枚数を引く
	RECYCLE,  ## 再編。自分の捨て札を全部、山に戻して混ぜる
	ECHO,  ## 残響。敵 1 体に、自分の捨て札の枚数 × ECHO_DAMAGE のダメージ
	KEEP,  ## 温存。このターンの終わりに持っていられる札が KEEP_BONUS 枚増える
	# ---- 1 回きりの一手 ----
	SEAL,  ## 封印。敵 1 体のスキルのクールダウンを SEAL_TURNS 増やす
	READY,  ## 準備。味方 1 体のスキルのクールダウンを 0 にする
	STRIP,  ## 剥奪。敵 1 体の良い状態（バリア・照準・突撃・奮起・構え）を全部外す
	CLEANSE,  ## 解放。味方 1 体の悪い状態（絡み・反動）を全部外す
	SURGE,  ## 気勢。自分の必殺技のゲージを SURGE_GAUGE 増やす
	SAP,  ## 消沈。相手の必殺技のゲージを SAP_GAUGE 減らす
	TRAIN,  ## 鍛錬。味方 1 体に経験値を TRAIN_EXPERIENCE 足す
}

## 札の相手の選び方。
enum Aim {
	NONE,  ## 相手を選ばない（使うと、すぐ効く）
	UNIT,  ## 駒 1 体を選ぶ
	UNIT_THEN_CELL,  ## 駒 1 体を選び、続けて、その駒を動かす先のマス（入れ替えは、相手の駒のマス）を選ぶ
	CELL,  ## 盤の上の効果のマスを 1 つ選ぶ（撤去）
}

## 札の種類の分け方（画面の線の色と、一覧の並び）。
enum Kind {
	BOARD,  ## 盤の駒を動かす
	DECK,  ## 手札と山を動かす
	STROKE,  ## 1 回きりの一手
}

# ---- 調整値 ----

## 部隊の山の枚数（21 種から、各 1 枚まで）。
const DECK_SIZE := 7
## 引き寄せで届く歩数（味方から）。
const PULL_RANGE := 3
## 入れ替えで届く歩数。
const SWAP_RANGE := 3
## 残響の、捨て札 1 枚あたりのダメージ。
const ECHO_DAMAGE := 2
## 補充で引く枚数、押し付けで相手が引く枚数。
const RESTOCK_DRAW := 2
const FLOOD_DRAW := 2
## 温存で増える、ターンの終わりに持っていられる枚数。
const KEEP_BONUS := 2
## 封印で増えるクールダウン。
const SEAL_TURNS := 2
## 気勢で増えるゲージ、消沈で減るゲージ（100% を Ults.GAUGE_MAX として）。
const SURGE_GAUGE := 150
const SAP_GAUGE := 150
## 鍛錬で足す経験値。
const TRAIN_EXPERIENCE := 40
## 足止めの残りのターン数（相手の番に 1 減り、自分の番の始めに外れる。相手の次の番のあいだ動けない）。
const SNARE_TURNS := 2


## 文の表の鍵（Id の名前の小文字）。
static func key(id: Id) -> StringName:
	return StringName(String(Id.find_key(id)).to_lower())


static func from_key(name: StringName) -> int:
	return Id.get(String(name).to_upper(), -1)


## 選べる札の一覧（種類の番号の順）。
static func pool() -> Array[int]:
	var ids: Array[int] = []
	ids.assign(Id.values())
	return ids


static func kind_of(id: Id) -> Kind:
	if id <= Id.CLEAR:
		return Kind.BOARD
	if id <= Id.KEEP:
		return Kind.DECK
	return Kind.STROKE


static func aim(id: Id) -> Aim:
	match id:
		Id.SHOVE, Id.PULL, Id.SWAP, Id.RETREAT:
			return Aim.UNIT_THEN_CELL
		Id.SNARE, Id.SEAL, Id.READY, Id.STRIP, Id.CLEANSE, Id.TRAIN, Id.ECHO:
			return Aim.UNIT
		Id.CLEAR:
			return Aim.CELL
	return Aim.NONE


## 相手の選び方が「相手の陣営の駒」の札か（味方ではなく）。
static func aims_at_foe(id: Id) -> bool:
	return id in [Id.SHOVE, Id.PULL, Id.SNARE, Id.SEAL, Id.STRIP, Id.ECHO]


## 説明の文に差し込む値。
@warning_ignore("integer_division")
static func summary_args(id: Id) -> Dictionary:
	match id:
		Id.PULL:
			return {"range": PULL_RANGE}
		Id.SWAP:
			return {"range": SWAP_RANGE}
		Id.ECHO:
			return {"damage": ECHO_DAMAGE}
		Id.RESTOCK:
			return {"count": RESTOCK_DRAW}
		Id.FLOOD:
			return {"count": FLOOD_DRAW}
		Id.KEEP:
			return {"count": KEEP_BONUS}
		Id.SEAL:
			return {"turns": SEAL_TURNS}
		Id.SURGE:
			return {"gauge": SURGE_GAUGE * 100 / Ults.GAUGE_MAX}
		Id.SAP:
			return {"gauge": SAP_GAUGE * 100 / Ults.GAUGE_MAX}
		Id.TRAIN:
			return {"experience": TRAIN_EXPERIENCE}
	return {}


## 使うと、捨て札にも行かずに無くなる札か（回収・再編。捨て札を手札や山へ戻す札が、自分を戻して繰り返さないように）。
static func leaves_game(id: Id) -> bool:
	return id == Id.SALVAGE or id == Id.RECYCLE


## 部隊の山 cards が、山として正しいか（DECK_SIZE 枚、どれも一覧にあり、同じ札が 2 枚無い）。
static func is_deck(cards: Array[int]) -> bool:
	if cards.size() != DECK_SIZE:
		return false
	var seen := {}
	for card in cards:
		if not Id.values().has(card) or seen.has(card):
			return false
		seen[card] = true
	return true
