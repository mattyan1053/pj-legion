title: ストーリー用の山札の窓に、まだ解放していない札を出さない
**人間に見た目を確かめてほしい PR です。** 見てほしい所: ストーリー用の部隊の部隊編成で「山札」の「変更」を押した窓に、解放した札だけが並ぶこと。
exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

Issue #46 の 12/5「ストーリー用の手札編成でまだ未解放の札が見えてるの見えなくても良いかもな」から。

## 変えたこと

- ストーリー用の部隊の山の窓（`game/card_pile_window.gd`）は、解放した札だけを並べる。まだの札（いままでは沈んだ色で押せず、乗せると「未解放」）は出さない。
  取っておいた山に、まだの札が入っていれば（手で書き換えた記録など）、外せるように出す。
- 枠の大きさは変えない: 窓の板は決まった大きさのまま、列（共通・軍・必殺）の高さも札が無くても同じ。札は列の真ん中に寄せる。
  対戦用の部隊の窓（札が全部並ぶ）と、見出し・下の説明の枠・ボタンの位置が同じことをテストで確かめた。
- 使わなくなった文「未解放」（`deck.pile.locked`）を消した。持ち物と軍略の「未解放」はそのまま（今回は札の窓だけ）。
- 解放の窓と、部隊編成のほかの所に、札が「未解放」で見えることを前提にした文は無かった。
- 文書: `docs/deck-screen.md`、`docs/story-hand.md`。撮る場面 `decks_story_pile` の説明と、乗せる札（解放した軍の札「土嚢」に）。

## 絵

部隊編成の「ストーリー用」で、連邦の本編の 1 話目をクリアしたあとの山の窓:

![decks_story_pile](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/aa9eb63/decks_story_pile.jpg)

いままで（まだの札が沈んで並ぶ）:

![before_decks_story_pile](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/aa9eb63/before_decks_story_pile.jpg)

## 検査

- `tools/check.sh godot` が通る。
- テスト: `tests/game/test_story_hand.gd` の `test_the_story_pile_window_shows_only_unlocked_cards`（解放した札だけが押せて見える／山に入ったまだの札は出る／対戦用の窓と部品の位置が同じ）。前の作りに戻すと落ちることを確かめた。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxXmxQuW9ygHa6iBEc
