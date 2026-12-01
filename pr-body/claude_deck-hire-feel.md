title: 部隊編成の手応え: 雇う・持たせると行が光って弾み、それぞれの音が鳴る
**人間に見た目を確かめてほしい PR**です。exe は、この PR の CI `windows` の成果物 `pj-legion-windows`。部隊編成で兵を雇う・持ち物の「＋」を押すと出ます。動きと音の PR なので、止めた絵ではほとんど分かりません（下の絵は、雇った直後のコマ。光はほぼ戻ったところ）。音はコンテナでは聴いていません。

見てほしい所:
- 雇った兵の行が真鍮に光って小さく弾む（0.32 秒）のが、雇った手応えになっているか
- 音: 雇う = 鎧の当たる音、持たせる = 刃を収める音、外す・持ち物を減らす = 戻すときの布の音。大きさ（ボタンのクリックより少し控えめにした）
- 枠の大きさは変えていない（拡大と色だけ）

## なにを変えたか

11/30 夜の「華がない」の目で画面を見直した仕事の 3 つ目（兵を雇う・持ち物を付ける手応え）。前は、どのボタンも同じクリックの音で、部隊の行が増えるだけだった。

- 雇える兵の札を押す → 部隊の最後に入った行が光って弾む。音は `deck_hire`（`bfh1_metal_hit_01`。いまある素材）。
- 持ち物の「＋」→ 選んでいる兵の行と、その持ち物の行が光る。音は `deck_equip`（`blade_01`。いまある素材）。
- 「外す」・持ち物の「−」は `ui_back`。
- 素材は足していない（いまある効果音の組み合わせ）。

## 前と後

前（main）/ 後（雇った直後）

![before_deck_built](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/7f9aaf1/before_deck_built.jpg)
![after_deck_hire_pop](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/7f9aaf1/after_deck_hire_pop.jpg)

## 検査

- `tools/check.sh godot` が通る。
- スクリーンショットの場面 `deck_hire_pop` を足した。
- 文書: `docs/deck-screen.md`、`docs/sound.md`。

Issue #46

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwqeDVmTDoGYuWB6t7
