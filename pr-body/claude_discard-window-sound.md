title: 捨てる札の窓で、札を選ぶ・外すときに押した音を鳴らす
12/4 の通しの点検（Issue #46、`pr-body/issue46-sweep-1204.md` の 4 件目）で見つかった「捨てる札の窓で札を選ぶ・外すときに音が鳴らない」を直す。

## 変えたこと
- 捨てる札の窓（`game/discard_window.gd`）の札を選ぶ・外すを、札のボタンの `pressed` を通すようにした。
  ボタンを押したときの音（`sound.gd` の `ui_click`）が、ほかの札の窓（部隊の中身の窓の札など）と同じに鳴る。マウスでもキーでも同じ道。
- 新しい音は足していない。`docs/sound.md` の `ui_click` の行に、鳴るときを書き足した。
- テスト: `tests/game/test_key_nav.gd` の `test_the_discard_window_cards_go_through_pressed`（クリックでもキーでも `pressed` を通る。直す前に落ちるのを確かめた）。

## 確かめたこと
- `tools/check.sh godot` が通る。
- 音そのものは、コンテナでは鳴らせないので聞いていない（exe で）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzQ9NQnKtp4K8QGHbr
