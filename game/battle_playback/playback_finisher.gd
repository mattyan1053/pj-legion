extends "res://game/battle_playback/playback_skills.gd"
## 必殺の見せ場（docs/battle-view.md の「必殺の見せ場」）: 必殺技（手札なしの対戦とストーリー）と必殺の札（手札ありの対戦）の再生。
## どちらも同じ順で見せる（同時に 2 つの物を動かさない）:
## 1. 見せ場の帯（finisher_cut_in.gd）: 上下に黒い帯が下りて画面が暗くなり、陣営の色の帯に将の姿と技の名前（必殺の札は札の顔も）。
##    カメラは将へ寄る。
## 2. 技の動き（finisher_moves.gd）: 帯が退いたら、カメラが技の掛かる所が入るまで引き、技ごとに違う大きな動きを盤に出す。
## 3. 効果（状態が付いた、ダメージ、引いた札など）は、続くイベントがいつもの形で見せる。見せ終えたら黒い帯が上がり、カメラの距離を戻す。
## 合わせて 2 秒ほど。秒数は Engine.time_scale に従い、相手の番のスキップでは見せずに済ませる。

const FinisherMoves := preload("res://game/finisher_moves.gd")
const FinisherCutIn := preload("res://game/finisher_cut_in.gd")

## 見せ場の帯の間に、カメラが将へ寄る距離（いまの距離に対する割合）。
const FINISHER_CLOSE := 0.7
## 技の動きで引くカメラの距離: 技の掛かる所の広がり（マス）に掛ける倍率と、いちばん近い距離。
const FINISHER_FIT := 1.6
const FINISHER_WIDE := 14.0
## 技の動きの前に、カメラが引き終わるのを待つ秒数。
const FINISHER_AIM := 0.2
## 必殺技（手札なし）の鍵: 必殺技 -> 同じ動きの必殺の札。
const ULT_MOVES := {
	Ult.Id.ALL_OUT_ASSAULT: Card.Id.ASSAULT,
	Ult.Id.MANA_ERUPTION: Card.Id.ERUPTION,
}

## 見せ場の前のカメラの距離（見せ終えたら戻す。見せ場の外では負）。
var _finisher_back_to := -1.0
## 見せた技の鍵（必殺の札の種類）の列。検査用。
var finisher_shown: Array[int] = []


## 必殺技を使った。見せ場の帯と技の動きを見せる。効果（駒ごとの状態など）は、続くイベントを play_all がまとめて同時に見せる（_play_ult_effects）。
func _play_ult_used(event: UltUsedEvent) -> void:
	refresh_status.call(replay.turn, replay.phase)
	var ult := Ults.by_id(event.ult)
	var key: int = ULT_MOVES.get(event.ult, -1)
	await _finisher_open(event.side, Names.ult(ult), key, ult.army(), Text.t("battle.finisher.ult", {"side": side_name.call(event.side)}))
	await _finisher_move(key, event.side, Vector3.INF)


## 必殺技の効果（必殺技のすぐあとに続く、状態が付いた・スキルが使えるようになった）を、駒ごとに順にではなく、全員に同時に見せる。
## 効果の掛かった駒に陣営の色の光の柱が立ち、それぞれの知らせが一度に出る。待つのは 1 回だけ。見せ終えたら見せ場を終える。
func _play_ult_effects(side: Unit.Side, effects: Array[BattleEvent]) -> void:
	var points: Array[Vector3] = []
	_in_ult_effects = true
	for event in effects:
		var unit_id: int = event.get(&"unit_id")
		if _views.has(unit_id):
			points.append(_view(unit_id).position)
		_play(event)  # 待たずに始めて、同時に流す
	_in_ult_effects = false
	if not skipping:
		_effects.ult_burst(points, team_colors[side])
		await after(ULT_EFFECTS_TIME)
	_finisher_end()


## 見せ場の帯を出して、退き終わるまで待つ。title は技の名前、key は技の鍵（Card.Id の必殺の札）、card は帯に開く札（負なら出さない）。
func _finisher_open(side: Unit.Side, title: String, key: int, army: UnitKind.Army, caption: String, card := -1) -> void:
	if skipping or _hud == null:
		return
	finisher_shown.append(key)
	var king := _king_of(side)
	var figure: Array = []
	if king >= 0:
		var piece := replay.piece(king)
		var looks: Array[StringName] = _hud.king_looks
		figure = [piece.kind, side, piece.evolution != Evolution.Id.NONE, _hud.unit_looks.get(king, looks[side] if side < looks.size() else &"")]
	if _rig != null and _finisher_back_to < 0.0:
		_finisher_back_to = _rig.target_distance()
		if king >= 0 and _views.has(king):
			_rig.focus_on(_view(king).position)
		_rig.zoom_to(_finisher_back_to * FINISHER_CLOSE)
	_sound(&"finisher")
	_hud.finisher_open(title, caption, team_colors[side], army, figure, card)
	await after(FinisherCutIn.OPEN_TIME)
	_sound(&"ult")  # 名前が滑り込む瞬間に、必殺技の音
	if not skipping:
		await after(FinisherCutIn.SHOW_TIME - FinisherCutIn.OPEN_TIME)
	if skipping:
		_hud.finisher_stop()


## 技の動きを見せる（key が負なら、何もしない）。カメラが技の掛かる所が入るまで引いてから、動きを出して待つ。target は狙ったマスの中心（無ければ INF）。
func _finisher_move(key: int, side: Unit.Side, target: Vector3) -> void:
	if skipping or key < 0 or _hud == null:
		return
	var scene := _finisher_scene(side, target)
	var points := FinisherMoves.focus_points(key, scene)
	if _rig != null and not points.is_empty():
		var low := points[0]
		var high := points[0]
		for at in points:
			low = low.min(at)
			high = high.max(at)
		_rig.focus_on((low + high) / 2.0)
		var spread := maxf(high.x - low.x, high.z - low.z) * FINISHER_FIT
		_rig.zoom_to(maxf(spread, maxf(FINISHER_WIDE, _finisher_back_to if _finisher_back_to > 0.0 else 0.0)))
		await after(FINISHER_AIM)
	if skipping:
		_hud.finisher_stop()
		return
	_sound(FinisherMoves.SOUNDS.get(key, &"ult"))
	FinisherMoves.play(key, scene)
	await after(FinisherMoves.TIME)
	_hud.finisher_close()


## 見せ場を終える: 黒い帯を上げ（まだなら）、カメラの距離を見せ場の前に戻す。
func _finisher_end() -> void:
	if _hud == null:
		pass
	elif skipping:
		_hud.finisher_stop()
	else:
		_hud.finisher_close()
	if _finisher_back_to > 0.0 and _rig != null:
		_rig.zoom_to(_finisher_back_to)
	_finisher_back_to = -1.0


## side の将の駒の番号（盤にいなければ -1）。
func _king_of(side: Unit.Side) -> int:
	for unit_id in replay.ids_of(side):
		if replay.piece(unit_id).kind == UnitKind.Id.KING and _views.has(unit_id):
			return unit_id
	return -1


## 技の動きに渡す盤の様子（再生の盤のいま）。
func _finisher_scene(side: Unit.Side, target: Vector3) -> FinisherMoves.Scene:
	var scene := FinisherMoves.Scene.new()
	scene.fx = _effects
	scene.color = team_colors[side]
	scene.target = target
	var foe_side := Unit.Side.PLAYER2 if side == Unit.Side.PLAYER1 else Unit.Side.PLAYER1
	for unit_id in replay.ids_of(side):
		if not _views.has(unit_id):
			continue
		scene.allies.append(_view(unit_id))
		if replay.piece(unit_id).acted:
			scene.acted.append(_view(unit_id))
	for unit_id in replay.ids_of(foe_side):
		if _views.has(unit_id):
			scene.foes.append(_view(unit_id))
	var king := _king_of(side)
	var foe_king := _king_of(foe_side)
	if king >= 0:
		scene.king = _view(king).position
	if foe_king >= 0:
		scene.foe_king = _view(foe_king).position
	if replay.board != null and side < replay.board.hq_cells.size():
		scene.base = BoardView.cell_center(replay.board.hq_cells[side])
	var from := scene.leader()
	var to := scene.foe_king if scene.foe_king != Vector3.INF else FinisherMoves.Scene.center(scene.foe_points())
	var toward := Vector3(to.x - from.x, 0.0, to.z - from.z)
	if toward.length() > 0.01:
		scene.forward = toward.normalized()
	return scene
