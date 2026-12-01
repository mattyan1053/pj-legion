extends "res://game/battle_hud/hud_hand.gd"
## 札を使ったときの帯の上の演出（docs/hand-cards.md の「画面」の「再生」）: 盤へ飛ぶ札（fly_card）、山から手もとへ滑り込む札（draw_card）、
## 捨て札から山へ流れる札（recycle_cards）、砕ける札（shatter_card）。再生の間、手札の帯の枚数と札を、出来事に合わせて動かす
## （hand_counts・fan_take・fan_put。帯は再生のあとに場面が対戦から描き直すので、ここは再生の間の見かけだけ）。
## 帯が出ていない（リプレイ・手札の無い対戦）ときは、陣営ごとの画面の決まった所（hand_spot）で同じ動きを見せる。

## 盤へ飛ぶ札の大きさ（px）。
const FLY_SIZE := Vector2(96.0, 134.0)
## 飛ぶ札: 浮かぶ・飛ぶ・弾ける秒数（Engine.time_scale に従う）。
const FLY_RISE := 0.12
const FLY_TRAVEL := 0.3
const FLY_POP := 0.12


## side の札がどこから飛ぶか: 手札の帯がその陣営のものなら帯から、相手なら画面の上から。
func card_origin(side: Unit.Side) -> Vector2:
	var screen: Vector2 = screen_size()
	if _hand_panel.visible and _hand_args[2] == side:
		return _hand_panel.get_global_rect().get_center()
	return Vector2(screen.x * 0.5, TOP_BAR_HEIGHT)


## 札 card の顔を from から飛ばし、target（呼ぶたびに、いまの行き先の画面の点を返す。カメラが動いても追う）で弾けさせる。
## 終わったら出る signal を返す（必殺の札は飛ばさない。必殺の見せ場の帯に開く。finisher_cut_in.gd）。
func fly_card(card: int, from: Vector2, target: Callable) -> Signal:
	var face := CardFace.new(FLY_SIZE)
	face.show_card(card)
	face.pivot_offset = face.size / 2.0
	face.modulate.a = 0.0
	face.z_index = 20
	add_child(face)
	var place := func(point: Vector2) -> void: face.position = point - face.size / 2.0
	place.call(from)
	face.scale = Vector2.ONE * 0.6
	var tween := create_tween()
	var rise: Vector2 = from + Vector2(0.0, -40.0 if from.y > screen_size().y * 0.5 else 40.0)
	tween.set_parallel(true)
	tween.tween_method(place, from, rise, FLY_RISE).set_ease(Tween.EASE_OUT)
	tween.tween_property(face, "scale", Vector2.ONE, FLY_RISE)
	tween.tween_property(face, "modulate:a", 1.0, FLY_RISE)
	tween.chain().tween_method(func(t: float) -> void: place.call(rise.lerp(target.call(), t)), 0.0, 1.0, FLY_TRAVEL).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(face, "scale", Vector2.ONE * 0.55, FLY_TRAVEL)
	tween.chain().tween_property(face, "scale", Vector2.ONE * 0.85, FLY_POP)
	tween.tween_property(face, "modulate:a", 0.0, FLY_POP)
	tween.chain().tween_callback(face.queue_free)
	return tween.finished


# ---- 帯の上で札が動く（引く・混ぜて戻す・砕ける） ----

## 帯の上を動く小さな札の大きさ（px）と秒数（Engine.time_scale に従う）。
const MOVE_CARD_SIZE := Vector2(44.0, 62.0)
const DRAW_TIME := 0.2
const RECYCLE_TIME := 0.42
const RECYCLE_CARDS := 5
const SHATTER_TIME := 0.34
const SHARDS := 6

## 札の動く先: 山、捨て札、手もと（手札の扇か、相手の枚数）。
enum Spot { PILE, DISCARD, HAND }


## 手札の帯の持ち主（帯が出ていなければ -1）。
func band_side() -> int:
	return _hand_args[2] if _hand_panel.visible else -1


## side の札の spot が、画面のどこにあるか。帯の持ち主なら帯の左の欄（山・捨て札）と扇の真ん中、
## 相手なら帯の右の欄（相手の枚数）。帯が出ていなければ、プレイヤー1 は画面の下、プレイヤー2 は画面の上の真ん中。
func hand_spot(side: Unit.Side, spot: Spot) -> Vector2:
	var screen := screen_size()
	if not _hand_panel.visible:
		var y := screen.y - BOTTOM_BAR_HEIGHT - 70.0 if side == Unit.Side.PLAYER1 else TOP_BAR_HEIGHT + 70.0
		return Vector2(screen.x * (0.42 if spot == Spot.PILE else (0.58 if spot == Spot.DISCARD else 0.5)), y)
	if side != band_side():
		return _hand_foe.get_global_rect().get_center()
	var left := _hand_pile.get_global_rect()
	match spot:
		Spot.PILE:
			return left.get_center() - Vector2(0.0, left.size.y * 0.2)
		Spot.DISCARD:
			return left.get_center() + Vector2(0.0, left.size.y * 0.2)
	return _hand_fan.get_global_rect().get_center()


## 再生の間に、side の手札の枚数（hand）、山（pile）、捨て札（discards）が変わった（負は変わらない）。帯の欄の文字だけを描き直す。
func hand_counts(side: Unit.Side, hand := -1, pile := -1, discards := -1) -> void:
	if not _hand_panel.visible:
		return
	if side == band_side():
		if pile >= 0:
			_hand_args[0] = pile
		if discards >= 0:
			_hand_args[3] = discards
		_hand_pile.text = "%s\n%s" % [Text.t("battle.hand.pile", {"count": _hand_args[0]}), Text.t("battle.hand.discards", {"count": _hand_args[3]})]
	elif hand >= 0:
		_hand_args[1] = hand
		_hand_foe.text = Text.t("battle.hand.foe", {"count": hand})


## 帯の端の欄の文字: [左（山・捨て札）, 右（相手の枚数）]。検査用。
func hand_side_texts() -> Array[String]:
	return [_hand_pile.text, _hand_foe.text]


## 必殺の札の欄で、札 card を裏返す（使った。必殺の見せ場が始まるとき。再生の間の見かけ）。
## 使った札は欄の後ろに並ぶので、後ろへ移してから、横に縮んで裏になって広がる。
func special_flip(card: int) -> void:
	if not _special_panel.visible:
		return
	for i in _special_cards.size():
		var entry: Dictionary = _special_cards[i]
		if entry["card"] == card and not entry.get("used", false):
			var cards := _special_cards.duplicate()
			cards.remove_at(i)
			var used := entry.duplicate()
			used.merge({"usable": false, "chosen": false, "confirming": false, "used": true}, true)
			cards.append(used)
			_special_cards = cards
			_special_hover = -1
			var face := _special_faces[cards.size() - 1]
			var turn := face.create_tween()
			turn.tween_property(face, "scale:x", 0.0, SPECIAL_FLIP_TIME / 2.0).set_ease(Tween.EASE_IN)
			turn.tween_callback(func() -> void:
				_paint_specials()
				face.scale.x = 0.0)  # 描き直しは大きさを戻すので、縮んだまま裏にしてから広げる
			turn.tween_property(face, "scale:x", 1.0, SPECIAL_FLIP_TIME / 2.0).set_ease(Tween.EASE_OUT)
			var others := _special_cards.duplicate()
			others[cards.size() - 1] = entry  # 裏返るまでは表のまま
			_special_cards = others
			_paint_specials()
			_special_cards = cards
			return


## 必殺の札が裏返る秒数（Engine.time_scale に従う）。
const SPECIAL_FLIP_TIME := 0.2


## 必殺の札の欄の札ごとの、裏か（検査用）。
func special_faces_down() -> Array[bool]:
	var result: Array[bool] = []
	for index in mini(_special_cards.size(), _special_faces.size()):
		result.append(_special_cards[index].get("used", false))
	return result


## 帯の持ち主の扇から、札 card を 1 枚抜く（使った・捨てさせられた。再生の間の見かけ）。
func fan_take(card: int) -> void:
	if not _hand_panel.visible:
		return
	for i in _hand_cards.size():
		if _hand_cards[i]["card"] == card:
			var cards := _hand_cards.duplicate()
			cards.remove_at(i)
			_hand_cards = cards
			_paint_hand()
			return


## 帯の持ち主の扇に、札 card を足す（引いた。押せるかは、再生のあとに場面が描き直す）。
func fan_put(card: int) -> void:
	if not _hand_panel.visible:
		return
	var cards := _hand_cards.duplicate()
	cards.append({"card": card, "usable": false, "off": "", "chosen": false, "confirming": false})
	_hand_cards = cards
	_paint_hand()


## 札を 1 枚引く: 山から、裏の札が手もとへ滑り込む（相手なら、相手の枚数の欄へ上から）。終わったら出る signal を返す。
func draw_card(side: Unit.Side, card: int) -> Signal:
	var mine := side == band_side()
	var to := hand_spot(side, Spot.HAND)
	var from := hand_spot(side, Spot.PILE) if mine or not _hand_panel.visible else to - Vector2(0.0, 56.0)
	if not _hand_panel.visible:
		from = to + Vector2(-90.0, 0.0)
	var face := _moving_card(card if mine else -1, from)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_method(func(point: Vector2) -> void: face.position = point - face.size / 2.0, from, to, DRAW_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(face, "modulate:a", 1.0, DRAW_TIME * 0.4)
	tween.tween_property(face, "scale", Vector2.ONE * 1.1, DRAW_TIME)
	tween.chain().tween_property(face, "modulate:a", 0.0, 0.06)
	tween.chain().tween_callback(face.queue_free)
	return tween.finished


## 捨て札を混ぜて山に戻す: 捨て札の欄から山の欄へ、裏の札が続けて流れる。終わったら出る signal を返す。
func recycle_cards(side: Unit.Side) -> Signal:
	var from := hand_spot(side, Spot.DISCARD)
	var to := hand_spot(side, Spot.PILE)
	if side != band_side() and _hand_panel.visible:
		from += Vector2(36.0, 0.0)
		to -= Vector2(36.0, 0.0)
	var tween := create_tween()
	tween.set_parallel(true)
	for i in RECYCLE_CARDS:
		var face := _moving_card(-1, from)
		var start := RECYCLE_TIME * 0.12 * i
		var arc := func(t: float) -> void: face.position = from.lerp(to, t) + Vector2(0.0, -28.0 * sin(t * PI)) - face.size / 2.0
		tween.tween_property(face, "modulate:a", 1.0, 0.05).set_delay(start)
		tween.tween_method(arc, 0.0, 1.0, RECYCLE_TIME * 0.5).set_delay(start).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(face, "modulate:a", 0.0, 0.06).set_delay(start + RECYCLE_TIME * 0.5)
		tween.tween_callback(face.queue_free).set_delay(start + RECYCLE_TIME * 0.5 + 0.06)
	return tween.finished


## 札 card が砕ける（捨てさせられた）: side の手もとに札の顔が浮き、震えて赤く染まり、かけらに割れて散る。終わったら出る signal を返す。
func shatter_card(side: Unit.Side, card: int) -> Signal:
	var at := hand_spot(side, Spot.HAND) - Vector2(0.0, 52.0 if side == band_side() or not _hand_panel.visible else -40.0)
	var face := _moving_card(card, at, FLY_SIZE * 0.8)
	var tween := create_tween()
	tween.tween_property(face, "modulate:a", 1.0, SHATTER_TIME * 0.2)
	for i in 3:
		tween.tween_property(face, "rotation", 0.08 * (1 - 2 * (i % 2)), SHATTER_TIME * 0.08)
	tween.tween_property(face, "modulate", Color(1.0, 0.45, 0.4, 1.0), SHATTER_TIME * 0.12)
	tween.tween_callback(func() -> void: _shards(face.get_global_rect(), CardLooks.card_color(card)))
	tween.tween_callback(face.queue_free)
	tween.tween_interval(SHATTER_TIME * 0.6 + 0.02)  # かけらが散り終わるまで
	return tween.finished


## 札の形の四角 rect から、かけら（三角）が外へ散って消える。
func _shards(rect: Rect2, color: Color) -> void:
	var center := rect.get_center()
	for i in SHARDS:
		var angle := TAU * (i + 0.5) / SHARDS
		var shard := Polygon2D.new()
		var a := Vector2.from_angle(angle - 0.5) * rect.size.x * 0.5
		var b := Vector2.from_angle(angle + 0.5) * rect.size.x * 0.5
		shard.polygon = PackedVector2Array([Vector2.ZERO, a, b])
		shard.color = color.lerp(Palette.DANGER, 0.5) if i % 2 == 0 else Palette.PANEL.lerp(color, 0.3)
		shard.position = center
		shard.z_index = 20
		add_child(shard)
		var tween := shard.create_tween()
		tween.set_parallel(true)
		tween.tween_property(shard, "position", center + Vector2.from_angle(angle) * rect.size.y * 0.9 + Vector2(0.0, 18.0), SHATTER_TIME * 0.6)
		tween.tween_property(shard, "rotation", (1.0 if i % 2 == 0 else -1.0) * 2.4, SHATTER_TIME * 0.6)
		tween.tween_property(shard, "modulate:a", 0.0, SHATTER_TIME * 0.6).set_ease(Tween.EASE_IN)
		tween.chain().tween_callback(shard.queue_free)


## 動かす札（card が負なら裏）を、真ん中が at に来るように置いて返す。透けた所から出る。
func _moving_card(card: int, at: Vector2, size_ := MOVE_CARD_SIZE) -> CardFace:
	var face := CardFace.new(size_)
	face.show_card(maxi(card, 0) if card >= 0 else Card.Id.SHOVE, true, false, false, "", false, card < 0)
	face.pivot_offset = face.size / 2.0
	face.position = at - face.size / 2.0
	face.modulate.a = 0.0
	face.z_index = 20
	add_child(face)
	return face
