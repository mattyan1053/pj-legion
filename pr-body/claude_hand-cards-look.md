**人間に見た目を確かめてほしい PR です。** exe は CI の `windows` の成果物 `pj-legion-windows`。見てほしい所: 手札の帯と右下の必殺の欄の札の顔、札に乗せたときの持ち上がり、**札を使ったときの演出**（札が手もとから相手の兵へ飛んで弾ける。相手の札は画面の上から飛んでくる。必殺の札は画面の真ん中で大きく開き、強い知らせと光）、部隊編成の山の窓。コンテナの描画は実機と違うので、最終の見え方と動きは exe で（演出は静止画に写らない）。

前 / 後（部隊編成の山の窓）

![before_deck_pile_window](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-710/572254e/before_deck_pile_window.jpg)
![deck_pile_window](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-710/572254e/deck_pile_window.jpg)

前 / 後（対戦の手札の帯。後は、右下に必殺の欄）

![before_hand_target](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-710/572254e/before_hand_target.jpg)
![hand_target](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-710/572254e/hand_target.jpg)
![hand_special](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-710/572254e/hand_special.jpg)

人間の言葉（Issue #47 の 11/30 夜）「手札はルールもそうだけど見た目もかなりシンプルでしょぼかった」を受けて。絵は描かず、スクリプトで描く。

- 札の顔（`game/card_face.gd`）: 地と枠（共通は水色、軍の札は軍の色と左上に軍の紋、必殺の札は金の二重の枠と光の筋）、札ごとの印（押す・引く・入れ替え・跳ぶ・結び目・札の束・破る・爆ぜる・土嚢・階級章・照準・盾・光・兵が加わる・聖域。`game/card_looks.gd` の `glyph_of`・`draw_glyph`）、名前。欄の大きさで並べ方を替える（横長で幅があれば印を左、狭ければ印を隅に小さく、縦長なら印を上）
- 手札の帯・必殺の欄・山の窓が同じ顔を使う。乗せると縁が明るくなり持ち上がる。選んだ札は金の光の輪。山の窓は、山に入れた札だけを明るく
- 札を使った演出（`game/battle_hud/hud_hand.gd` の `fly_card`、`game/battle_playback/playback_skills.gd`）: 札の顔が手もと（相手なら画面の上）から相手の兵・マス（相手を選ばない札は画面の真ん中）へ飛び、弾けてから効果を再生（同時に動かさない）。カメラが寄っても行き先を追う。必殺の札は真ん中で開いて見せてから飛ぶ。速さは Engine.time_scale に従い、リプレイも同じ道
- 集計の道具: `--list=1` の `CARDS` 行に必殺の札も出す
- 枠の大きさは変えていない（Steady の検査と、文があふれる検査が通る）。テスト `tests/game/test_card_flight.gd`（飛び終えると札が残らない・動く行き先に着く）
- 検査: tools/check.sh 通過

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxvLXW4C5BnEn8R4A5
