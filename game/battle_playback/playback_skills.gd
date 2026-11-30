extends "res://game/battle_playback/playback_board.gd"
## スキルと必殺技、軍略、状態のイベントの再生。

const ArmyLook := preload("res://game/army_look.gd")


## スキルを使った。対象のほうを向いて手を振り、スキルの名前をスキルの色で出す。足元にスキルの色の輪が広がり、
## スキルごとの形が対象に届く（battle_effects.gd の skill_flash）。届いてから、続くイベントが効果を見せる。
func _play_skill_used(event: SkillUsedEvent) -> void:
	var view := _view(event.unit_id)
	var at := BoardView.cell_center(event.target)
	if not at.is_equal_approx(view.position):
		view.face(at - view.position)
	_acted_with_effect = true
	_after_skill = true
	var color: Color = BattleEffects.SKILL_COLORS[event.skill]
	_pop_number(view.position + Vector3(0.0, 0.5, 0.0), Names.skill(Skills.by_id(event.skill)), color.lightened(0.45))
	_effects.skill_flash(event.skill, view.position, at)
	await after(maxf(view.play_attack(), BattleEffects.SKILL_TIME))


## スキルをまた使えるようになった。魔力解放のときだけ、駒の上に知らせる（クールダウンが明けただけのときは何も出さない。
## 残りは駒の情報とスキルのボタンに出る）。
func _play_skill_ready(event: SkillReadyEvent) -> void:
	if _in_ult_effects and _views.has(event.unit_id):
		_pop_number(_view(event.unit_id).position, Text.t("battle.pop.skill_ready"), BattleEffects.SKILL_COLORS[event.skill].lightened(0.45))


## 必殺技を使った。画面が必殺技の色に一瞬光り、必殺技の名前を大きく出す。
## 効果（駒ごとの状態など）は、続くイベントを _play_all がまとめて同時に見せる（_play_ult_effects）。
func _play_ult_used(event: UltUsedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	var color: Color = BattleHud.ULT_COLORS[event.ult]
	_hud.flash_screen(color)
	_sound(&"ult")  # 音の山が、続く光の柱（_play_ult_effects）に重なる
	_hud.show_banner(Text.t("battle.banner.ult", {"side": side_name.call(event.side), "ult": Names.ult(Ults.by_id(event.ult))}), color, true)
	await after(0.5)


## 必殺技の効果（必殺技のすぐあとに続く、状態が付いた・スキルが使えるようになった）を、駒ごとに順にではなく、全員に同時に見せる。
## 効果の掛かった駒に陣営の色の光の柱が立ち、それぞれの知らせが一度に出る。待つのは 1 回だけ。
func _play_ult_effects(side: Unit.Side, effects: Array[BattleEvent]) -> void:
	var points: Array[Vector3] = []
	_in_ult_effects = true
	for event in effects:
		var unit_id: int = event.get(&"unit_id")
		if _views.has(unit_id):
			points.append(_view(unit_id).position)
		_play(event)  # 待たずに始めて、同時に流す
	_in_ult_effects = false
	_effects.ult_burst(points, team_colors[side])
	await after(ULT_EFFECTS_TIME)


## 札を使った（手札。docs/hand-cards.md）。札の顔が、使った側の手もと（相手なら画面の上）から相手の兵（相手を選ばない札は画面の真ん中）へ飛んで弾ける。
## 相手の兵がいれば、カメラを寄せて、兵の上に札の名前を出す。必殺の札は、画面の真ん中で大きく開いて見せ、画面を光らせ、強い知らせを出す。
## 効果は、続くイベントが見せる（札が飛び終えてから。同時に 2 つの物を動かさない）。
func _play_card_played(event: CardPlayedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	_after_skill = false
	var name := Names.card(event.card)
	var special := Card.is_special(event.card)
	var view: UnitView = _view(event.unit_id) if event.unit_id != 0 and _views.has(event.unit_id) else null
	var at := view.position if view != null else (BoardView.cell_center(event.target) if event.target != Board.NO_CELL else Vector3.INF)
	if at != Vector3.INF:
		_rig.focus_on(at)
	var middle: Vector2 = _hud.screen_size() / 2.0
	var target := func() -> Vector2: return _rig.camera.unproject_position(at) if at != Vector3.INF and _rig != null else middle
	if special:
		var color: Color = team_colors[event.side]
		_sound(&"ult")
		_hud.show_banner(Text.t("battle.banner.special", {"side": side_name.call(event.side), "card": name}), color, true)
		await _hud.fly_card(event.card, _hud.card_origin(event.side, true), target)
		_hud.flash_screen(color)
		if at != Vector3.INF:
			_flash(at, COLOR_CARD, 1.6)
		await after(0.2)
		return
	_sound(&"ui_confirm")
	await _hud.fly_card(event.card, _hud.card_origin(event.side, false), target)
	if view != null:
		_flash(view.position, COLOR_CARD, 1.1)
		_pop_number(view.position + Vector3(0.0, 0.7, 0.0), Text.t("battle.pop.card", {"card": name}), COLOR_CARD)
	elif at != Vector3.INF:
		_flash(at, COLOR_CARD, 1.1)
	else:
		_hud.show_banner(Text.t("battle.banner.card", {"side": side_name.call(event.side), "card": name}), COLOR_CARD)
	await after(0.25)


## 札を引いた。下の手札の帯が増えるので、ここは音だけ（帯は refresh_status が描き直す）。
func _play_card_drawn(_event: CardDrawnEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)


## 札を捨てた・捨てさせられた。手札の帯は refresh_status が描き直す。
func _play_card_discarded(_event: CardDiscardedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)


## 番の始めに山が 0 枚だった。手札の帯を描き直す（選ぶのは、場面の窓か CPU）。
func _play_pile_choice_offered(_event: PileChoiceOfferedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)


## 捨て札が山に戻った。山の残りは refresh_status が描き直す。
func _play_pile_shuffled(event: PileShuffledEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	if event.reason == PileShuffledEvent.Reason.REBUILD:
		_hud.show_banner(Text.t("battle.banner.pile_rebuilt", {"side": side_name.call(event.side)}), COLOR_CARD)
		await after(0.35)


## 手札の決まりでダメージを受けた（再構築・山が 0 枚で引く・残響）。
func _play_hand_damaged(event: HandDamagedEvent) -> void:
	if not _views.has(event.unit_id):
		return
	if event.reason == HandDamagedEvent.Reason.NO_DRAW:
		await _play_hit(event, COLOR_CARD, 0.12)  # 散るダメージは、味方の全員に続けて
		return
	_rig.focus_on(_view(event.unit_id).position)
	await _play_hit(event, COLOR_CARD, 0.3)


## 札（封印）でスキルのクールダウンが増えた。兵の上に知らせる。
func _play_skill_sealed(event: SkillSealedEvent) -> void:
	if _views.has(event.unit_id):
		_pop_number(_view(event.unit_id).position, Text.t("battle.pop.sealed", {"turns": event.cooldown}), COLOR_CARD)
		await after(0.3)


## 札で押し出された。隣のマスへ滑る。
func _play_pushed(event: UnitPushedEvent) -> void:
	var view := _view(event.unit_id)
	_flash(view.position, COLOR_CARD, 0.9)
	var slide := create_tween()
	slide.tween_property(view, "position", BoardView.cell_center(event.to), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_rig.focus_on(BoardView.cell_center(event.to))
	await slide.finished


## 必殺技のゲージがいっぱいになった。上の帯のゲージを「READY」にする（ボタンは、自分の番に押せるようになる）。
func _play_ult_ready(_event: UltReadyEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	_sound(&"ult_ready")


## 軍略が攻撃に効いた（docs/troop-traits.md）。軍略を持つ側の駒の上に、軍略の名前と増減の札を出す（ダメージの数の手前）。
func _play_trait_triggered(event: TraitTriggeredEvent) -> void:
	var down := Traits.shields(event.trait_id)
	var text := Text.t("battle.pop.trait_down" if down else "battle.pop.trait_up",
		{"effect": Names.troop_trait(event.trait_id), "amount": event.amount})
	_pop_number(_view(event.unit_id).position + Vector3(0.0, 0.35, 0.0), text, _trait_color(event.trait_id).lightened(0.3))
	await after(0.3)


## 補給線で回復した（docs/troop-traits.md）。回復した駒の上に、軍略の名前と回復の量を出す。
func _play_supply_healed(event: SupplyHealedEvent) -> void:
	if not _views.has(event.unit_id):
		return
	var text := Text.t("battle.pop.trait_up", {"effect": Names.troop_trait(Traits.Id.SUPPLY), "amount": event.amount})
	_pop_number(_view(event.unit_id).position + Vector3(0.0, 0.6, 0.0), text, _trait_color(Traits.Id.SUPPLY).lightened(0.3))
	await _play_heal(event, true)


## 軍略の札の色（その軍略の軍の色）。
static func _trait_color(id: int) -> Color:
	return ArmyLook.color(Traits.army_of(id))


## 駒に状態が付いた。状態の名前を出す（付いている状態は、駒の情報に出る）。
func _play_status_applied(event: StatusAppliedEvent) -> void:
	if _after_skill and event.status != Status.Type.FATIGUE:
		return  # スキルの名前と形が見せている（反動は、スキルの形では分からないので出す）
	_pop_number(_view(event.unit_id).position, Names.status(event.status), Color("9fd8ff"))
	await after(0.25)


## 駒の状態が外れた。使い切ったときは、ダメージや攻撃の再生が見せているので、ここでは何も出さない。
func _play_status_removed(event: StatusRemovedEvent) -> void:
	if event.reason == StatusRemovedEvent.Reason.CONSUMED:
		return
	var key := "battle.pop.status_broken" if event.reason == StatusRemovedEvent.Reason.MOVED else "battle.pop.status_expired"
	_pop_number(_view(event.unit_id).position, Text.t(key, {"status": Names.status(event.status)}), Color("b8c4d0"))
	await after(0.2)
