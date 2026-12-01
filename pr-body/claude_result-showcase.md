title: 決着の画面に見せ場: 勝ちは金の光の筋と輪、負けは重く落ちる見出し
**人間に見た目を確かめてほしい PR**です。exe は、この PR の CI `windows` の成果物 `pj-legion-windows`。CPU に勝つ・負ける（対戦モード）か、ストーリーの話を勝つ・負けると出ます。絵はコンテナのソフトウェア描画で、実機の光の強さ・動きの速さは exe で見てください。

見てほしい所:
- VICTORY が止まった瞬間の光の輪とひらめき、回る光の筋、字の上を横切る光が「華」になっているか（うるさくないか）
- DEFEAT が上から落ちて止まり、揺れと重い音（`hit_slam`）が来るのが、負けの重さとして合っているか
- 見出しが真ん中に留まる時間を 0.9 → 1.25 秒に延ばした（戦績が出るのは 0.35 秒遅くなる。クリックで飛ばせるのは同じ）

## なにを変えたか

11/30 夜の「華がない」の目で画面を見直した仕事の 1 つ目（決着の見せ場がいちばん華の要る所）。前の決着の画面は、見出しが 0.9 秒で上へ退き、後ろの光も薄く、すぐに戦績とボタンの並びになっていた。

- **勝ち**: 見出しが止まったところで、見出しの真ん中から光の輪が 2 重に広がって消え、白いひらめき。見出しの色の細い光の筋（14 本）がゆっくり回りだし、見出しが上へ退いたあとも薄く後ろに残る。VICTORY はタイトルの題字と同じ彫った金（`title_gold.gdshader`）にし、斜めの光が 1 度だけ左から右へ横切る。人どうしの「〜 の勝ち」も輪と筋は出る（色は陣営の色）。
- **負け**: DEFEAT が上から重く落ちて止まり、小さく揺れて、冷たい色の輪が 1 つ広がる。光の筋とひらめきは出さない（灰の粒と沈んだ藍は前のまま）。
- 引き分けは何も足していない。
- 絵は使わず、`game/result_burst.gd` で描く。時刻は `result_base.gd` の調整値。

## 前と後

前（main）: 勝ち / 負け / 見出しの瞬間

![before_victory](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/before_victory.jpg)
![before_defeat](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/before_defeat.jpg)
![before_headline](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/before_headline.jpg)

後: 見出しが止まった瞬間（勝ち 0.62 秒 / 負け 0.5 秒）

![after_victory_burst](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/after_victory_burst.jpg)
![after_defeat_burst](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/after_defeat_burst.jpg)

後: 出そろったところ（勝ちは光の筋が見出しの後ろに残る）

![after_victory](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/after_victory.jpg)
![after_defeat](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2dd588d/after_defeat.jpg)

## 検査

- `tools/check.sh godot` が通る（85 秒）。
- スクリーンショットの場面を 2 つ足した（`result_victory_burst`、`result_defeat_burst`）。見出しを留める時間を延ばしたので、`result_stats`・`result_mvp` の止める秒も 0.4 秒ずらした。
- 文書: `docs/result-screen.md`（「見出しの後ろの見せ場」）、`docs/sound.md`（`hit_slam`）。

Issue #46

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwqeDVmTDoGYuWB6t7
