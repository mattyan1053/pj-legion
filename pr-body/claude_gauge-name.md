## 変えたこと

通しの点検（Issue #46 のコメント）が「予測のパネルは『必殺技のゲージ』、手札ありの下の帯は『必殺のゲージ』」と言っていたので、画面の呼び方を **「必殺のゲージ」** にそろえた。

- 手札ありの対戦では必殺技が必殺の札に替わるので、どちらのモードでも合う「必殺の」を取った（手札のあり・なしで呼び分けない）。
- `docs/wording.md` の用語の表に 1 行足した（使わない言葉: 必殺技のゲージ、必殺ゲージ）。

| 鍵 | 前 | 後 |
| --- | --- | --- |
| `battle.forecast.gauge` | 必殺技のゲージ 40% → 60% | 必殺のゲージ 40% → 60% |
| `battle.log.start_gauge` | 青の必殺技のゲージは 60% から | 青の必殺のゲージは 60% から |
| `setup.side.first_gauge` | 先手: 必殺技のゲージ | 先手: 必殺のゲージ |
| `sign.brim.summary` | 必殺技のゲージが 2 倍の速さでたまる | 必殺のゲージが 2 倍の速さでたまる |

文書の中の、しくみを説明する「必殺技のゲージ」（コードの呼び名）はそのまま。画面の文を引いている 2 か所（`battle-log.md`・`battle-view.md`）だけ直した。

## テスト

- `tests/game/test_text.gd` に `test_texts_call_the_gauge_one_name`（表の文が「必殺技のゲージ」「必殺ゲージ」と言わない）。
- `tools/check.sh godot`

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmweitHJ1Av1u8Gnvq2
