title: キーボードだけで操作: タイトル・オプション・システムメニュー・窓
**人間に見た目を確かめてほしい PR**: キーボードで選んでいるボタンの金の枠と光。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は実機と違うので、最終の見え方は exe で。

## 何をしたか

キーボードだけで全部の画面を最後まで操作できるようにする仕事（通しの点検 #46 のコメント）の 1 つ目。土台と、タイトルまわりと窓。

- `game/key_nav.gd`: 画面・窓のボタンを、キーボードで選んで押す道具。
  - 矢印: その向きでいちばん近いボタンへ（まっすぐ先を先に。端で止まる）。最初の 1 回で最初のもの。
  - Tab / Shift+Tab: 読む順に次へ・前へ（端で回る）。
  - Enter: 押す（クリックと同じ道。音も同じ）。トグルは入・切、選ぶ欄は並びを開く。スライダーは左右で値を動かす。
  - マウスを動かしたら、キーでの選びをやめる（一覧の画面のカードと同じ）。
  - 選べるのは、見えていて押せるボタンとスライダーだけ。画面にボタンを足せば、何もしなくても選べる。
- `game/key_ring.gd`: 選んでいるものを、乗せたときの見た目にし、金の枠と光で囲む。
- 使う所:
  - タイトル（最初の矢印で「ストーリー」）
  - システムメニュー（項目・確かめ・オプションの画面）
  - 窓の土台 `window_base.gd`（を継ぐ窓すべて: クレジット、確かめ、駒の情報、部隊の中身、初期配置、捨てる札、山札が切れたとき、対戦設定 など）
- 表: `docs/keyboard.md`（画面ごとに、キーボードで行ける・行けない所）。残りの画面は、このあと画面ごとの PR で直す。
- 画面に操作の説明の文は足していない。
- スクリーンショットの場面 `title_keys`・`settings_keys` を足した。

## 絵

タイトルで下の矢印 2 回（「対戦」）:
![title_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c32000/title_keys.jpg)

オプションで、音量のスライダーを選んだところ:
![settings_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/8c32000/settings_keys.jpg)

## exe で見てほしい所

- タイトルで矢印・Tab・Enter。オプションで音量を左右で動かす。Esc のメニューで矢印と Enter。
- 金の枠の太さ・光の強さ。マウスを動かすと消えること。

## テスト

`tests/game/test_key_nav.gd`（近いものの選び方、押す・トグル・スライダー、枠と見た目の戻し、タイトル・システムメニュー・窓）。`tools/check.sh` 通過。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
