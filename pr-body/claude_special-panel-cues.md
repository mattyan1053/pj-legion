title: 必殺の札の欄: 使った札は見せ場の始めに裏返り、ゲージが 50% に届くと小さく光る
**人間に見た目を確かめてほしい PR** です。exe は CI の `windows` の成果物 `pj-legion-windows` から。
見てほしい所: 手札ありの対戦の右下の必殺の札の欄。札を使った瞬間に裏返るか。ゲージが 50% に届いた瞬間の光と音が、うるさくないか。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

## 何をしたか

- **使った札が裏返るのが、演出の再生のあとになっていた**（#729 の見送り）→ 必殺の見せ場（#733）が始まるとき（札が欄を出るとき）に、欄の中で横に縮んで裏返り、欄の後ろへ移る（再生のあとの並びと同じ）。
- **ゲージが 50%（必殺の札を使える量）に届いた瞬間**に、欄に金の縁の光が浮かんで消え（0.9 秒）、使える札が小さく跳ね、小さな鐘（`special_ready`。満タンの `ult_ready` と同じ鐘を -22 dB で）。
  届いたままのとき・欄を出したときから届いていたとき・人どうしで欄の持ち主が替わったときは出ない。使って 50% を割り、また届けば、また出る。
- 検査: `tests/game/test_card_flight.gd` に 2 つ（使った札が裏になって後ろへ移る / 届いた瞬間だけ 1 度光る）。文書: `docs/hand-cards.md`・`docs/sound.md`。

## 前と後

前（main。見せ場の間も、使った札が表のまま）/ 後（見せ場の始めに裏になっている）:

![before_special_panel](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/eebad22/before_special_panel.jpg)
![after_special_panel](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/eebad22/after_special_panel.jpg)

50% に届いたときの光は、短い動きなので絵には撮っていない（exe で見てください）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQ6ZgnEcmU7WS6uxy
