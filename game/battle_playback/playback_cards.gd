extends "res://game/battle_playback/playback_finisher.gd"
## 札（手札。docs/hand-cards.md）のイベントの再生。札が飛んだあとの「起きたこと」を、目で追える形で見せる
## （札ごとの見え方の表は docs/hand-cards.md の「使うと何が見えるか」）。
## - 手札・山・捨て札に触る札: 帯の上で札が動く（引く = 山から手もとへ滑り込む、捨てさせる = 手もとの札が砕ける、混ぜて戻す = 捨て札が山へ流れる）。
##   再生の間、帯の枚数と扇の札も、出来事に合わせて増え減りする（相手の札が飛ぶ間は、相手の枚数がもう減っている）。
## - クールダウン・行動に触る札: 掛かった兵の上に短い形（糸と針、時計の針と光、時計の針と鎖）。絡みは、掛かっている間ずっと足元に縫い目。
## - 全体に掛かる札（2 体以上）: 掛かった兵を、画面の左から順に短く光らせる（盤を横切る波）。必殺の札は、兵ごとに金の柱も立つ。
## 記録（再生の盤・ログ）には、起きた順に食わせる（見せる順を替えても、ログの行の順は変わらない）。

const CardEffects := preload("res://game/card_effects.gd")

## 札の効果のイベント: 札を使ったすぐあとに続く、これらの種類のイベントを、play_all が集めて _play_card_effects に渡す。
static func card_effect_kinds() -> Array[Script]:
	return [CardDrawnEvent, CardDiscardedEvent, PileShuffledEvent, StatusAppliedEvent, SkillReadyEvent, SkillSealedEvent]

## 全体に掛かる札で、兵を順に光らせる間（秒）と、順に光らせる全体の長さの上限、最後の兵のあとに待つ秒数。
const CARD_WAVE_STEP := 0.1
const CARD_WAVE_SPAN := 0.8
const CARD_WAVE_TAIL := 0.45
## 全体に掛かる札で、掛かった兵へカメラを向けてから波を始めるまでの秒数と、兵の広がり（マス）からカメラの距離を決める倍率。
const CARD_WAVE_AIM := 0.3
const CARD_WAVE_FIT := 1.7
## 1 体に掛かった札の形を見せる秒数。
const CARD_MARK_TIME := 0.42
## 状態ごとの、札で付いたときの形の色。
const COLOR_RESOLVE := Color("ff8a4a")
const COLOR_BRACE := Color("e8c878")
const COLOR_BARRIER := Color("9fd8ff")
const COLOR_AIM := Color("ff6b6b")

## いま効果を見せている札（無ければ -1）。
var _card_in_play := -1
## 全体に掛かる札の効果を、兵を順に光らせて見せている途中か（待たずに次の兵へ）。_card_wave_named は、名前の文字を出し終えたか（最初の 1 体だけに出す）。
var _card_wave := false
var _card_wave_named := false


## event が札の効果のイベントの種類か。
static func is_card_effect(event: BattleEvent) -> bool:
	for kind in card_effect_kinds():
		if is_instance_of(event, kind):
			return true
	return false


## 札を使った（手札。docs/hand-cards.md）。札の顔が、使った側の手もと（相手なら画面の上）から相手の兵（相手を選ばない札は画面の真ん中）へ飛んで弾ける。
## 手札の帯の持ち主の札は、飛び立つときに扇から抜け、相手の札なら、相手の枚数が飛び立つときに減る。
## 相手の兵がいれば、カメラを寄せて、兵の上に札の名前を出す。帯の持ち主でない側（相手・リプレイ）の札は、名前の帯も出す（何を使ったか分かるように）。
## 必殺の札は、必殺の見せ場（playback_finisher.gd）: 帯に将の姿・札の名前・札の顔が出て、技ごとの動きを見せる（札は飛ばさない）。
## 効果は、続くイベントが見せる（札が飛び終えてから。同時に 2 つの物を動かさない）。
func _play_card_played(event: CardPlayedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	_after_skill = false
	var name := Names.card(event.card)
	var special := Card.is_special(event.card)
	var mine := event.side == _hud.band_side()
	if not special:
		if mine:
			_hud.fan_take(event.card)
		else:
			_hud.hand_counts(event.side, event.hand_size)
	var view: UnitView = _view(event.unit_id) if event.unit_id != 0 and _views.has(event.unit_id) else null
	var at := view.position if view != null else (BoardView.cell_center(event.target) if event.target != Board.NO_CELL else Vector3.INF)
	if special:
		if mine:
			_hud.special_flip(event.card)  # 必殺の欄の札は、飛び立つ（見せ場が始まる）ときに裏返る
		await _finisher_open(event.side, name, event.card, Card.army_of(event.card), Text.t("battle.finisher.special", {"side": side_name.call(event.side)}), event.card)
		await _finisher_move(event.card, event.side, at)
		return
	if at != Vector3.INF:
		_rig.focus_on(at)
	var middle: Vector2 = _hud.screen_size() / 2.0
	var target := func() -> Vector2: return _rig.camera.unproject_position(at) if at != Vector3.INF and _rig != null else middle
	_sound(&"card_play")
	if not mine or view == null:
		_hud.show_banner(Text.t("battle.banner.card", {"side": side_name.call(event.side), "card": name}), COLOR_CARD)
	await _hud.fly_card(event.card, _hud.card_origin(event.side), target)
	if view != null:
		_flash(view.position, COLOR_CARD, 1.1)
		_pop_number(view.position + Vector3(0.0, 0.7, 0.0), Text.t("battle.pop.card", {"card": name}), COLOR_CARD)
	elif at != Vector3.INF:
		_flash(at, COLOR_CARD, 1.1)
	await after(0.25)


## 札の効果（札を使ったすぐあとに続く、札の効果のイベント）を見せる。手札・山・捨て札の出来事は起きた順に 1 つずつ（帯の上）。
## 兵に掛かる出来事は、1 体なら、その兵の上に形を出して待つ。2 体以上なら、画面の左から順に短く光らせる（_card_wave_play）。
## 飛ばしている（skipping）間は、見せずに済ませる。
func _play_card_effects(use: CardPlayedEvent, effects: Array[BattleEvent]) -> void:
	_card_in_play = use.card
	var on_units: Array[BattleEvent] = []
	var mixed := false  # 兵の出来事のあとに、帯の出来事が来る（いまの札には無い。来たら、起きた順のまま 1 つずつ見せる）
	for event in effects:
		var unit_event := event is StatusAppliedEvent or event is SkillReadyEvent or event is SkillSealedEvent
		if not unit_event and not on_units.is_empty():
			mixed = true
		if unit_event:
			on_units.append(event)
	for event in effects:
		if not mixed and on_units.has(event):
			continue  # 兵の出来事は下でまとめて（飛ばすときも、1 度だけ済ませる）
		if skipping:
			_settle(event)
		else:
			await _play(event)
	if not mixed and not on_units.is_empty():
		if skipping:
			for event in on_units:
				_settle(event)
		elif on_units.size() == 1:
			await _play(on_units[0])
		else:
			await _card_wave_play(use, on_units)
	_card_in_play = -1
	if Card.is_special(use.card):
		_finisher_end()


## 全体に掛かる札: 記録（再生の盤・ログ）には起きた順に食わせ、見せるのは画面の左から右へ、兵を順に短く光らせる（盤を横切る波）。
## 名前の文字は最初の 1 体だけ。必殺の札は、兵ごとに金の光の柱も立つ。
func _card_wave_play(use: CardPlayedEvent, events: Array[BattleEvent]) -> void:
	var order: Array[BattleEvent] = []
	for event in events:
		played_count(event)
		_feed(event)
		if _views.has(event.get(&"unit_id")):
			order.append(event)
	var camera := _rig.camera if _rig != null else null
	var screen_x := func(event: BattleEvent) -> float:
		var at := _view(event.get(&"unit_id")).position
		return camera.unproject_position(at).x if camera != null and camera.is_inside_tree() else at.x
	order.sort_custom(func(a: BattleEvent, b: BattleEvent) -> bool: return screen_x.call(a) < screen_x.call(b))
	var step := minf(CARD_WAVE_STEP, CARD_WAVE_SPAN / maxf(order.size(), 1.0))
	# 掛かった兵がみな見えるよう、カメラを兵の真ん中へ寄せ、広がりが入るまで引く（見せ終えたら、元の距離へ戻す）。
	var back_to := -1.0
	if _rig != null and not order.is_empty():
		var low := Vector3.INF
		var high := -Vector3.INF
		for event in order:
			var at := _view(event.get(&"unit_id")).position
			low = low.min(at)
			high = high.max(at)
		_rig.focus_on((low + high) / 2.0)
		var spread := maxf(high.x - low.x, high.z - low.z) * CARD_WAVE_FIT
		if spread > _rig.target_distance():
			back_to = _rig.target_distance()
			_rig.zoom_to(spread)
		await after(CARD_WAVE_AIM)
		order.sort_custom(func(a: BattleEvent, b: BattleEvent) -> bool: return screen_x.call(a) < screen_x.call(b))
	_card_wave = true
	_card_wave_named = false
	for event in order:
		if skipping:
			break
		if Card.is_special(use.card):
			_effects.ult_burst([_view(event.get(&"unit_id")).position] as Array[Vector3], COLOR_CARD)
		call(_players[event.get_script()], event)  # 待たずに始めて、次の兵へ
		await after(step)
	_card_wave = false
	if not skipping:
		await after(CARD_WAVE_TAIL)
	if back_to > 0.0:
		_rig.zoom_to(back_to)


## 再生した数に 1 を足す（_play と同じ数え方。検査用）。
func played_count(event: BattleEvent) -> void:
	played[event.get_script()] = played.get(event.get_script(), 0) + 1


## 兵の上に、札の効果の名前を出す（全体に掛かる札では、最初の 1 体だけ）。
func _card_mark_name(at: Vector3, text: String, color: Color) -> void:
	if _card_wave and _card_wave_named:
		return
	_card_wave_named = true
	_pop_number(at, text, color)


## 1 体に掛かった札の形を見せ終わるまで待つ（全体に掛かる札では待たない）。
func _card_mark_wait() -> void:
	if not _card_wave:
		await after(CARD_MARK_TIME)


## 駒に状態が付いた。札で付いたときは、状態ごとの形を兵の上に出す（絡み: 糸と針、奮起: 立ちのぼる火、構え: 足元へ締まる輪、
## バリア: 泡、照準: 十字、突撃: 光の柱）。それ以外は、状態の名前を出す（playback_skills.gd）。
func _play_status_applied(event: StatusAppliedEvent) -> void:
	if _card_in_play < 0 or not _views.has(event.unit_id):
		await super(event)
		return
	var view := _view(event.unit_id)
	var at := view.position
	view.set_status_mark(true)
	match event.status:
		Status.Type.SNARE:
			CardEffects.snare(_effects, at)
			view.set_snare_mark(true)
		Status.Type.RESOLVE:
			_effects._rise(at, COLOR_RESOLVE)
		Status.Type.BRACE:
			_effects._ring(at + Vector3(0.0, 0.08, 0.0), COLOR_BRACE, 1.8, 0.9, 0.32)
			_effects._burst(at + Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0), COLOR_BRACE, 0.7, 0.2)
		Status.Type.BARRIER:
			_effects._bubble(at + Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0), COLOR_BARRIER)
		Status.Type.AIM:
			_effects._reticle(at + Vector3(0.0, BattleEffects.BODY_HEIGHT, 0.0), COLOR_AIM)
		Status.Type.ASSAULT:
			_effects._pillar(at, team_colors[replay.side_of(event.unit_id)] if replay.side_of(event.unit_id) >= 0 else COLOR_CARD, 0.5, 2.4, 0.45)
		_:
			_flash(at, COLOR_CARD, 0.9)
	_card_mark_name(at, Names.status(event.status), Color("9fd8ff"))
	await _card_mark_wait()


## スキルをまた使えるようになった。札（瞑想・魔力解放）なら、兵の頭の上で時計の針が逆に回り、光が弾ける。
func _play_skill_ready(event: SkillReadyEvent) -> void:
	if _card_in_play < 0 or not _views.has(event.unit_id):
		await super(event)
		return
	var at := _view(event.unit_id).position
	CardEffects.clock(_effects, at, true)
	_card_mark_name(at, Text.t("battle.pop.skill_ready"), BattleEffects.SKILL_COLORS[event.skill].lightened(0.45))
	await _card_mark_wait()


## 札（制圧射撃）でスキルのクールダウンが増えた。兵の頭の上で時計の針が進み、鎖の輪が締まる。兵の上に知らせる。
func _play_skill_sealed(event: SkillSealedEvent) -> void:
	if not _views.has(event.unit_id):
		return
	var at := _view(event.unit_id).position
	CardEffects.clock(_effects, at, false)
	_card_mark_name(at, Text.t("battle.pop.sealed", {"turns": event.cooldown}), COLOR_CARD)
	await _card_mark_wait()


## 札を引いた。山の札が手もとへ滑り込み（札の効果のときだけ。番の始めの 1 枚は滑らせない）、帯の枚数と扇が増える。
func _play_card_drawn(event: CardDrawnEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	_sound(&"card_draw")
	if _card_in_play >= 0:
		await _hud.draw_card(event.side, event.card)
	_hud.hand_counts(event.side, event.hand_size, event.pile_left)
	if event.side == _hud.band_side():
		_hud.fan_put(event.card)


## 札を捨てた・捨てさせられた。捨てさせられた（撹乱・封鎖）なら、その札が手もとで砕ける。帯の枚数と扇が減る。
func _play_card_discarded(event: CardDiscardedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	_sound(&"card_discard")
	if event.side == _hud.band_side():
		_hud.fan_take(event.card)
	if event.reason == CardDiscardedEvent.Reason.DISRUPTED:
		_hud.hand_counts(event.side, event.hand_size)
		await _hud.shatter_card(event.side, event.card)
	_hud.hand_counts(event.side, event.hand_size, -1, event.discard_size)


## 捨て札が山に戻った。札（補給・大補給）なら、捨て札の札が山へ流れる。山の残りと捨て札の枚数を描き直す。
## 山切れの再構築は、知らせの帯も出す。
func _play_pile_shuffled(event: PileShuffledEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	_sound(&"pile_shuffle")
	if _card_in_play >= 0 or event.reason == PileShuffledEvent.Reason.REBUILD:
		await _hud.recycle_cards(event.side)
	_hud.hand_counts(event.side, -1, event.pile_size, 0)
	if event.reason == PileShuffledEvent.Reason.REBUILD:
		_hud.show_banner(Text.t("battle.banner.pile_rebuilt", {"side": side_name.call(event.side)}), COLOR_CARD)
		await after(0.35)


## 番の始めに山が 0 枚だった。手札の帯を描き直す（選ぶのは、場面の窓か CPU）。
func _play_pile_choice_offered(_event: PileChoiceOfferedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)


## 手札の決まりでダメージを受けた（再構築・山が 0 枚で引く・残響）。
func _play_hand_damaged(event: HandDamagedEvent) -> void:
	if not _views.has(event.unit_id):
		return
	if event.reason == HandDamagedEvent.Reason.NO_DRAW:
		await _play_hit(event, COLOR_CARD, 0.12)  # 散るダメージは、味方の全員に続けて
		return
	_rig.focus_on(_view(event.unit_id).position)
	await _play_hit(event, COLOR_CARD, 0.3)


## 札で押し出された。隣のマスへ滑る。
func _play_pushed(event: UnitPushedEvent) -> void:
	var view := _view(event.unit_id)
	_flash(view.position, COLOR_CARD, 0.9)
	var slide := create_tween()
	slide.tween_property(view, "position", BoardView.cell_center(event.to), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_rig.focus_on(BoardView.cell_center(event.to))
	await slide.finished
