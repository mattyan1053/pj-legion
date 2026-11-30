## 見つけた不具合

main の長い検査（`full-check`）が、#721 のあとから落ちている。

- `test_army_watch_screen.gd` の `test_long_the_deck_editor_lays_out_a_third_army`（3 つ目の軍を足したときの部隊編成の並び）
- `deck_editor.gd` の `_specials_row` が、まだ選んでいない必殺の札の欄に裏の札を出すとき、その軍の必殺の札の 1 枚目を借りる。必殺の札をまだ持たない軍（足したばかりの軍）では、配列が空で `Out of bounds get index '0'` になり、編集の画面が組み立て途中で止まる。

## 直したこと

裏を出すのに借りる札を、その軍に必殺の札が無ければ、ほかの軍の必殺の札にする。いまの 2 つの軍では見た目は変わらない。

## テスト

- 落ちていた `test_long_the_deck_editor_lays_out_a_third_army` が通る（直す前の main では手元でも同じスクリプトのエラーで落ちることを確かめた）。
- `tools/check.sh godot`

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmz2X8H9ZmumtkNPhPi
