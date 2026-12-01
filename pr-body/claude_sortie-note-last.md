title: 出撃準備の駒の欄: 「未選択」の空の欄をやめ、最後の駒を出したままに
**人間に見た目を確かめてほしい PR** です。出撃準備の左下の駒の欄を見てください。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後

前（左下が「未選択」とだけの空の欄）:
![before_story_sortie](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/db0c7e5/before_story_sortie.jpg)

後（始めは並びの最初の駒。乗せた・選んだ駒は、離れても残る。対戦設定の「初期位置」の窓も同じ）:
![story_sortie](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/db0c7e5/story_sortie.jpg)
![setup_placement](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/db0c7e5/setup_placement.jpg)

## 比べた案

- **案 A（採った）**: 駒を選んでも乗せてもいない間は、最後に出した駒を出したまま（始めは並びの最初の駒）。マップ選択の説明の欄（#742）と同じ決まり。欄の形は 1 つだけで、出し入れで中身の種類が替わらない。「選択中」の札は、選んでいる駒にだけ。
- 案 B（採らなかった）: 何も選んでいない間は、マップの名前・広さ・ひとことを出す。欄の中身が「マップ」と「駒」で入れ替わり、同じ欄が何の欄か分かりにくくなる。マップの名前は左上にもある。

![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/db0c7e5/plan_b_mock.jpg)

（案 B の絵は、前の絵の上に描いた下書き）

## 変えたこと

- `game/deploy_note.gd`（と、縮図の `lead_unit`・`has_unit`）。部隊を選び替えて駒が作り直されたら、新しい並びの最初の駒へ。
- 自動の対戦（`title_checks.gd`）: 選ぶ前は並びの最初の駒、マウスが離れても最後の駒が残る。
- 文書 `docs/story.md`。

見送ったもの: 左上の「初期位置　マップ「尾根の小道」」は、話の題とマップの名前が同じ話でだけ重なって見える（話の題とマップは別のことが多い）ので、そのまま。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
