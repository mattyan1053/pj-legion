## 見つけた不具合

相手を選ばない札（補充・撹乱・補給・必殺の札の多く）を 1 回押すと、札の名前の所が「もう一度押して使用」に替わる。
札の名前の札は 1 行ぶんの高さしかなく、折り返した 2 行目が切れて「もう一度押し」と出ていた（手札の札。必殺の札はもっと狭い）。

前（main）:

![前](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/sweep-confirm/before.jpg)

## 直したこと

- 文を「もう一度」「押して使用」の 2 行に分けて書く（`game/text/battle.csv` の `battle.hand.confirm`。改行は表の `\n`）。
- `game/card_face.gd`: 名前の代わりの文を出す間は、名前の札を 2 行が入る高さ（`NOTE_PLATE`）にし（絵の枠がそのぶん縮む）、行の全部が幅にも高さにも収まるまで字を小さくする。札の大きさ（枠）は変えない。

後（上が手札の補充、下が必殺の札の封鎖）:

![後](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/sweep-confirm/after.jpg)

## テスト

- `tests/game/test_card_flight.gd` に `test_the_confirm_note_fits_the_hand_and_special_cards`（手札の札と必殺の札の大きさで、文が名前の札に収まる）。直す前のコードで落ちることを確かめた。
- `name_fits` は、改行で分けた行の全部を、幅と高さで見るようにした（名前の札の検査 `test_every_card_name_fits_every_card_size` はそのまま通る）。
- `tools/check.sh godot`

コンテナの描画は Windows の実機と違う。字の大きさの最終の見え方は exe で。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmz2X8H9ZmumtkNPhPi
