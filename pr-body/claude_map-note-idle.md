title: マップ選択の下の欄を空にしない: 乗せていない間も、最後に乗せたマップの説明を残す
**人間に見た目を確かめてほしい PR**です。exe は、この PR の CI `windows` の成果物 `pj-legion-windows`。タイトルの「対戦」で出るマップ選択。

見てほしい所:
- 開いたときから、下の欄に一覧の最初のマップ（中央平原）の説明が出ているか。カードから外しても、最後に乗せたマップの説明が残るのが分かりにくくないか（欄の見出しに番号と名前が出る）

## なにを変えたか

11/30 夜の「華がない」の目で画面を見直した仕事の 4 つ目（点検の一覧は Issue #46 のコメント「12/1 画面の見た目の見直し」）。
前は、カードにマウスを乗せていない間、下の大きな枠に「マップ選択」とだけ出ていた（空の枠に見え、上の題とも同じ言葉）。

- 乗せていない間は、最後に乗せたカードの説明を残す。開いたときは一覧の最初のマップ。
- 使わなくなった画面の文 `map_select.choose` を表から外した。
- 枠の大きさは前のまま（いちばん長い説明で決める）。

## 前と後

![before_map_select](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/14cfdeb/before_map_select.jpg)
![after_map_select](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/14cfdeb/after_map_select.jpg)

## 検査

- `tools/check.sh godot` が通る。
- 文書: `docs/map-select.md`。

Issue #46

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwqeDVmTDoGYuWB6t7
