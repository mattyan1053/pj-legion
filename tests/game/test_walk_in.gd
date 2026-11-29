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
