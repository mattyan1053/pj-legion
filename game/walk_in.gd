extends RefCounted
## 盤の外から歩いて入る道（増援の兵が加わるとき。docs/battle-view.md の「増援」）。ノードに依存しない。
## 歩いて入る動きは、ここにまとめる（盤のカットシーンの「画面の外から歩いて入る」も、ここへそろえられるように）。
##
## 道は、置くマスから、いちばん近い盤の端のマスまで、入れる地形（Terrain.is_walkable）をたどった歩数のいちばん短い道を
## 逆にたどり、その端の外の 1 マスを頭に付けたもの。兵・物は道を塞がない（見せるだけで、ルールの移動ではない）。
## 端まで入れる地形でつながっていなければ、いちばん近い端の外から、まっすぐ置くマスへ。


## 盤 board の外から cell まで歩く道（盤の外の 1 マスが先頭、cell が最後）。
static func path_from_edge(board: Board, cell: Vector2i) -> Array[Vector2i]:
	var came := {cell: cell}
	var queue: Array[Vector2i] = [cell]
	var edge := Board.NO_CELL
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if _is_edge(board, at):
			edge = at
			break
		for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var next := at + step
			if board.in_bounds(next) and not came.has(next) and Terrain.is_walkable(board.terrain_at(next)):
				came[next] = at
				queue.append(next)
	var path: Array[Vector2i] = []
	if edge == Board.NO_CELL:
		edge = nearest_edge(board, cell)
		return [edge + _outward(board, edge), cell]
	var at := edge
	while true:
		path.append(at)
		if at == cell:
			break
		at = came[at]
	path.push_front(edge + _outward(board, edge))
	return path


## cell からいちばん近い盤の端のマス（同じ距離なら、上・左・右・下の順）。
static func nearest_edge(board: Board, cell: Vector2i) -> Vector2i:
	var choices: Array[Vector2i] = [
		Vector2i(cell.x, 0), Vector2i(0, cell.y), Vector2i(board.size.x - 1, cell.y), Vector2i(cell.x, board.size.y - 1),
	]
	var best := choices[0]
	for choice in choices:
		if Combat.distance(choice, cell) < Combat.distance(best, cell):
			best = choice
	return best


static func _is_edge(board: Board, cell: Vector2i) -> bool:
	return cell.x == 0 or cell.y == 0 or cell.x == board.size.x - 1 or cell.y == board.size.y - 1


## 端のマス edge から、盤の外へ出る向き（角なら、左右の向きを先に）。
static func _outward(board: Board, edge: Vector2i) -> Vector2i:
	if edge.x == 0:
		return Vector2i.LEFT
	if edge.x == board.size.x - 1:
		return Vector2i.RIGHT
	if edge.y == 0:
		return Vector2i.UP
	return Vector2i.DOWN
