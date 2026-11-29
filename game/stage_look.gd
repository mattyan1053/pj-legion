extends RefCounted
## マップの見た目（テーマ）。見た目ごとに 1 つの定義（THEMES の 1 項目。鍵は見た目の名前）で、次をまとめて決める。
## - 地面: 色（平地・森・岩場・結晶泉）と模様（石畳、乾き）。ground.gdshader に渡す。
## - 盤の上の置物: 障害物と森のマスに置くもの（素材か、コードで作った結晶）。泉の石と、結晶泉の結晶の色。board_view.gd が使う。
## - 盤の外の景色: 大きいもの（岩山など）・小さいもの（木など）・散らばるもの（石など）の候補。scenery.gd が並べる。
## - 空と霞と光: 色、日の向きと強さ。build_environment で作り、apply で当てる。
## - マップ選択のカードと、ミニマップの色（map_card.gd）も、ここの色を使う。
##
## マップを足す・素材を替えるときは、THEMES に定義を 1 つ書く（または書き換える）だけにする。
## 盤の形はルール（BoardGenerator）が決める。ここは見た目だけ。
## 見た目は名前で引く（マップの番号では引かない）。どの見た目で描くかは、対戦の画面に渡すもの（battle_source.gd の look）が決める。
## 対戦モードの生成のマップは、OF_STAGE で見た目の名前に直す。
##
## 守ること（遊びやすさが先）:
## - マスの種類（通れない・森・平地）が、どのテーマでもひと目で見分けられる。障害物は背の高い硬いもの（岩山・壁）、
##   森は木、平地は何も置かない。地面の色も 3 つで明るさを変える。
## - 本陣の陣営の色、マスの塗り分け、駒、HP の棒、起爆樽とポータルの色は、どのテーマでも変えない（読み方を変えないため）。

const CrystalMesh := preload("res://game/crystal_mesh.gd")
const GraveMesh := preload("res://game/grave_mesh.gd")
const FireMesh := preload("res://game/fire_mesh.gd")
const BOARD_SKY := preload("res://game/board_sky.gdshader")
const RenderTone := preload("res://game/render_tone.gd")

## 空の球の半径（カメラの見える距離より内側）と、その名前（apply が探す）。
const SKY_RADIUS := 220.0
const SKY_NODE := "Sky"
## 画面の効果（オプションの「画面の効果」。光るものの光のにじみ、物の合わせ目の陰、色の調子）。
## にじむのは、この明るさを超えたところだけ（結晶、ポータル、泉、演出の光）。地面や駒はにじませない。
const GLOW_THRESHOLD := 1.0
const GLOW_INTENSITY := 0.55
## 光るもの（結晶など）の光の強さ。GLOW_THRESHOLD を超えて、にじむ。
const CRYSTAL_GLOW := 1.3
## 焚き火の炎の光の強さ（景色の「fire」。fire_mesh.gd）。
const FIRE_GLOW := 3.0

## 霞が始まる距離と、すっかり霞む距離（カメラから）。いちばん引いて盤の端から端を見ても、盤の中はほとんど霞まない。
const FOG_BEGIN := 64.0
const FOG_END := 108.0
## 霞の濃い見た目（MIST が 1）の、霞が始まる距離と、すっかり霞む距離。盤の外の景色は近くから霞むが、盤の中は、まだほとんど霞まない。
const MIST_BEGIN := 46.0
const MIST_END := 84.0

## 色の名前（地面と空気）。
const NORMAL := &"normal"  ## 平地
const FOREST := &"forest"  ## 森の地面
const OBSTACLE := &"obstacle"  ## 岩場の地面
const FONT := &"font"  ## 結晶泉の地面
const HAZE := &"haze"  ## 霞と、地平の空
const SKY := &"sky"  ## 高い空
const SUN := &"sun"  ## 日の光
const AMBIENT := &"ambient"  ## まわりの光
## 置物の色。
const CRYSTAL := &"crystal"  ## 結晶泉の結晶
const SPRING_STONE := &"spring_stone"  ## 回復の泉の石の縁と札の柱

## 数の名前。
const SUN_PITCH := &"sun_pitch"  ## 日の高さ（度。負で見下ろす）
const SUN_YAW := &"sun_yaw"  ## 日の向き（度）
const SUN_ENERGY := &"sun_energy"
const AMBIENT_ENERGY := &"ambient_energy"
const PAVING := &"paving"  ## 地面の石畳の濃さ（0 = 無し）
const DRY := &"dry"  ## 地面の、ところどころ枯れた色に寄せる濃さ
## 無くてよい数（書かなければ 0）。
const STRATA := &"strata"  ## 地面の、掘り下げた段々（露天掘りの棚）の濃さ
const CRACKS := &"cracks"  ## 地面の、ひび割れの濃さ
const CLOUD_SHADE := &"cloud_shade"  ## 地面を流れる影の濃さ（書かなければ、いつもの薄い雲の影。濃くすると、木もれ日のまだらになる）
const SNOW := &"snow"  ## 地面の残雪の濃さ（盤の中は薄く、外は濃く）
const MIST := &"mist"  ## 霞を近くから掛ける量（0 = いつもの距離、1 = MIST_BEGIN・MIST_END の距離から）
const SEAM_GLOW := &"seam_glow"  ## 盤の向こう（プレイヤー2 の本陣の先）の地面を横切る、光る裂け目の明るさ

## 置物の定義の名前。
const OBSTACLE_PROPS := &"obstacle_props"  ## 障害物のマス（下の「置き方」）
const FOREST_PROPS := &"forest_props"  ## 森のマス（下の「置き方」）
const SCENERY := &"scenery"  ## 盤の外（BIG・SMALL・SCATTER の候補と、TINT）
const BIG := &"big"
const SMALL := &"small"
const SCATTER := &"scatter"
const TINT := &"tint"
const BIG_SPREAD := &"big_spread"  ## 無くてよい。大きいものの尾根を太らせる量（書かなければ 0。0.3 で、ほぼ倍の数）
const SMALL_SPREAD := &"small_spread"  ## 無くてよい。小さいもののかたまりを太らせる量（書かなければ 0。0.2 で、盤を囲む深い森）
const SMALL_SHARE := &"small_share"  ## 無くてよい。小さいものを置く割合（書かなければ 1 = 森のように詰めて）

## マスの置き方（OBSTACLE_PROPS・FOREST_PROPS）:
##   {style, props: [素材, …], tint: Color, crystals?: Color, と style ごとの数}
## style:
##   SINGLE: マスごとに props から 1 つを選んで、素材の大きさの scale 倍で置く。向きは 60 度刻みでばらす。
##   WALL: マスの真ん中に柱（props[0]）を立て、右と下のマスも同じ種類なら、間を壁（props[1]、ときどき props[2]）でつなぐ。
##         続いた障害物が、1 本の石の壁に見える。height は柱の高さ（マス）。
##         lone_wall が真なら、隣に障害物の無い 1 マスを、柱ではなく短い壁（両端に細い柱）にする（修練場。台詞が「壁」と呼ぶ）。
##   CRAG: 辺で接する障害物のかたまりを、1 つの岩山に見せる（crag_mesh.gd がコードで形を作る。props は使わない）。
##         内側ほど高く、縁は低い崖。low・cliff・top は面の色（崖の下・崖の上・上を向いた面）。
## crystals があれば、その色の結晶の群れを、置いたものの上に生やす（光る。CRAG は、かたまりの内側のところどころに）。
## few（障害物のマスだけ。無くてよい）: {props, count, apart}。盤の真ん中に近い障害物のマス count 個だけに、props から選んで SINGLE で置く
##   （2 つ目からは、ほかの few のマスから apart 歩以上離す）。焚き火のように、どのマスにも混ぜると数が多すぎるもの（board_terrain.gd の few_cells）。
const SINGLE := &"single"
const WALL := &"wall"
const CRAG := &"crag"

## 素材: {scene: パス, height: 大きさ 1 のときの高さ} か、{crystal: Color, height: 1.0}（コードで作る結晶の群れ。crystal_mesh.gd）か、
## {grave: Color, height: 1.0}（コードで作る墓標の群れ。grave_mesh.gd。Color は石の色）。
## size があれば、景色に置くときの大きさに掛ける（大きく・小さく見せたいもの）。height は検査が素材と突き合わせる。
## tint があれば、景色に置くときの色に掛ける（景色の色 TINT と合わせて）。
const HEX := "res://assets/kaykit/medieval-hexagon/"
const DUNGEON := "res://assets/kaykit/dungeon-remastered/"
const TREES_A := {"scene": HEX + "trees_A_small.gltf", "height": 1.09}
const TREES_B := {"scene": HEX + "trees_B_small.gltf", "height": 0.92}
const TREES_B_MEDIUM := {"scene": HEX + "trees_B_medium.gltf", "height": 1.15}
const MOUNTAIN_A := {"scene": HEX + "mountain_A.gltf", "height": 1.43}
const MOUNTAIN_B := {"scene": HEX + "mountain_B.gltf", "height": 1.77}
const MOUNTAIN_C := {"scene": HEX + "mountain_C.gltf", "height": 1.51}
const ROCK_A := {"scene": HEX + "rock_single_A.gltf", "height": 0.07}
const ROCK_C := {"scene": HEX + "rock_single_C.gltf", "height": 0.19}
const ROCK_E := {"scene": HEX + "rock_single_E.gltf", "height": 0.19, "size": 0.5}
const PILLAR := {"scene": DUNGEON + "pillar.glb", "height": 4.0}
const STONE_WALL := {"scene": DUNGEON + "wall.glb", "height": 4.0}
const STONE_WALL_BROKEN := {"scene": DUNGEON + "wall_broken.glb", "height": 4.0}
const STONE_WALL_HALF := {"scene": DUNGEON + "wall_half.glb", "height": 4.0}
const COLUMN := {"scene": DUNGEON + "column.glb", "height": 1.4}
const BARRIER := {"scene": DUNGEON + "barrier_column.glb", "height": 1.4}
const RUBBLE := {"scene": DUNGEON + "rubble_half.glb", "height": 3.5}
const RUBBLE_LARGE := {"scene": DUNGEON + "rubble_large.glb", "height": 3.5}
const TREES_A_CUT := {"scene": HEX + "trees_A_cut.gltf", "height": 0.2, "size": 0.16}
const MINE := {"scene": HEX + "building_mine_yellow.gltf", "height": 1.14, "size": 0.42, "tint": Color("c8b8a8")}
const SCAFFOLDING := {"scene": HEX + "building_scaffolding.gltf", "height": 1.3, "size": 0.42, "tint": Color("c8b8a8")}
const WHEELBARROW := {"scene": HEX + "wheelbarrow.gltf", "height": 0.19, "size": 0.4}
const STONE_PILE := {"scene": HEX + "resource_stone.gltf", "height": 0.28, "size": 0.5}
const CRATE := {"scene": HEX + "crate_A_big.gltf", "height": 0.21, "size": 0.5, "tint": Color("b8a890")}
const LONG_CRATE := {"scene": HEX + "crate_long_A.gltf", "height": 0.15, "size": 0.35, "tint": Color("b8a890")}
const RUINED_HOUSE := {"scene": HEX + "building_destroyed.gltf", "height": 0.98, "size": 0.4}
const BROKEN_ARMS := {"scene": DUNGEON + "sword_shield_broken.glb", "height": 1.17, "size": 0.75}
const GRAVES := {"grave": Color("b4b9aa"), "height": 1.0, "size": 0.85}
const TENT := {"scene": HEX + "tent.gltf", "height": 0.52, "size": 0.8, "tint": Color("e8d8c0")}
const WOOD_FENCE := {"scene": HEX + "fence_wood_straight.gltf", "height": 0.5, "size": 0.5}
const WEAPON_RACK := {"scene": HEX + "weaponrack.gltf", "height": 0.24, "size": 0.6}
const TARGET := {"scene": HEX + "target.gltf", "height": 0.3, "size": 0.7}
const TREES_A_LARGE := {"scene": HEX + "trees_A_large.gltf", "height": 0.92}
const TREES_B_LARGE := {"scene": HEX + "trees_B_large.gltf", "height": 1.15}
const TREE_SINGLE_B := {"scene": HEX + "tree_single_B.gltf", "height": 1.11}
const WOODED_MOUNTAIN := {"scene": HEX + "mountain_B_grass_trees.gltf", "height": 2.5}
const CRATE_STACK := {"scene": DUNGEON + "crates_stacked.glb", "height": 2.14}
const BARRACKS := {"scene": HEX + "building_barracks_green.gltf", "height": 1.64, "size": 0.5}
## 読み物の背景（話の会話の place に当てる見た目）の素材。建物は KayKit の六角形の町の素材（屋根の色は連邦が青、騎士領が緑）。
const TAVERN := {"scene": HEX + "building_tavern_blue.gltf", "height": 1.40, "size": 0.5}
const WELL := {"scene": HEX + "building_well_blue.gltf", "height": 0.83, "size": 0.45}
const HOME_A := {"scene": HEX + "building_home_A_blue.gltf", "height": 0.93, "size": 0.5}
const HOME_B := {"scene": HEX + "building_home_B_blue.gltf", "height": 1.28, "size": 0.5}
const SMITHY := {"scene": HEX + "building_blacksmith_blue.gltf", "height": 0.98, "size": 0.5}
const MARKET := {"scene": HEX + "building_market_blue.gltf", "height": 0.98, "size": 0.45}
const CASTLE := {"scene": HEX + "building_castle_green.gltf", "height": 3.98, "size": 0.9}
const CHURCH := {"scene": HEX + "building_church_green.gltf", "height": 1.65, "size": 0.55}
const TOWER := {"scene": HEX + "building_tower_base_green.gltf", "height": 1.50, "size": 0.5}
const CASTLE_WALL := {"scene": HEX + "wall_straight.gltf", "height": 1.10}
const STONE_FENCE := {"scene": HEX + "fence_stone_straight.gltf", "height": 0.22, "size": 0.35}
const BARREL := {"scene": HEX + "barrel.gltf", "height": 0.21, "size": 0.45}
const SACK := {"scene": HEX + "sack.gltf", "height": 0.06, "size": 0.22}
const BUCKET := {"scene": HEX + "bucket_water.gltf", "height": 0.11, "size": 0.3}
const OPEN_CRATE := {"scene": HEX + "crate_open.gltf", "height": 0.20, "size": 0.45, "tint": Color("b8a890")}
const LUMBER := {"scene": HEX + "resource_lumber.gltf", "height": 0.21, "size": 0.45}
const FLAG_BLUE := {"scene": HEX + "flag_blue.gltf", "height": 0.28, "size": 0.8}
const FLAG_GREEN := {"scene": HEX + "flag_green.gltf", "height": 0.28, "size": 0.8}
const WOODED_HILLS := {"scene": HEX + "hills_A_trees.gltf", "height": 1.33}
const HILLS := {"scene": HEX + "hills_B.gltf", "height": 0.37, "size": 0.5}
## 焚き火（炎の形はコードで作る。fire_mesh.gd）。
const CAMPFIRE := {"fire": Color("ff8c34"), "height": 1.0, "size": 0.45}
## 盤のマス（OBSTACLE_PROPS の SINGLE）に、ほかの素材と混ぜて置くときの形（cell_scale は、置き方の scale に掛ける倍率）。
const TENT_ON_CELL := {"scene": HEX + "tent.gltf", "height": 0.52, "size": 0.8, "tint": Color("e8d8c0"), "cell_scale": 2.6}
const CAMPFIRE_ON_CELL := {"fire": Color("ff8c34"), "height": 1.0, "size": 0.45, "cell_scale": 1.1}
const WELL_ON_CELL := {"scene": HEX + "building_well_blue.gltf", "height": 0.83, "size": 0.45, "cell_scale": 1.3}
const BARREL_ON_CELL := {"scene": HEX + "barrel.gltf", "height": 0.21, "size": 0.45, "cell_scale": 3.0}
const OPEN_CRATE_ON_CELL := {"scene": HEX + "crate_open.gltf", "height": 0.20, "size": 0.45, "tint": Color("b8a890"), "cell_scale": 3.0}
const LUMBER_ON_CELL := {"scene": HEX + "resource_lumber.gltf", "height": 0.21, "size": 0.45, "cell_scale": 2.5}
const HOME_A_ON_CELL := {"scene": HEX + "building_home_A_blue.gltf", "height": 0.93, "size": 0.5, "cell_scale": 1.3}
const SMITHY_ON_CELL := {"scene": HEX + "building_blacksmith_blue.gltf", "height": 0.98, "size": 0.5, "cell_scale": 1.1}
const SACK_ON_CELL := {"scene": HEX + "sack.gltf", "height": 0.06, "size": 0.22, "cell_scale": 7.0}
const HOME_B_ON_CELL := {"scene": HEX + "building_home_B_blue.gltf", "height": 1.28, "size": 0.5, "cell_scale": 1.0}
const WOOD_FENCE_ON_CELL := {"scene": HEX + "fence_wood_straight.gltf", "height": 0.5, "size": 0.5, "cell_scale": 1.6}
## 夜の野営の焚き火は、盤の真ん中のあたりの数か所だけ（OBSTACLE_PROPS の few）。
const FEW_CAMPFIRES := {"props": [CAMPFIRE_ON_CELL], "count": 2, "apart": 4}
const ONE_CAMPFIRE := {"props": [CAMPFIRE_ON_CELL], "count": 1}
const CRYSTAL_VIOLET := {"crystal": Color("9465f0"), "height": 1.0}
## 盤の上の結晶の岩山の結晶。ポータル（紫 b06cff）・中ボス（紫）・結晶泉（水色）と見分けられる青。
const CRAG_CRYSTAL := Color("4f63e8")
const CRYSTAL_CYAN := {"crystal": Color("5fe0f5"), "height": 1.0}

## どのマップの見た目も持つ項目（検査が確かめる）。
const KEYS: Array[StringName] = [
	NORMAL, FOREST, OBSTACLE, FONT, HAZE, SKY, SUN, AMBIENT, CRYSTAL, SPRING_STONE,
	SUN_PITCH, SUN_YAW, SUN_ENERGY, AMBIENT_ENERGY, PAVING, DRY, OBSTACLE_PROPS, FOREST_PROPS, SCENERY,
]

## 盤の外の景色に掛ける色の、どのテーマにも共通の分（盤の上の木立や岩山より沈ませる）。
const SCENERY_SHADE := Color(0.84, 0.88, 0.86)

## 見た目の名前。対戦モードのマップの名前とは別の名前の空間（マップ → 見た目は OF_STAGE、ストーリーの話 → 見た目は話の look。Episode.look）。
## 同じ見た目を、いくつものマップや話で使い回せる。マップの見た目を替えるときは OF_STAGE を書き換え、見た目そのものは替えない。
const GRASSLAND := &"grassland"  ## 草原（中央平原）
const STONE_WALLS := &"stone_walls"  ## 石の壁（迷宮回廊、ストーリーの尾根の小道）
const CRYSTAL_FOREST := &"crystal_forest"  ## 結晶の森（双子結晶）
const QUARRY := &"quarry"  ## 採掘場（結晶の採掘場）
const SEAM := &"seam"  ## 縫い目の谷
const BARROW := &"barrow"  ## 古戦場
const PASS := &"pass"  ## 峠（大岩の峠）
const RIDGE := &"ridge"  ## 尾根（尾根の小道）
const DEEP_FOREST := &"deep_forest"  ## 深い森（リュエルの森）
const DRILL_YARD := &"drill_yard"  ## 演習場（練兵場）
const CRYSTAL_NIGHT := &"crystal_night"  ## 月夜の結晶の岩山（結晶の岩山）
const SHRINE := &"shrine"  ## 祠（結晶の祠）
const TRIAL_COURT := &"trial_court"  ## 修練場（リュエル騎士領の演習。練兵場の盤を、この見た目で使う）
## 読み物の背景（話の会話の place に、look で当てる見た目。docs/story.md の「使える背景」）。
const GARRISON_NIGHT := &"garrison_night"  ## 駐屯地の夜（峠の駐屯地。兵舎と天幕、焚き火）
const MESS_YARD := &"mess_yard"  ## 炊事場（駐屯地の朝。炊事の棟と井戸、樽と袋）
const CAMP_NIGHT := &"camp_night"  ## 野営の焚き火（夜の野営地。天幕と焚き火）
const PIT_TOWN := &"pit_town"  ## 坑の町（坑口と鍛冶場の並ぶ、夕方の町）
const HIGHWAY := &"highway"  ## 街道（丘の間を行く道。畑の家と柵）
const CASTLE_COURT := &"castle_court"  ## 騎士領の城（城の中庭。城壁と塔、旗）
const CHAPEL := &"chapel"  ## 礼拝堂（騎士領の礼拝堂と墓所。夕暮れ）
const STABLE_YARD := &"stable_yard"  ## 厩の庭（騎士領の厩の前。柵と干し草の袋、水桶）
const COURT_NIGHT := &"court_night"  ## 騎士領の夜の庭（城の修練場の夜。白い石の壁と柱、まわりに城と塔）
## 名前を渡されないとき・知らない名前のときの見た目。
const DEFAULT := GRASSLAND
## 対戦モードの生成のマップ（BoardGenerator.Stage）-> 見た目の名前。
const OF_STAGE := {
	BoardGenerator.Stage.PLAIN: GRASSLAND,
	BoardGenerator.Stage.LABYRINTH: STONE_WALLS,
	BoardGenerator.Stage.TWIN_SPRINGS: CRYSTAL_FOREST,
}

const THEMES := {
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

## 夜の光（話の場面の look に「night」と書く）。場所（place）のマップの見た目のまま、空と霞と光を夜にし、地面と置物の色を沈める。
## マスに置くもの・まわりの景色・地面の模様は替えない（古戦場の墓は墓のまま、尾根の石の壁は壁のまま）。
## 夜の見た目の名前は「元の見た目の名前 + NIGHT_MARK」（night_of）。THEMES には並べない（of が元から作る）。
const NIGHT := &"night"
const NIGHT_MARK := "/night"
## 夜の空と霞と光（月の光。結晶の岩山の月夜 CRYSTAL_NIGHT に近い色）。日の向き（SUN_YAW）と霞の量（MIST）は元のまま。
const NIGHT_LIGHT := {
	HAZE: Color("26325e"), SKY: Color("0a0e2a"), SUN: Color("c8d6ff"), AMBIENT: Color("7c8cb8"),
	SUN_PITCH: -62.0, SUN_ENERGY: 0.85, AMBIENT_ENERGY: 0.6,
}
## 地面の色と、置物・景色の色に掛ける色（暗く、青く）。平地・森・障害物の明るさの差は、掛けたあとも残る。
const NIGHT_SHADE := Color(0.66, 0.72, 0.9)

static var _nights := {}  # 夜の見た目の名前 -> 見た目
static var _meshes := {}  # 素材の定義の文字列 -> Mesh
static var _materials := {}  # [素材, 色] -> Material


## 名前 look_name の見た目。夜の見た目（night_of の名前）なら、元の見た目から作る。知らない名前なら、既定（DEFAULT）。
static func of(look_name: StringName) -> Dictionary:
	if THEMES.has(look_name):
		return THEMES[look_name]
	var base := base_of_night(look_name)
	if base == &"":
		return THEMES[DEFAULT]
	if not _nights.has(look_name):
		_nights[look_name] = _night(THEMES[base])
	return _nights[look_name]


## 名前 look_name の見た目があるか（THEMES の名前か、その夜の見た目）。
static func has(look_name: StringName) -> bool:
	return THEMES.has(look_name) or base_of_night(look_name) != &""


## 見た目 look_name の、夜の見た目の名前（マスに置くものと景色はそのまま、光だけ夜）。
static func night_of(look_name: StringName) -> StringName:
	return StringName(String(look_name) + NIGHT_MARK)


## 夜の見た目の名前 look_name の、元の見た目の名前。夜の見た目の名前でなければ空。
static func base_of_night(look_name: StringName) -> StringName:
	var text := String(look_name)
	if not text.ends_with(NIGHT_MARK):
		return &""
	var base := StringName(text.trim_suffix(NIGHT_MARK))
	return base if THEMES.has(base) else &""


static func _night(look: Dictionary) -> Dictionary:
	var night := look.duplicate(true)
	for key: StringName in NIGHT_LIGHT:
		night[key] = NIGHT_LIGHT[key]
	for key: StringName in [NORMAL, FOREST, OBSTACLE, SPRING_STONE]:
		night[key] = (look[key] as Color) * NIGHT_SHADE
	for key: StringName in [OBSTACLE_PROPS, FOREST_PROPS]:
		var spec: Dictionary = night[key]
		for color: String in ["tint", "low", "cliff", "top"]:
			if spec.has(color):
				spec[color] = (spec[color] as Color) * NIGHT_SHADE
	var scenery: Dictionary = night[SCENERY]
	scenery[TINT] = (scenery[TINT] as Color) * NIGHT_SHADE
	return night


## 対戦モードの生成のマップ stage の見た目の名前。知らないマップなら、既定（DEFAULT）。
static func name_of_stage(stage: int) -> StringName:
	return OF_STAGE.get(stage, DEFAULT)


## 素材の形（シーンの中の形はどれも 1 つで、原点に置いてある）。結晶の群れはコードで作る。1 回だけ読む。
static func mesh_of(prop: Dictionary) -> Mesh:
	var key := _key(prop)
	if not _meshes.has(key):
		if prop.has("crystal"):
			_meshes[key] = CrystalMesh.cluster()
		elif prop.has("grave"):
			_meshes[key] = GraveMesh.cluster()
		elif prop.has("fire"):
			_meshes[key] = FireMesh.cluster()
		else:
			var root: Node = (load(prop.scene) as PackedScene).instantiate()
			var found: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
			_meshes[key] = found.mesh
			root.free()
	return _meshes[key]


## 素材の色（素材の色に tint を掛ける）。結晶は光る。同じ素材と色なら、同じものを返す。
static func material_of(prop: Dictionary, tint: Color) -> Material:
	var key := [_key(prop), tint]
	if not _materials.has(key):
		var material: StandardMaterial3D
		if prop.has("crystal"):
			material = crystal_material(prop.crystal)
		elif prop.has("fire"):
			material = fire_material(prop.fire)
		elif prop.has("grave"):
			material = StandardMaterial3D.new()
			material.albedo_color = (prop.grave as Color) * tint
			material.roughness = 1.0
		else:
			material = mesh_of(prop).surface_get_material(0).duplicate()
			material.albedo_color = material.albedo_color * tint
		_materials[key] = material
	return _materials[key]


## 結晶の色（光る、つやのある面。画面の効果があれば、光がにじむ）。
static func crystal_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = CRYSTAL_GLOW
	material.roughness = 0.25
	return material


## 焚き火の炎の色（光る、つやの無い面。結晶より強く光り、画面の効果があれば、光がにじむ）。
static func fire_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = FIRE_GLOW
	material.roughness = 1.0
	return material


static func _key(prop: Dictionary) -> String:
	if prop.has("grave"):
		return "grave:%s" % prop.grave
	if prop.has("fire"):
		return "fire:%s" % prop.fire
	return str(prop.get("scene", prop.get("crystal")))


## 画面の効果を使うか（オプション。アプリの入口が set_effects で決める）。
static var effects := true
static var _environments: Array[WeakRef] = []


## 画面の効果を入れる・切る。いま出ている景色にも、すぐ効く。
static func set_effects(on: bool) -> void:
	effects = on
	var alive: Array[WeakRef] = []
	for ref in _environments:
		var environment := ref.get_ref() as Environment
		if environment != null:
			_apply_effects(environment)
			alive.append(ref)
	_environments = alive


static func _apply_effects(environment: Environment) -> void:
	environment.ssao_enabled = effects
	environment.glow_enabled = effects
	environment.adjustment_enabled = effects


## 空・霞・光を parent に足す（タイトルと対戦設定の場面の背景も、同じ景色にする。backdrop.gd）。
## 色と光の向きは、中央平原のもの。マップの見た目は apply で当てる。
static func build_environment(parent: Node) -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	if RenderTone.is_forward():  # 互換の描画で決めた見え方に寄せる（render_tone.gd）
		environment.tonemap_mode = RenderTone.FORWARD_TONEMAP
		environment.tonemap_exposure = RenderTone.FORWARD_EXPOSURE
	# 遠くの地面と景色は、空の色の霞に溶かす（盤の外の端が、ぷつりと切れて見えないように）。
	# 盤の中は、いちばん引いても霞まない距離から始める。
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_sun_scatter = 0.0
	environment.fog_depth_begin = FOG_BEGIN
	environment.fog_depth_end = FOG_END
	environment.fog_depth_curve = 1.6
	# 画面の効果: 光るものだけを、控えめににじませる。色は、ほんの少し締める。
	environment.glow_hdr_threshold = GLOW_THRESHOLD
	environment.glow_intensity = GLOW_INTENSITY
	environment.glow_bloom = 0.0
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	environment.adjustment_contrast = 1.06
	environment.adjustment_saturation = 1.04
	_apply_effects(environment)
	_environments.append(weakref(environment))

	var world := WorldEnvironment.new()
	world.environment = environment
	parent.add_child(world)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	parent.add_child(sun)

	# 空: 大きな球の内側に描く（低く構えて引いたとき、地平の上に見える）。
	var dome := SphereMesh.new()
	dome.radius = SKY_RADIUS
	dome.height = SKY_RADIUS * 2.0
	dome.radial_segments = 32
	dome.rings = 16
	var material := ShaderMaterial.new()
	material.shader = BOARD_SKY
	var sky := MeshInstance3D.new()
	sky.name = SKY_NODE
	sky.mesh = dome
	sky.material_override = material
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.extra_cull_margin = 4000.0  # カメラがどこにいても描く
	parent.add_child(sky)
	apply(parent, of(DEFAULT))


## マップの見た目（of）の霞・空・光を、build_environment で足したものに当てる。
static func apply(parent: Node, look: Dictionary) -> void:
	for node in parent.get_children():
		var world := node as WorldEnvironment
		if world != null:
			world.environment.background_color = look[HAZE]
			world.environment.fog_light_color = look[HAZE]
			world.environment.ambient_light_color = look[AMBIENT]
			world.environment.ambient_light_energy = look[AMBIENT_ENERGY] * RenderTone.ambient_scale()
			var mist := float(look.get(MIST, 0.0))
			world.environment.fog_depth_begin = lerpf(FOG_BEGIN, MIST_BEGIN, mist)
			world.environment.fog_depth_end = lerpf(FOG_END, MIST_END, mist)
		var sun := node as DirectionalLight3D
		if sun != null:
			sun.light_color = look[SUN]
			sun.light_energy = look[SUN_ENERGY]
			sun.rotation_degrees = Vector3(look[SUN_PITCH], look[SUN_YAW], 0.0)
		if node.name == SKY_NODE:
			var material := (node as MeshInstance3D).material_override as ShaderMaterial
			material.set_shader_parameter(&"zenith", look[SKY])
			material.set_shader_parameter(&"horizon", look[HAZE])
			material.set_shader_parameter(&"sun_color", look[SUN])
			var pitch := deg_to_rad(float(look[SUN_PITCH]))
			var yaw := deg_to_rad(float(look[SUN_YAW]))
			material.set_shader_parameter(&"sun_direction", Basis.from_euler(Vector3(pitch, yaw, 0.0)) * Vector3.BACK)
