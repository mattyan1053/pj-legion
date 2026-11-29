extends RefCounted
## マップの見た目（game/stage_look.gd）の部品: 見た目の定義に書く項目の名前、置物の素材、見た目の名前。
## 見た目の定義そのものは、マップの見た目（map_looks.gd）と読み物の背景（scape_looks.gd）に分けて書く。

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
