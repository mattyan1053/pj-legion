title: 「もう一度押して使用」を札の絵の枠に重ねて、小さい必殺の札でも読めるようにする
**人間に見た目を確かめてほしい PR** です。exe は CI の `windows` の成果物 `pj-legion-windows` から。
見てほしい所: 手札ありの対戦で、相手を選ばない札（必殺の札の総員突撃・手札の補充など）を 1 回押したときの札の見た目。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

## 何をしたか

- 通しの点検（11/30）の残り: 相手を選ばない札の「もう一度押して使用」が、必殺の札（小さい札）では名前の札に 2 行で詰まり、8〜9 の字になっていた。
  → **名前の札は名前のまま**にし、文は**絵の枠を沈めて、その上に金の字で 3 行**（「もう一度 / 押して / 使用」）で重ねる。字は絵の枠に収まる大きさで 11 より小さくしない（必殺の札で 11〜12、手札の札で 13〜15）。
  重ねている間は、札の右上の軍の紋は出さない（字に重なる）。
- 検査（`tests/game/test_card_flight.gd` の `test_the_confirm_note_fits_the_hand_and_special_cards`）は、名前と重ねた文がそれぞれ収まり、重ねた文が 11 以上であることを見る（下限を上げると落ちることを確かめた）。
- 撮る道具に `hand_special_confirm`。文書: `docs/hand-cards.md`。
- **#746 の Codex の指摘への対応**も入れた: 使った必殺の札が裏返るとき、真ん中の描き直しで札の大きさが戻り、後半の広がる動きが見えなかった → 縮んだまま裏にしてから広げる。
  検査 `test_a_flipping_special_opens_from_its_edge`（直す前のコードで落ちることを確かめた）。

## 前と後

前（main）/ 後:

![before_confirm](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/80312dc/before_confirm.jpg)
![after_confirm](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/80312dc/after_confirm.jpg)

右下の拡大（左が前、右が後の途中の版。行の間をさらに詰めたのが下）:

![before_after_zoom_old](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/80312dc/before_after_zoom_old.jpg)
![after_zoom](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/80312dc/after_zoom.jpg)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQ6ZgnEcmU7WS6uxy
