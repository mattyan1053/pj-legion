**人間に見た目を確かめてほしい PR です。** exe は CI の `windows` の成果物 `pj-legion-windows`。見てほしい所: 手札が「カードゲームの手札」に見えるか（縦長の札が扇に並ぶ・乗せた札が持ち上がり、その上に説明）、札ごとの絵で見分けが付くか、右下の必殺の札（使えるときに光る・使うと裏返る）、部隊編成の山の窓。コンテナの描画は実機と違うので、最終の見え方は exe で。

前 / 後（部隊編成の山の窓）

![before_deck_pile_window](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-712/fb9b4d3/before_deck_pile_window.jpg)
![deck_pile_window](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-712/fb9b4d3/deck_pile_window.jpg)

前 / 後（対戦。右下が必殺の札）

![before_hand_special](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-712/fb9b4d3/before_hand_special.jpg)
![hand_special](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-712/fb9b4d3/hand_special.jpg)

手札が多いとき（重ねて全部並べる。3 枚目に乗せている）と、ふつうのとき

![hand_many](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-712/fb9b4d3/hand_many.jpg)
![hand](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-712/fb9b4d3/hand.jpg)

メインから届いた感想（前の PR の絵が「まだ横長のボタンの並びに見える」）を受けた 2 段目。絵は描かず、スクリプトで描く。

- 札を縦長のカードに（`game/card_face.gd`）: 上に大きな絵、下に名前。共通は水色の地、軍の札は軍の色の地模様と紋、必殺の札は金の二重の縁と光の筋。名前は札の幅に収まるまで字を詰める
- 札ごとの絵（`game/card_art.gd`。35 枚それぞれ）: 押し出し＝押される敵兵と矢印、砲撃＝弾道と爆ぜ、土嚢＝積んだ袋、名乗り＝旗、縫い留め＝針と糸、星落とし＝流れ星、など。前の小さな印（`card_looks.gd` の `glyph_of`）は外した
- 手札の帯: 持っている枚数だけを少し重ねて扇のように並べる（空の欄と送るボタンは無くした。12 枚まで、多いほど重ねを詰める）。乗せた札は持ち上がって大きくなり、その上に説明。札は帯の上の縁から立つ（Steady の `let_out`）。帯の枠の大きさは変わらない
- 必殺の欄: 縦長の札 3 枚。使えるときは金に光り、足りないときは暗く、使った札は裏返る（`Battle.specials_used` を足した。手札が入の対戦だけ）
- 部隊編成の山の窓: 同じ札を 3 段（共通・軍・必殺）に並べ、入れた札を明るく光らせる
- 守ったこと: 枠の大きさ（Steady の検査）、文があふれない、リプレイの間は帯と必殺の欄を隠す、3 つの画面の大きさで重ならない（`tests/game/test_hud_overlap.gd`）。どの札の名前もどの大きさの札にも収まる（`tests/game/test_card_flight.gd`）
- 検査: tools/check.sh 通過

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxvLXW4C5BnEn8R4A5
