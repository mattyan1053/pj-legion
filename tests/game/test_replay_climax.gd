extends "res://tests/base_test.gd"
## リプレイでターンの頭へ飛んだときの終盤の曲（docs/battle-view.md の「リプレイ」）: 飛んだ先の盤だけでなく、そこまでの道で 1 度でも
## 終盤の条件を越えたかで決める（対戦の間の曲は、越えたら戻さない）。game/battle_screen/screen_replay.gd の apply_prefix。

const BattleScreen := preload("res://game/battle_screen.gd")
const SoundCatalog := preload("res://game/sound_catalog.gd")


## 将が半分を切った盤で、隣の衛生兵が将を治して半分より上へ戻す 1 手。[始めの盤, 行動の列, 将の番号]
static func _healed_king() -> Array:
	var board := Board.new(Vector2i(6, 4))
	board.hq_cells = [Vector2i(0, 3), Vector2i(5, 0)]
	var battle := Battle.new(board)
	var king := battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER1, Vector2i(0, 3))
	battle.add_unit(UnitKind.Id.KING, Unit.Side.PLAYER2, Vector2i(5, 0))
	var medic := battle.add_unit(UnitKind.Id.MEDIC, Unit.Side.PLAYER1, Vector2i(1, 3))
	king.hp = int(king.max_hp() * SoundCatalog.CLIMAX_KING_HP) - 1
	var actions: Array[BattleAction] = [HealAction.new(medic.id, king.id)]
	return [battle, actions, SoundCatalog.kings_of(battle)]


func test_the_climax_stays_after_the_king_is_healed_above_half() -> void:
	var setup := _healed_king()
	var battle: Battle = setup[0]
	var accepted := []
	var climax: bool = BattleScreen.apply_prefix(battle, setup[1], 1, setup[2], func(result: ActionResult, _i: int) -> void: accepted.append(result.accepted))
	assert_eq(accepted, [true], "衛生兵が将を治せる")
	assert_false(SoundCatalog.climax_reached(battle, setup[2]), "治したあとの盤だけを見ると、終盤でない（この検査の前提）")
	assert_true(climax, "そこまでに終盤を越えていれば、治ったあとへ飛んでも終盤の曲")


func test_no_climax_when_the_kings_never_drop_to_half() -> void:
	var setup := _healed_king()
	var battle: Battle = setup[0]
	var king: Unit = battle.unit_by_id(setup[2][0])
	king.hp = king.max_hp() - 1
	assert_false(BattleScreen.apply_prefix(battle, setup[1], 1, setup[2]), "半分を切らなければ、対戦の曲のまま")
