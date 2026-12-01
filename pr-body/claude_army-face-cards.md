title: 軍選択の札を、軍の顔が一目で分かる札に（将・兵・軍略・軍の札）
**人間に見た目を確かめてほしい PR** です。部隊編成の「新規編成」で出る軍選択を見てください。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後

前（兵の額の下に、同じことを書いた「シールドトルーパー（前衛）」… の文。札の下が空く）:
![before_deck_army](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fef041e/before_deck_army.jpg)

後:
![deck_army](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fef041e/deck_army.jpg)

## 比べた案

- **案 A（採った）**: 紋と名前・コスト上限の下に、大きな将の額（縁は国の色）と、雇える兵の額を 2×2。その下に小見出し「軍略」で 3 つの印と名前、「軍の札」で手札の軍の札 7 種の顔、いちばん下に必殺技。兵・軍略・札は乗せると名前と文が出る。
- 案 B（採らなかった）: 将を真ん中に大きく、左右に兵を 2 体ずつ、見出しなしで軍略と札を並べる。絵としては派手だが、左右に兵が割れて「どこを見れば分かるか」がぼやけ、軍略と札の並びが何なのかが見出し無しでは分からない。

![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fef041e/plan_b_mock.jpg)

（案 B の絵は、案 A の絵を切り貼りした下書き）

## 変えたこと

- `game/deck_screen/deck_list_actions.gd`: 軍のカードの中身。兵の名前と役割の文の行は外し、額に乗せたときの名前に。カードは決まった大きさ（`ARMY_CARD_HEIGHT`）で `Steady.mark`。軍が 3 つ以上でカードが細くなるときは、中の額と札の顔も同じ割合で小さくする。
- テスト: どの軍のカードも中身がはみ出さず、軍略の印と軍の札の顔の数が軍の表どおり（`tests/game/test_steady_frames.gd`）。
- 文書 `docs/deck-screen.md`。

## exe で見てほしい所

- 札の顔（小さい）と軍略の印が、何か分かるか。乗せたときの名前の出方。
- 4:3（1024×768）で上下が空く件は、別の PR で扱う。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
