title: 迷宮回廊の真ん中を広場にして、連邦の勝率を戻す
**人間に見た目を確かめてほしい PR** です。対戦モードの「迷宮回廊」の盤の真ん中（結晶泉の 4 つに囲まれた辺り）が、壁の無い 6 x 6 の広場になります。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

| 前 | 後 |
| --- | --- |
| ![before_close](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/651156b/before_close.jpg) | ![after_close](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/651156b/after_close.jpg) |
| ![before_wide](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/651156b/before_wide.jpg) | ![after_wide](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/651156b/after_wide.jpg) |

## 何が外れていたか

`docs/cpu-ai.md` の「いまの集計」で、迷宮回廊だけ MILITARY 42.1%（1008 局）。将の撃破は五分で、差は拠点で勝った局（MIL 254 / FAN 422）。
同じ種の 336 局を先手・後手で分けると、騎士領は先手でも後手でも拠点で勝ち越していた（騎士領 64 / 86、連邦 31 / 48）。先手・後手の寄せ（`STRONGHOLD_LEAN`）の問題ではなく、
拠点が幅 1 の道の中にあると、乗った駒の隣に立てるマスが少なく、堅い騎士領の駒が居座りやすい、とみた。

## 比べたもの

版 main `64c384d` に盤の生成だけを替えたもの。`--stage=2 --pairings=mixed --squads=random --list=1`、シード 200001〜200336（同じ種）。

| 形 | 局数 | 先手 | MILITARY | 拠点で勝った局（MIL / FAN） |
| --- | --- | --- | --- | --- |
| いまの迷路（前） | 336 | 45.2% | 41.7% | 79 / 150 |
| 壁の穴を全体に増やす（空きやすさ 0.50 → 0.60） | 336 | 45.8% | 47.6% | 91 / 122 |
| 真ん中の 4 x 4 の壁を除く | 336 | 47.3% | 43.8% | 84 / 118 |
| **真ん中の 6 x 6 の壁を除く（広場）** | **1008（336 / 672）** | **51.0%（48.2 / 52.4）** | **48.2%（47.0 / 48.8）** | **270 / 289** |

- 6 x 6 の広場（`BoardGenerator.LABYRINTH_PLAZA = 3`）を採った。拠点勝ちが五分になり、先手も真ん中に寄った。拠点で決まる局は 68% → 55%。
- 穴を全体に増やす形は MILITARY は上がるが、拠点勝ちは騎士領に寄ったまま、先手が 45.8% と境目。4 x 4 は足りない。
- 軍・札・寄せの数値は触っていない。

## 変えたもの

- `rules/board_generator.gd`: 迷宮回廊を作ったあと、真ん中の 6 x 6（`x,y: 12〜17`）の壁を除く（中央平原と同じ `_clear_obstacles`）。乱数の引き方は変えていないので、広場の外の壁は前と同じ。
- テスト: 迷宮回廊の真ん中が広場で、拠点がその辺りに置かれること。壁の割合の下限を 0.25 → 0.20。
- 文書: `docs/game-board.md`、`docs/map-objects.md` の「拠点」、`docs/cpu-ai.md` の「いまの集計」に「迷宮回廊に広場を開けたとき」。

## ほかが変わっていないこと

- `--games=12 --list=1 --seed=1` の `GAME` 行: 迷宮回廊の 4 局のほか（中央平原・双子結晶）は main と同じ。
- 尾根の小道・裂け目の渡し（`--stage=<鍵> --games=12`）、話の `drill_capture`・`barrow_knight`（`--episode --games=6`）の `GAME` 行も main と同じ（話は迷宮回廊を使わない）。
- `tools/check.sh --full godot` が通った。

## 人の手では

- 広場は拠点の周りが開けるので、遠くから撃つ駒（スナイパー）が拠点の駒を狙いやすくなる。人が遊ぶときの拠点の取り合いの感じは、実機で見てほしい。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxWYYSq6mh6vC53Nmc
