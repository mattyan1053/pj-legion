title: PR ごとの検査を縮める（話の形の通しを長い検査へ、テストのまとまりの釣り合い）
健康診断 6 回目（`docs/code-health.md`）の「直す順」の 1。PR ごとの検査（CI の `check`）が 1 分を越えていた（12/1 の 20 回で `check` の段 47〜86 秒、中ほど 78 秒。ジョブ 63〜110 秒、中ほど 95 秒）。ふるまいは変えない（検査の道具だけ）。

## 何を

- 自動の対戦の `story`（操作の決まりの場面）が回していた「形の違う話を 3 つ、通しの点検と同じ道で通す」（`AutoplaySweeps.story_shapes`）を、長い検査だけにした。
  長い検査の通しの点検（`--story-all`）が、どの話も同じ道で、全部の答えで通すので、PR ごとに同じ道を通す分を外した（1 つずつ回して 22 → 15 秒）。長い検査の `autoplay_ui` は、いままでどおり回す。
- テストの 3 つのまとまりの釣り合い: 残り全部のまとまり（`tests`）が 1 つだけ長く（1 つずつ回して 57 秒。ほか 46・44 秒）、全体の時間になっていた。
  `test_finisher.gd` を `TESTS_A`、`test_card_flight.gd` を `TESTS_B` へ移した（どちらも本物の時間を待つ所がある）。
- `docs/README.md` の「検査の分け方」を合わせた。

## 測った

| | 前（main） | このブランチ |
| --- | --- | --- |
| 手元 `tools/check.sh`（4 コア、2 回目） | 61 秒（`tests` 58） | 55 秒（`tests` 50・`tests_a` 46・`tests_b` 52）を 2 回 |

CI では 78 → 70 秒ほどの見込み。1 分の内側にはまだ戻らない。これ以上は、確かめを PR ごとから外すかどうか（CPU どうしの対局のテスト、全部の話を歩くテスト）を決める必要があり、`docs/code-health.md` に候補を書いた。

## 確かめたこと

- `tools/check.sh godot` が通る（2 回）。
- `tools/check.sh --full --part=rest godot` が通り、`autoplay_ui` で形の違う話を通している。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxb2fWM9VPrXW8JPiz
