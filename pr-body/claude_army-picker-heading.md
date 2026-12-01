title: 部隊編成の軍選択に、一覧と同じ見出しの飾り
**人間に見た目を確かめてほしい PR**です。exe は、この PR の CI `windows` の成果物 `pj-legion-windows`。部隊編成の「新規編成」で出る軍選択。

見てほしい所:
- 「軍選択」の題が左上に浮かず、一覧の画面（部隊編成）と同じ見出しに見えるか
- 軍の札を押したときの音（決めたときの音 `ui_confirm`。前はふつうのクリック）

## なにを変えたか

11/30 夜の「華がない」の目で画面を見直した仕事の 6 つ目（点検の一覧は Issue #46 のコメント「12/1 画面の見た目の見直し」の「部隊編成: 軍を選ぶ」の 1）。

- 見出しを、部隊の一覧と同じ「明朝の題 + 右へ伸びる飾りの線」にした。
- 軍の札を押したときの音を `ui_confirm` に。
- 札の下が空く件（同じ一覧の 3）と、役割の文の一覧（2）は見送った（札の形が変わるので、別に案を出す）。

## 前と後

![before_deck_army](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/823cbfa/before_deck_army.jpg)
![after_deck_army](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/823cbfa/after_deck_army.jpg)

## 検査

- `tools/check.sh godot` が通る。
- 文書: `docs/deck-screen.md`、`docs/sound.md`。

Issue #46

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwqeDVmTDoGYuWB6t7
