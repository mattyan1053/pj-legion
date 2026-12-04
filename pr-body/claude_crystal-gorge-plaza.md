title: 結晶の岩山（対戦モード）を形から作り直す: 真ん中を開けた広場にして、拠点を両軍の間に
**人間に見た目を確かめてほしい PR** です。exe は CI の `windows` の成果物 `pj-legion-windows`（Actions の、この PR の実行の Artifacts）。
見てほしい所: マップ選択の「5 結晶の岩山」と、対戦を始めたときの盤。拠点（広場の真ん中の旗）のまわりが窮屈でないか、広場の左右の砲台、東西の端の回り道。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

## 何をしたか

Issue #47 の「結晶の岩山、拠点どこにおいても微妙すぎるな......」（12/1 夜）を受けて、拠点の場所でなく盤の形から作り直した。

- 対戦モードの「結晶の岩山」を、話の盤と別のファイル `game/maps/crystal_gorge_versus.txt`（21 x 21）にした。`game/versus_fields.gd` の `CRYSTAL_GORGE` の `MAP` を替えただけ（鍵・番号・曲の並びはそのまま）。
  **元に戻すときは、この PR を revert すれば前の抜け道の版に戻る。**
- 形: 岩山（3 行）を真ん中で切って、7 x 3 の開けた広場にした。拠点は広場の中（`(10, 9)`）、広場の四隅に結晶の岩（1 マス）を立てて遮りに、広場の左右に砲台。越え方は広場と、東西の端の回り道（幅 2）。本陣は前と同じ対角、点対称。ポータルは無くした（相手の陣地のただ中へ出るポータルは置かない、のめやす）。
- 勝利条件は変えていない（拠点は 1 つ）。
- 話の盤 `crystal_gorge.txt` は形を変えていない。対戦モードだけの文字（`H`・`P`・`V`）を、話での中身（平地・岩山・平地）に書き直し、説明を直しただけ。
- マップ選択の文（`menus.csv`）、`docs/map-objects.md`（拠点と砲台の表）、`docs/hand-map.md`（`P` は、いま使うマップが無い）、`docs/cpu-ai.md`（いまの集計）。

| 前（抜け道の版） | 後（広場） |
| --- | --- |
| ![before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328/grid_before.png) | ![after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328/grid_after.png) |
| ![before_top](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328-2/before_top.jpg) | ![after_top](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328/scape.crystal_gorge.top.jpg) |

![map_hover_crystal](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328/map_hover_crystal.jpg)
![wide](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328/scape.crystal_gorge.wide.jpg)

## 比べた案（部隊を変えた CPU どうし。`--pairings=mixed --squads=random`、シード 500001〜）

| 形 | 局 | 先手 | MILITARY | 拠点で勝った局（先手 / 後手） | 決着（拠点 / 将 / 本陣） | ターン |
| --- | --- | --- | --- | --- | --- | --- |
| 抜け道（前。#797） | 1008 | 51.3% | 51.0% | 284 / 256 | | |
| 谷: 岩山を 2 本にし、拠点を間の谷の真ん中に | 336 | 62.8% | 47.3% | 128 / 66 | 58% / 31% / 11% | 15.3 |
| 谷: 岩山の入り口を端へ | 336 | 56.3% | 41.3% | 114 / 78 | 57% / 33% / 10% | 16.8 |
| 広場: 拠点は広場のちょうど真ん中 `(10, 10)` | 1008 | 57.4%（56.5 / 58.3） | 48.5% | 254 / 184 | 43% / 39% / 17% | 15.6 |
| 広場、砲台なし | 336 | 58.0% | 49.1% | 76 / 62 | 41% / 41% / 18% | 16.1 |
| 広場、拠点を `(11, 10)` | 336 | 55.8% | 49.3% | 77 / 73 | 45% / 39% / 16% | 15.0 |
| **広場、拠点を `(10, 9)`（採った）** | **1008** | **50.6%（50.8 / 50.5）** | **50.0%（48.0 / 52.1）** | **176 / 240** | **41% / 41% / 18%** | **14.9** |

谷の形（2 本の岩山の間に拠点）:

![valley](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/87033328/grid_valley.png)

- 谷は拠点で決まる局が 6 割近く、先手に大きく寄った。広場はちょうど真ん中だと先手が先に着いて勝ち越す（同じ種の 336 局で 56.1%）ので、拠点を後手の本陣の側へ縦に 1 マス寄せた（同じ種で 50.9%、1008 局で 50.6%）。砲台を外しても先手は戻らなかったので、砲台は残した。
- 決着は拠点・将・本陣が 4 : 4 : 2 で、1 つの勝ち方に寄らない。局の長さは平均 15 ターンほど。

## 確かめたこと

- 話のふるまいは変わらない: 結晶の岩山を使う 5 話（`patrol_crags`、`crag_drums`、`gorge_rejoin`、`gorge_crossing`、`gorge_rout`）の `--episode=<鍵> --games=6 --seed=1 --list=1` の `GAME` 行が main と同じ。
- `tools/check.sh` と `tools/check.sh --full` が手元で通る。

## 人の手で崩れそうな点

- 拠点が真ん中から 1 マス後手の側にあるので、人どうしでは後手が少し有利に感じるかもしれない（CPU どうしでは拠点で勝つ局が後手 240 / 先手 176）。
- 広場の左右の砲台に後衛を乗せると、拠点のマスに届く。人が砲台を先に押さえると強いかもしれない（砲台を使った回数は数えていない）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPn1BnWVVdBFqAkpmCs8
