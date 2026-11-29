extends RefCounted
## 盤の外から歩いて入る道（増援の兵が加わるとき。docs/battle-view.md の「増援」）。ノードに依存しない。
## 歩いて入る動きは、ここにまとめる（盤のカットシーンの「画面の外から歩いて入る」も、ここへそろえられるように）。
##
## 道は、置くマスから、いちばん近い盤の端のマスまで、入れる地形（Terrain.is_walkable）をたどった歩数のいちばん短い道を
## 逆にたどり、その端の外の 1 マスを頭に付けたもの。兵・物は道を塞がない（見せるだけで、ルールの移動ではない）。
## 端まで入れる地形でつながっていなければ、いちばん近い端の外から、まっすぐ置くマスへ。
##
## 大きい駒（size が 2・3。docs/big-monsters.md）は、道のマスが左上で、占めるマスの全部が入れる地形の道をたどる。
## 頭に付ける盤の外のマスは、占めるマスが盤の外に出きる所（端から size マス外）から、1 マスずつ端まで。


## 盤 board の外から cell まで歩く道（盤の外のマスが先頭、cell が最後）。size は駒の大きさ（cell は左上）。
static func path_from_edge(board: Board, cell: Vector2i, size := 1) -> Array[Vector2i]:
	var came := {cell: cell}
	var queue: Array[Vector2i] = [cell]
	var edge := Board.NO_CELL
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if _is_edge(board, at, size):
			edge = at
			break
		for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var next := at + step
			if not came.has(next) and _fits(board, next, size):
				came[next] = at
				queue.append(next)
	var path: Array[Vector2i] = []
	if edge == Board.NO_CELL:
		edge = nearest_edge(board, cell, size)
		path.assign(_outside(board, edge, size))
		path.append(cell)
		return path
	var at := edge
	while true:
		path.append(at)
		if at == cell:
			break
		at = came[at]
	var outside := _outside(board, edge, size)
	outside.append_array(path)
	return outside


## 大きさ size の駒（左上が cell）がいちばん近い盤の端に着く左上（同じ距離なら、上・左・右・下の順）。
static func nearest_edge(board: Board, cell: Vector2i, size := 1) -> Vector2i:
	var choices: Array[Vector2i] = [
		Vector2i(cell.x, 0), Vector2i(0, cell.y), Vector2i(board.size.x - size, cell.y), Vector2i(cell.x, board.size.y - size),
	]
	var best := choices[0]
	for choice in choices:
		if Combat.distance(choice, cell) < Combat.distance(best, cell):
			best = choice
	return best


## 左上が cell の大きさ size の駒の占めるマスが、盤の中で、どれも入れる地形か。
static func _fits(board: Board, cell: Vector2i, size: int) -> bool:
	for at in Footprint.cells(cell, size):
		if not board.in_bounds(at) or not Terrain.is_walkable(board.terrain_at(at)):
			return false
	return true


static func _is_edge(board: Board, cell: Vector2i, size: int) -> bool:
	return cell.x == 0 or cell.y == 0 or cell.x == board.size.x - size or cell.y == board.size.y - size


## 端に着いた左上 edge の、盤の外側の道（占めるマスが盤の外に出きる所から、端の 1 つ手前まで。外から順）。
static func _outside(board: Board, edge: Vector2i, size: int) -> Array[Vector2i]:
	var outward := _outward(board, edge, size)
	var cells: Array[Vector2i] = []
	for i in range(size, 0, -1):
		cells.append(edge + outward * i)
	return cells


## 端のマス edge（大きい駒は左上）から、盤の外へ出る向き（角なら、左右の向きを先に）。
static func _outward(board: Board, edge: Vector2i, size: int) -> Vector2i:
	if edge.x == 0:
		return Vector2i.LEFT
	if edge.x == board.size.x - size:
		return Vector2i.RIGHT
	if edge.y == 0:
		return Vector2i.UP
	return Vector2i.DOWN
