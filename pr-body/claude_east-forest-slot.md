title: 物語の一覧に番外の 2 つ目（東の森）の置き場を足す

**人間に見た目を確かめてほしい PR です。** 物語を選ぶ場面の並べ方が変わります（番外は本編の右に小さいカードで縦に並ぶ）。
exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

![story_campaigns](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/7da0716/story_campaigns.jpg)
![story_campaigns_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/7da0716/story_campaigns_keys.jpg)

## 何をしたか

Issue #49 の 12/5「続きの置き場として番外を 2 つ足す」の入れ物。騎士領の番外「東の森」と、連邦の番外「北の兆し」が同じ仕組みを使う。

- 物語のファイルの `[campaign]` に 2 つのキーを足した（どちらも無くてよい）。
  - `side_of = <本編の id>`: 番外。物語を選ぶ場面で、本編のカードの右に小さいカードで縦に並ぶ（3 つまで）。
  - `after = <物語の id>`: 開く条件。その物語の話を全部クリアするまで「未解放: 本編のクリアで開く」で押せない。
- 開くかどうかは記録に書かず、クリアの記録からその場で求める（`Story.is_open`）。番外を足す前のセーブデータもそのまま読める（テストあり）。
  確かめ用の解放（F5）の間は条件を見ない。通しの点検（story の長い道）は、物語を選ぶ前に F5 を押すように替えた。
- `game/story/east_forest/`（番外　東の森。騎士領）を、話の無い「準備中」で置いた。`after = fantasy`（骨組みに解放の条件が無いので、騎士領の本編のクリア後）。話は次の PR。
- 縫い代の見回りに `side_of = military` を足した（右の列へ移る）。開く条件は付けていない（いまのまま最初から選べる）。
- 会話の曲の組（`STORY_TALKS`）に `east_forest` を足した（騎士領と同じ古典派）。

## 自分で決めたこと

- 4 枚を同じ大きさで横に並べると 1280 の幅を越えるので、番外だけ小さいカードにした。小さいカードは、将の顔・名前・軍・状態。紹介の 1 行は乗せたときの説明に回した。
  「部隊編成」の帯は、カードの右の縁に縦につなげた。3 つ目の番外（北の兆し）まで同じ列に収まる。
- 未解放の状態の文は、言葉の決まりの「状態は名詞で、理由は『: 』のあと」に合わせて「未解放: 本編のクリアで開く」。

## 北の兆しのセッションへ

`story.txt` の `[campaign]` に `side_of = military` と（開く条件を付けるなら）`after = <id>` を書き、`order = 5`、`game/sound_catalog.gd` の `STORY_TALKS` に物語の id を足す。
`tests/game/test_episode_data.gd` の `test_story_folders_are_found_in_order` は頭の 4 つだけを見る形にしてある。

## 検査

- `tools/check.sh godot`: OK（手元 53 秒）
- 足したテスト: `tests/game/test_side_stories.gd`（開く条件・F5・古いセーブ・書き間違い・場面の並び）

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmyEvxPmEcXJArnATT4
