class_name Neutral
extends RefCounted
## 中立のフェーズ: 中立の駒（エナジー・コアと中ボス）が動き、近くのプレイヤーの駒を襲い、結晶泉と中ボスの場所に新しく湧く。
##
## 中立の駒はどちらのプレイヤーにも操作されない。中立のフェーズに、ここが 1 体ずつ動かす。
## 移動・攻撃は、プレイヤーの駒と同じ計算（Movement、Combat）と同じイベントを通す。
## 確率は Battle.rng だけを使う。
##
## 中立の駒は「家」（Unit.home_cell。エナジー・コアなら湧いた結晶泉、中ボスなら置かれた場所）の周りの縄張りを守る:
## - 縄張りは、家からマンハッタン距離 TERRITORY_RADIUS 以内のマス。縄張りの外には止まらない
## - 狙うのは、縄張りから攻撃が届くプレイヤーの駒（家からの距離が TERRITORY_RADIUS + 射程 以内）
## - 狙う相手がいなければ、家へ戻る
##
## 問い合わせ（target_of、destination、attack_target_of）は盤と駒を変えない。
## ただし同点の決着に rng を引くことがあるので、先読み（戦闘予測、CPU）は Battle.clone() の上で呼ぶ。

# ---- 調整値（docs/neutral-minion.md の「調整値」） ----

## 縄張りの広さ（家からのマンハッタン距離）。
const TERRITORY_RADIUS := 4
## 泉のエナジー・コアが倒れたあと、中立のフェーズごとに新しく湧く確率（%）。
const RESPAWN_CHANCE_PERCENT := 35
## 結晶泉に湧く中立の駒の種類。
const SPAWN_KIND := UnitKind.Id.MINION
## 中ボス（docs/neutral-mid-boss.md）の種類と、現れるターン（このターンの中立のフェーズ。場所が空くまで待つ）。
const MID_BOSS_KIND := UnitKind.Id.ELITE_MINION
const MID_BOSS_SPAWN_TURN := 1


## 中立のフェーズの中身（PhaseStartedEvent のあと）。起きたことを起きた順に返す。
## 1. いまいる中立の駒が、番号の順に 1 体ずつ動いて攻撃する（湧いたばかりの駒は、次のフェーズから動く）
## 2. 空いている結晶泉に湧く（盤面の font_cells の順）。続けて、中ボスが現れる（mid_boss_cells の順）
## 駒 1 体の行動のたびに Battle.settle() を呼ぶ。決着したら、そこで止める。
static func play_phase(battle: Battle) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	var acting: Array[Unit] = []
	for unit in battle.units:
		if unit.side == Unit.Side.NEUTRAL:
			acting.append(unit)
	for unit in acting:
		if not battle.units.has(unit):
			continue
		var step := _act(battle, unit)
		events.append_array(step)
		events.append_array(battle.settle(step))
		if battle.is_over():
			return events
	events.append_array(spawn(battle))
	events.append_array(spawn_mid_bosses(battle))
	return events


## 空いている結晶泉に、中立の駒を 1 体ずつ湧かせる。
## - その泉を家にする中立の駒が生きている間は、湧かない（泉ごとに 1 体まで）
## - 泉のマスにほかの駒が乗っている間は、湧かない（確率も引かない）
## - ターン 1 では必ず湧く。それより後は RESPAWN_CHANCE_PERCENT の確率で（縫い目の様子の札で変わる。Seam.respawn_percent）
static func spawn(battle: Battle) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	for font in battle.board.font_cells:
		if guardian_of(battle, font) != null or battle.unit_at(font) != null:
			continue
		if not battle.board.is_walkable(font):
			continue
		if battle.turn > 1 and battle.rng.randi_range(1, 100) > Seam.respawn_percent(battle):
			continue
		var unit := battle.add_unit(SPAWN_KIND, Unit.Side.NEUTRAL, font)
		unit.home_cell = font
		events.append(UnitSpawnedEvent.new(unit))
	return events


## 中ボスを、盤面の中ボスの場所（Board.mid_boss_cells）に 1 体ずつ置く（UnitSpawnedEvent）。
## - MID_BOSS_SPAWN_TURN から。確率は使わない
## - 倒れた中ボスは、二度と現れない（Battle.is_mid_boss_defeated）。生きている間も、もう 1 体は置かない
## - 場所にほかの駒が乗っている間は、現れない（空いた中立のフェーズに現れる）
static func spawn_mid_bosses(battle: Battle) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	if battle.turn < MID_BOSS_SPAWN_TURN:
		return events
	for index in battle.board.mid_boss_cells.size():
		var cell := battle.board.mid_boss_cells[index]
		if battle.is_mid_boss_defeated(index) or guardian_of(battle, cell) != null:
			continue
		var unit := battle.add_unit(MID_BOSS_KIND, Unit.Side.NEUTRAL, cell)
		if unit == null:
			continue  # 駒が乗っているか、入れないマス
		unit.home_cell = cell
		events.append(UnitSpawnedEvent.new(unit))
	return events


## その場所を家にしている中立の駒（いなければ null）。
static func guardian_of(battle: Battle, home: Vector2i) -> Unit:
	for unit in battle.units:
		if unit.side == Unit.Side.NEUTRAL and unit.home_cell == home:
			return unit
	return null


## 縄張りのマスか（家を持たない中立の駒には、縄張りの制限が無い）。
static func in_territory(unit: Unit, cell: Vector2i) -> bool:
	return unit.home_cell == Board.NO_CELL or Combat.distance(cell, unit.home_cell) <= TERRITORY_RADIUS


## 中立の駒が狙うプレイヤーの駒（いなければ null）。
## 縄張りから攻撃が届く駒のうち、いちばん近い（いちばん近いマスどうしのマンハッタン距離。大きい魔物は占めるマス全体で測る）もの。同じ近さなら HP の少ないもの。
## それでも並べば、rng で選ぶ（盤の上下や番号の順で、片方のプレイヤーに寄らないように）。
static func target_of(battle: Battle, unit: Unit) -> Unit:
	var candidates: Array[Unit] = []
	for other in battle.units:
		if other.side == Unit.Side.NEUTRAL:
			continue
		if unit.home_cell != Board.NO_CELL:
			if Footprint.gap(unit.home_cell, unit.size, other.cell, other.size) > TERRITORY_RADIUS + unit.attack_range():
				continue
		candidates.append(other)
	return _closest(battle, unit, candidates)


## 中立の駒が動く先。target が null なら家へ戻る（家を持たなければ動かない）。
## - target を攻撃できるマス（射程に入り、間に盾が無い。Combat.reaches）があれば、そのうち使う移動力がいちばん少ないマス
## - 無ければ、target にいちばん近づけるマス（同じなら使う移動力の少ないマス）。射程に入っても盾越しのマスは、射程の 1 歩外と同じに数える
## どれも縄張りの中で、通常の移動で止まれるマス（いまのマスを含む）。同点は移動範囲の探索の順で先のもの。
static func destination(battle: Battle, unit: Unit, target: Unit) -> Vector2i:
	var goal := unit.home_cell if target == null else target.cell
	if goal == Board.NO_CELL:
		return unit.cell
	var reach := unit.attack_range() if target != null else 0
	var goal_size := target.size if target != null else unit.size
	var best := unit.cell
	var best_key := Vector2i(_gap(battle, unit, unit.cell, goal, goal_size, reach), 0)
	var stops := Movement.reachable(battle, unit, false, true)
	for cell: Vector2i in stops:
		if not in_territory(unit, cell):
			continue
		var key := Vector2i(_gap(battle, unit, cell, goal, goal_size, reach), stops[cell])
		if key < best_key:
			best = cell
			best_key = key
	return best


## 動いたあとに攻撃する相手（いなければ null）。target を攻撃できれば target。
## できなければ、いまの位置から攻撃できるプレイヤーの駒のうち、target_of と同じ決め方で選ぶ。
static func attack_target_of(battle: Battle, unit: Unit, target: Unit) -> Unit:
	if target != null and Combat.can_attack(battle, unit, target):
		return target
	var candidates: Array[Unit] = []
	for other in Combat.targets(battle, unit):
		if other.side != Unit.Side.NEUTRAL:
			candidates.append(other)
	return _closest(battle, unit, candidates)


## 中立の駒 1 体の行動: 動いて（UnitMovedEvent。ポータルを通れば UnitWarpedEvent も）、
## 攻撃できれば攻撃する（AttackDamagedEvent、倒れたら UnitDefeatedEvent。煙幕に阻まれたら SmokeBlockedEvent。Combat.strike）。
## 中立の駒は「行動済み」を持たないので、UnitActedEvent は出さない。
static func _act(battle: Battle, unit: Unit) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	var target := target_of(battle, unit)
	var to := destination(battle, unit, target)
	if to != unit.cell:
		var path := Movement.path_to(battle, unit, to, false, true)
		events.append_array(MoveAction.events_along(battle, unit.id, path, false))
		unit.cell = to
	var victim := attack_target_of(battle, unit, target)
	if victim != null:
		events.append_array(Combat.strike(battle, unit, victim))
	return events


## unit にいちばん近い駒（いちばん近いマスどうし）。同じ近さなら HP の少ないもの。それでも並べば rng で選ぶ。
static func _closest(battle: Battle, unit: Unit, candidates: Array[Unit]) -> Unit:
	var best: Array[Unit] = []
	var best_key := Vector2i(1 << 30, 0)
	for other in candidates:
		var key := Vector2i(unit.gap_to(other), other.hp)
		if key < best_key:
			best = [other]
			best_key = key
		elif key == best_key:
			best.append(other)
	if best.is_empty():
		return null
	if best.size() == 1:
		return best[0]
	return best[battle.rng.randi_range(0, best.size() - 1)]


## unit が左上を cell に置いたとき、goal（左上。大きさ goal_size）まで、あと何マス寄れば射程 reach の攻撃が届くか（届けば 0）。
## 射程に入っても間に盾があれば 1。家へ戻るとき（reach 0）は、家に左上が乗れば 0。
static func _gap(battle: Battle, unit: Unit, cell: Vector2i, goal: Vector2i, goal_size: int, reach: int) -> int:
	if reach == 0 and unit.size > 1:
		return Combat.distance(cell, goal)
	if Combat.reaches_from(battle, cell, unit.size, goal, goal_size, reach):
		return 0
	return maxi(1, Footprint.gap(cell, unit.size, goal, goal_size) - reach)
