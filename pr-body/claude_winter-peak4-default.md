title: 「冬」の既定を山4 にし、山3 を聴き比べの組から外す
**人間に聴いて確かめてほしい PR**（exe は CI の `windows` の成果物 `pj-legion-windows`）。
オプションの「BGM の組」を「編曲」にし、「編曲の版」が「冬」（＝山4）になっていることを見てほしい。曲そのものは前の山4 と同じファイル（作り直していない）。

## 変えたこと

Issue #46 の 12/1 の人間の決定「山４いいんじゃない？これでいこう」「『冬』の既定は山4」を受けて:

- 編曲の版を **冬（山4。既定）/ 夏 / 旧夏** の 3 つに。山3（`winter_peak3.ogg`、1.8 MB）は外した（作り直し方は `assets/audio/classical/README.md`。ogg はコミット 2793c4c にある）。
- 選択肢の名前は、冬が 1 つになったので「山4」→「冬」。説明の文も合わせた。
- 前の設定を読み替える（`settings.gd` の版 2 → 3）: 山3 → 冬（山4）、山4 → 冬、夏 → 夏、旧夏 → 旧夏。
- 中ボス（`battle_boss`）が「夏」なのは前のまま。
- `docs/sound.md`・`docs/system-menu.md`・`assets/audio/classical/README.md`・`tools/classical_bgm/build.sh`（既定で作る版）を合わせた。

## 確かめたこと

- `tools/check.sh godot` が通る。版 2 の設定ファイルの読み替え（0→0, 1→0, 2→1, 3→2）と、いまの版を読み替えないことをテストに足した。
- exe の音は 1.8 MB 減る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmykrnNHkPXrBKkPhye
