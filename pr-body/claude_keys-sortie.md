title: キーボードだけで操作: 出撃準備と初期位置の縮図
**人間に見た目を確かめてほしい PR**: 出撃準備の初期位置の縮図で、キーで動かすマスの金の枠。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は実機と違うので、最終の見え方は exe で。

## 何をしたか

キーボードだけで全部の画面を操作できるようにする仕事の続き（#796・#802・#816・#818）。出撃準備は、これまでキーを Esc しか受けていなかった。

- 出撃準備: 部隊の選択・「部隊編成」・「出撃」・「おまかせ」・駒の札を、矢印・Tab で選び Enter（`key_nav.gd`）。駒の札は Enter で詳しい説明の窓。
- 初期位置の縮図（`deploy_map.gd`。出撃準備と、対戦設定の「初期位置」の窓）: 縮図を選んで Enter で、キーでマスを動かし始める。
  矢印でマス（金の枠）、Enter でそのマスを押す（駒を選ぶ・置く・入れ替える）。Esc は、駒を選んでいればやめ、選んでいなければマスを動かすのをやめる（画面は戻らない）。マウスを動かしたらやめる。
- #818 への Codex の指摘の直し（#818 は直しを積む前にマージされたので、ここに入れた）: 選んでいたものが消えたあとでマウスに持ち替えると、次のキーで消えたものの所を選び直していた。やめたら、選び直しの待ちもやめる。
- 表 `docs/keyboard.md`: 出撃準備を「行ける」に、「盤の縮図（初期位置）」の節を足した。
- スクリーンショットの場面 `story_sortie_keys` を足した。

## 絵

キーで縮図に入り、駒を選んで 1 マス右へ動かしたところ:
![story_sortie_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0d7c704/story_sortie_keys.jpg)

## exe で見てほしい所

- 縮図のマスの金の枠が見やすいか。縮図を囲む枠（選んでいる部品）と、マスの枠が紛れないか。

## テスト

`tests/game/test_key_nav.gd`: 出撃準備で縮図に入り、駒を選んで空いた置けるマスへ置き、Esc でやめて「出撃」まで。消えたものを選んでいたあとの clear。`tools/check.sh` 通過。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
