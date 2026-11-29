extends "res://game/stage_look/look_parts.gd"
## 読み物の背景の見た目の定義（話の会話の place に、look で当てる見た目。docs/story.md の「使える背景」）。項目はマップの見た目と同じ。

const LOOKS := {
	# 駐屯地の夜: 雪の残る峠の駐屯地の、月の夜。灰青の地面に残雪、障害物は積んだ木箱、森は暗い針葉樹。
	# 盤の外は、兵舎と天幕と家、木の柵、武器の架、樽、雪の峰。焚き火は、盤の真ん中のあたりに 1 つだけ（few）。低い月の青白い光と、藍の霞。焚き火の光がにじむ（画面の効果）。
	# 結晶の岩山（月夜）とは、結晶でなく兵舎と天幕と焚き火、雪で見分ける。
	GARRISON_NIGHT: {
		NORMAL: Color("34485a"), FOREST: Color("1c3c2c"), OBSTACLE: Color("4a3c3c"), FONT: Color("46bcd6"),
		HAZE: Color("26345a"), SKY: Color("0a1028"), SUN: Color("c4d2ff"), AMBIENT: Color("7486b4"),
		SUN_PITCH: -38.0, SUN_YAW: -125.0, SUN_ENERGY: 0.8, AMBIENT_ENERGY: 0.55,
		PAVING: 0.0, DRY: 0.0, SNOW: 0.35,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("7c86a8"),
		OBSTACLE_PROPS: {
			"style": SINGLE, "props": [BARRACKS, TENT_ON_CELL, HOME_B_ON_CELL, TENT_ON_CELL, BARREL_ON_CELL, BARRACKS, OPEN_CRATE_ON_CELL, WOOD_FENCE_ON_CELL],
			"scale": 0.5, "tint": Color("a0a4b8"), "few": ONE_CAMPFIRE,
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_A, TREES_B], "scale": 0.62, "tint": Color("4c6c78")},
		SCENERY: {
			BIG: [BARRACKS, MOUNTAIN_B, BARRACKS, MOUNTAIN_C],
			SMALL: [TENT, WOOD_FENCE, TENT, WEAPON_RACK, BARREL, HOME_B, TENT, TREES_A, CRATE, WOOD_FENCE],
			SCATTER: [BARREL, LUMBER, ROCK_C, CRATE],
			TINT: Color("8090b8"), SMALL_SPREAD: 0.1, SMALL_SHARE: 0.7,
		},
	},
	# 炊事場: 峠の駐屯地の朝の炊事場。踏み固めた土の地面に、障害物は積んだ木箱、森は針葉樹。
	# 盤の外は、酒保（炊事の棟）と井戸、兵舎、樽・袋・開いた木箱・薪の山・水桶、焚き火。朝の低い金色の光と、湯気のような白い霞。
	MESS_YARD: {
		NORMAL: Color("7a6a4e"), FOREST: Color("2f5a40"), OBSTACLE: Color("3a2c28"), FONT: Color("3fa9bd"),
		HAZE: Color("e4dccc"), SKY: Color("6c9ccc"), SUN: Color("ffe2b0"), AMBIENT: Color("c4bcb0"),
		SUN_PITCH: -26.0, SUN_YAW: -110.0, SUN_ENERGY: 1.15, AMBIENT_ENERGY: 0.55,
		PAVING: 0.0, DRY: 0.3, MIST: 0.2,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("c8c0b0"),
		OBSTACLE_PROPS: {"style": SINGLE, "props": [TAVERN, WELL_ON_CELL, BARREL_ON_CELL, OPEN_CRATE_ON_CELL, BARREL_ON_CELL, TAVERN, OPEN_CRATE_ON_CELL, CAMPFIRE_ON_CELL], "scale": 0.5, "tint": Color("e0d4c0")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color("a0b8a8")},
		SCENERY: {
			BIG: [TAVERN, BARRACKS, MOUNTAIN_B, TAVERN],
			SMALL: [WELL, BARREL, OPEN_CRATE, LUMBER, CAMPFIRE, SACK, BUCKET, BARREL, TENT, TREES_A, OPEN_CRATE],
			SCATTER: [BARREL, SACK, BUCKET, LUMBER],
			TINT: Color("ece2d0"), SMALL_SPREAD: 0.12, SMALL_SHARE: 0.7,
		},
	},
	# 野営の焚き火: 行軍の途中の、夜の野営地。暗い草地に、障害物は荷を積んだ木箱、森は暗い木立。
	# 盤の上は、天幕と荷（薪・木箱・袋・樽）と柵。焚き火は、盤の真ん中のあたりに 2 つだけ（few）。盤の外は、天幕の並び、薪の山、樽、遠くの暗い山。月の無い夜（日の光は弱い橙）、焚き火の光がにじむ。
	CAMP_NIGHT: {
		NORMAL: Color("3c5440"), FOREST: Color("10301c"), OBSTACLE: Color("4a2c28"), FONT: Color("46bcd6"),
		HAZE: Color("1c1e30"), SKY: Color("070814"), SUN: Color("ffc898"), AMBIENT: Color("6c6c94"),
		SUN_PITCH: -30.0, SUN_YAW: 40.0, SUN_ENERGY: 0.55, AMBIENT_ENERGY: 0.5,
		PAVING: 0.0, DRY: 0.2,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("807c90"),
		OBSTACLE_PROPS: {
			"style": SINGLE, "props": [TENT_ON_CELL, TENT_ON_CELL, LUMBER_ON_CELL, OPEN_CRATE_ON_CELL, TENT_ON_CELL, SACK_ON_CELL, WOOD_FENCE_ON_CELL, BARREL_ON_CELL],
			"scale": 0.5, "tint": Color("b0a49c"), "few": FEW_CAMPFIRES,
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color("4c6450")},
		SCENERY: {
			BIG: [MOUNTAIN_A, MOUNTAIN_B, TREES_B_LARGE],
			SMALL: [TENT, WOOD_FENCE, TENT, LUMBER, TENT, BARREL, OPEN_CRATE, TREES_A, TENT, WEAPON_RACK],
			SCATTER: [LUMBER, BARREL, SACK, WOOD_FENCE],
			TINT: Color("6c7090"), SMALL_SPREAD: 0.12, SMALL_SHARE: 0.75,
		},
	},
	# 坑の町: 結晶を掘る坑の町の、夕方。煤けた土の地面に、障害物は町の家々（マスごとに 1 軒）、森は木立。
	# 盤の外は、坑口・足場・鍛冶場・市場・家、石の山・手押し車・木箱、遠くの岩山。夕日の低い橙の光と、煤けた茶色の霞。
	PIT_TOWN: {
		NORMAL: Color("6a5c4c"), FOREST: Color("2c5a2c"), OBSTACLE: Color("3a2828"), FONT: Color("3fa9bd"),
		HAZE: Color("c8a88c"), SKY: Color("5c6c94"), SUN: Color("ffbc84"), AMBIENT: Color("b4a49c"),
		SUN_PITCH: -24.0, SUN_YAW: -70.0, SUN_ENERGY: 1.2, AMBIENT_ENERGY: 0.5,
		PAVING: 0.35, DRY: 0.6, CRACKS: 0.3,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("c0b4a4"),
		OBSTACLE_PROPS: {"style": SINGLE, "props": [HOME_A_ON_CELL, HOME_B, SMITHY_ON_CELL, HOME_A_ON_CELL], "scale": 0.6, "tint": Color("d8ccc0")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color("a8b088")},
		SCENERY: {
			BIG: [MINE, MOUNTAIN_C, SCAFFOLDING, MOUNTAIN_A, MINE],
			SMALL: [SMITHY, HOME_A, STONE_PILE, MARKET, WHEELBARROW, HOME_B, CRATE, BARREL, HOME_A, TREES_A_CUT],
			SCATTER: [STONE_PILE, WHEELBARROW, BARREL, ROCK_C],
			TINT: Color("d8c4b4"), SMALL_SPREAD: 0.14, SMALL_SHARE: 0.7,
		},
	},
	# 街道: 丘の間を行く、縫い代の街道。乾いた草地に石の混じる道（地面の石畳を薄く）、障害物は道端の岩、森は木立。
	# 盤の外は、木の茂る丘と低い丘、畑の家、木の柵と石の柵、手押し車と袋、まばらな木。高い日の白い光と、淡い黄緑の霞。
	HIGHWAY: {
		NORMAL: Color("6c8050"), FOREST: Color("3c6434"), OBSTACLE: Color("54504c"), FONT: Color("3fa9bd"),
		HAZE: Color("ccd8c0"), SKY: Color("5c94d0"), SUN: Color("fff4dc"), AMBIENT: Color("b8c4c0"),
		SUN_PITCH: -52.0, SUN_YAW: -20.0, SUN_ENERGY: 1.2, AMBIENT_ENERGY: 0.5,
		PAVING: 0.3, DRY: 0.55,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("c8c8b4"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE,
			"low": Color("4a4a44"), "cliff": Color("787468"), "top": Color("8c9070"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color.WHITE},
		SCENERY: {
			BIG: [WOODED_HILLS, MOUNTAIN_A, WOODED_HILLS],
			SMALL: [HILLS, TREES_A, HOME_A, WOOD_FENCE, STONE_FENCE, TREE_SINGLE_B, HILLS, WHEELBARROW, HOME_B, TREES_B],
			SCATTER: [SACK, ROCK_C, STONE_FENCE, ROCK_A],
			TINT: Color("e8ecd8"), SMALL_SPREAD: 0.06, SMALL_SHARE: 0.55,
		},
	},
	# 騎士領の城: リュエル騎士領の城の中庭（広間の前）。明るい石畳に、障害物は城壁（石の壁と柱）、森は庭の大きな木。
	# 盤の外は、城と塔、城壁、緑の旗、礼拝堂、騎士領の森と木の茂る山。晴れた午後の白い光と、淡い若緑の霞。
	# 修練場（灰緑の石畳と白い壁、藤色の霞。まわりは森と墓標）とは、城と塔と旗、明るい石畳、霞の色で見分ける。
	CASTLE_COURT: {
		NORMAL: Color("a09c8c"), FOREST: Color("3c6a3a"), OBSTACLE: Color("54525c"), FONT: Color("3fa9bd"),
		HAZE: Color("d4e0c4"), SKY: Color("5888cc"), SUN: Color("fff4e4"), AMBIENT: Color("c0c4cc"),
		SUN_PITCH: -46.0, SUN_YAW: -60.0, SUN_ENERGY: 1.15, AMBIENT_ENERGY: 0.55,
		PAVING: 1.0, DRY: 0.0,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("dcdcd4"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL, STONE_WALL_HALF], "height": 1.0, "tint": Color("ece8dc"), "lone_wall": true},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B_LARGE, TREES_A_LARGE], "scale": 0.5, "tint": Color("a4c4a0")},
		SCENERY: {
			BIG: [CASTLE, TOWER, WOODED_MOUNTAIN, CASTLE, TOWER],
			SMALL: [CASTLE_WALL, FLAG_GREEN, TOWER, CHURCH, TREES_B_LARGE, CASTLE_WALL, FLAG_GREEN, COLUMN, TREES_A_LARGE, CASTLE_WALL],
			SCATTER: [FLAG_GREEN, BARREL, COLUMN, OPEN_CRATE],
			TINT: Color("e4e4dc"), SMALL_SPREAD: 0.12, SMALL_SHARE: 0.7,
		},
	},
	# 礼拝堂: 騎士領の礼拝堂と墓所。苔の付いた石畳に、障害物は低い石の壁（墓所の囲い）、森は枝を広げた木。
	# 盤の外は、礼拝堂、墓標の群れ、石の柱、騎士領の森。夕暮れの低い茜の光と、紫がかった霞。
	CHAPEL: {
		NORMAL: Color("647060"), FOREST: Color("1c4a2a"), OBSTACLE: Color("3a2c44"), FONT: Color("3fa9bd"),
		HAZE: Color("a898b8"), SKY: Color("3c4c88"), SUN: Color("ffb48c"), AMBIENT: Color("a4a0c0"),
		SUN_PITCH: -20.0, SUN_YAW: 100.0, SUN_ENERGY: 1.0, AMBIENT_ENERGY: 0.55,
		PAVING: 0.6, DRY: 0.15, MIST: 0.2,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("bcbcc8"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL_HALF, STONE_WALL_BROKEN], "height": 0.7, "tint": Color("c8c4cc"), "lone_wall": true},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B_LARGE, TREES_A_LARGE], "scale": 0.5, "tint": Color("8ca490")},
		SCENERY: {
			BIG: [CHURCH, WOODED_MOUNTAIN, CHURCH, TREES_B_LARGE],
			SMALL: [GRAVES, TREES_B_LARGE, GRAVES, COLUMN, TREES_A_LARGE, GRAVES, STONE_WALL_HALF, TREE_SINGLE_B],
			SCATTER: [GRAVES, ROCK_C, BARRIER],
			TINT: Color("b4b0c4"), SMALL_SPREAD: 0.1, SMALL_SHARE: 0.7,
		},
	},
	# 騎士領の夜の庭: リュエル騎士領の城の、修練場の夜。月に青白く照る石畳に、障害物は白い石の壁と柱、森は庭の大きな木。
	# 盤の外は、黒く沈んだ城と塔、城壁、緑の旗、石の柱、騎士領の森と木の茂る山。高い月の青白い光と、深い藍緑の霞。
	# 盤の向こうの地面を、縫い代の糸がかすかに光って横切る（話の「裏の縫い代で、糸がかすかに光っていた」）。
	# 修練場（昼）と同じ石の庭の、夜の姿。結晶の岩山（月夜）とは、結晶でなく石畳と白い壁、城と塔で見分ける。
	COURT_NIGHT: {
		NORMAL: Color("4a5866"), FOREST: Color("1c4a30"), OBSTACLE: Color("4a2c44"), FONT: Color("46bcd6"),
		HAZE: Color("1e3444"), SKY: Color("08101e"), SUN: Color("c8d8ff"), AMBIENT: Color("7c8cb4"),
		SUN_PITCH: -58.0, SUN_YAW: -100.0, SUN_ENERGY: 0.85, AMBIENT_ENERGY: 0.6,
		PAVING: 0.85, DRY: 0.0, SEAM_GLOW: 0.25,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("8890ac"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL, STONE_WALL_HALF], "height": 1.0, "tint": Color("b4bcd4"), "lone_wall": true},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B_LARGE, TREES_A_LARGE], "scale": 0.5, "tint": Color("5c7c74")},
		SCENERY: {
			BIG: [CASTLE, TOWER, WOODED_MOUNTAIN, CASTLE, MOUNTAIN_B],
			SMALL: [CASTLE_WALL, TREES_B_LARGE, FLAG_GREEN, COLUMN, TOWER, TREES_A_LARGE, CASTLE_WALL, PILLAR, WEAPON_RACK, TREES_B_MEDIUM],
			SCATTER: [COLUMN, BARRIER, ROCK_C, FLAG_GREEN],
			TINT: Color("7484a8"), SMALL_SPREAD: 0.1, SMALL_SHARE: 0.7,
		},
	},
	# 厩の庭: 騎士領の厩の前。踏まれた草と土の地面に、障害物は積んだ干し草（木箱の山）、森は木立。
	# 盤の外は、厩（兵舎の棟）と納屋（家）、木の柵、干し草の袋、水桶、樽、手押し車、まばらな木と、木の茂る丘。晴れた朝のやわらかな光と、淡い若草色の霞。
	STABLE_YARD: {
		NORMAL: Color("788454"), FOREST: Color("2c5a30"), OBSTACLE: Color("4e3424"), FONT: Color("3fa9bd"),
		HAZE: Color("c8dcc0"), SKY: Color("5a8ccc"), SUN: Color("fff0d4"), AMBIENT: Color("b8c4b8"),
		SUN_PITCH: -36.0, SUN_YAW: -140.0, SUN_ENERGY: 1.15, AMBIENT_ENERGY: 0.55,
		PAVING: 0.0, DRY: 0.65,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("c8c4b0"),
		OBSTACLE_PROPS: {"style": SINGLE, "props": [BARRACKS, BARREL_ON_CELL, SACK_ON_CELL, BARRACKS], "scale": 0.5, "tint": Color("ece0c8")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color("b0c8a0")},
		SCENERY: {
			BIG: [WOODED_HILLS, BARRACKS, WOODED_MOUNTAIN],
			SMALL: [HOME_B, WOOD_FENCE, SACK, BUCKET, WOOD_FENCE, BARREL, WHEELBARROW, HOME_A, TREES_A, WOOD_FENCE, LUMBER],
			SCATTER: [SACK, BUCKET, WOOD_FENCE, BARREL],
			TINT: Color("e4e8d4"), SMALL_SPREAD: 0.08, SMALL_SHARE: 0.65,
		},
	},
}
