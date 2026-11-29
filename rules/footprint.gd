class_name Footprint
extends RefCounted
## 駒が占めるマス（大きい魔物。docs/big-monsters.md）。
##
## 駒の大きさは 1（1 マス）・2（2x2）・3（3x3）。駒の位置（Unit.cell）は、占めるマスの左上（いちばん小さい列と行）。
## 2 つの駒の距離は、互いにいちばん近いマスどうしの距離（上下左右の歩数）。隣り合うのも、いちばん近いマスどうしで見る。
## ここの関数はマスと大きさだけを読む（盤も対戦も読まない）。

## 駒の大きさの上限（3x3）。
const MAX_SIZE := 3
## 大きい駒の最大 HP の割合（大きさ 2 / 3。100 で そのまま）。
const HP_PERCENT_2 := 200
const HP_PERCENT_3 := 300
## 大きい駒の攻撃力に足す値（大きさ 2 / 3）。
const POWER_BONUS_2 := 2
const POWER_BONUS_3 := 4


## anchor（左上）に置いた大きさ size の駒が占めるマス。上の行から、左の列から。
static func cells(anchor: Vector2i, size: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for dy in size:
		for dx in size:
			result.append(anchor + Vector2i(dx, dy))
	return result


## anchor に置いた大きさ size の駒が、cell を占めるか。
static func covers(anchor: Vector2i, size: int, cell: Vector2i) -> bool:
	return cell.x >= anchor.x and cell.y >= anchor.y and cell.x < anchor.x + size and cell.y < anchor.y + size


## 2 つの駒（左上と大きさ）の、列と行それぞれの隙間（重なれば 0。隣なら 1）。
static func _gaps(a: Vector2i, a_size: int, b: Vector2i, b_size: int) -> Vector2i:
	return Vector2i(
		maxi(0, maxi(b.x - (a.x + a_size - 1), a.x - (b.x + b_size - 1))),
		maxi(0, maxi(b.y - (a.y + a_size - 1), a.y - (b.y + b_size - 1)))
	)


## 2 つの駒のいちばん近いマスどうしの距離（上下左右の歩数。Combat.distance と同じ物差し）。重なれば 0。
static func gap(a: Vector2i, a_size: int, b: Vector2i, b_size: int) -> int:
	var d := _gaps(a, a_size, b, b_size)
	return d.x + d.y


## 2 つの駒が、周り 8 マスの間柄か（重ならず、いちばん近いマスどうしが斜めも含めて隣）。
static func touches(a: Vector2i, a_size: int, b: Vector2i, b_size: int) -> bool:
	var d := _gaps(a, a_size, b, b_size)
	return maxi(d.x, d.y) == 1


## 2 つの駒が、上下左右の隣か（重ならず、いちばん近いマスどうしが辺で接する）。
static func side_by_side(a: Vector2i, a_size: int, b: Vector2i, b_size: int) -> bool:
	return gap(a, a_size, b, b_size) == 1


## 駒 a のマスのうち、駒 b にいちばん近いもの。列と行それぞれで、b の範囲にいちばん近い値（重なる範囲なら、b に寄せた端）。
## 大きさ 1 の駒では、いつも anchor。
static func nearest(a: Vector2i, a_size: int, b: Vector2i, b_size: int) -> Vector2i:
	if a_size == 1:
		return a
	return Vector2i(_near_axis(a.x, a_size, b.x, b_size), _near_axis(a.y, a_size, b.y, b_size))


## 1 つの軸で、a から a + a_size - 1 の範囲のうち、b から b + b_size - 1 の範囲にいちばん近い値（重なれば、重なりのいちばん小さい値）。
static func _near_axis(a: int, a_size: int, b: int, b_size: int) -> int:
	if b + b_size - 1 < a:
		return a
	if b > a + a_size - 1:
		return a + a_size - 1
	return maxi(a, b)


## anchor に置いた大きさ size の駒の周り 8 マス（占めるマスに斜めも含めて接するマス。盤の外も含む）。上の行から、左の列から。
static func ring(anchor: Vector2i, size: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in range(anchor.y - 1, anchor.y + size + 1):
		for x in range(anchor.x - 1, anchor.x + size + 1):
			var cell := Vector2i(x, y)
			if not covers(anchor, size, cell):
				result.append(cell)
	return result


## 大きさ size の駒の最大 HP の割合（百分率）。
static func hp_percent(size: int) -> int:
	match size:
		2:
			return HP_PERCENT_2
		3:
			return HP_PERCENT_3
	return 100


## 大きさ size の駒の攻撃力に足す値。
static func power_bonus(size: int) -> int:
	match size:
		2:
			return POWER_BONUS_2
		3:
			return POWER_BONUS_3
	return 0
