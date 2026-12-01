title: 4:3 の窓で、話の一覧と軍選択の下が空かないように
**人間に見た目を確かめてほしい PR** です。4:3（1024×768 など）の窓で、話の一覧と部隊編成の軍選択を見てください。16:9 の見た目は変わりません。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後（1024×768）

前（中身が上に寄り、下の 3 分の 1 が空く）:
![before_story_list_4x3](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9af21ee/before_story_list_4x3.jpg)
![before_deck_army_4x3](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9af21ee/before_deck_army_4x3.jpg)

後:
![story_list_4x3](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9af21ee/story_list_4x3.jpg)
![deck_army_4x3](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9af21ee/deck_army_4x3.jpg)

## 比べた案

- **案 A（採った）**: 増えた高さを、その画面の絵に使う。話の一覧は縮図（その話のマップの絵）を高くし（増えた高さの 6 割、150 まで）、下の欄とボタンを画面の下へ。軍選択は、軍のカードの並びを大きく見せる（4:3 で 1.25 倍）。
- 案 B（採らなかった）: 縦長のときは話のカードを 2 段に並べ替える。並びの決まり（横に 1 段で送る、キーの左右で選ぶ）が窓の形で替わり、話が少ないうちは 2 段目が空く。

![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9af21ee/plan_b_mock.jpg)

（案 B の絵は、前の絵を切り貼りした下書き）

## 変えたこと

- `game/episode_list_screen.gd`（`TALL_MAP_SHARE`・`TALL_MAP_MAX`）、`game/deck_screen/deck_list_actions.gd`（`ARMY_TALL_GROW`）。どちらも場面を開いたときの窓の高さで決める（開いたまま窓の大きさを変えても並べ直さない）。
- 文書 `docs/screen-size.md`。

## exe で見てほしい所

- 4:3 の窓で、軍選択のカードを大きく見せたぶん、字がぼやけないか（並びごと拡大している）。ぼやけるなら、額と札の顔だけを大きくする形に替える。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
