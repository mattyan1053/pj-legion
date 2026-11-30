class_name EndPhaseAction
extends BattleAction
## いまのプレイヤーのフェーズを終え、次のフェーズへ進める（「ターン終了」）。
##
## 全部の駒が行動を終えても、フェーズは自動では終わらない。未行動の駒が残っていても終えてよい。
## 行動の途中の駒がいれば、待機したことにして終える。
## プレイヤー2 のあとの中立のフェーズ（Neutral.play_phase）は、続けてこの中で進め、次のターンのプレイヤー1 のフェーズまで進む。
## 中立のフェーズで決着したら、そこで止まる。中立のフェーズのあと、ターンの終わりに決まること（守り切る。Battle.end_turn）で
## 決着しても、そこで止まる（次のターンへは進まない）。
## プレイヤーのフェーズの始めに、まず HP が半分を切っている変身する駒が変わる（Shift.start_phase。docs/shifters.md）。
## 続けて、回復の泉に乗っているそのプレイヤーの駒が回復し、続けて再生の特性の駒が回復する。
## 続けて、このターンの攻撃の覚え（集中砲火・誓い）を消し、補給線の陣営なら、回復役と隣り合う駒が回復する（Traits.start_phase）。
## そのあと、そのプレイヤーの盤の上の効果が働き、期間が進む（聖域の回復、結び目の立ち直り、煙幕・聖域の残りのターン数。FieldEffects.start_phase）。
## 続けて、そのプレイヤーの駒の状態の残りのターン数が 1 減り、0 になった状態は外れる（Statuses.start_phase）。
## 続けて、そのプレイヤーの駒のスキルのクールダウンが 1 減る（Skills.start_phase）。
## 続けて、そのプレイヤーの必殺技のゲージがたまる（Ults.charge_phase）。
## 続けて、きっかけを満たした増援の組が加わる（Reinforcement.start_phase。docs/reinforcements.md）。
## 最後に、手札が入なら、札を引く（Hand.start_phase）。
## フェーズを終える前に、敵の本陣の占拠を数え、続けて拠点の確保を数える（Stronghold.count。拠点の無い盤では何もしない）。
## それで勝ちが決まれば、次のフェーズへは進まない。
## 手札が入なら、いちばん先に、持っていられる枚数を超えたぶんの札 discards を捨てる（Hand.end_phase）。
## discards がちょうど超えたぶんの枚数で、どれも手にあるときだけ受け付ける（Hand.can_end_with）。

## 番を終えるときに捨てる札（Card.Id の並び）。
var discards: Array[int] = []


func _init(dropped: Array[int] = []) -> void:
	discards = dropped.duplicate()

func is_valid(battle: Battle) -> bool:
	return battle.phase != Unit.Side.NEUTRAL and Hand.can_end_with(battle, discards)


func execute(battle: Battle) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = Hand.end_phase(battle, discards)
	var acting := battle.unit_by_id(battle.acting_unit_id)
	if acting != null:
		events.append(battle.finish_action(acting))
	events.append_array(battle.count_capture(battle.phase))
	events.append_array(Stronghold.count(battle, battle.phase))
	if battle.is_over():
		return events

	if battle.phase == Unit.Side.PLAYER1:
		events.append_array(_start_phase(battle, Unit.Side.PLAYER2))
	else:
		events.append_array(_start_phase(battle, Unit.Side.NEUTRAL))
		events.append_array(Neutral.play_phase(battle))
		if battle.is_over():
			return events  # 中立の駒の攻撃で将が倒れた
		events.append_array(battle.end_turn())
		if battle.is_over():
			return events  # 守り切った
		battle.turn += 1
		events.append_array(_start_phase(battle, Unit.Side.PLAYER1))
	return events


static func _start_phase(battle: Battle, side: Unit.Side) -> Array[BattleEvent]:
	battle.phase = side
	for unit in battle.units:
		if unit.side == side:
			unit.reset_action()
	var events: Array[BattleEvent] = [PhaseStartedEvent.new(battle.turn, side)]
	events.append_array(Shift.start_phase(battle, side))
	for unit in MapObject.spring_targets(battle, side):
		events.append(Mend.give(unit, MapObject.SPRING_HEAL, SpringHealedEvent.new(unit.cell)))
	for unit in Evolution.regeneration_targets(battle, side):
		events.append(Mend.give(unit, Evolution.REGENERATION_HEAL, RegenerationHealedEvent.new()))
	events.append_array(Traits.start_phase(battle, side))
	events.append_array(FieldEffects.start_phase(battle, side))
	events.append_array(Statuses.start_phase(battle, side))
	events.append_array(Skills.start_phase(battle, side))
	Ults.charge_phase(battle, side)
	events.append_array(Reinforcement.start_phase(battle, side))
	events.append_array(Hand.start_phase(battle, side))
	return events
