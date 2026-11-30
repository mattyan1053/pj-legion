#707（リプレイの曲）のマージのあとに付いた Codex の指摘（P2、`screen_replay.gd`）への直し。

- リプレイでターンの頭へ飛んだとき、終盤の曲にするかを、飛んだ先の盤だけで決めていた。将が半分を切ったあと治って半分より上に戻ると、その先へ飛んだときに対戦の曲へ戻ってしまい、続けて見たときと曲が違った。
- 飛ぶときの当て直し（`_seek`）を `apply_prefix`（static）に分け、始めの盤を含めて、当て直す間に 1 度でも終盤の条件を越えたかを返すようにした。対戦の間の曲（`_update_climax`）が、越えたら戻さないのと同じ決め方。
- テスト `tests/game/test_replay_climax.gd`: 将が半分を切った盤で、衛生兵が将を治して半分より上へ戻す 1 手のあとも終盤のまま（治したあとの盤だけなら終盤でないことも確かめる）。半分を切らなければ対戦の曲のまま。
- 文書: `docs/battle-view.md` の「リプレイ」の曲の行。

`tools/check.sh godot` は通った。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzCqjbop4kszz5fX12
