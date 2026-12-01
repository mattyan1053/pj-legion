extends "res://tools/shots/battle_info_scenes.gd"
## スクリーンショットの場面: 演出の途中（攻撃が当たる瞬間、スキル、必殺技）と、相手の番の見え方。


func _scene_hit_slam() -> bool:
	return await _attack_frame([UnitKind.Id.SHIELD_TROOPER, UnitKind.Id.PALADIN], 0.08)


func _scene_hit_slash() -> bool:
	return await _attack_frame([UnitKind.Id.COMMANDO, UnitKind.Id.SPELLBLADE], 0.08)


func _scene_hit_shot() -> bool:
	return await _attack_frame([UnitKind.Id.SNIPER], 0.06)


func _scene_hit_magic() -> bool:
	return await _attack_frame([UnitKind.Id.SORCERER], -0.07)


func _scene_auto_confirm() -> bool:
	if not _advance(func() -> bool: return _battle.turn >= 2 and _battle.phase == Unit.Side.PLAYER1):
		return false
	_show()
	await _idle()
	_scene.press_auto()
	return _scene.is_confirming_auto()


func _scene_cpu_watch() -> bool:
	# 手札なしの対戦で（手札ありでは、番を終えると捨てる札の窓が開いて時間が止まり、相手の番に入らない）。
	_new_battle([], [], [OptionalRules.HAND])
	if not _advance(func() -> bool: return _battle.turn >= 2 and _battle.phase == Unit.Side.PLAYER1):
		return false
	_show()
	await _idle()
	_scene.set_opponent(true)
	_park_mouse()
	_scene.set_time_scale_base(SLOW_MOTION)
	_scene.press_end_turn()
	_scene.pass_confirm_guard()
	_scene.press_end_turn()
	await get_tree().create_timer(0.4).timeout
	_mid_animation = true
	return _scene.watch_controls_state()[0]


func _scene_wait_sign() -> bool:
	if not _advance(func() -> bool: return _battle.turn >= 2 and _battle.phase == Unit.Side.PLAYER1):
		return false
	_show()
	var unit: Unit = null
	for candidate in _own_units():
		if _battle.can_act(candidate) and candidate.kind != UnitKind.Id.KING:
			unit = candidate
			break
	if unit == null:
		return false
	await _settle_camera(unit.cell)
	_park_mouse()
	_scene.set_time_scale_base(SLOW_MOTION)
	_scene.act(WaitAction.new(unit.id))
	await get_tree().create_timer(0.15).timeout
	_mid_animation = true
	return true


## skill を持つ駒が使える場面まで進め、使って、使った瞬間から after 秒あとに撮る。
## 対象は、駒のいるマス（自分のほか）を優先する。カメラは対象へ寄せる。
func _skill_frame(skill: Skill.Id, after: float) -> bool:
	var find := func() -> Array:
		if _battle.phase == Unit.Side.NEUTRAL:
			return []
		for unit in _own_units():
			if Skills.of(unit) == null or Skills.of(unit).id() != skill or not _battle.can_act(unit):
				continue
			var cells := Queries.skill_cells(_battle, unit)
			if cells.is_empty():
				continue
			for cell in cells:
				if cell != unit.cell and _battle.unit_at(cell) != null:
					return [unit, cell]
			return [unit, cells[0]]
		return []
	if not _advance(func() -> bool: return not find.call().is_empty()):
		return false
	var found: Array = find.call()
	var unit: Unit = found[0]
	_show()
	await _settle_camera((unit.cell + found[1]) / 2)
	_park_mouse()
	_scene.set_time_scale_base(SLOW_MOTION)
	_scene.act(UseSkillAction.new(unit.id, found[1]))
	await get_tree().create_timer(after).timeout
	_mid_animation = true
	return true


func _scene_skill_fireball() -> bool:
	return await _skill_frame(Skill.Id.FIREBALL, 0.43)


func _scene_skill_barricade() -> bool:
	return await _skill_frame(Skill.Id.TACTICAL_BARRICADE, 0.47)


## 置いたばかりの盾（青）と、削られた盾（赤。残りの耐久 7）を並べ、削られた盾にマウスを乗せる。
func _scene_barricade_worn() -> bool:
	_new_battle()
	var spots: Array[Vector2i] = []
	var middle := _battle.board.size / 2
	for y in range(middle.y - 3, middle.y + 4):
		for x in range(middle.x - 4, middle.x + 4):
			var cell := Vector2i(x, y)
			var next := cell + Vector2i(2, 0)
			if spots.is_empty() and FieldEffects.can_place_barricade(_battle, cell) and FieldEffects.can_place_barricade(_battle, next):
				spots = [cell, next]
	if spots.is_empty():
		return false
	FieldEffects.place_barricade(_battle, Unit.Side.PLAYER1, spots[0])
	FieldEffects.place_barricade(_battle, Unit.Side.PLAYER2, spots[1])
	_battle.board.barricade_at(spots[1]).durability = 7
	_show()
	await _settle_camera(spots[0] + Vector2i(1, 0))
	_scene.click_cell(spots[1])
	_scene.hover(spots[1])
	return _scene.barricade_bar_durability(_battle.board.barricade_at(spots[1]).id) == 7


func _scene_skill_smoke() -> bool:
	return await _skill_frame(Skill.Id.SMOKE_GRENADE, 0.5)


func _scene_skill_saint() -> bool:
	return await _skill_frame(Skill.Id.SAINT_PLACE, 0.5)


func _scene_skill_shield() -> bool:
	return await _skill_frame(Skill.Id.DIVINE_SHIELD, 0.5)


func _scene_skill_aim() -> bool:
	return await _skill_frame(Skill.Id.PRECISION_AIM, 0.55)


func _scene_skill_shadow() -> bool:
	return await _skill_frame(Skill.Id.SHADOW_STEP, 0.48)


func _scene_skill_adrenaline() -> bool:
	return await _skill_frame(Skill.Id.ADRENALINE_SHOT, 0.58)


## army の必殺技が使える場面まで進め、使って、使った瞬間から after 秒あとに撮る。
## 手札なしの対戦で撮る（手札ありでは、必殺技は必殺の札に替わる。docs/hand-cards.md の「必殺の札」）。
func _ult_frame(army: UnitKind.Army, after: float) -> bool:
	_new_battle([], [], [OptionalRules.HAND])
	var ready := func() -> bool:
		return Ults.can_use(_battle) and Ults.of(_battle, _battle.phase) != null and Ults.of(_battle, _battle.phase).army() == army
	if not _advance(ready):
		return false
	_show()
	# 効果の掛かる駒（いまの番の陣営の駒）が、いちばん多く集まっているところを見る。
	var units := _own_units()
	var best := units[0].cell
	var best_count := -1
	for unit in units:
		var count := 0
		for other in units:
			if _distance(unit.cell, other.cell) <= 4:
				count += 1
		if count > best_count:
			best = unit.cell
			best_count = count
	_aim(17.0, 0.0, OrbitCamera.DEFAULT_PITCH)
	_scene.focus_camera(best)
	await get_tree().create_timer(SETTLE).timeout
	await _banner_gone()
	_park_mouse()
	_scene.set_time_scale_base(SLOW_MOTION)
	_scene.act(UseUltAction.new())
	await get_tree().create_timer(after).timeout
	_mid_animation = true
	return true


## 必殺の見せ場の帯（技の名前が出そろったところ）と、技の動きの途中。
func _scene_ult_assault() -> bool:
	return await _ult_frame(UnitKind.Army.MILITARY, 0.7)


func _scene_ult_eruption() -> bool:
	return await _ult_frame(UnitKind.Army.FANTASY, 1.75)


# ---- 必殺技の途中（ult.<軍>.<秒>。docs/battle-view.md の「必殺の見せ場」） ----

const ULT_SHOT := "ult."
const ULT_SHOT_USAGE := "ult.<military か fantasy>.<使ってからの対戦の秒>。例: ult.military.1.7"


## ult.<軍>.<秒> を [軍, 秒] に分ける（読めなければ空）。
func _ult_shot_parts(name: String) -> Array:
	var rest := name.trim_prefix(ULT_SHOT)
	var dot := rest.find(".")
	if dot < 0:
		return []
	var army: int = {"military": UnitKind.Army.MILITARY, "fantasy": UnitKind.Army.FANTASY}.get(rest.substr(0, dot), -1)
	var seconds := rest.substr(dot + 1)
	if army < 0 or not seconds.is_valid_float():
		return []
	return [army, float(seconds)]


func _ult_shot_known(name: String) -> bool:
	return not _ult_shot_parts(name).is_empty()


func _ult_shot(name: String) -> bool:
	var parts := _ult_shot_parts(name)
	return await _ult_frame(parts[0], parts[1])


# ---- 札を使った途中（card.<札>.<秒>。docs/hand-cards.md の「使うと何が見えるか」） ----

## 名前の頭と、書き方。札は Card.Id の名前を小文字で（snare、great_stitch）、秒は札を使ってからの対戦の時間（ゆっくり流すので、実の時間はその 4 倍）。
const CARD_SHOT := "card."
const CARD_SHOT_USAGE := "card.<札（Card.Id の名前を小文字で）>.<札を使ってからの秒>。例: card.great_stitch.1.4"
## 札の場面を流す速さ（時間の倍率）。
const CARD_SHOT_SCALE := 0.25


## card.<札>.<秒> を [札, 秒] に分ける（読めなければ空）。
func _card_shot_parts(name: String) -> Array:
	var rest := name.trim_prefix(CARD_SHOT)
	var dot := rest.find(".")
	if dot < 0:
		return []
	var key := rest.substr(0, dot).to_upper()
	var seconds := rest.substr(dot + 1)
	if not Card.Id.has(key) or not seconds.is_valid_float():
		return []
	return [Card.Id[key], float(seconds)]


func _card_shot_known(name: String) -> bool:
	return not _card_shot_parts(name).is_empty()


## 手札ありの対戦を、プレイヤー1 の番（ターン 3 から）まで進め、札をプレイヤー1 の手札（必殺の札なら必殺の欄とゲージ）に入れて、
## 選べる最初の相手・最初のマスに使い、秒の時点で撮る。クールダウンに触る札のために、両方の陣営のスキルを持つ兵のクールダウンを 2 にしておく。
func _card_shot(name: String) -> bool:
	var parts := _card_shot_parts(name)
	var card: Card.Id = parts[0]
	_new_battle([OptionalRules.STRONGHOLD, OptionalRules.HAND])
	if not _advance(func() -> bool: return _battle.phase == Unit.Side.PLAYER1 and _battle.turn >= 3 and not Hand.of(_battle, Unit.Side.PLAYER2).is_empty()):
		return false
	var me := Unit.Side.PLAYER1
	for unit in _battle.units:
		if Skills.of(unit) != null and unit.skill_cooldown == 0:
			unit.skill_cooldown = 2  # 撮るためだけ（瞑想・魔力解放が戻すもの）
	if Card.is_special(card):
		_battle.specials[me] = [card]
		_battle.ult_gauge[me] = maxi(_battle.ult_gauge[me], Card.SPECIAL_COST)
	else:
		_battle.hands[me].append(card)
	if card == Card.Id.SUPPLY or card == Card.Id.RESUPPLY:
		_battle.discards[me].append_array([Card.Id.SHOVE, Card.Id.PULL, Card.Id.SWAP])  # 撮るためだけ（山へ流れる札）
	if card == Card.Id.SECOND_WAVE or card == Card.Id.RECALL:
		_spend_three(me, card == Card.Id.RECALL)
	if card == Card.Id.MOURN:
		_mark_slayer(me)
	if card == Card.Id.ORDERS:
		_spend_near_king(me)
	if not Hand.can_play(_battle, card):
		return false
	var target := Board.NO_CELL
	var spot := Board.NO_CELL
	if Card.aim(card) != Card.Aim.NONE:
		target = Hand.targets(_battle, card)[0]
		if Card.aim(card) == Card.Aim.UNIT_THEN_CELL:
			spot = Hand.spots(_battle, card, target)[0]
	_show()
	await _idle()
	await _settle_camera(target if target != Board.NO_CELL else _battle.units[0].cell)
	_park_mouse()
	_scene.set_time_scale_base(CARD_SHOT_SCALE)
	_scene.act(PlayCardAction.new(card, target, spot))
	await get_tree().create_timer(float(parts[1])).timeout  # 対戦の時間で測る（Engine.time_scale に従う）
	_mid_animation = true
	return true


## 撮るためだけ: 番の始め（ターン 3）では、行動を終えた兵も倒れた兵もいないので、再攻撃命令と帰還が使えない。
## side の将でない兵を 3 体まで行動済みにする（再攻撃命令が起こす兵）。fallen なら、その 1 体目を倒れた兵の並びにも入れる（帰還が戻す兵）。
func _spend_three(side: Unit.Side, fallen: bool) -> void:
	var count := 0
	for unit in _battle.units:
		if unit.side != side or unit.kind == UnitKind.Id.KING or count >= 3:
			continue
		unit.acted = true
		if fallen and count == 0:
			_battle.fallen_units[side].append([unit.kind, unit.level])
		count += 1


## 撮るためだけ: 番の始めには行動を終えた兵がいないので、号令が使えない。side の将にいちばん近い 1 マスの兵を、
## 号令の届く所（Card.ORDERS_RANGE 歩以内）にいなければ将の隣の空いたマスへ置き直し、行動済みにする。
func _spend_near_king(side: Unit.Side) -> void:
	var king: Unit = null
	for unit in _battle.units:
		if unit.side == side and unit.kind == UnitKind.Id.KING:
			king = unit
	if king == null:
		return
	var nearest: Unit = null
	for unit in _battle.units:
		if unit.side == side and unit != king and unit.size == 1 and (nearest == null or unit.gap_to(king) < nearest.gap_to(king)):
			nearest = unit
	if nearest == null:
		return
	if nearest.gap_to(king) > Card.ORDERS_RANGE:
		for step: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
			if _battle.can_place(king.cell + step):
				nearest.cell = king.cell + step
				break
	nearest.acted = true


## 撮るためだけ: 弔いは、味方を倒した敵が要る。side から見た敵で、最初の兵（将のほか）に「side の兵を倒した」印を付ける。
func _mark_slayer(side: Unit.Side) -> void:
	for unit in _battle.units:
		if unit.side != side and unit.side != Unit.Side.NEUTRAL and unit.kind != UnitKind.Id.KING:
			unit.slew_sides |= 1 << side
			return
