title: 解放の窓の札を要点だけにし、乗せると裏返して詳しく読めるようにする
**人間に見た目を確かめてほしい PR** です。exe は CI の `windows` の成果物 `pj-legion-windows` から。
見てほしい所: ストーリーの話を初めてクリアしたときの解放の窓。札の表の読む量と、札にマウスを乗せたときの裏返り。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

## 何をしたか

#710 で作った解放の窓は、札の下にスキルの細かい決まりまで 6 行ほど並び、4 枚並ぶと読む量が多かった（メインの判断。人間は未確認）。

- 札の表は **絵・種類・名前と、1〜2 行の要点**だけにした。
  - 兵: 役割とスキルの名前（「回復　スキル「アドレナリン注射」」）
  - 持ち物: 効果（「森歩き」「防御 +2」など）
  - 軍略: 効果の 1 文（もともと 2 行に収まる）
  - コスト上限: 上がった量
- 長い説明（スキルの中身と役割の説明、持ち物の特性の説明）は、**札にマウスを乗せると札が裏返って**読める。離すと表へ。札の大きさは変わらない。
  詳しい説明のある札だけ、右下に小さく「詳細 ▸」。
- 検査（`tests/game/test_unlock_window.gd`）: 全部の話の知らせで、表の要点は 2 行（`POINT_LINES`）、裏は 9 行（`TEXT_LINES`）まで。裏返しても札の大きさが同じこと。
- 撮る道具に `story_unlock_detail`（裏返したところ）。文書は `docs/story.md` の「解放」。

## 前と後

前（main）:

![before_unlock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ca36631/before_unlock.jpg)
![before_item_unlock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ca36631/before_item_unlock.jpg)

後（表 / 衛生兵に乗せて裏返したところ / 持ち物）:

![after_unlock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ca36631/after_unlock.jpg)
![after_unlock_detail](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ca36631/after_unlock_detail.jpg)
![after_item_unlock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/ca36631/after_item_unlock.jpg)

## 自分で決めたこと

- 詳しく読む手段は「乗せる」だけにした（クリックは窓を送るので、クリックで裏返すと送りと取り合う）。
- 「詳細 ▸」は操作の案内文にしない（`docs/wording.md`）。駒の情報の「詳細」と同じ語。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQ6ZgnEcmU7WS6uxy
