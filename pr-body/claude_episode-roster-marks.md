title: 話の一覧の下の欄を額と印に、物語選択の小見出しを外す
**人間に見た目を確かめてほしい PR** です。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。絵はコンテナのソフトウェア描画なので、最終の見え方は exe で。

## 前と後

話の一覧の下の欄（前: 「雇える兵種: …　持ち物: …　コスト上限: 22」の文）:
![before_story_list_items](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94-2/before_story_list_items.jpg)
![story_list_items](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94-2/story_list_items.jpg)
![story_list](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94-2/story_list.jpg)

物語選択（前: 題の下に「物語選択」、カードに「軍: MILITARY」）:
![before_story_campaigns](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94-2/before_story_campaigns.jpg)
![story_campaigns](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94-2/story_campaigns.jpg)

## 比べた案

- **案 A（採った）**: 1 つの欄の中に、小さな見出し「雇える兵」「持ち物」「コスト上限」で 3 つに分け、兵の額（縁は国の色・右下に役割の印）、持ち物の印、コストの宝石と大きな数を 1 行に。額と印は乗せると名前。
- 案 B（採らなかった）: 3 つを別々の額縁にして、上の縁に明朝の札。飾りは増えるが、持ち物が全部（10 個）そろうと持ち物の額だけが大きく伸び、枠の大きさを中身で変えない決まりと合わない。額縁が 3 つ並ぶと、上のカードの列と競る。

![plan_b_mock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c89e94-2/plan_b_mock.jpg)

（案 B の絵は、案 A の絵の上に描いた下書き）

## 変えたこと

- `game/episode_list_screen.gd`: 下の欄を文から額・印・宝石に。欄は決まった大きさ（`NOTE_SIZE`）で `Steady.mark`。
- `game/campaign_list_screen.gd`: 小見出し「物語選択」を外した。カードの「軍: MILITARY」を、国の紋 + 軍の名前（国の色）に。
- テスト: どの物語も全部クリアしたところで、解放した兵・持ち物・コスト上限を全部並べ、欄に収まる（`tests/game/test_episode_data.gd`。前の「文が欄の幅で折り返す」検査の置き換え）。
- 文書 `docs/story.md`。

## exe で見てほしい所

- 下の欄の兵の額と持ち物の印が、何か分かるか（乗せると名前が出る）。小さすぎないか。
- 物語のカードの紋と軍の名前の行。

見送ったもの: カードの「クリア報酬: …」も文のまま（カードの中の作りが変わるので、この PR では触っていない）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
