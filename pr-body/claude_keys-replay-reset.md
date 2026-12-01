title: リプレイの帯: リザルトへ戻ったら、キーで選んだボタンの選びを消す
## 見つけた不具合

リプレイの帯のボタン（一時停止・速さ・「リザルトへ」など）を矢印・Tab で選んだままリプレイを終える（終わりまで見る・「リザルトへ」）と、
選びが残ったままになっていた。もう一度「リプレイ」を押すと、帯が出た時点で前に選んだボタンが光って金の枠が付いたままで、
そのまま Enter を押すと、そのボタンが押される（「リザルトへ」を選んでいたなら、すぐにリザルトへ戻る）。

## 直したこと

- リプレイを終えるとき（`_stop_replay_state`）に、帯のボタンの選びをやめる（`game/battle_screen/screen_replay.gd`）。
- `docs/keyboard.md` の表の「リプレイ」の行に「リザルトへ戻ると選びは消える」を足した。

## テスト

- 自動の対戦の場面 `replay`（`game/autoplay/board_checks.gd`）: キーで「一時停止」を選んだ 1 回目のリプレイのあと、2 回目のリプレイを始めた時点で何も選んでいないことを足した。
  直す前のコードでは「前のリプレイでキーで選んだ帯のボタンが、次のリプレイでも選ばれたまま」で落ちることを確かめた。
- `tools/check.sh` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmztLXiGgy8whuvpYXu
