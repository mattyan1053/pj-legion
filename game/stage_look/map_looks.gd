extends "res://game/stage_look/look_parts.gd"
## マップの見た目の定義（対戦モードのマップと、話の戦いの盤。名前の定数は look_parts.gd）。項目は game/stage_look.gd の頭と look_parts.gd。

const LOOKS := {
	# 中央平原: いつもの草原。明るい若草色、昼の白い光。森と、灰色の岩山（固まった障害物は 1 つの岩山に）。
	GRASSLAND: {
		NORMAL: Color("5a9549"), FOREST: Color("386a38"), OBSTACLE: Color("767b84"), FONT: Color("3fa9bd"),
		HAZE: Color("b4cbdc"), SKY: Color("4f86c9"), SUN: Color("fff3dc"), AMBIENT: Color("a9bbd8"),
		SUN_PITCH: -48.0, SUN_YAW: -35.0, SUN_ENERGY: 1.15, AMBIENT_ENERGY: 0.5,
		PAVING: 0.0, DRY: 0.45,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("b9bcc0"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE,
			"low": Color("464a52"), "cliff": Color("6c717b"), "top": Color("878d80"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color.WHITE},
		SCENERY: {BIG: [MOUNTAIN_A], SMALL: [TREES_A, TREES_B], SCATTER: [], TINT: Color.WHITE},
	},
	# 迷宮回廊: 遺跡。石畳の乾いた地面に、石の壁と柱が続く。盤の外は崩れた石組みと柱、枯れた木、砂色の岩山。
	# 夕方寄りの低い金色の光と、砂ぼこりの霞。
	STONE_WALLS: {
		NORMAL: Color("9a8f74"), FOREST: Color("5d7c38"), OBSTACLE: Color("5a5246"), FONT: Color("3fa9bd"),
		HAZE: Color("d9c9a6"), SKY: Color("7f9bb4"), SUN: Color("ffdcaa"), AMBIENT: Color("c8b8a0"),
		SUN_PITCH: -42.0, SUN_YAW: -62.0, SUN_ENERGY: 1.25, AMBIENT_ENERGY: 0.5,
		PAVING: 1.0, DRY: 0.8,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("d8c8a4"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL, STONE_WALL_BROKEN], "height": 1.0, "tint": Color("efe2c8")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color("c8c890")},
		SCENERY: {
			BIG: [MOUNTAIN_C, {"scene": DUNGEON + "wall_broken.glb", "height": 4.0, "size": 0.45}, RUBBLE_LARGE],
			SMALL: [PILLAR, COLUMN, STONE_WALL_HALF],
			SCATTER: [RUBBLE, ROCK_A, BARRIER],
			TINT: Color("e8d8b8"),
		},
	},
	# 双子結晶: 結晶の森。夜明けの薄紫の霞と、低い桃色の光。苔むした暗い青緑の地面に、青い結晶の生えた暗い紫の岩山、
	# 暗い針葉樹の森。盤の外にも結晶が光る。
	CRYSTAL_FOREST: {
		NORMAL: Color("3c6f68"), FOREST: Color("1d4440"), OBSTACLE: Color("4a4468"), FONT: Color("46bcd6"),
		HAZE: Color("b4a3cf"), SKY: Color("3a3f86"), SUN: Color("ffc8b8"), AMBIENT: Color("8f9ad0"),
		SUN_PITCH: -30.0, SUN_YAW: 40.0, SUN_ENERGY: 1.1, AMBIENT_ENERGY: 0.55,
		PAVING: 0.0, DRY: 0.0,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("8c8aa8"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE, "crystals": CRAG_CRYSTAL,
			"low": Color("1f1d2e"), "cliff": Color("3f3b5a"), "top": Color("5b5a7c"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B, TREES_A], "scale": 0.64, "tint": Color("6a9aa8")},
		SCENERY: {
			BIG: [MOUNTAIN_B, {"crystal": Color("9465f0"), "height": 1.0, "size": 0.6}],
			SMALL: [TREES_B, TREES_B_MEDIUM, CRYSTAL_VIOLET, CRYSTAL_CYAN],
			SCATTER: [ROCK_C, CRYSTAL_CYAN],
			TINT: Color("8a98c0"),
		},
	},
	# 結晶の採掘場: 露天掘り。掘り返した赤茶の土が段々に下がり、障害物は切り出した岩の山に、掘り残した青い結晶がのぞく。
	# 盤の外は、坑口、足場、木箱と樽の山、石の山、手押し車、切り株。高い日の白い光と、土ぼこりの霞。
	QUARRY: {
		NORMAL: Color("806850"), FOREST: Color("56663a"), OBSTACLE: Color("3f322d"), FONT: Color("3fa9bd"),
		HAZE: Color("d9c2ad"), SKY: Color("6a94bc"), SUN: Color("fff4e2"), AMBIENT: Color("c2b3a8"),
		SUN_PITCH: -62.0, SUN_YAW: 18.0, SUN_ENERGY: 1.25, AMBIENT_ENERGY: 0.5,
		PAVING: 0.0, DRY: 0.3, STRATA: 1.0,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("c9b8a4"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE, "crystals": CRAG_CRYSTAL,
			"low": Color("3b2a24"), "cliff": Color("8a5f44"), "top": Color("ab8a6a"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.6, "tint": Color("b9b46e")},
		SCENERY: {
			BIG: [MOUNTAIN_C, MOUNTAIN_A, MOUNTAIN_C, MINE, SCAFFOLDING],
			SMALL: [CRATE, STONE_PILE, LONG_CRATE, WHEELBARROW, TREES_A_CUT, STONE_PILE],
			SCATTER: [ROCK_C, STONE_PILE, {"crystal": CRAG_CRYSTAL, "height": 1.0, "size": 0.8}],
			TINT: Color("d8c0a8"), SMALL_SHARE: 0.5,
		},
	},
	# 縫い目の谷: 糸を抜かれて、いちばん傷んだ所。灰色のひび割れた地面（菫の光で青く沈まないよう、少し暖かい灰。移動範囲の青が読めるように）に、結晶の抜けた暗い岩の帯。森は枯れかけた木立。
	# 盤の外は、両側から迫る暗い山並みと、割れ残った結晶。宵の暗い菫の霞と冷たい光。プレイヤー2 の本陣の向こうの地面を、光る裂け目（縫い目）が横切る。
	SEAM: {
		NORMAL: Color("736b62"), FOREST: Color("3e4a44"), OBSTACLE: Color("2c2a33"), FONT: Color("46bcd6"),
		HAZE: Color("5a4c84"), SKY: Color("151433"), SUN: Color("d6dcff"), AMBIENT: Color("9c94c8"),
		SUN_PITCH: -52.0, SUN_YAW: -150.0, SUN_ENERGY: 1.0, AMBIENT_ENERGY: 0.6,
		PAVING: 0.0, DRY: 0.0, CRACKS: 1.0, SEAM_GLOW: 1.0,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("9a98b0"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE,
			"low": Color("17161d"), "cliff": Color("3a3944"), "top": Color("6f7180"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.6, "tint": Color("8a9484")},
		SCENERY: {
			BIG: [MOUNTAIN_B, MOUNTAIN_A, MOUNTAIN_B, {"crystal": Color("9465f0"), "height": 1.0, "size": 0.5}],
			SMALL: [TREES_A, ROCK_E, CRYSTAL_VIOLET, ROCK_C],
			SCATTER: [ROCK_C, ROCK_A, CRYSTAL_CYAN],
			TINT: Color("7c7a96"), SMALL_SHARE: 0.25, BIG_SPREAD: 0.3,
		},
	},
	# 古戦場: 両方の国の兵が、同じ土の下に眠る野。枯れ草まじりのくすんだ草地に、苔むした石の壁（崩れたものが多い）。
	# 盤の外は、墓標の群れ、土に刺さった折れた剣と盾、崩れた家と石組み、葉の落ちかけた木。曇り空の平たい光と、近くから掛かる灰緑の霞。
	BARROW: {
		NORMAL: Color("6e7a5a"), FOREST: Color("3a5e34"), OBSTACLE: Color("5a5552"), FONT: Color("3fa9bd"),
		HAZE: Color("a9b4ad"), SKY: Color("77838c"), SUN: Color("e6ebee"), AMBIENT: Color("b4beb8"),
		SUN_PITCH: -58.0, SUN_YAW: 70.0, SUN_ENERGY: 0.85, AMBIENT_ENERGY: 0.7,
		PAVING: 0.0, DRY: 1.0, MIST: 1.0,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("a8aca4"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL_BROKEN, STONE_WALL], "height": 0.92, "tint": Color("b4bca6")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B, TREES_A], "scale": 0.62, "tint": Color("9aa27c")},
		SCENERY: {
			BIG: [RUINED_HOUSE, RUBBLE_LARGE, {"scene": DUNGEON + "wall_broken.glb", "height": 4.0, "size": 0.4}, MOUNTAIN_A],
			SMALL: [GRAVES, GRAVES, GRAVES, BROKEN_ARMS, TREES_B, COLUMN],
			SCATTER: [GRAVES, BROKEN_ARMS, GRAVES, RUBBLE, GRAVES],
			TINT: Color("b0b8a8"),
		},
	},
	# 大岩の峠: 雪の残る高い峠。灰緑の高山の草地に残雪、障害物は雪をかぶった灰色の岩山（大岩）、森は暗い針葉樹。
	# 盤の外は、四方を囲む雪の峰と、まばらな針葉樹、岩。澄んだ冷たい朝の低い光（長い影）と、淡い青の霞。
	PASS: {
		NORMAL: Color("64806e"), FOREST: Color("2f5140"), OBSTACLE: Color("4d515e"), FONT: Color("3fa9bd"),
		HAZE: Color("c6d6e8"), SKY: Color("3d74c4"), SUN: Color("fff5e4"), AMBIENT: Color("b2c6e6"),
		SUN_PITCH: -34.0, SUN_YAW: -125.0, SUN_ENERGY: 1.2, AMBIENT_ENERGY: 0.55,
		PAVING: 0.0, DRY: 0.2, SNOW: 1.0,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("c4ccd6"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE,
			"low": Color("3a404a"), "cliff": Color("707886"), "top": Color("e6ecf2"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_A, TREES_B], "scale": 0.62, "tint": Color("86a89c")},
		SCENERY: {
			BIG: [MOUNTAIN_B, MOUNTAIN_A, MOUNTAIN_C],
			SMALL: [TREES_A, {"scene": HEX + "rock_single_E.gltf", "height": 0.19, "size": 0.4}, TREES_A],
			SCATTER: [ROCK_C, ROCK_A],
			TINT: Color("dfe8f4"), SMALL_SHARE: 0.45, BIG_SPREAD: 0.25,
		},
	},
	# 尾根の小道: 両軍が陣を張る、風の通る尾根。暗めの枯れ草色の草地に、灰色の石の壁。森は濃い木立。
	# 盤の外は、天幕、木の柵、武器の架、木箱、まばらな木と岩、遠くの山。夕焼けの低い橙の光（長い影）と、桃色がかった霞。
	RIDGE: {
		NORMAL: Color("6c6f4c"), FOREST: Color("34562e"), OBSTACLE: Color("4b4a52"), FONT: Color("3fa9bd"),
		HAZE: Color("e2b49c"), SKY: Color("54689c"), SUN: Color("ffb878"), AMBIENT: Color("a8a4c4"),
		SUN_PITCH: -22.0, SUN_YAW: 118.0, SUN_ENERGY: 1.45, AMBIENT_ENERGY: 0.55,
		PAVING: 0.0, DRY: 0.7,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("b8b4bc"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL, STONE_WALL_BROKEN], "height": 1.0, "tint": Color("c6c8d2")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color("b8c890")},
		SCENERY: {
			BIG: [MOUNTAIN_A, MOUNTAIN_C],
			SMALL: [TENT, TENT, WOOD_FENCE, WEAPON_RACK, CRATE, TREES_A, TREES_B, TARGET],
			SCATTER: [ROCK_C, CRATE, ROCK_A],
			TINT: Color("d8c8b8"), SMALL_SHARE: 0.5,
		},
	},
	# リュエルの森: 騎士領の、古い深い森。苔むした濃い緑の地面に、森のマスは枝を広げた大きな木立、障害物は苔の付いた岩。
	# 盤の外は、すぐそばから盤を囲む高い森と、木の茂る山。木もれ日の淡い金の光と、緑がかった朝もや。
	DEEP_FOREST: {
		NORMAL: Color("35603c"), FOREST: Color("183c24"), OBSTACLE: Color("62625e"), FONT: Color("3fa9bd"),
		HAZE: Color("a8c8b0"), SKY: Color("5a98bc"), SUN: Color("fff0c4"), AMBIENT: Color("9ab8a4"),
		SUN_PITCH: -44.0, SUN_YAW: 52.0, SUN_ENERGY: 1.15, AMBIENT_ENERGY: 0.45,
		PAVING: 0.0, DRY: 0.0, MIST: 0.7, CLOUD_SHADE: 0.38,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("a8b4a0"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE,
			"low": Color("262c24"), "cliff": Color("505a4c"), "top": Color("5f8250"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B_LARGE, TREES_A_LARGE, TREES_B_MEDIUM], "scale": 0.5, "tint": Color("8fb894")},
		SCENERY: {
			BIG: [WOODED_MOUNTAIN, MOUNTAIN_B],
			SMALL: [TREES_B_LARGE, TREES_B_MEDIUM, TREES_A_LARGE, TREE_SINGLE_B, TREES_B_LARGE],
			SCATTER: [ROCK_C, {"scene": HEX + "tree_single_B.gltf", "height": 1.11, "size": 1.6}],
			TINT: Color("90b498"), SMALL_SPREAD: 0.22, SMALL_SHARE: 0.68,
		},
	},
	# 練兵場: 連邦の演習場。踏み固めた明るい土の地面に、障害物は積んだ木箱（演習の遮蔽物）、森は木立。
	# 盤の外は、兵舎、天幕、木の柵、的、武器の架、木箱。晴れた午前の明るい光と、淡い空色の霞。
	DRILL_YARD: {
		NORMAL: Color("857648"), FOREST: Color("3f6e34"), OBSTACLE: Color("54463a"), FONT: Color("3fa9bd"),
		HAZE: Color("c2d6e4"), SKY: Color("4a88cc"), SUN: Color("fff6e4"), AMBIENT: Color("b4c0d4"),
		SUN_PITCH: -50.0, SUN_YAW: -28.0, SUN_ENERGY: 1.2, AMBIENT_ENERGY: 0.5,
		PAVING: 0.0, DRY: 0.25,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("d0c4a8"),
		OBSTACLE_PROPS: {"style": SINGLE, "props": [CRATE_STACK], "scale": 0.37, "tint": Color("d8c8b0")},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.62, "tint": Color.WHITE},
		SCENERY: {
			BIG: [BARRACKS, MOUNTAIN_A, BARRACKS],
			SMALL: [TENT, WOOD_FENCE, TARGET, WEAPON_RACK, TENT, CRATE, TARGET, WOOD_FENCE, TREES_A, TREES_B],
			SCATTER: [CRATE, TARGET, WEAPON_RACK],
			TINT: Color("e4dccc"), SMALL_SPREAD: 0.14, SMALL_SHARE: 0.75,
		},
	},
	# 結晶の岩山: 月夜。結晶の森（双子結晶）と同じ土地の、夜の姿。暗い藍緑の地面に、青い結晶の光る黒い岩山、暗い針葉樹。
	# 盤の外は、黒い峰と、光る紫と水色の結晶。高い月の青白い光と、濃い藍の霞。結晶の光がにじむ（画面の効果）。
	CRYSTAL_NIGHT: {
		NORMAL: Color("2c5a66"), FOREST: Color("123a3a"), OBSTACLE: Color("3a3254"), FONT: Color("46bcd6"),
		HAZE: Color("2a3668"), SKY: Color("0c1030"), SUN: Color("d0dcff"), AMBIENT: Color("8090b8"),
		SUN_PITCH: -64.0, SUN_YAW: -40.0, SUN_ENERGY: 0.95, AMBIENT_ENERGY: 0.6,
		PAVING: 0.0, DRY: 0.0,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("7c80a8"),
		OBSTACLE_PROPS: {
			"style": CRAG, "props": [], "tint": Color.WHITE, "crystals": CRAG_CRYSTAL,
			"low": Color("120e1c"), "cliff": Color("30264a"), "top": Color("57447e"),
		},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_A, TREES_B], "scale": 0.64, "tint": Color("5a8aa0")},
		SCENERY: {
			BIG: [MOUNTAIN_B, MOUNTAIN_A, {"crystal": Color("9465f0"), "height": 1.0, "size": 0.7}],
			SMALL: [TREES_A, CRYSTAL_CYAN, TREES_B_MEDIUM, CRYSTAL_VIOLET, CRYSTAL_CYAN],
			SCATTER: [CRYSTAL_CYAN, ROCK_C, CRYSTAL_VIOLET],
			TINT: Color("5c6ca0"), SMALL_SHARE: 0.7,
		},
	},
	# 結晶の祠: 縫い目の土地の、古い祠の窪地。苔むした翡翠色の石畳に、障害物は青い結晶を抱いた石の柱（祠の柱）、森は暗い針葉樹。
	# 盤の外は、柱の列と崩れた石組み、光る水色と紫の結晶、遠くの峰。高い日の白い光が、近くから掛かる淡い翡翠の霞に差す。
	# 結晶の森（双子結晶）とは、石畳と柱、霞の色（紫でなく翡翠）、昼の光で見分ける。
	SHRINE: {
		NORMAL: Color("487566"), FOREST: Color("1c4636"), OBSTACLE: Color("8a94a0"), FONT: Color("46bcd6"),
		HAZE: Color("a9d6cc"), SKY: Color("2f6f8a"), SUN: Color("fff2d8"), AMBIENT: Color("9cc4c0"),
		SUN_PITCH: -56.0, SUN_YAW: 150.0, SUN_ENERGY: 1.1, AMBIENT_ENERGY: 0.55,
		PAVING: 0.6, DRY: 0.0, MIST: 0.3,
		CRYSTAL: Color("5fe0f5"), SPRING_STONE: Color("b8c8c4"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL, STONE_WALL_BROKEN], "height": 1.0, "tint": Color("c4d2d0"), "crystals": CRAG_CRYSTAL},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B, TREES_A], "scale": 0.64, "tint": Color("7aa898")},
		SCENERY: {
			BIG: [MOUNTAIN_B, {"scene": DUNGEON + "wall_broken.glb", "height": 4.0, "size": 0.5}, {"crystal": Color("9465f0"), "height": 1.0, "size": 0.7}, RUBBLE_LARGE, MOUNTAIN_B],
			SMALL: [PILLAR, TREES_B_MEDIUM, CRYSTAL_CYAN, PILLAR, TREES_B, STONE_WALL_HALF, CRYSTAL_VIOLET, TREES_B_MEDIUM, PILLAR],
			SCATTER: [CRYSTAL_CYAN, RUBBLE, COLUMN, ROCK_C, BARRIER],
			TINT: Color("a8c4c0"), SMALL_SPREAD: 0.06, SMALL_SHARE: 0.75, BIG_SPREAD: 0.15,
		},
	},
	# 修練場: リュエル騎士領の、導師の修練場。森に囲まれた、白い石の庭。灰緑の石畳に、障害物は白い石の壁と柱、森は枝を広げた大きな木立。
	# 盤の外は、すぐそばまで迫る騎士領の高い森と木の茂る山、石の柱、的と武器の架、墓所の墓標。晴れた午後の白い光と、淡い藤色の霞。
	# 練兵場（連邦の土の演習場。木箱と天幕と兵舎）とは、石畳と石の壁、まわりの森、霞の色で見分ける。
	TRIAL_COURT: {
		NORMAL: Color("7f8c78"), FOREST: Color("3c6a3a"), OBSTACLE: Color("4e5262"), FONT: Color("3fa9bd"),
		HAZE: Color("c9c4e0"), SKY: Color("5b78c8"), SUN: Color("fff0dc"), AMBIENT: Color("b4b8d4"),
		SUN_PITCH: -40.0, SUN_YAW: -100.0, SUN_ENERGY: 1.2, AMBIENT_ENERGY: 0.5,
		PAVING: 0.85, DRY: 0.1,
		CRYSTAL: Color("4fd8f0"), SPRING_STONE: Color("d4d8e0"),
		OBSTACLE_PROPS: {"style": WALL, "props": [PILLAR, STONE_WALL, STONE_WALL_HALF], "height": 1.0, "tint": Color("dfe4ee"), "lone_wall": true},
		FOREST_PROPS: {"style": SINGLE, "props": [TREES_B_LARGE, TREES_A_LARGE], "scale": 0.5, "tint": Color("9cc09c")},
		SCENERY: {
			BIG: [WOODED_MOUNTAIN, {"scene": DUNGEON + "wall.glb", "height": 4.0, "size": 0.45}, MOUNTAIN_B],
			SMALL: [COLUMN, TREES_B_LARGE, PILLAR, TARGET, TREES_A_LARGE, WEAPON_RACK, GRAVES, TREES_B_MEDIUM, STONE_WALL_HALF, TREES_B_LARGE],
			SCATTER: [GRAVES, BARRIER, ROCK_C, GRAVES],
			TINT: Color("c8d2cc"), SMALL_SPREAD: 0.12, SMALL_SHARE: 0.7,
		},
	},
}
