title: ♻️ 盤のマスの枠を 1 つの部品にする（健康診断の 8）

`docs/code-health.md`（健康診断 6 回目。#848）の「直す順」4、「見つけたもの」8。ふるまいと見た目は変えていない。

## 直したこと

- キーで動かす盤のマスの枠（いまのマス・矢印のキーの向き・盤の端で止めること）を `game/cell_keys.gd` 1 つにした。
  - 対戦の盤 `game/battle_screen/screen_keys.gd` と、「初期位置」の窓の縮図 `game/deploy_map.gd` が 1 つずつ持つ。
  - 最初に出すマス、矢印をカメラの向きに合わせるか（`board_step`）、説明・枠の絵・カメラは、いままでどおり持ち主が決める。
- 写しに戻らないよう、`tests/game/test_key_nav.gd` に 2 つ足した。
  - `test_the_cell_frame_stops_at_the_edge`: 矢印の向きと、端で止まること。
  - `test_board_cell_frames_use_one_part`: 2 か所が `CellKeys` を使い、`_key_cell` を自分で持たないこと。
- `docs/keyboard.md` にコードの置き場所を足し、`docs/code-health.md` の 8 と直す順 4 を済みにした。

## 確かめたこと

- `tools/check.sh godot` が通る（手元 67 秒）。キーで枠を動かす既存の検査（自動の対戦の `keys`、出撃準備をキーだけで通すテスト）もそのまま通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQMhU67KALxi6ZHk2
