title: ♻️ 会話の場面の talk_screen.gd から、文を出す所を分ける（健康診断の 11）

`docs/code-health.md`（健康診断 6 回目。#848）の「直す順」6「大きいファイルを分ける」の 3 本目（`talk_screen.gd`）。ふるまいと見た目は変えていない（関数を写しただけ）。

## 直したこと

`game/talk_screen.gd`（830 行）から、文を出す所を `game/talk_screen/talk_lines.gd`（新、256 行）へ移した。`talk_screen.gd` は 579 行。

- `talk_lines.gd`: 文 1 つを出す `_show_line`、知らせの行と解放の窓（`_show_news`・`_after_news`・`_back_from_news`）、盤のカットシーンで文の前の塊を挟む `_go_to_line`、ログ（`open_log`・`_record`）、検査とスクリーンショットの道具が読む問い合わせ（`line_count`・`figures`・`bottom_rect` など）。
- 移した関数は、移した関数どうしと継ぐ元のファイルしか呼ばない（`talk_screen.gd` の関数を呼ばない）ので、空の関数は置いていない。
- 継ぐ順は `talk_board.gd` → `talk_lines.gd` → `talk_screen.gd`（`talk_screen.gd` の頭の説明に足した）。
- `docs/story.md` の、`_show_line` の場所を直した。

## 確かめたこと

- `tools/check.sh godot` が通る。
- 会話の場面のテストを長い形でも回した（`run_tests.gd -- --full --only=test_talk_screen.gd,test_talk_shapes.gd,test_story.gd,test_unlock_window.gd`。60 通る）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQMhU67KALxi6ZHk2
