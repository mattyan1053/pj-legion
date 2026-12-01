# KayKit : Dungeon Remastered 1.0

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

- 作者: Kay Lousberg（https://www.kaylousberg.com）
- 入手元: https://github.com/KayKit-Game-Assets/KayKit-Dungeon-Remastered-1.0 （`main`、コミット `b0ca9bd`、`addons/kaykit_dungeon_remastered/Assets/gltf/`）
- ライセンス: CC0 1.0（`LICENSE.txt`）。商用・改変・再配布が自由で、クレジット表記は任意
- 確かめた日: 2026-11-16
- 入れたもの（**中身は無改変**。名前の `.gltf.glb` を `.glb` に縮めただけ）:
  - `pillar` / `wall` / `wall_broken`: 迷宮回廊の障害物のマス（石の柱と、柱どうしをつなぐ壁）
  - `wall_broken` / `wall_half` / `column` / `rubble_large` / `rubble_half` / `barrier_column`: 迷宮回廊の盤の外の、崩れた石組み
  - `sword_shield_broken`（折れた剣と盾）: 古戦場の盤の外に、土に刺さった形で置く（2026-11-21 に足した。コミットは同じ `b0ca9bd`）
  - `crates_stacked`（積んだ木箱）: 練兵場の障害物のマス（2026-11-21。コミットは同じ `b0ca9bd`）
  - 家の中の背景（2026-12-01 に足した。コミットは同じ `b0ca9bd`、ライセンスも同じ CC0 1.0 を確かめた）: 部屋の床・壁・家具・小物。
    `banner_patternA_green` / `banner_shield_blue` / `barrel_large` / `barrel_small` / `bed_frame` / `bottle_A_brown` / `box_large` / `box_stacked` / `candle_lit` / `candle_thin_lit` / `candle_triple` / `chair` / `chest` / `floor_tile_large` / `floor_wood_large` / `floor_wood_large_dark` / `keg` / `plate_food_A` / `plate_stack` / `shelf_small_candles` / `shelves` / `stool` / `sword_shield` / `table_long` / `table_long_decorated_A` / `table_medium` / `table_small` / `torch_mounted` / `trunk_large_A` / `wall_doorway` / `wall_shelves` / `wall_window_open`。
    どの部屋にどう置くかは `game/stage_look/room_looks.gd`、組むのは `game/room_view.gd`（`docs/story.md` の「使える背景」）。
  - 騎士領の部屋（2026-12-01 に足した。コミットは同じ `b0ca9bd`、ライセンスも同じ CC0 1.0 を確かめた。中身は無改変）:
    `wall_archedwindow_open`（礼拝堂の弓形の窓）/ `pillar_decorated`（礼拝堂の飾りの柱）/ `banner_thin_green`（礼拝堂の細い旗）/
    `banner_triple_green`（修練場の広間の三つ旗）/ `table_long_tablecloth`（布を掛けた長い卓。広間の食卓と礼拝堂の祭壇）/
    `plate`（上座の空の椀）/ `candle_melted`（書斎の机の溶けた蝋燭）/ `trunk_medium_A`（書斎の出立の荷）。
    部屋は `court_hall`・`chapel_room`・`study`（`room_looks.gd` の `LAYOUTS`）。
  - `*_dungeon_texture.png`: 各 `.glb` に埋め込まれたテクスチャを、Godot の取り込みが書き出したもの（中身はどれも同じ `dungeon_texture.png`）

どこにどう置くかは `game/stage_look.gd`（マップの見た目）で決めている。
