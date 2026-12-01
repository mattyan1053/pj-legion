title: 出来事を選んで読む所の一覧を、テストに持たせる
`docs/code-health.md`（5 回目。#766）の「直す順」の 6（見つけたものの 11）。テストと文書だけ。ゲームのふるまいは変えない（`rules/` のファイルは読むだけで、触っていない）。

## 何を

出来事を `is` / `as` で読むのに、`tests/game/test_event_readers.gd` の見張り（`READERS`。全部の種類について読むか読まないかを決める表）の外にあるファイルが 12 あった。
どれも「決まった種類だけを拾う」所なので、新しい出来事を読み落としても落ちない。

- `PICKERS`: 選んで読むファイル 14 と、それぞれ何を拾うか（予測の文・ログの言い分け・再生の流れ・台詞のきっかけ・番の寄せ・決着・撮る道具の待ちなど）。
- `OTHER_NAMERS`: 出来事の名前を出すが読む所ではないもの（出来事のスクリプト自身）。
- 新しいテスト `test_every_file_that_reads_events_is_listed`: `game/`・`rules/`・`tools/` で出来事を `is` / `as` で読むファイルが、`READERS`・`PICKERS`・`OTHER_NAMERS` のどれかに載っていること。
  一覧にあるのにもう読んでいないファイルも落とす（一覧が古くならない）。
- `docs/battle.md` の「出来事を 1 つ足すとき」に 6 を足した（選んで読む所は落ちないので、`PICKERS` の一覧で拾うべき所を見る）。

拾う種類を全部の出来事について決めさせる形（`READERS` と同じ）にはしなかった。12 の所はどれも 1〜7 種類しか拾わず、60 の出来事ごとに「拾わない理由」を書かせると、出来事を足すたびの手が大きく増えるため。

## 確かめたこと

- `tools/check.sh godot` が通る。
- `PICKERS` から 1 つ（`phase_focus.gd`）を抜くと、新しいテストが行の名前つきで落ちる。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzS6CjNqqt3Pnk6koz
