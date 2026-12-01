title: 決着の画面: キーで選んだ行き先を、次の決着の画面へ持ち越さない
## 見つけた不具合

決着の画面で、行き先のボタン（「同じマップで再戦」「リプレイ」など）を矢印・Tab で選んで Enter を押すと、その選びが残ったままになっていた。
次に決着の画面が出たとき（再戦して決着した、リプレイからリザルトへ戻った）、前に選んだボタンが選ばれたまま出て、
**何も選んでいないつもりの Enter（決まった行き先。ストーリーなら「次へ」）が、前に選んだボタンを押す**。
たとえば、話で負けて「同じマップで再戦」をキーで選び、勝ったあとに Enter で次へ進もうとすると、もう一度再戦になる。

## 直したこと

- 決着の画面を閉じるとき（`hide_result`）に、キーでの選びをやめる（`game/result_screen.gd`）。
- `docs/keyboard.md` の表の「決着」の行に 1 文足した。

## テスト

- `tests/game/test_result_actions.gd` の `test_a_key_choice_does_not_outlive_the_result`: Tab でボタンを選び、決着の画面を閉じて出し直すと、何も選んでいない。
  直す前のコードでは「前の決着の画面でキーで選んだボタンが、次の決着の画面でも選ばれたまま」で落ちることを確かめた。
- `tools/check.sh` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmztLXiGgy8whuvpYXu
