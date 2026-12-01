title: 決着の画面の行き先: Enter の 1 つを大きく、ほかは下に 1 列
**人間に見た目を確かめてほしい PR** です。決着の画面のボタンの並びを見てください。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後

前（対戦モードで 8 つが同じ形で 2 段。ストーリーで勝ったとき）:
![before_result_victory](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/before_result_victory.jpg)
![before_story_result](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/before_story_result.jpg)

後（対戦モード / 「新しいマップ」を押したところ / ストーリーで勝った / 負けた）:
![result_victory](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/result_victory.jpg)
![result_maps](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/result_maps.jpg)
![story_result](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/story_result.jpg)
![story_defeat](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/story_defeat.jpg)

## 比べた案

- **案 A（採った）**: Enter で選ぶ 1 つだけを上の段に大きく（金。右に明滅する「Enter」の札）、ほかは下の段に同じ大きさで 1 列。「新しいマップ」3 つは 1 つにまとめ、押すと下の段が「戻る・中央平原・迷宮回廊・双子結晶」に替わる。
- 案 B（採らなかった）: 主役を真ん中に置き、左右に 2 つずつ、「詳しい戦績」をその下に。左右に目が散り、主役の左右どちらを見ればよいかが分からない。段の高さも増え、戦績が 5 行のときに下の帯へ近づく。

![plan_a_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/plan_a_mock.jpg)
![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94/plan_b_mock.jpg)

（案の絵は前の絵の上に描いた下書き。案 A の本物は「後」の絵）

## 変えたこと

- `game/result_screen/result_actions.gd`: Enter の行き先を上の段へ、ほかを下の段へ振り分ける。下の「Enter: 〜」の案内の行はやめ、上の段のボタンの中の札に。
- Enter の行き先の決まり（勝った話は「次へ」、負けた話は「同じマップで再戦」、対戦モードは「マップ選択へ」）は変えていない。前に「良い」と言われた負けたときの台詞の板と、表の詳しい戦績もそのまま。
- ボタンの親を替えると、音と手応えの付け直しで同じつなぎが 2 度になっていたので、`game/sound.gd`・`game/ui_feel.gd` を 1 度だけ付けるように。
- テスト `tests/game/test_result_actions.gd`（対戦モードの下の段が 1024 幅に収まる、ストーリーの勝ち負けで上の段が替わっても段の高さが動かない、「新しいマップ」で下の段が替わる）。撮る場面 `result_maps`。
- 文書 `docs/result-screen.md`。

## exe で見てほしい所

- 上の段の大きいボタンと「Enter」の札が、押すものとして一目で分かるか。
- 「新しいマップ」を押して下の段が替わる動きが、分かりにくくないか（右クリックでは戻らない。「戻る」で戻る）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
