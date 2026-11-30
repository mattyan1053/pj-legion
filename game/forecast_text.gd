extends RefCounted
## 戦闘予測（Forecast）を、画面に出す形に直す。ルールは持たない（Forecast をそのまま読む。計算を二重に持たない）。ノードに依存しない。
##
## - summarize(): 予測のパネル（forecast_panel.gd）に出す、駒ごとの行と、駒に属さない行。
## - describe(): 同じものを文にしたもの（1 行ずつ）。

const BattleHud := preload("res://game/battle_hud.gd")
const Text := preload("res://game/text.gd")
const Names := preload("res://game/names.gd")


## 予測のパネルの 1 行（何かが起きる駒 1 体ぶん）。
class Row:
	extends RefCounted
	var unit_id := 0
	var name := ""
	var side := Unit.Side.PLAYER1
	## 行動する駒自身か（爆発に巻き込まれるときの警告に使う）。
	var is_actor := false
	var hp_before := 0
	var hp_after := 0
	var max_hp := 0
	## 受けるダメージ（防がれたぶんは 0）。当たらなければ -1。
	var damage := -1
	var defeated := false
	var healed := 0
	## ダメージの内訳（クリティカル、森、爆発）と、防がれた理由（バリア、煙幕）。
	var notes: Array[String] = []
	## 防がれて 0 ダメージか（バリア・煙幕）。
	var blocked := false
	## ほかに起きること（状態、移る先、もう一度行動、経験とレベルアップ・進化）。
	var effects: Array[String] = []


## 予測のパネルの中身。
class Summary:
	extends RefCounted
	var rows: Array[Row] = []
	## 駒に属さないこと（置かれる効果、盾、聖遺物、必殺技のゲージ、決着）。
	var lines: Array[String] = []
	## 行動する駒自身がダメージを受けるか（樽の爆発など）。パネルで目立たせる。
	var hurts_actor := false
	## 倒れる駒の数（行動する駒自身を除く）。
	var defeats := 0
	## 決着するか（勝ち・引き分け）。lines にも書く。
	var decides := false


## 行動の見込み（戦闘予測）を、駒ごとの行と、駒に属さない行に分ける。どの行動にも同じ読み方を使う。
## viewer は、必殺技のゲージの変わり方を出すプレイヤー（ふつうは行動する駒の持ち主）。
## actor は行動する駒。札（駒を選ばずに使う）は null で、そのときは番の陣営の側から読む。
static func summarize(battle: Battle, forecast: Forecast, actor: Unit) -> Summary:
	var summary := Summary.new()
	var acting_side := actor.side if actor != null else battle.phase
	for placed in forecast.placed:
		var line := Text.t("battle.forecast.place", {"effect": Names.field_effect(placed.type)})
		if placed.type == FieldEffect.Type.WRECK:
			line = Text.t("battle.forecast.wreck", {"effect": Names.field_effect(placed.type)})  # 倒れた側が残す（置くのでなく、残る）
		if placed.cells.size() > 1:
			var inside := 0
			for unit in battle.units:
				if unit.side == acting_side and placed.cells.has(unit.cell):
					inside += 1
			line = Text.t("battle.forecast.place_area", {"effect": Names.field_effect(placed.type), "count": inside})
		summary.lines.append(line)
	for outcome in forecast.units:
		var unit := battle.unit_by_id(outcome.unit_id)
		if unit == null:
			continue
		var row := Row.new()
		row.unit_id = unit.id
		row.name = Names.unit(unit)
		row.side = unit.side
		row.is_actor = unit == actor
		row.hp_before = outcome.hp_before
		row.hp_after = outcome.hp_after
		row.max_hp = outcome.max_hp_after
		row.defeated = outcome.defeated
		row.healed = outcome.healed
		if outcome.smoked:
			row.damage = 0
			row.blocked = true
			row.notes.append(Text.t("battle.forecast.smoked"))
		elif outcome.blocked_by != -1 and outcome.damage == 0:
			var shield := Names.status(outcome.blocked_by as Status.Type)
			row.damage = 0
			row.blocked = true
			row.notes.append(Text.t("battle.forecast.blocked", {"status": shield}))
		elif outcome.hits > 0:
			row.damage = outcome.damage
			if outcome.critical:
				row.notes.append(Text.t("battle.log.note.critical"))
			if outcome.forest:
				row.notes.append(Text.t("battle.log.note.forest"))
			if outcome.spores:
				row.notes.append(Text.t("battle.log.note.spores"))
			for id: int in outcome.traits:  # 軍略で増える・減るぶん（docs/troop-traits.md）
				var down := Traits.shields(id)
				row.notes.append(Text.t("battle.pop.trait_down" if down else "battle.pop.trait_up",
					{"effect": Names.troop_trait(id), "amount": outcome.traits[id]}))
			if outcome.exploded:
				row.notes.append(Text.t("battle.pop.exploded"))
			if row.is_actor:
				summary.hurts_actor = true
		if row.defeated and not row.is_actor:
			summary.defeats += 1
		for status: int in outcome.statuses_applied:
			row.effects.append(Text.t("battle.forecast.status_added", {"status": Names.status(status as Status.Type), "turns": outcome.statuses_applied[status]}))
		for status in outcome.statuses_removed:
			if status != outcome.blocked_by:
				row.effects.append(Text.t("battle.forecast.status_removed", {"status": Names.status(status as Status.Type)}))
		if outcome.moved_to != Board.NO_CELL:
			row.effects.append(Text.t("battle.forecast.moved", {"x": outcome.moved_to.x, "y": outcome.moved_to.y}))
		if outcome.reactivated:
			row.effects.append(Text.t("battle.pop.refreshed"))
		if outcome.shifts:  # 半分を切って、次の自分の番の始めに変身する（docs/shifters.md）
			row.effects.append(Text.t("battle.forecast.shifts", {"kind": Names.kind(unit.shift_kind as UnitKind.Id)}))
		if outcome.experience > 0:
			var text := Text.t("battle.forecast.experience", {"amount": outcome.experience})
			if outcome.evolution_ready:
				var names: Array[String] = []
				for choice in Evolution.options_for(unit.kind):
					names.append(Names.evolution(choice))
				text = Text.t("battle.forecast.experience_evolve", {"amount": outcome.experience, "choices": " / ".join(names)})
			elif outcome.levels_gained > 0:
				text = Text.t("battle.forecast.experience_level", {"amount": outcome.experience, "level": unit.level + outcome.levels_gained})
			row.effects.append(text)
		summary.rows.append(row)
	for barricade in forecast.barricades:
		if barricade.destroyed:
			summary.lines.append(Text.t("battle.forecast.barricade_broken", {"before": barricade.durability_before}))
		else:
			summary.lines.append(Text.t("battle.forecast.barricade_hit", {"before": barricade.durability_before, "after": barricade.durability_after}))
	for relic in forecast.relics:
		summary.lines.append(Text.t("battle.forecast.relic", {"relic": Names.relic(relic.relic), "effect": Names.relic_summary(relic.relic)}))
	summary.lines.append_array(_card_lines(battle, forecast, acting_side))
	if acting_side != Unit.Side.NEUTRAL:
		var side := acting_side
		var before := _percent(forecast.gauge_before[side])
		var after := _percent(forecast.gauge_after[side])
		if forecast.accepted and after != before and Ults.of(battle, side) != null:
			summary.lines.append(Text.t("battle.forecast.gauge", {"before": before, "after": mini(after, 100)}))
	if forecast.drawn:
		summary.lines.append(Text.t("battle.forecast.draw"))
		summary.decides = true
	elif forecast.winner != -1:
		summary.lines.append(Text.t("battle.forecast.win", {"side": Names.side(forecast.winner)}))
		summary.decides = true
	return summary


## 札の効果のうち、駒ごとの行に出ないもの（引く・捨てさせる・山に戻す・加わる駒・消える効果・スキルの待ち）。
## Forecast はこれをまとめないので、起きたことの列（events）を直に読む（docs/battle-forecast.md の「読めるもの」）。
static func _card_lines(battle: Battle, forecast: Forecast, side: Unit.Side) -> Array[String]:
	var lines: Array[String] = []
	var drawn := 0
	var dropped := 0
	for event in forecast.events:
		if event is CardDrawnEvent and (event as CardDrawnEvent).side == side:
			drawn += 1
		elif event is CardDiscardedEvent and (event as CardDiscardedEvent).side != side:
			dropped += 1
		elif event is PileShuffledEvent and (event as PileShuffledEvent).side == side:
			lines.append(Text.t("battle.forecast.recycle"))
		elif event is UnitSpawnedEvent:
			var spawned := event as UnitSpawnedEvent
			lines.append(Text.t("battle.forecast.spawn", {"kind": Names.kind(spawned.kind), "x": spawned.cell.x, "y": spawned.cell.y}))
		elif event is FieldEffectRemovedEvent and (event as FieldEffectRemovedEvent).reason == FieldEffectRemovedEvent.Reason.DISPELLED:
			lines.append(Text.t("battle.forecast.effect_removed", {"effect": Names.field_effect((event as FieldEffectRemovedEvent).type)}))
		elif event is SkillReadyEvent:
			var unit := battle.unit_by_id((event as SkillReadyEvent).unit_id)
			if unit != null:
				lines.append(Text.t("battle.forecast.skill_ready", {"unit": Names.unit(unit)}))
		elif event is SkillSealedEvent:
			var sealed := event as SkillSealedEvent
			var unit := battle.unit_by_id(sealed.unit_id)
			if unit != null:
				lines.append(Text.t("battle.forecast.skill_sealed", {"unit": Names.unit(unit), "turns": sealed.cooldown}))
	if drawn > 0:
		lines.push_front(Text.t("battle.forecast.cards_drawn", {"count": drawn}))
	if dropped > 0:
		lines.push_front(Text.t("battle.forecast.cards_dropped", {"count": dropped}))
	return lines


## 必殺技のゲージを、100 をいっぱいとした値で（Ults.percent と同じ切り捨て）。
static func _percent(gauge: int) -> int:
	@warning_ignore("integer_division")
	return gauge * 100 / Ults.GAUGE_MAX


## 1 体ぶんの HP の行（「N ダメージ → 残り HP X」「倒れる」「+N → HP X / Y」）。ダメージも回復も無ければ空。
static func hp_text(row: Row) -> String:
	if row.damage >= 0:
		if row.blocked:
			return Text.t("battle.forecast.no_damage")
		if row.defeated:
			return Text.t("battle.forecast.damage_defeat", {"damage": row.damage})
		return Text.t("battle.forecast.damage", {"damage": row.damage, "hp": row.hp_after})
	if row.healed > 0:
		return Text.t("battle.forecast.heal", {"amount": row.healed, "hp": row.hp_after, "max_hp": row.max_hp})
	return ""


## 行動の見込み（戦闘予測）を、駒ごとの行に並べた文。何も起きなければ「何も起きない」。
static func describe(battle: Battle, forecast: Forecast, actor: Unit) -> String:
	var summary := summarize(battle, forecast, actor)
	var lines: Array[String] = []
	for row in summary.rows:
		var name := Text.t("battle.forecast.self") if row.is_actor else row.name
		var hp := hp_text(row)
		if hp != "":
			var notes := " ".join(row.notes)
			lines.append(Text.t("battle.forecast.row", {"unit": name, "text": ((notes + " ") if notes != "" else "") + hp}))
		for effect in row.effects:
			lines.append(Text.t("battle.forecast.row", {"unit": name, "text": effect}))
	lines.append_array(summary.lines)
	if lines.is_empty():
		lines.append(Text.t("battle.forecast.nothing"))
	return "\n".join(lines)
