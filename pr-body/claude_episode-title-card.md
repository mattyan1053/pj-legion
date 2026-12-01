title: 話を始めるときに「話の扉」: 切り替えの幕に、番号・題・軍の紋
**人間に見た目を確かめてほしい PR**です。exe は、この PR の CI `windows` の成果物 `pj-legion-windows`。ストーリーの話の一覧で、話のカードを押したときに出ます（続きから読むときも）。絵はコンテナの描画です。

見てほしい所:
- 話を選んでから会話（か出撃準備）が始まるまでの間に、「第 7 話」と題と軍の紋が 1.1 秒ほど出るのが、つなぎとして気持ちよいか。待たされる感じがしないか（クリックでは飛ばせない。長ければ短くする）
- 題の字の大きさ・位置（真ん中）

## なにを変えたか

11/30 夜の「華がない」の目で画面を見直した仕事の 5 つ目（話を選んで始まるまでのつなぎ。点検の一覧は Issue #46 のコメント「12/1 画面の見た目の見直し」）。
前は、話のカードを押すと、ほかの切り替えと同じ短い幕（覆って明ける 0.22 秒ずつ）だけで、すぐ会話の画面だった。

- 話の一覧で話を始めるときだけ、幕が覆っている間に「話の扉」を出す（`game/title_card.gd`）: 話の番号（演習は「第 1 話（演習）」）、左右に細くなる線と物語の軍の紋、題（明朝）、後ろに薄く大きな紋。
- `App.TITLE_CARD_HOLD`（1.1 秒）見せてから、幕が明けるのと一緒に消える。曲は前と同じく、幕と一緒に替わる。
- 部隊編成への寄り道や、対戦のあとの場面の切り替えには出さない。自動の対戦は待たない。

## 後

（前は、暗い幕だけ）

![after_story_title_card](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/d87e817/after_story_title_card.jpg)

## 検査

- `tools/check.sh godot` が通る。
- スクリーンショットの場面 `story_title_card` を足した。
- 文書: `docs/scene-flow.md`（「話の扉」）。

Issue #46

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwqeDVmTDoGYuWB6t7
