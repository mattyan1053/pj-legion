title: 決着の画面の戦績を、軍の飾りと紋の板に札で並べる
**人間に見た目を確かめてほしい PR**: 決着の画面の「〜の戦績」の板。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

Issue #46 の問い 37（12/1 の見送りの 3 つ目「戦績は文字の表だけ」）。

## 変えたこと
- 戦績の板に、話のカード・軍選択の札（#751）と同じ**軍の飾り**（`nation_decor.gd`。上の縁の帯と、右下に薄く大きな紋）。見出しの左右に**その陣営の軍の紋**。
- 上の縁の帯は**勝ち負けの色**: CPU 戦で勝てば金、負ければ冷たい色（DEFEAT の字と同じ系統）、人どうしは勝った側の色、引き分けは真鍮。
- 「項目　値」の文字の表をやめ、見出しの下にマップの名前、その下に**札**（`stat_tile.gd`。項目を小さく、数を大きく、単位を小さく）: 経過ターン・敵軍撃破・中立撃破・聖遺物（聖遺物は印。乗せると名前）。札は MVP の額・解放の窓の札と同じ、沈んだ地に真鍮の縁。
- **数の意味と、出す・出さないの決まりは変えていない**（中立撃破 0・聖遺物なしは出さない。`ResultSummary.lines` もそのまま）。板の高さは決まっていて、札の数で変わらない。1 つずつ出る音と間も前と同じ（マップの名前 → 札の順）。
- 新しい演出の部品は足していない（帯は `NationDecor`、紋は `Crest` をそのまま使う）。
- テスト: 札の数と中身・大きさ・はみ出し（`test_stats_board_shows_tiles_and_keeps_its_size`）、札の数で板の大きさが変わらない（`test_result_stats_keep_their_size_whatever_the_lines` を札に合わせて書き直し）。

## 案の比べ（1280×720、CPU に勝ったとき）
- **選んだ: A（枠のある札）** — MVP の額・解放の窓の札と並んで、手に入れた勲章のように見える。
- 選ばなかった: B（枠なしで、数の間に細い縦線）— 静かで読みやすいが、前の文字の表と印象があまり変わらない。

| A（選んだ） | B（選ばなかった） |
|---|---|
| ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_a_victory_1280.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_rejected_b_1280.jpg) |

負けたとき（冷たい色の帯・騎士領の紋）: ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_after_defeat_1280.jpg)

## 前と後（人どうしの対戦。勝った側の色の帯）
| | 前 | 後 |
|---|---|---|
| 1280×720 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_before_1280.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_after_1280.jpg) |
| 3440×1440 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_before_3440.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_after_3440.jpg) |
| 1024×768 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_before_1024.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/67964b1/a3_after_1024.jpg) |

## 見てほしい所
- 上の縁の帯の色で勝ち負けが分かるか（金・冷たい色）。札の数の大きさと単位の小ささの釣り合い。聖遺物の札（コンテナで撮れる場面が無く、絵は無い）。

`tools/check.sh godot` は手元で通した。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwdiMzt1XQH3D9Ewrh
