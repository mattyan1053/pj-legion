title: 撮る道具の作れない場面を直し、全部の場面を確かめる入口を足す
`docs/code-health.md`（5 回目。#766）の「直す順」の 5（見つけたものの 8）。ゲームのふるまいは変えない（撮る道具と文書だけ）。

## 直した場面

全部の場面（312）を撮らずに作ってみて、作れなかった・止まったものを直した。

| 場面 | 何が起きていたか | 直し方 |
| --- | --- | --- |
| `ult`・`info_status` | 必殺技が使える局面を待つが、手札の決まり（既定で入）では必殺技が必殺の札に替わり、いつまでも来ない | 手札なしの対戦で作る（`ult_assault` などと同じ） |
| `cpu_watch` | 番を終えると捨てる札の窓が開いて時間が止まり（`Engine.time_scale` が 0）、0.4 秒待つ所で止まったまま | 手札なしの対戦で作る |
| `story_rout_start`・`story_rout_wide` | 「岩山の掃討」の盤の前の会話に選択肢が足され、会話を飛ばす所が答えを待って止まったまま | 対戦へ飛ばす所（`_sortie_to_battle`）でも、出撃準備へ飛ばす所と同じく 1 つ目の答えを選ぶ |
| `story_rout_wide` | 対戦ルールの知らせが、引いた盤の真ん中に重なる | 撮る前に知らせを閉じる |
| `story_talk_narration` | 「尾根の小道」の地の文が、出撃準備のあとの会話から、頭の会話（峠の朝）へ移った | 頭の会話で撮る |
| `story_boss_mvp` | 「峠の番人」に敵の第 2 波が足され、どの種でも人の側が敵の駒を撃つので、「敵の駒にダメージを与えずに勝つ」が来ない（連邦の中ボスの話でも同じ） | その条件を外し、中ボスを倒して勝ったリザルトにした（説明も直した）。MVP が中ボスへのダメージで決まる絵ではなくなった |

## 全部の場面を確かめる入口

`tools/shots_dry_all.sh godot [--jobs=<数>] [場面,…]`（手で回す）。場面を CPU の数のまとまりに分けて、撮らずに作るだけを並べて回し、
作れなかった場面と、**止まった場面**（5 分進まない。`STALL` で変える）を名前で出す。止まった場面は打ち切って、そのまとまりの残りから続ける。
手元の 4 コアで 312 場面が 526 秒。長いので PR ごとの検査にも `--full` にも入れない（`check.sh` は変えていない）。`docs/screenshots.md` に使い方とよくある原因を書いた。

## 確かめたこと

- `tools/shots_dry_all.sh godot`: 312 場面が全部作れた。
- `tools/check.sh godot` が通る。
- 直した場面を撮って見た（下）。

![ult](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2bb0f35/ult.jpg)
![info_status](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2bb0f35/info_status.jpg)
![cpu_watch](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2bb0f35/cpu_watch.jpg)
![story_rout_wide](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2bb0f35/story_rout_wide.jpg)
![story_boss_mvp](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2bb0f35/story_boss_mvp.jpg)
![story_talk_narration](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2bb0f35/story_talk_narration.jpg)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzS6CjNqqt3Pnk6koz
