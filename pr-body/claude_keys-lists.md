title: キーボードだけで操作: 一覧の画面（セーブデータ選択・物語選択・話の一覧・マップ選択）のカードの外のボタン
**人間に見た目を確かめてほしい PR**: 一覧の画面で、キーボードで選んだボタンの金の枠。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は実機と違うので、最終の見え方は exe で。

## 何をしたか

キーボードだけで全部の画面を操作できるようにする仕事の 2 つ目（1 つ目は #796）。通しの点検（#46）が残した「物語選択と話の一覧の『部隊編成』はキーボードだけでは選べない」を直す。

- `card_picker.gd` に `use_nav(画面の根, カードの並び)` を足した。カードの外のボタンも、矢印・Tab で選び Enter で押せる（#796 の `key_nav.gd`）。
  カードどうしは左右（マップ選択の 2 段は上下も）、カードから下へ行くと、カードの下のボタン。数字キーと Esc は前のまま。
- 使う所:
  - セーブデータ選択（「コピー」「削除」「タイトルへ戻る」）
  - 物語選択（カードの下の「部隊編成」の帯、「タイトルへ戻る」）
  - 話の一覧（「名前を変える」「部隊編成」「物語選択へ戻る」）
  - マップ選択（段の間の上下、「部隊編成」「タイトルへ戻る」）
- カードを選んだときは、前と同じに、マウスを乗せたときのこと（背景の景色を替える）をする。
- 表 `docs/keyboard.md` の 4 行を「行ける」に。`docs/ui-theme.md` の「一覧の画面」に `use_nav` を 1 行。
- スクリーンショットの場面 `story_campaigns_keys` を足した。

## 絵

物語選択で右・下（最初の物語の「部隊編成」の帯）:
![story_campaigns_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/dd0e943/story_campaigns_keys.jpg)

## exe で見てほしい所

- 物語選択・話の一覧・マップ選択で、矢印を上下左右に押して、行きたいボタンに素直に行けるか。

## テスト

`tests/game/test_key_nav.gd` に 4 つ（物語選択の帯、話の一覧・セーブデータ選択のボタン、マップ選択の段とボタン）。`tools/check.sh` 通過。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
