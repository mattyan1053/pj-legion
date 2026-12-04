title: キーで操作しているとき、山札が 0 枚の窓と捨てる札の窓で、最初の選びに枠を置く
**人間に見た目を確かめてほしい PR です。** キーだけで遊んで、番の始めに山札が 0 枚の窓が出たとき「再構築」に金の枠が付き、Enter で選べるか。捨てる札の窓で、最初の札に枠が付き、Enter で選ぶと「決定」へ移るか。マウスで遊んでいるときは、今までどおり何も選ばれないか。
exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

12/4 の通しの点検（Issue #46、`pr-body/issue46-sweep-1204.md` の 1 件目）で見つかった「山札が 0 枚の窓と捨てる札の窓で、何も選ばずの Enter が効かない」を直す。

**#3 の PR（`claude/talk-guide-keys`。最後に使った入力を覚える `game/input_kind.gd`）と #4 の PR（`claude/discard-window-sound`）の上に積んでいる。** 先にそちらが入れば、この PR の差分はこの件だけになる。

## 前後

前（何も選ばれていない。Enter では何もしない）:
![hand_pile](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/deb9434/hand_pile.jpg)

あと（キーで操作しているとき）:
![hand_pile_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/01aee2c/hand_pile_keys.jpg)
![hand_discard_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/01aee2c/hand_discard_keys.jpg)

## 変えたこと
- 窓の土台（`game/window_base.gd`）に `select_if_keys`: 開いたときに、最後に使った入力がキーなら、窓が決めた最初の選びを選んでおく（金の枠が見え、Enter がそれを押す）。マウスなら何も選ばない（枠の見えないまま Enter で決まらない）。
- 山札が 0 枚の窓: 「再構築」（金の地）を選んでおく。大将が傷む選びなので、開いてから 0.4 秒（`PileChoiceWindow.PRESS_GUARD`。会話の答えの `OPTION_GUARD` と同じ）は Enter を受けない（前の操作の Enter の連打で決まらないように）。
- 捨てる札の窓: 最初の札を選んでおく。キーで選んで、ちょうど要る枚数がそろったら「決定」へ移る（Enter を続けて押せば決まる）。
- 文書: `docs/keyboard.md`（決まりと表の行）、`docs/hand-cards.md` の「画面」。
- 撮る場面 `hand_pile_keys`・`hand_discard_keys` を足した。
- テスト: `tests/game/test_key_nav.gd` の `test_the_pile_window_starts_on_rebuild_by_keys`・`test_the_discard_window_starts_on_the_first_card_by_keys`。

## 自分で決めたこと
- 捨てる札の窓で、そろったら「決定」へ移すのは依頼に無かったが、Enter だけで送れるように足した（そろったあとは、ほかの札は選べないので）。

## 確かめたこと
- `tools/check.sh godot` が通る。撮った絵を見て、枠の位置と重なりを見た。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzQ9NQnKtp4K8QGHbr
