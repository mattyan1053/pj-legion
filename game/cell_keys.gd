extends RefCounted
## 盤のマスをキーボードで選ぶ枠（docs/keyboard.md）。対戦の盤（game/battle_screen/screen_keys.gd）と、
## 「初期位置」の窓の縮図（game/deploy_map.gd）が 1 つずつ持つ。ノードに依存しない。
## ここが持つのは「いまのマス」「矢印のキーの向き」「盤の端で止める」だけ。最初に出すマス、矢印をカメラの向きに合わせるか、
## 動いたあとの説明・枠の絵・カメラは、持ち主が決める。

const NO_CELL := Vector2i(-1, -1)

## いま枠のあるマス（無ければ NO_CELL）。
var cell := NO_CELL


## 枠が出ているか。
func is_on() -> bool:
	return cell != NO_CELL


## 枠を at に出す。
func place(at: Vector2i) -> void:
	cell = at


## 枠を消す。出ていたなら真。
func clear() -> bool:
	if cell == NO_CELL:
		return false
	cell = NO_CELL
	return true


## 枠を step だけ動かす。大きさ size の盤の端では止まる（回らない）。マスが替わったら真。
func move(step: Vector2i, size: Vector2i) -> bool:
	var before := cell
	cell = (cell + step).clamp(Vector2i.ZERO, size - Vector2i.ONE)
	return cell != before


## 矢印のキーの画面の向き（上が (0, -1)、右が (1, 0)）。矢印でなければ ZERO。
static func arrow(code: Key) -> Vector2i:
	match code:
		KEY_UP:
			return Vector2i.UP
		KEY_DOWN:
			return Vector2i.DOWN
		KEY_LEFT:
			return Vector2i.LEFT
		KEY_RIGHT:
			return Vector2i.RIGHT
	return Vector2i.ZERO
