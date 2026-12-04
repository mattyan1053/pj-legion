title: 手札ありの話の出撃準備に、自分と敵の山札・必殺の札の枚数を出す
**人間に見た目を確かめてほしい PR です。** 手札ありの話（尾根の待ち伏せ・森の守りなど）の出撃準備で、「敵の部隊」と「出撃する部隊」の見出しの行の右に、札の 1 行が出るか。手札なしの話（尾根の小道まで）では出ないか。
exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

12/4 の通しの点検（Issue #46、`pr-body/issue46-sweep-1204.md` の 2 件目）で見つかった「手札ありの話の出撃準備に、自分の山札も敵の札も出ない」を直す。

## 前後

前（森の守り）:
![forest_sortie_no_pile](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/deb9434/forest_sortie_no_pile.jpg)

あと（森の守り。敵「山札 7 枚・必殺の札 1 枚」、自分「山札 7 枚・必殺の札 3 枚」）:
![story_fantasy_forest_sortie](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/92677b3/story_fantasy_forest_sortie.jpg)

手札なしの話（尾根の小道。出さない）:
![story_sortie](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/92677b3/story_sortie.jpg)

## 変えたこと
- 出撃準備の「敵の部隊」「出撃する部隊」の見出しの行の右に、札の 1 行（`game/sortie_screen/sortie_base.gd` の `cards_text`）。
  - 「山札 7 枚・必殺の札 1 枚」。山札が無ければ「必殺の札 3 枚だけ」（尾根の待ち伏せの敵）、必殺の札が無ければ「山札 7 枚」、どちらも無ければ「札なし」。
  - 数は対戦で使う形（`MatchSetup.cards_of`・`specials_of`）。自分の側は選んだ部隊で書き直す（解放した札だけ、足りなければ足したもの）。
- 見出しの行に置くので、欄の高さは変わらない。1 行は決まった幅（`CARDS_LINE_WIDTH` 240px）で右に寄せ、長ければ切る。
- 文は `game/text/story.csv` の `sortie.cards*`。呼び方は、いまの画面に合わせて「山札」「必殺の札」（「札」を漢字一文字で使うかの確認待ちなので、対戦の帯・窓の言い方のまま）。
- 文書: `docs/story-hand.md` に「出撃準備」。
- テスト: `tests/game/test_story_hand.gd` の `test_the_sortie_tells_the_cards_of_both_sides`（尾根の小道は出さない、尾根の待ち伏せは「必殺の札 3 枚だけ」、尾根の籠城は「山札 7 枚・必殺の札 1 枚」）。

## 確かめたこと
- `tools/check.sh godot` が通る（枠の見張りを含む）。撮った絵を見て、文が欄に収まり、「部隊編成」のボタンや軍略の札と重ならないことを見た。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzQ9NQnKtp4K8QGHbr
