# KayKit : Medieval Hexagon Pack 1.0

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

- 作者: Kay Lousberg（https://www.kaylousberg.com）
- 入手元: https://github.com/KayKit-Game-Assets/KayKit-Medieval-Hexagon-Pack-1.0 （`main`、`addons/kaykit_medieval_hexagon_pack/Assets/gltf/decoration/nature/`）
- ライセンス: CC0 1.0（`LICENSE.txt`）。商用・改変・再配布が自由で、クレジット表記は任意
- 入れたもの（**無改変**）:
  - `trees_A_small` / `trees_B_small`（`.gltf` + `.bin`）: 森のマスの木立
  - `mountain_A`（`.gltf` + `.bin`）: 障害物のマスの岩山
  - `mountain_B` / `mountain_C`: 双子結晶・迷宮回廊の盤の外の岩山
  - `rock_single_A` / `rock_single_C` / `rock_single_E`: 双子結晶の障害物のマスの岩（上に結晶を生やす）と、盤の外に散らばる石
  - `trees_B_medium`: 双子結晶の盤の外の森
  - `trees_A_cut`（切り株）、`buildings/yellow/building_mine_yellow`（坑口）、`buildings/neutral/building_scaffolding`（足場）、
    `decoration/props/` の `wheelbarrow`・`resource_stone`・`crate_A_big`・`crate_long_A`: 結晶の採掘場の盤の外の景色（2026-11-21 に足した。コミットは同じ `84fa4e9`）
  - `buildings/neutral/building_destroyed`（崩れた家）: 古戦場の盤の外の景色（2026-11-21。コミットは同じ `84fa4e9`）
  - `decoration/props/` の `tent`（天幕）・`weaponrack`（武器の架）・`target`（的）、`buildings/neutral/fence_wood_straight`（木の柵）:
    尾根の小道の盤の外の景色（2026-11-21。コミットは同じ `84fa4e9`）
  - `trees_A_large` / `trees_B_large` / `tree_single_B` / `mountain_B_grass_trees`: リュエルの森の森のマスの大きな木立と、盤の外の森・木の茂る山
    （2026-11-21。コミットは同じ `84fa4e9`）
  - `buildings/green/building_barracks_green`（兵舎）: 練兵場の盤の外の景色（2026-11-21。コミットは同じ `84fa4e9`）
  - 読み物の背景（話の会話の `place` に当てる見た目。`docs/story.md` の「使える背景」）のために、2026-11-29 に足した（コミットは同じ `84fa4e9`）:
    - `buildings/blue/` の `building_tavern_blue`（炊事の棟）・`building_well_blue`（井戸）・`building_home_A_blue` / `building_home_B_blue`（家・納屋）・
      `building_blacksmith_blue`（鍛冶場）・`building_market_blue`（市場）: 駐屯地の炊事場・坑の町・街道・厩の庭
    - `buildings/green/` の `building_castle_green`（城）・`building_church_green`（礼拝堂）・`building_tower_base_green`（塔）: 騎士領の城・礼拝堂
    - `buildings/neutral/` の `wall_straight`（城壁）・`fence_stone_straight`（石の柵）
    - `decoration/props/` の `barrel`（樽）・`sack`（袋）・`bucket_water`（水桶）・`crate_open`（開いた木箱）・`resource_lumber`（薪の山）・`flag_blue` / `flag_green`（旗）
    - `decoration/nature/` の `hills_A_trees`（木の茂る丘）・`hills_B`（低い丘）
  - `buildings/yellow/` の `building_watermill_yellow`（水車小屋）・`building_lumbermill_yellow`（製材所。のこぎりと歯車）:
    機械の国の工房の町の候補（2026-11-30。コミットは同じ `84fa4e9`。**まだどこでも使っていない**。`docs/asset-candidates.md`）
  - `hexagons_medieval.png`: 上の全部が共通で使うテクスチャ
- 確かめた日: 2026-11-16（`mountain_B` から下を足したとき。コミット `84fa4e9`）

どこにどう置くか（大きさ・向き・色）は `game/stage_look.gd`（マップの見た目）で決めている（元は六角形のマス用）。
