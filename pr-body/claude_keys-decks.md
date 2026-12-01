title: キーボードだけで操作: 部隊編成
**人間に見た目を確かめてほしい PR**: 部隊編成で、キーボードで選んだ札・ボタンの金の枠。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は実機と違うので、最終の見え方は exe で。

## 何をしたか

キーボードだけで全部の画面を操作できるようにする仕事の 3 つ目（#796・#802 の続き）。部隊編成は、これまでキーを Esc しか受けていなかった。

- いま出している板（一覧・軍の選択・組む画面・確かめと名前の入力の窓）のボタンを、矢印・Tab で選び、Enter で押す（`key_nav.gd`）。
  雇える兵の札・必殺の札・軍略の札・持ち物・山札の「変更」・「編成完了」まで、全部ボタンなので、そのまま選べる。
- 選ぶと、マウスを乗せたときと同じに、右の欄に札の中身が出る（#796 で入れた、選んだときの `mouse_entered`）。
- 名前を打つ欄が入力を持っている間は、矢印と Enter を欄に任せる（前から）。
- 表 `docs/keyboard.md` の「部隊編成」を「行ける」に。
- スクリーンショットの場面 `deck_keys` を足した。

## 絵

空の部隊を組み始めて、雇える兵の札をキーで選んだところ（右に中身）:
![deck_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/05226ba/deck_keys.jpg)

## exe で見てほしい所

- 組む画面で、矢印で札の列・部隊の並び・右の欄・下のボタンの間を素直に行き来できるか。

## テスト

`tests/game/test_key_nav.gd` に 1 つ（一覧の「新規編成」→ 軍 → 組む画面で雇う札を Enter で雇う）。`tools/check.sh` 通過。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
