title: ♻️ 部隊編成の deck_editor.gd から、軍略と山の欄を分ける（健康診断の 11）

`docs/code-health.md`（健康診断 6 回目。#848）の「直す順」6「大きいファイルを分ける」の 2 本目（`deck_editor.gd`）。ふるまいと見た目は変えていない（関数を写しただけ）。

## 直したこと

`game/deck_screen/deck_editor.gd`（917 行）から、駒のほかに選ぶものの欄を `game/deck_screen/deck_choices.gd`（新、337 行）へ移した。`deck_editor.gd` は 586 行。

- `deck_choices.gd`: 軍略の欄（`_build_trait_box`・`_refresh_traits`・`choose_trait` など）、誓い（`press_oath`・`_oath_tag`）、手札の山の欄と必殺の札（`_build_pile_box`・`_refresh_pile`・`press_pile` など）。
- 継ぐ順は `deck_list.gd` → `deck_choices.gd` → `deck_editor.gd` → `deck_list_actions.gd`。
- 軍略・誓い・山を押したあとの組み直し `_refresh_editor` は `deck_editor.gd` にある。`deck_choices.gd` に空の `_refresh_editor` を置き、`deck_editor.gd` が上書きする（前のファイルは後のファイルの関数を呼べないため。`game/deck_screen.gd` の頭の説明に書いた）。
- 欄のファイルを指していた文書（`docs/deck-screen.md`・`docs/story-hand.md`・`docs/troop-traits.md`）を直した。

## 確かめたこと

- `tools/check.sh godot` が通る（部隊編成の画面のテストと、自動の対戦の部隊編成の場面）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQMhU67KALxi6ZHk2
