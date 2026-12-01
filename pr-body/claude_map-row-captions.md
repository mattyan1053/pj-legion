title: マップ選択の段の見出しを「ランダム生成」「固定マップ」だけに
**人間に見た目を確かめてほしい PR** です。マップ選択の 2 つの段の見出しを見てください。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後

前（「ランダム生成 ─ 対戦のたびに形が変わる」「固定マップ ─ いつも同じ形」の説明の文）:
![before_map_select](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/580b0af/before_map_select.jpg)

後（段の名前だけ。違いは見出しに乗せると出る）:
![map_select](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/580b0af/map_select.jpg)

## 比べた案

- **案 A（採った）**: 見出しは段の名前だけ残す。段が 2 つあることと、どちらの段かは見出しで分かる。
- 案 B（採らなかった）: 見出しを外し、カードの「ランダム」「固定」の札だけで分ける。段の切れ目が見出し無しでは分かりにくい。

![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/580b0af/plan_b_mock.jpg)

（案 B の絵は、後の絵の見出しをぼかした下書き）

## 変えたこと

- `game/map_select_screen.gd`、`game/text/menus.csv`（`map_select.row.*.note`）、`docs/map-select.md`。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
