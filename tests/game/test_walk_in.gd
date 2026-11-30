extends "res://tests/base_test.gd"
## 盤の外から歩いて入る道（game/walk_in.gd。増援の兵）。

const Maps := preload("res://tests/support/maps.gd")
const WalkIn := preload("res://game/walk_in.gd")


func test_the_path_starts_outside_and_ends_on_the_cell() -> void:
	var board := Maps.board([
		"......",
		".####.",
		".#..#.",
		"......",
	])
	var path := WalkIn.path_from_edge(board, Vector2i(2, 2))
	assert_false(board.in_bounds(path[0]), "盤の外から")
	assert_eq(path[-1], Vector2i(2, 2))
	for i in range(1, path.size()):
		assert_eq(Combat.distance(path[i - 1], path[i]), 1, "1 歩ずつ")
		assert_true(Terrain.is_walkable(board.terrain_at(path[i])), "壁を通らない")
	# いちばん近い端は下（2 歩）。
	assert_eq(path, [Vector2i(2, 4), Vector2i(2, 3), Vector2i(2, 2)] as Array[Vector2i])


func test_an_edge_cell_walks_in_one_step() -> void:
	var board := Maps.board(["....", "....", "...."])
	assert_eq(WalkIn.path_from_edge(board, Vector2i(0, 1)), [Vector2i(-1, 1), Vector2i(0, 1)] as Array[Vector2i])
	assert_eq(WalkIn.path_from_edge(board, Vector2i(2, 0)), [Vector2i(2, -1), Vector2i(2, 0)] as Array[Vector2i])


func test_a_walled_in_cell_comes_straight_from_the_nearest_edge() -> void:
	var board := Maps.board([
		".....",
		".###.",
		".#.#.",
		".###.",
		".....",
	])
	var path := WalkIn.path_from_edge(board, Vector2i(2, 2))
	assert_eq(path.size(), 2)
	assert_false(board.in_bounds(path[0]))


## 大きい駒（2x2。左上で数える）は、占めるマスが全部入れる地形の道をたどり、占めるマスが盤の外に出きった所から入る。
func test_a_big_unit_walks_in_whole_and_around_walls() -> void:
	var board := Maps.board([
		"..#...",
		"......",
		"......",
		"......",
		"......",
	])
	# 1 マスの駒なら上へ 1 歩だが、2x2 は上の端で壁（2,0）に掛かる。左の端へ 1 歩出て、2 マス左から入る。
	var path := WalkIn.path_from_edge(board, Vector2i(1, 1), 2)
	assert_eq(path, [Vector2i(-2, 1), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)] as Array[Vector2i])
	assert_eq(WalkIn.path_from_edge(board, Vector2i(1, 1)), [Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1)] as Array[Vector2i], "1 マスの駒は上から")
	for at: Vector2i in Footprint.cells(path[0], 2):
		assert_false(board.in_bounds(at), "頭は占めるマスの全部が盤の外: %s" % at)
	for i in range(1, path.size()):
		assert_eq(Combat.distance(path[i - 1], path[i]), 1, "1 歩ずつ")
		for at: Vector2i in Footprint.cells(path[i], 2):
			assert_true(not board.in_bounds(at) or Terrain.is_walkable(board.terrain_at(at)), "壁に掛からない: %s" % at)


## 右と下の端は、占めるマスの右・下の列が端に着いた所（左上は盤の幅 - 大きさ）。
func test_a_big_unit_on_the_far_edges_comes_from_beyond_them() -> void:
	var board := Maps.board(["......", "......", "......", "......", "......", "......"])
	assert_eq(WalkIn.path_from_edge(board, Vector2i(3, 2), 3),
		[Vector2i(6, 2), Vector2i(5, 2), Vector2i(4, 2), Vector2i(3, 2)] as Array[Vector2i], "右の端（3 マスの駒）")
	assert_eq(WalkIn.path_from_edge(board, Vector2i(2, 4), 2),
		[Vector2i(2, 6), Vector2i(2, 5), Vector2i(2, 4)] as Array[Vector2i], "下の端（2 マスの駒）")
