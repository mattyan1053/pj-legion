class_name Moment
extends RefCounted
## 対戦の「いつ」の決まり（きっかけ）の表。docs/reinforcements.md の「きっかけ」。
##
## 増援（Reinforcement）と、対戦の途中の台詞（game/battle_cues.gd の [cues]）が、同じ表を読む。
## どちらも「その状態になったか」（is_met）を見る。違うのは見る時だけ:
## 台詞は行動ごと（初めて満たした行動のあとに 1 度）、増援は加わる陣営のフェーズの始め。
## 話のファイルには WORDS の言葉で書く（「turn 3」「fallen ally」「king_half enemy」）。

enum Kind {
	TURN,  ## ターン N（value）になった（ターンは人の番＝プレイヤー1 のフェーズの始めに進む）
	FALLEN,  ## 陣営 value の将でない兵が、これまでに 1 体でも倒れた（Battle.fallen_counts）
	KING_HALF,  ## 陣営 value の将の HP が、いま半分を切っている
}

## 話のファイルに書く言葉。
const TURN_WORD := &"turn"
const FALLEN_WORD := &"fallen"
const KING_HALF_WORD := &"king_half"
const WORDS: Dictionary = {TURN_WORD: Kind.TURN, FALLEN_WORD: Kind.FALLEN, KING_HALF_WORD: Kind.KING_HALF}


## いま、きっかけ kind（値 value）を満たしているか。
static func is_met(battle: Battle, kind: Kind, value: int) -> bool:
	match kind:
		Kind.TURN:
			return battle.turn >= value
		Kind.FALLEN:
			return value >= 0 and value < battle.fallen_counts.size() and battle.fallen_counts[value] > 0
		Kind.KING_HALF:
			for unit in battle.units:
				if unit.side == value and unit.kind == UnitKind.Id.KING:
					return unit.hp * 2 < unit.max_hp()
			return false
	return false
