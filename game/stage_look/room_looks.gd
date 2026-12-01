extends RefCounted
## 家の中の背景（話の会話の look に書く部屋の名前。docs/story.md の「使える背景」）。部屋を組むのは game/room_view.gd。
##
## 部屋は、手前の壁の無い箱（幅 WIDTH・奥行き DEPTH・高さ HEIGHT）。床と、奥と左右の壁を素材で並べ、家具を置き、
## 灯り（蝋燭・松明・炉・窓の光）で照らす。カメラは手前の開いた所から、少し見下ろして中を映す（盤は映さない）。
## 部屋の形（LAYOUTS。床・壁・家具）と光（LIGHTS）は別々に書き、部屋（ROOMS）はその組。同じ部屋の昼と夜を、光だけ替えて作れる。
##
## 素材は KayKit の Dungeon Remastered（assets/kaykit/dungeon-remastered/。CC0）と、六角形の町（medieval-hexagon）。
## 天幕の布と炉の炎はコードで作る（tent: 天幕の布の色。fire: 炎。room_view.gd）。

## 部屋の大きさ（素材の長さ。壁 1 枚が 4）。x は -WIDTH/2 から WIDTH/2、z は -DEPTH（奥の壁）から 0（手前の開いた所）。
const WIDTH := 12.0
const DEPTH := 8.0
const HEIGHT := 4.0
## 壁と床の 1 枚の長さ。
const TILE := 4.0

const D := "res://assets/kaykit/dungeon-remastered/"
const H := "res://assets/kaykit/medieval-hexagon/"

## 床（4×4 の板を並べる）。
const FLOOR_WOOD := D + "floor_wood_large.glb"
const FLOOR_WOOD_DARK := D + "floor_wood_large_dark.glb"
const FLOOR_STONE := D + "floor_tile_large.glb"
## 壁（4 幅。奥の壁は左から 3 枚、横の壁は奥から 2 枚）。
const WALL := D + "wall.glb"
const WINDOW := D + "wall_window_open.glb"
const DOORWAY := D + "wall_doorway.glb"
const WALL_SHELVES := D + "wall_shelves.glb"
const WINDOW_ARCHED := D + "wall_archedwindow_open.glb"
## 窓の壁（外に光る空の板を置き、光を差す。room_view.gd）。
const WINDOWS := [WINDOW, WINDOW_ARCHED]
## 家具と小物。
const TABLE_LONG := D + "table_long.glb"
const TABLE_LONG_SET := D + "table_long_decorated_A.glb"
const TABLE := D + "table_medium.glb"
const TABLE_SMALL := D + "table_small.glb"
const CHAIR := D + "chair.glb"
const STOOL := D + "stool.glb"
const SHELVES := D + "shelves.glb"
const SHELF_CANDLES := D + "shelf_small_candles.glb"
const CANDLE := D + "candle_lit.glb"
const CANDLE_THIN := D + "candle_thin_lit.glb"
const CANDLES := D + "candle_triple.glb"
const TORCH := D + "torch_mounted.glb"
const BED := D + "bed_frame.glb"
const KEG := D + "keg.glb"
const BARREL_BIG := D + "barrel_large.glb"
const BARREL_SMALL := D + "barrel_small.glb"
const BOXES := D + "box_stacked.glb"
const BOX := D + "box_large.glb"
const CRATES := D + "crates_stacked.glb"
const TRUNK := D + "trunk_large_A.glb"
const CHEST := D + "chest.glb"
const BANNER_GREEN := D + "banner_patternA_green.glb"
const BANNER_SHIELD := D + "banner_shield_blue.glb"
const PLATE_FOOD := D + "plate_food_A.glb"
const PLATES := D + "plate_stack.glb"
const BOTTLE := D + "bottle_A_brown.glb"
const SWORD_SHIELD := D + "sword_shield.glb"
const COLUMN := D + "column.glb"
const PILLAR := D + "pillar_decorated.glb"
const BANNER_THIN_GREEN := D + "banner_thin_green.glb"
const BANNER_TRIPLE_GREEN := D + "banner_triple_green.glb"
const TABLE_CLOTH := D + "table_long_tablecloth.glb"
const CANDLE_MELTED := D + "candle_melted.glb"
const PLATE := D + "plate.glb"
const TRUNK_SMALL := D + "trunk_medium_A.glb"
const SACK := H + "sack.gltf"
const BUCKET := H + "bucket_water.gltf"
const LUMBER := H + "resource_lumber.gltf"
const WEAPON_RACK := H + "weaponrack.gltf"

## 部屋の形の項目。
const FLOOR := &"floor"  ## 床の素材
const BACK := &"back"  ## 奥の壁（左から 3 枚。null は壁を置かない）
const LEFT := &"left"  ## 左の壁（奥から 2 枚）
const RIGHT := &"right"  ## 右の壁（奥から 2 枚）
const TENT := &"tent"  ## 無くてよい。天幕の布の色（壁の代わりに、布の天幕で囲む。床は FLOOR）
const PROPS := &"props"  ## 置くもの: [素材, 位置, 向き（度）, 大きさ（無くてよい。1）]
const FIRES := &"fires"  ## 無くてよい。炎（炉・火鉢）の位置と大きさ: [位置, 大きさ]
const WALL_TINT := &"wall_tint"  ## 壁と床に掛ける色
const LAMPS := &"lamps"  ## 灯りの置き場所（LIGHTS の灯りの色で光る）: [位置, 強さの割合]

## 光の項目。
const AMBIENT := &"ambient"  ## まわりの光の色
const AMBIENT_ENERGY := &"ambient_energy"
const BACKGROUND := &"background"  ## 部屋の外（窓と手前の暗がり）の色
const LAMP := &"lamp"  ## 灯り（蝋燭・松明・炉）の色
const LAMP_ENERGY := &"lamp_energy"  ## 灯りの強さ（0 で灯りを点けない）
const WINDOW_LIGHT := &"window_light"  ## 窓から差す光の色
const WINDOW_ENERGY := &"window_energy"  ## 窓から差す光の強さ（0 で差さない）
const FLAMES := &"flames"  ## 炎と蝋燭を灯すか（昼の部屋は灯さない）

## 部屋の形。
const LAYOUTS := {
	# 教官室（詰所）: 板の床の小さな部屋。奥に窓と棚の壁、真ん中に机と椅子、机の上に蝋燭。左に寝台、右に戸口と樽。
	&"office": {
		FLOOR: FLOOR_WOOD, BACK: [WALL_SHELVES, WINDOW, WALL], LEFT: [WALL, WALL], RIGHT: [WALL, DOORWAY],
		WALL_TINT: Color("d8d0c4"),
		PROPS: [
			[TABLE, Vector3(0.4, 0, -4.6), 0.0], [CHAIR, Vector3(0.4, 0, -6.0), 0.0],
			[CANDLE, Vector3(1.0, 1.0, -4.3), 0.0, 0.45], [BOTTLE, Vector3(-0.2, 1.0, -4.9), 0.0, 0.5],
			[BED, Vector3(-4.8, 0, -5.6), 0.0], [TRUNK, Vector3(-4.8, 0, -3.3), 90.0, 0.8],
			[SHELVES, Vector3(-5.7, 0.4, -2.2), 90.0, 0.8], [BARREL_SMALL, Vector3(4.9, 0, -7.0), 0.0],
			[SACK, Vector3(4.6, 0, -2.0), 30.0, 3.2], [WEAPON_RACK, Vector3(-2.6, 0, -7.2), 0.0, 3.6],
			[TORCH, Vector3(5.5, 1.7, -2.8), -90.0],
		],
		LAMPS: [[Vector3(1.0, 1.8, -4.3), 1.0], [Vector3(5.0, 2.6, -2.8), 0.7]],
	},
	# 天幕（少佐の天幕）: 布の天幕の中。奥に長い机（地図と書類）、椅子、奥の旗、木箱と長持。灯りは机の上。
	&"command_tent": {
		FLOOR: FLOOR_WOOD_DARK, TENT: Color("d8c8a8"), WALL_TINT: Color("c8bca8"),
		PROPS: [
			[TABLE_LONG_SET, Vector3(0, 0, -4.8), 90.0], [CHAIR, Vector3(0, 0, -6.6), 0.0],
			[CHAIR, Vector3(-1.4, 0, -3.2), 200.0], [CANDLES, Vector3(1.4, 1.0, -4.5), 0.0, 0.7],
			[BANNER_SHIELD, Vector3(0, 0.2, -7.9), 0.0, 0.8], [CHEST, Vector3(-4.2, 0, -6.4), 20.0, 0.9],
			[BOX, Vector3(4.4, 0, -6.4), 10.0, 0.9], [BOX, Vector3(4.1, 1.3, -6.3), 35.0, 0.6],
			[TRUNK, Vector3(4.2, 0, -3.4), 80.0, 0.8], [BARREL_SMALL, Vector3(-4.4, 0, -3.0), 0.0],
		],
		LAMPS: [[Vector3(1.4, 2.0, -4.5), 1.0], [Vector3(-2.0, 3.2, -6.0), 0.5]],
	},
	# 天幕（手当て）: 布の天幕の中に、寝台が 2 つ。小さな机に瓶、桶、木箱と袋。
	&"aid_tent": {
		FLOOR: FLOOR_WOOD, TENT: Color("c8bca0"), WALL_TINT: Color("d8d0bc"),
		PROPS: [
			[BED, Vector3(-3.4, 0, -5.2), 0.0], [BED, Vector3(3.4, 0, -5.2), 0.0],
			[TABLE_SMALL, Vector3(0, 0, -6.2), 0.0], [BOTTLE, Vector3(-0.2, 1.0, -6.2), 0.0, 0.5],
			[BOTTLE, Vector3(0.25, 1.0, -6.0), 0.0, 0.4], [CANDLE_THIN, Vector3(0.1, 1.0, -6.5), 0.0, 0.5],
			[BUCKET, Vector3(1.4, 0, -6.6), 0.0, 4.0], [BOX, Vector3(-0.8, 0, -3.0), 25.0, 0.6],
			[SACK, Vector3(4.8, 0, -2.4), 0.0, 3.0], [STOOL, Vector3(-1.6, 0, -4.6), 0.0],
		],
		LAMPS: [[Vector3(0.1, 2.2, -6.5), 0.8]],
	},
	# 炊事の棟: 石の床の大部屋。真ん中に長い机と椀、腰掛け。奥に炉、右に酒樽と樽、左に皿の棚。
	&"mess_hall": {
		FLOOR: FLOOR_STONE, BACK: [WALL_SHELVES, WALL, WINDOW], LEFT: [WALL, WALL], RIGHT: [WALL, DOORWAY],
		WALL_TINT: Color("d8ccbc"),
		PROPS: [
			[TABLE_LONG, Vector3(-0.6, 0, -4.2), 90.0], [PLATE_FOOD, Vector3(-1.6, 1.0, -4.2), 0.0, 0.5],
			[PLATE_FOOD, Vector3(0.4, 1.0, -4.0), 40.0, 0.5], [PLATES, Vector3(-0.6, 1.0, -4.5), 0.0, 0.5],
			[PLATE_FOOD, Vector3(-2.6, 1.0, -4.0), 80.0, 0.5],
			[STOOL, Vector3(-2.2, 0, -5.6), 0.0], [STOOL, Vector3(0.6, 0, -5.6), 0.0], [STOOL, Vector3(-1.0, 0, -2.8), 0.0],
			[KEG, Vector3(4.6, 0, -6.6), -90.0, 0.8], [BARREL_SMALL, Vector3(4.9, 0, -4.6), 0.0],
			[LUMBER, Vector3(1.4, 0, -7.0), 0.0, 5.0], [COLUMN, Vector3(0.6, 0, -7.4), 0.0, 0.8], [COLUMN, Vector3(2.2, 0, -7.4), 0.0, 0.8],
			[SACK, Vector3(-4.8, 0, -6.6), 0.0, 3.2], [SACK, Vector3(-4.2, 0, -6.9), 50.0, 3.0],
			[TORCH, Vector3(-5.5, 1.7, -3.0), 90.0],
		],
		FIRES: [[Vector3(1.4, 0.15, -7.2), 1.1]],
		LAMPS: [[Vector3(1.4, 1.2, -6.4), 1.3], [Vector3(-5.0, 2.6, -3.0), 0.6]],
	},
	# 蔵: 石の床。奥と左右に積んだ木箱と樽と長持、壁に剣と盾。奥の窓から光が差す。
	&"storehouse": {
		FLOOR: FLOOR_STONE, BACK: [WALL, WINDOW, WALL], LEFT: [WALL, WALL], RIGHT: [WALL_SHELVES, WALL],
		WALL_TINT: Color("d4d0c8"),
		PROPS: [
			[BOXES, Vector3(-4.0, 0, -6.0), 15.0, 0.9], [CRATES, Vector3(4.2, 0, -6.4), -10.0],
			[BARREL_BIG, Vector3(-4.6, 0, -2.8), 0.0, 0.8], [BARREL_SMALL, Vector3(-3.4, 0, -3.2), 0.0],
			[CHEST, Vector3(0.6, 0, -6.6), 0.0], [TABLE_SMALL, Vector3(2.2, 0, -4.4), 20.0],
			[SWORD_SHIELD, Vector3(-1.6, 2.4, -7.45), 0.0, 0.8], [SWORD_SHIELD, Vector3(-5.45, 2.4, -4.2), 90.0, 0.8],
			[TRUNK, Vector3(4.4, 0, -2.8), -80.0], [SACK, Vector3(1.4, 0, -2.4), 20.0, 3.0],
		],
		LAMPS: [],
	},
	# 砦の中: 石の床の部屋。積んだ連邦の木箱、真ん中に机と椀、腰掛け、松明、奥に窓。
	&"fort_room": {
		FLOOR: FLOOR_STONE, BACK: [WALL, WINDOW, WALL], LEFT: [WALL, DOORWAY], RIGHT: [WALL, WALL],
		WALL_TINT: Color("c8c4bc"),
		PROPS: [
			[CRATES, Vector3(-4.0, 0, -6.4), 10.0], [CRATES, Vector3(4.4, 0, -6.6), -20.0, 0.8],
			[BOX, Vector3(4.6, 0, -4.0), 15.0, 0.9], [BOX, Vector3(-4.6, 0, -3.0), -10.0, 0.8],
			[TABLE, Vector3(0, 0, -4.4), 0.0], [PLATE_FOOD, Vector3(-0.4, 1.0, -4.5), 0.0, 0.5],
			[PLATE_FOOD, Vector3(0.5, 1.0, -4.2), 60.0, 0.5], [PLATES, Vector3(0.2, 1.0, -4.9), 0.0, 0.45],
			[STOOL, Vector3(-1.6, 0, -4.4), 0.0], [STOOL, Vector3(1.6, 0, -4.4), 0.0], [STOOL, Vector3(0, 0, -6.0), 0.0],
			[TORCH, Vector3(-3.0, 2.2, -7.45), 0.0], [TORCH, Vector3(3.0, 2.2, -7.45), 0.0],
		],
		LAMPS: [[Vector3(-3.0, 2.8, -6.8), 0.8], [Vector3(3.0, 2.8, -6.8), 0.8], [Vector3(0, 1.6, -4.4), 0.3]],
	},
	# 騎士領の広間: 暗い板の床に長い卓と椅子、上座の椅子。奥の壁に緑の旗、松明と燭台。
	&"knight_hall": {
		FLOOR: FLOOR_WOOD_DARK, BACK: [WALL, WALL, WALL], LEFT: [WINDOW, WALL], RIGHT: [WALL_SHELVES, WALL],
		WALL_TINT: Color("d0ccc0"),
		PROPS: [
			[TABLE_LONG_SET, Vector3(0, 0, -4.6), 90.0], [CHAIR, Vector3(0, 0, -6.4), 0.0],
			[CHAIR, Vector3(-1.2, 0, -3.2), 180.0], [CHAIR, Vector3(1.2, 0, -3.2), 180.0],
			[STOOL, Vector3(-2.6, 0, -4.6), 0.0], [STOOL, Vector3(2.6, 0, -4.6), 0.0],
			[BANNER_GREEN, Vector3(-3.0, 0.1, -7.9), 0.0], [BANNER_GREEN, Vector3(3.0, 0.1, -7.9), 0.0],
			[TORCH, Vector3(-1.2, 2.0, -7.45), 0.0], [TORCH, Vector3(1.2, 2.0, -7.45), 0.0],
			[CANDLES, Vector3(1.4, 1.0, -4.5), 0.0, 0.7], [TRUNK, Vector3(-4.6, 0, -6.6), 0.0, 0.8],
			[SHELF_CANDLES, Vector3(-5.5, 1.8, -2.4), 90.0],
		],
		LAMPS: [[Vector3(-1.2, 2.6, -6.8), 0.8], [Vector3(1.2, 2.6, -6.8), 0.8], [Vector3(1.4, 1.9, -4.5), 0.8]],
	},
	# 修練場の広間: 板の床。真ん中に布を掛けた長い卓（薄焼きの皿と瓶）、奥の上座に椅子と空の椀、その後ろの壁に緑の三つ旗。
	# 左の奥に炉と薪、右の奥に木剣の掛け台と樽、棚の壁。
	&"court_hall": {
		FLOOR: FLOOR_WOOD, BACK: [WINDOW, WALL, WALL_SHELVES], LEFT: [WALL, WALL], RIGHT: [WALL, DOORWAY],
		WALL_TINT: Color("e0d8c8"),
		PROPS: [
			[TABLE_CLOTH, Vector3(0, 0, -4.4), 90.0], [CHAIR, Vector3(0, 0, -6.0), 0.0], [PLATE, Vector3(0, 1.0, -5.0), 0.0, 0.5],
			[PLATE_FOOD, Vector3(-1.4, 1.0, -4.2), 0.0, 0.5], [PLATE_FOOD, Vector3(1.2, 1.0, -4.0), 50.0, 0.5],
			[PLATES, Vector3(0.2, 1.0, -3.9), 0.0, 0.45], [BOTTLE, Vector3(-0.5, 1.0, -4.6), 0.0, 0.5], [CANDLE, Vector3(0.7, 1.0, -4.7), 0.0, 0.45],
			[STOOL, Vector3(-1.4, 0, -2.8), 0.0], [STOOL, Vector3(1.4, 0, -2.8), 0.0],
			[STOOL, Vector3(-2.6, 0, -4.4), 0.0], [STOOL, Vector3(2.6, 0, -4.4), 0.0],
			[BANNER_TRIPLE_GREEN, Vector3(0, 0.1, -7.9), 0.0, 0.8],
			[LUMBER, Vector3(-3.4, 0, -7.0), 0.0, 5.0], [COLUMN, Vector3(-4.2, 0, -7.0), 0.0, 0.8], [COLUMN, Vector3(-2.6, 0, -7.0), 0.0, 0.8],
			[WEAPON_RACK, Vector3(3.2, 0, -7.2), 0.0, 3.6], [KEG, Vector3(4.6, 0, -6.0), -90.0, 0.7], [BARREL_SMALL, Vector3(4.9, 0, -3.8), 0.0],
			[SACK, Vector3(-4.8, 0, -4.4), 20.0, 3.0], [TORCH, Vector3(-5.5, 1.7, -3.0), 90.0],
		],
		FIRES: [[Vector3(-3.4, 0.15, -6.8), 1.0]],
		LAMPS: [[Vector3(-3.4, 1.2, -6.0), 1.2], [Vector3(0.7, 1.8, -4.7), 0.6], [Vector3(-5.0, 2.6, -3.0), 0.5]],
	},
	# 礼拝堂の中: 石の床。奥の祭壇（布を掛けた卓に燭台）と、両脇の細い緑の旗、飾りの柱。左右の弓形の窓から光が差す。手前に腰掛けの列。
	&"chapel_room": {
		FLOOR: FLOOR_STONE, BACK: [WALL, WINDOW_ARCHED, WALL], LEFT: [WINDOW_ARCHED, WALL], RIGHT: [WINDOW_ARCHED, DOORWAY],
		WALL_TINT: Color("e8e4dc"),
		PROPS: [
			[TABLE_CLOTH, Vector3(0, 0, -6.4), 90.0], [CANDLES, Vector3(-1.0, 1.0, -6.4), 0.0, 0.7], [CANDLES, Vector3(1.0, 1.0, -6.4), 0.0, 0.7],
			[CANDLE_THIN, Vector3(0, 1.0, -6.6), 0.0, 0.6],
			[BANNER_THIN_GREEN, Vector3(-2.6, 0.1, -7.9), 0.0], [BANNER_THIN_GREEN, Vector3(2.6, 0.1, -7.9), 0.0],
			[PILLAR, Vector3(-4.6, 0, -6.8), 0.0, 0.8], [PILLAR, Vector3(4.6, 0, -6.8), 0.0, 0.8],
			[STOOL, Vector3(-2.0, 0, -3.8), 0.0], [STOOL, Vector3(-0.7, 0, -3.8), 0.0], [STOOL, Vector3(0.7, 0, -3.8), 0.0], [STOOL, Vector3(2.0, 0, -3.8), 0.0],
			[STOOL, Vector3(-2.0, 0, -2.4), 0.0], [STOOL, Vector3(2.0, 0, -2.4), 0.0],
			[BUCKET, Vector3(-4.8, 0, -3.0), 0.0, 4.0], [SHELF_CANDLES, Vector3(5.5, 1.8, -2.4), -90.0],
		],
		LAMPS: [[Vector3(0, 1.8, -6.2), 0.8]],
	},
	# 書斎: 暗い板の床。奥と左は書き物の棚の壁、奥の窓。真ん中に机（溶けた蝋燭と瓶）と椅子、左に立てた棚と旗。右に長持と、出立の荷（行李と袋）。
	&"study": {
		FLOOR: FLOOR_WOOD_DARK, BACK: [WALL_SHELVES, WINDOW, WALL_SHELVES], LEFT: [WALL_SHELVES, WALL], RIGHT: [WALL, DOORWAY],
		WALL_TINT: Color("e0d8cc"),
		PROPS: [
			[TABLE, Vector3(0, 0, -4.8), 0.0], [CHAIR, Vector3(0, 0, -6.2), 0.0], [CHAIR, Vector3(-1.6, 0, -3.8), 140.0],
			[CANDLE_MELTED, Vector3(0.5, 1.0, -4.5), 0.0, 0.6], [BOTTLE, Vector3(-0.4, 1.0, -4.9), 0.0, 0.45], [CANDLE_THIN, Vector3(-0.6, 1.0, -4.4), 0.0, 0.4],
			[SHELVES, Vector3(-3.4, 0, -7.2), 0.0, 0.9], [CHEST, Vector3(3.4, 0, -6.8), -10.0, 0.9],
			[TRUNK_SMALL, Vector3(2.8, 0, -4.4), -80.0], [TRUNK_SMALL, Vector3(2.6, 0.73, -4.4), -60.0, 0.7], [SACK, Vector3(3.6, 0, -3.4), 30.0, 3.0],
			[BANNER_GREEN, Vector3(-5.9, 0.1, -4.0), 90.0, 0.8], [STOOL, Vector3(-4.4, 0, -2.8), 0.0],
		],
		LAMPS: [[Vector3(0.5, 1.9, -4.5), 1.0], [Vector3(-3.0, 3.0, -6.0), 0.4]],
	},
}

## 光。
const LIGHTS := {
	# 夕方: 窓から低い西日が差す。灯りはまだ弱い。
	&"dusk": {
		AMBIENT: Color("b8a898"), AMBIENT_ENERGY: 0.5, BACKGROUND: Color("2a201c"),
		LAMP: Color("ffb070"), LAMP_ENERGY: 0.6, WINDOW_LIGHT: Color("ffb878"), WINDOW_ENERGY: 2.2, FLAMES: true,
	},
	# 夜: 窓の外は藍。蝋燭と松明と炉の、橙の灯りだけ。
	&"night": {
		AMBIENT: Color("5a5c88"), AMBIENT_ENERGY: 0.3, BACKGROUND: Color("0c0c18"),
		LAMP: Color("ff9c50"), LAMP_ENERGY: 2.0, WINDOW_LIGHT: Color("8098d8"), WINDOW_ENERGY: 0.5, FLAMES: true,
	},
	# 昼: 窓と布を通した、やわらかな白い光。灯りは点けない。
	&"day": {
		AMBIENT: Color("d8d4c8"), AMBIENT_ENERGY: 0.6, BACKGROUND: Color("3a3630"),
		LAMP: Color("fff0d8"), LAMP_ENERGY: 0.0, WINDOW_LIGHT: Color("fff4dc"), WINDOW_ENERGY: 2.4, FLAMES: false,
	},
}

## 部屋の名前（会話の look に書く）-> [部屋の形, 光]。
const ROOMS := {
	&"office": [&"office", &"dusk"],  ## 教官室（夕方。窓の西日）
	&"office_night": [&"office", &"night"],  ## 詰所・教官室の夜（灯りの下で報告を書く）
	&"command_tent": [&"command_tent", &"dusk"],  ## 少佐の天幕の中（机に報告、旗、灯り）
	&"aid_tent": [&"aid_tent", &"day"],  ## 手当ての天幕の中（寝台が 2 つ。昼）
	&"mess_hall": [&"mess_hall", &"dusk"],  ## 炊事の棟の中（長い机と椀、炉。夕方）
	&"storehouse": [&"storehouse", &"day"],  ## 蔵の中（木箱と樽と長持。窓から朝の光）
	&"fort_room": [&"fort_room", &"dusk"],  ## 砦の中（石の部屋。積んだ木箱、机と椀、松明。夕べ）
	&"knight_hall_night": [&"knight_hall", &"night"],  ## 騎士領の広間の夜（長い卓と上座、緑の旗、松明と燭台）
	&"court_hall": [&"court_hall", &"dusk"],  ## 修練場の広間（布を掛けた長い卓と、上座の空の椀。炉。夕べ）
	&"court_hall_night": [&"court_hall", &"night"],  ## 修練場の広間の夜（炉と松明の灯り）
	&"chapel_room": [&"chapel_room", &"day"],  ## 礼拝堂の中（祭壇の燭台、細い緑の旗、腰掛けの列。弓形の窓から昼の光）
	&"study": [&"study", &"day"],  ## 書斎（書き物の棚、書き物机、出立の荷。窓から昼の光）
	&"study_night": [&"study", &"night"],  ## 書斎の夜（机の蝋燭の灯りの下で、掟の書を読む）
}


## 名前 look_name が部屋か。
static func has(look_name: StringName) -> bool:
	return ROOMS.has(look_name)


## 部屋 look_name の形（LAYOUTS の 1 つ）と光（LIGHTS の 1 つ）。
static func layout_of(look_name: StringName) -> Dictionary:
	return LAYOUTS[ROOMS[look_name][0]]


static func light_of(look_name: StringName) -> Dictionary:
	return LIGHTS[ROOMS[look_name][1]]
