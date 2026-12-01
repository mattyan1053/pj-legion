title: 物語選択の「部隊編成」を、札の下の縁につながる帯に
**人間に見た目を確かめてほしい PR**: 物語選択の札の下（「部隊編成」）。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

Issue #46 の問い 37（12/1 の見送りの 2 つ目）。

## 変えたこと
- 札の下に離れてぶら下がっていたボタン 3 つを、**札の下の縁にすき間なくつながる帯**にした（札と同じ板、少し暗い地、国の紋 +「部隊編成」）。
  札の下の角と帯の上の角を四角にして、1 枚の札の足に見せる。乗せると帯だけが金の縁になる（札を選ぶのと押し分けられる）。
- 準備中の物語には出さない（場所は取り、札の高さをそろえる。前と同じ）。
- テスト: 帯が札の下につながり、幅がそろい、中身がはみ出さない（`test_campaign_cards_hold_any_number_of_faces`）。

## 案の比べ（1280×720。どちらも左の札に乗せたところ）
- **選んだ: A（札の幅いっぱいの帯）** — 札と一体の 1 枚に見える。
- 選ばなかった: B（札の下の真ん中に、幅 170 の小さな耳）— 付け足した感じが残る。

| A（選んだ） | B（選ばなかった） |
|---|---|
| ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_a_hover_1280.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_rejected_b_1280.jpg) |

## 前と後
| | 前 | 後 |
|---|---|---|
| 1280×720 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_before_1280.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_after_1280.jpg) |
| 3440×1440 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_before_3440.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_after_3440.jpg) |
| 1024×768 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_before_1024.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ad30326/a2_after_1024.jpg) |

## 見てほしい所
- 帯が押せるものに見えるか（札に乗せたときと、帯に乗せたときの光り方の違い）。札の影を外したので、浮き方が弱くなっていないか。

`tools/check.sh godot` は手元で通した。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwdiMzt1XQH3D9Ewrh
