title: ♻️ 自動の対戦の board_checks.gd を 3 つに分ける（健康診断の 11）

`docs/code-health.md`（健康診断 6 回目。#848）の「直す順」6「大きいファイルを分ける」の 1 本目（`board_checks.gd`）。ふるまいは変えていない（関数を写しただけで、中身の行は 1 行も変えていない）。

## 直したこと

`game/autoplay/board_checks.gd`（998 行）を、場面の種類で 3 つに分けた。継ぐ順に:

| ファイル | 行 | 場面 |
| --- | --- | --- |
| `game/autoplay/result_checks.gd`（新） | 252 | `result`・`replay`（と道具 `_feed_key`） |
| `game/autoplay/action_checks.gd`（新） | 413 | `skill`・`status`・`traits`・`hand`・`extra_action` |
| `game/autoplay/board_checks.gd` | 337 | `portal_and_spring`・`capture`・`reinforcement`・`barrel_draw`・`field_effect`・`monster_falls`・`shift`・`repair` |

`autoplay_base.gd` → `result_checks.gd` → `action_checks.gd` → `board_checks.gd` → `unit_checks.gd` …と継ぐ（`unit_checks.gd` から上は変えていない）。

- `tests/game/test_text.gd` の、直書きの日本語を見ないファイルの一覧に 2 つ足した。
- 場面のファイルを指していた文書（`docs/result-screen.md`・`docs/hand-cards.md`・`docs/battle-view.md`）を直した。

`docs/code-health.md` は、`deck_editor.gd`・`talk_screen.gd` も分けたあとで、まとめて済みにする（同じ行を PR ごとに書き換えて conflict させないため）。

## 確かめたこと

- `tools/check.sh godot` が通る。分けた場面はどれもまとまり `events` に入っていて、PR ごとの検査で回る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQMhU67KALxi6ZHk2
