title: 対戦設定の決まりの行: 注の文を、印とごく短い文に（説明は乗せると出る）
**人間に見た目を確かめてほしい PR** です。対戦設定の「拠点」「縫い目の様子」「手札」の行の右を見てください。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後

前（行の右に、書類の注のような 1 文）:
![before_setup](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/946ca54/before_setup.jpg)

後（決まりの印と、ごく短い文。前の 1 文は、行の見出し・ボタン・印に乗せると出る）:
![setup](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/946ca54/setup.jpg)

## 比べた案

- **案 A（採った）**: 拠点は勝ち方の印（対戦ルールの札と同じ）、縫い目の様子は縫い目の札の印、手札は伏せた札の印。文は「8 回 番を終えて勝利」「効果 0〜2 つ」「毎ターン 1 枚・手元に 3 枚まで」。
- 案 B（採らなかった）: ふだんは何も出さず、乗せた行だけ 1 文を出す。空いた所が空のまま残り、乗せるまで何の行かの手がかりが無い。

![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/946ca54/plan_b_mock.jpg)

（案 B の絵は、前の絵の上に描いた下書き）

## 変えたこと

- `game/match_setup_panel.gd` と `game/match_setup_panel/`: 行の右の欄（決まった大きさのまま `Steady.mark`）を、印 + 短い文に。文は `game/text/menus.csv` の `setup.rule.<決まり>.short`。
- テスト `tests/game/test_match_setup_panel.gd`（短い文が説明より短い、乗せると説明、欄の大きさが入・切で変わらない）、`tests/game/test_text.gd`（鍵の族に `.short`）。
- 文書 `docs/battle-view.md`。

## exe で見てほしい所

- 印が何の印か分かるか。乗せたときの説明の出方（Godot の既定の吹き出し）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
