title: 会話の下の操作の札を、最後に使った入力（キーかマウス）に合わせる
**人間に見た目を確かめてほしい PR です。** 会話を Enter で送ったとき、文の枠の右下の札が「Enter 次へ・L ログ」に替わるか。マウスを動かすと「クリック 次へ・右クリック 戻る・ホイール ログ」に戻るか。
exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

12/4 の通しの点検（Issue #46、`pr-body/issue46-sweep-1204.md` の 3 件目）で見つかった「会話の下の操作の札が、キーで送っていてもマウスの説明のまま」を直す。

## 前後

前（マウスの札のまま）:
![story_talk](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/cc9f877/story_talk.jpg)

あと（キーで送っているとき）:
![story_talk_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/cc9f877/story_talk_keys.jpg)

## 変えたこと
- 最後に使った入力を覚える `game/input_kind.gd` を足した（ほかの画面に同じ仕組みは無かった）。アプリが 1 つ持ち、窓に届く入力を、どの画面が受けるより前に見る（`Window.window_input`。入力は食わない）。キーを押したらキー、マウスを動かした・押したらマウス。
- 会話の文の枠の右下の札: マウスなら今までどおり、キーなら「Enter 次へ・L ログ」。キーで 1 つ前の文へ戻る道は無いので、キーの札に「戻る」は出さない。入力を替えたら、そのコマで替わる。
- 解放の窓の「クリック 次へ」も同じく「Enter 次へ」に替える。
- 文: `game/text/common.csv` に `common.key.enter`・`common.key.l`。
- 文書: `docs/keyboard.md` に「操作の案内の札」、`docs/story.md` の会話の案内の所。
- 撮る場面 `story_talk_keys` を足した（`tools/screenshots.gd`。場面の頭で、最後に使った入力をマウスに戻す）。
- テスト: `tests/game/test_talk_screen.gd` の `test_the_guide_follows_the_last_input`。

## 自分で決めたこと
- 対戦の右上の視点の札（ドラッグ・ホイール・WASD）など、ほかの画面の札は替えていない（依頼の範囲外。仕組みは同じものを使える）。

## 確かめたこと
- `tools/check.sh godot` が通る。撮った絵を見て、札が枠の中に収まり、重なりが無いことを見た。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzQ9NQnKtp4K8QGHbr
