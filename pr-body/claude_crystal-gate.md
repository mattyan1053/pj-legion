title: 結晶の岩山の拠点を、上下から入れる抜け道にする（対戦モードだけ）
**人間に見た目を確かめてほしい PR**: 結晶の岩山の真ん中の岩山の帯に、拠点のマスから下の広場へ抜ける幅 1 の抜け道を開けた（対戦モードだけ）。抜け道の見え方と、拠点の置き場として自然に見えるかを見てほしい。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は実機と違うので、最終の見え方は exe で。

| 前（拠点は上からだけ入れる窪み） | 後（上からも下からも入れる抜け道） |
| --- | --- |
| ![before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-crystal-gate/e8a2447/before_close.jpg) | ![after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-crystal-gate/e8a2447/after_close.jpg) |
| ![before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-crystal-gate/e8a2447/before_wide.jpg) | ![after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-crystal-gate/e8a2447/after_wide.jpg) |

（景色の場面 `scape.crystal_gorge.close` / `wide`。拠点の旗は、この場面では出ない。拠点は抜け道の上の端の `(9, 9)`。）

## 何を変えたか

- `game/maps/crystal_gorge.txt`: 拠点 `H (9, 9)` の下の `(9, 10)` を、新しい文字 `P`（対戦モードだけの通り道）にした。
- `rules/hand_map.gd`: `P` = 対戦モードの戦いの定義では平地、話では障害物（`V` の対戦モードだけの砲台と同じ考え）。本陣どうしは、対戦モードの形でも話の形でも通じることを調べる。
- テスト（`tests/rules/test_battery.gd`）、`docs/hand-map.md`・`docs/map-objects.md`・`docs/cpu-ai.md`（いまの集計「結晶の岩山の拠点を抜け道に」）。
- 景色の場面（`tools/shots/stage_scenes.gd`）: 対戦モードに出すマップは対戦モードの形で撮る。始めの「対戦ルール」の札が盤の真ん中を隠していたので、閉じてから撮る。

## なぜ

物差し（#759）の局数（1 つの盤 1008 局、±3.1）で測り直すと、いまの窪みは先手 44.6%（めやすの外）。窪みは上（後手の側）からだけ入れるので、拠点で勝つ局が後手に寄っていた（先手 216 / 後手 304）。人間の感想（Issue #47「拠点どこにおいても微妙」）を受けて、拠点の置き場だけでなく、岩山の形（入口の数）から見直した。

## 比べた形（版 `7d0e4ab`、`--stage=crystal_gorge --pairings=mixed --squads=random --list=1`、シード 100001〜101008、各 1008 局）

| 形 | 先手 | MILITARY | 拠点で勝った局（先手 / 後手） |
| --- | --- | --- | --- |
| 窪み（前） | 44.6% | 51.0% | 216 / 304 |
| 真ん中の 2x2 を開ける（幅 2 の通り道） | 54.5% | 51.1% | 279 / 227 |
| **`(9, 10)` を開ける（幅 1 の抜け道）** | **51.3%** | **51.0%** | **284 / 256** |

## 話は変えない

抜け道をふつうの平地にすると、この盤を使う 5 話の勝率が動いた（シード 1〜192、人の側の勝ち）: 岩山の蝙蝠 93.8 → 95.8%、亡者の太鼓 79.2 → 74.5%、岩山の合流 88.0 → 88.0%、岩山越え 94.8 → 100%、岩山の掃討 84.9 → 95.3%。
±5 ポイントを超えたので、抜け道は対戦モードだけ（`P`）にした。話の 5 話の `GAME` 行（各 6 局）は main と同じ。対戦モードは測った抜け道と同じ（12 局の `GAME` 行が同じ）。

## 確かめたこと

- `tools/check.sh --full godot` が手元で通った（main を取り込んだあと `tools/check.sh godot` も通った）。
- 人の手で崩れそうな点: 抜け道は幅 1 なので、1 体で栓ができる。CPU どうしでは拠点で勝つ局は寄らなかった。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPn15j8Ts5WUnNXrPdMy
