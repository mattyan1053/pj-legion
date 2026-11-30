extends "res://game/battle_playback/playback_base.gd"
## 駒のイベントの再生: 動く・戻す・転移、当たる、回復、経験とレベルアップ、進化、跳ぶ・入れ替わる、倒れる、湧く。


func _play_moved(event: UnitMovedEvent) -> void:
	if event.path.size() < 2:
		return
	var view := _view(event.unit_id)
	var side := replay.side_of(event.unit_id)
	var step_time := CRUISE_STEP_TIME if event.cruise else STEP_TIME
	if side == Unit.Side.NEUTRAL:
		step_time = NEUTRAL_STEP_TIME
	if cut_step_time > 0.0:
		step_time = cut_step_time
	# 自分で動かしていない駒（CPU の駒、中立の駒）は、歩いている間、カメラが追いかける（長く歩いても、画面の外へ出ていかない）。
	var followed := _camera_follows(side)
	if followed:
		camera_follows[event.unit_id] = camera_follows.get(event.unit_id, 0) + 1
		_rig.follow(view)
	view.play_run()
	var tween := create_tween()  # 再生の側の Tween（駒の側に持たせると、駒が消えたとき終わりを待ち続ける）
	walk(tween, view, event.path, step_time)
	await tween.finished
	view.play_idle()
	if followed:
		_rig.follow(null)


## 道順（path。マスの列）を歩く動きを、tween に積む。道順の全部のマスを 1 つの Tween につなぐ
## （マスごとに Tween を作って終わりを待つと、マスの境目ごとに 1 コマ止まり、歩きがカクつく）。
## 曲がり角は、向きを短く（TURN_TIME）回して替える（一瞬で替えると、そこでもカクつく）。回る向きは、近いほう。
## 歩き出しの向きは、その場で替える（最初の 1 歩を遅らせない）。
static func walk(tween: Tween, view: Node3D, path: Array, step_time: float) -> void:
	var from := view.position
	var heading := view.rotation.y
	for i in range(1, path.size()):
		var target: Vector3 = (view as UnitView).spot(path[i]) if view is UnitView else BoardView.cell_center(path[i])
		tween.tween_property(view, "position", target, step_time)
		var step := target - from
		if Vector2(step.x, step.z).length() > 0.001:
			var want := heading + wrapf(atan2(step.x, step.z) - heading, -PI, PI)
			if i == 1:
				view.rotation.y = want
			elif not is_equal_approx(want, heading):
				tween.parallel().tween_property(view, "rotation:y", want, minf(TURN_TIME, step_time))
			heading = want
		from = target


func _play_undone(event: MoveUndoneEvent) -> void:
	var view := _view(event.unit_id)
	var tween := create_tween()
	tween.tween_property(view, "position", view.spot(event.to), 0.15)
	await tween.finished


## 道順どおりに歩いたあとの、ポータルの転移。入ったポータルで縮んで消え、出たポータルに現れる。
func _play_warped(event: UnitWarpedEvent) -> void:
	var view := _view(event.unit_id)
	var color := BoardView.portal_color(replay.board, event.from)
	var to := BoardView.cell_center(event.to)
	_flash(BoardView.cell_center(event.from), color, 0.9)
	_sound(&"portal")
	var shrink := create_tween()
	shrink.tween_property(view, "scale", Vector3.ONE * 0.05, 0.16)
	await shrink.finished
	view.position = to
	if not _quiet_playback:
		_rig.focus_on(to)  # 行き先が画面の外でも、どこへ出たかが見えるようにする（静かな場面では、カメラを動かさない）。
	_flash(to, color, 0.9)
	var grow := create_tween()
	grow.tween_property(view, "scale", Vector3.ONE, 0.16)
	await grow.finished


## 駒の攻撃。攻撃の動きのあとに被弾。
func _play_attack_damaged(event: AttackDamagedEvent) -> void:
	var target := _view(event.unit_id)
	var attacker := _view(event.attacker_id)
	_show_strike(event.attacker_id, attacker, target)
	attacker.face(target.position - attacker.position)
	target.face(attacker.position - target.position)
	await _strike(attacker, target.position)
	await _play_hit(event, Color("ffe9a8"), 0.45)


## 爆発のダメージ（攻撃した駒がいない）は、被弾だけを続けて見せる。
func _play_explosion_damaged(event: ExplosionDamagedEvent) -> void:
	await _play_hit(event, Color("ffb14a"), 0.15)


## スキルのダメージ（使った駒の動きは SkillUsedEvent が見せた）は、被弾だけを続けて見せる。
func _play_skill_damaged(event: SkillDamagedEvent) -> void:
	await _play_hit(event, Color("ff7a4a"), 0.15)


func _play_hit(event: UnitDamagedEvent, color: Color, wait: float) -> void:
	var target := _view(event.unit_id)
	target.play_hit()
	target.set_hp(event.hp)
	if event.is_blocked():
		_sound(&"blocked")
		_pop_number(target.position, Text.t("battle.pop.blocked", {"status": Names.status(event.blocked_by as Status.Type)}), Color("9fd8ff"))
	elif event.critical:
		_sound(&"critical")
		_pop_number(target.position, Text.t("battle.pop.critical", {"amount": event.amount}), Color("ff5a4a"))
	else:
		_pop_number(target.position, "-%d" % event.amount, color)
	await after(wait)


## 回復役の回復。回復役が相手のほうを向いて手を振り、相手に光と数を出す。
func _play_healer_healed(event: HealerHealedEvent) -> void:
	var healer := _view(event.healer_id)
	var target := _view(event.unit_id)
	healer.face(target.position - healer.position)
	_acted_with_effect = true
	await after(healer.play_attack())
	await _play_heal(event, true)


## 回復の泉（フェーズの始め）は、光と数を出す。
func _play_spring_healed(event: SpringHealedEvent) -> void:
	await _play_heal(event, true)


## 再生（進化先の特性。フェーズの始め）も、光と数を出す。
func _play_regeneration_healed(event: RegenerationHealedEvent) -> void:
	await _play_heal(event, true)


func _play_heal(event: UnitHealedEvent, glow: bool) -> void:
	var view := _view(event.unit_id)
	view.set_hp(event.hp)
	_sound(&"heal")
	_pop_number(view.position, "+%d" % event.amount, Color("9cf09c"))
	if glow:
		_flash(view.position, BoardView.COLOR_SPRING_CROSS, 0.8)
	await after(0.35)


## 経験値が入った。数を小さく出すだけ（たまった量は左下の駒の情報に出る）。
func _play_experience_gained(event: ExperienceGainedEvent) -> void:
	var view := _view(event.unit_id)
	_pop_number(view.position + Vector3(0.0, 0.35, 0.0), Text.t("battle.pop.experience", {"amount": event.amount}), COLOR_EXPERIENCE)
	await after(0.2)


## レベルが上がった。札のレベルと HP のバーを描き直し、光と知らせを出す。
func _play_level_up(event: LevelUpEvent) -> void:
	var view := _view(event.unit_id)
	view.set_growth(event.level, event.max_hp)
	view.set_hp(event.hp)
	_flash(view.position + Vector3(0.0, 0.5, 0.0), COLOR_LEVEL_UP, 1.4)
	_sound(&"level_up")
	_pop_number(view.position + Vector3(0.0, 0.6, 0.0), Text.t("battle.pop.level_up", {"level": event.level}), COLOR_LEVEL_UP)
	await after(0.5)


## 進化先を選べるようになった。光と知らせだけ（選択肢は、再生が終わったあとに _refresh が出す）。
func _play_evolution_offered(event: EvolutionOfferedEvent) -> void:
	var view := _view(event.unit_id)
	_flash(view.position + Vector3(0.0, 0.5, 0.0), COLOR_EVOLUTION, 1.6)
	_pop_number(view.position + Vector3(0.0, 0.6, 0.0), Text.t("battle.pop.evolution_ready"), COLOR_EVOLUTION)
	await after(0.4)


## 進化した。札に印を付け、HP のバーを新しい最大 HP で描き直し、進化先の名前を出す。
func _play_evolved(event: UnitEvolvedEvent) -> void:
	var view := _view(event.unit_id)
	view.set_evolved(event.max_hp)
	view.set_hp(event.hp)
	_flash(view.position + Vector3(0.0, 0.5, 0.0), COLOR_EVOLUTION, 1.8)
	_sound(&"evolved")
	_pop_number(view.position + Vector3(0.0, 0.6, 0.0), Names.evolution(event.evolution), COLOR_EVOLUTION)
	await after(0.6)


## 変身した（Shift。docs/shifters.md）。番の知らせの帯が引いてから、カメラがその駒に寄り、前の姿が震えて縮んで消え、
## 同じ所から変わったあとの姿（大きさも）が膨らんで現れ、吠えて（声と、ひと揺れ）、変わった先の名前の帯。2 秒ほど。
## どれも 1 つずつ続ける（同時に 2 つの物が進んで見えないように）。寄った距離は、終わったら元へ戻す。時間はほかの演出と同じく、演出の速さに従う。
func _play_shifted(event: UnitShiftedEvent) -> void:
	while _hud.is_banner_shown() and not _quiet_playback:  # 番の知らせの帯が引いてから（同時に 2 つが進んで見えないように）
		await after(0.05)
	var old := _view(event.unit_id)
	var at := UnitView.spot_of(event.cell, event.size)
	var distance := _rig.target_distance()
	if not _quiet_playback:
		_rig.focus_on(at)
		_rig.zoom_to(minf(distance, SHIFT_CLOSE_DISTANCE + 3.0 * (event.size - 1)))
		await after(SHIFT_TIMES[0])
	# 震えて、縮んで消える。
	var shake := create_tween()
	for i in 4:
		shake.tween_property(old, "rotation:y", old.rotation.y + (0.18 if i % 2 == 0 else -0.18), SHIFT_TIMES[1] / 5.0)
	shake.tween_property(old, "rotation:y", old.rotation.y, SHIFT_TIMES[1] / 5.0)
	await shake.finished
	_flash(old.position + Vector3(0.0, 0.4, 0.0), COLOR_SHIFT, 1.4)
	var shrink := create_tween()
	shrink.tween_property(old, "scale", Vector3.ONE * 0.05, SHIFT_TIMES[2]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await shrink.finished
	var facing := old.rotation.y
	old.queue_free()
	# 膨らんで現れる。
	var view: UnitView = UnitView.new()
	view.position = at
	_stage.add_child(view)
	view.setup(event.kind, team_colors[event.side], event.hp, event.max_hp, &"", &"", event.size)
	view.rotation.y = facing
	_views[event.unit_id] = view
	_flash(at + Vector3(0.0, 0.5, 0.0), COLOR_SHIFT, 1.2 + 0.6 * event.size)
	view.scale = Vector3.ONE * 0.05
	var grow := create_tween()
	grow.tween_property(view, "scale", Vector3.ONE, SHIFT_TIMES[3]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await grow.finished
	# 吠える（声と、ひと揺れ）。
	_sound(&"boss_roar")
	var roar := create_tween()
	roar.tween_property(view, "scale", Vector3.ONE * 1.1, SHIFT_TIMES[4] * 0.4).set_trans(Tween.TRANS_SINE)
	roar.tween_property(view, "scale", Vector3.ONE, SHIFT_TIMES[4] * 0.6).set_trans(Tween.TRANS_SINE)
	await roar.finished
	# 名前の帯。
	_hud.show_banner(Text.t("battle.banner.shifted", {"side": side_name.call(event.side), "kind": Names.kind(event.kind)}), team_colors[event.side])
	await after(SHIFT_TIMES[5])
	if not _quiet_playback:
		_rig.zoom_to(distance)


## スキルで跳んだ（シャドウステップ）。その場で縮んで消え、着いたマスに現れる。
func _play_teleported(event: UnitTeleportedEvent) -> void:
	await _blink([[_view(event.unit_id), event.to]])


## 2 体の位置が入れ替わった（シャドウステップ）。2 体とも同時に消えて、互いのマスに現れる。
func _play_swapped(event: UnitsSwappedEvent) -> void:
	await _blink([[_view(event.unit_id), event.other_from], [_view(event.other_id), event.from]])


## 駒を、間を通さずに別のマスへ移す。moves は [駒の見た目, 行き先のマス] の列（同時に移す）。
func _blink(moves: Array[Array]) -> void:
	var color := Color("b98cff")
	var shrink := create_tween().set_parallel()
	for move in moves:
		var view: UnitView = move[0]
		_flash(view.position, color, 0.9)
		shrink.tween_property(view, "scale", Vector3.ONE * 0.05, 0.14)
	await shrink.finished
	var grow := create_tween().set_parallel()
	for move in moves:
		var view: UnitView = move[0]
		view.position = BoardView.cell_center(move[1])
		_flash(view.position, color, 0.9)
		grow.tween_property(view, "scale", Vector3.ONE, 0.14)
	_rig.focus_on((moves[0][0] as UnitView).position)
	await grow.finished


## 行動済みの駒が、行動前に戻った（アドレナリン注射）。行動済みの見た目を戻し、光と知らせを出す。
func _play_reactivated(event: UnitReactivatedEvent) -> void:
	var view := _view(event.unit_id)
	view.set_acted(false)
	_flash(view.position, Color("ffd24a"), 0.9)
	_pop_number(view.position + Vector3(0.0, 0.3, 0.0), Text.t("battle.pop.refreshed"), Color("ffd24a"))
	await after(0.25)


## 聖域（フェーズの始め）も、光と数を出す。
func _play_sanctuary_healed(event: SanctuaryHealedEvent) -> void:
	await _play_heal(event, true)


func _play_defeated(event: UnitDefeatedEvent) -> void:
	var view := _view(event.unit_id)
	_views.erase(event.unit_id)
	_sound(&"defeated")
	await view.play_death()


## 増援の兵が加わった（Reinforcement）。盤の外から、置いたマスまで歩いて入る（道は walk_in.gd）。カメラは歩く兵を追う。
## 行動済みで加わった兵は、着いてから行動済みの姿にする。
func _play_joined(event: UnitJoinedEvent) -> void:
	var path := WalkIn.path_from_edge(replay.board, event.cell, event.size)
	var view: UnitView = UnitView.new()
	view.position = UnitView.spot_of(path[0], event.size)
	_stage.add_child(view)
	view.setup(event.kind, team_colors[event.side], event.hp, event.max_hp, unit_looks.get(event.unit_id, &""), &"", event.size)
	view.face(view.spot(path[1]) - view.position)
	_views[event.unit_id] = view
	if not _quiet_playback:
		_rig.focus_on(view.spot(event.cell))  # 大きい駒は、占めるマスの真ん中
		_rig.follow(view)
	if not _joined_groups.has(event.group):
		# 組の最初の兵で、番の知らせと同じ帯に「〜の増援」を出す。
		_joined_groups[event.group] = true
		_sound(&"phase")
		_hud.show_banner(Text.t("battle.banner.joined", {"side": side_name.call(event.side)}), team_colors[event.side])
	view.play_run()
	var tween := create_tween()
	walk(tween, view, path, JOIN_STEP_TIME)
	await tween.finished
	view.play_idle()
	if not _quiet_playback:
		_rig.follow(null)
	_flash(view.spot(event.cell) + Vector3(0.0, 0.4, 0.0), team_colors[event.side], 1.0)
	if event.acted:
		view.set_acted(true)


## 中立の駒が結晶泉に湧いた（中ボスが現れた。骨起こしで骸骨兵が起きた）。光とともに、小さい形から大きくする。
## 行動済みで現れた駒（骨起こし）は、行動済みの姿で置く。
func _play_spawned(event: UnitSpawnedEvent) -> void:
	var at := UnitView.spot_of(event.cell, event.size)
	var view: UnitView = UnitView.new()
	view.position = at
	_stage.add_child(view)
	view.setup(event.kind, team_colors[event.side], event.hp, event.max_hp, unit_looks.get(event.unit_id, &""), &"", event.size)
	view.face(BoardView.cell_center(event.cell + Vector2i.DOWN) - at)
	if event.acted:
		view.set_acted(true)
	_views[event.unit_id] = view
	if not _quiet_playback:
		_rig.focus_on(at)
	_flash(at + Vector3(0.0, 0.4, 0.0), team_colors[event.side], 1.6)
	if event.kind == Neutral.MID_BOSS_KIND:
		_sound(&"boss_roar")
	view.scale = Vector3.ONE * 0.05
	var grow := create_tween()
	grow.tween_property(view, "scale", Vector3.ONE, 0.3)
	await grow.finished
