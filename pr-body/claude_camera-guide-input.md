title: 対戦の右上の視点の案内を、最後に使った入力に合わせる
Issue #46 の 12/5 のメインの受け取りから。対戦の右上の、視点の動かし方の案内（ドラッグ・ホイール・WASD）を、#859 で入れた `game/input_kind.gd` を使って、最後に使った入力に合わせる。会話の下の案内・解放の窓と同じ考え方。**操作そのものは変えていない**（人間: 「操作も一旦今のままで」）。

## 変えたこと

- マウスなら「ドラッグ 回転　ホイール 拡大　WASD 移動」（いままでどおり）、キーなら「Q・E 回転　R 角度　WASD 移動」。入力を替えたら、そのコマで替わる（`battle_hud.gd` の `_process`）。
  キーで拡大する鍵は無いので、キーの案内に拡大は出さない。
- 2 つの案内を重ねて置き、見せないほうを透明にする（板の幅は長いほう＝マウスの案内で決まり、入力を替えても板が動かない。下のミニマップや、駒のそばのメニューが避ける場所も変わらない）。
- 文: `common.key.qe`（Q・E）、`common.key.r`（R）、`battle.hud.camera.tilt`（角度）。
- 文書: `docs/battle-view.md`（画面に出るもの の右上）、`docs/keyboard.md`（操作の案内の札）。
- 撮る場面 `start_keys`（対戦の始めで、最後の入力がキー）を足した。

## 絵

キーを使ったあと（右上が「Q・E 回転　R 角度　WASD 移動」）:

![start_keys](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/edc5a26/start_keys.jpg)

マウス（いままでどおり。右上が「ドラッグ 回転　ホイール 拡大　WASD 移動」）:

![start](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/edc5a26/start.jpg)

コンテナの描画は Windows の実機と違うので、最終の見え方は exe（CI の `windows` の成果物 `pj-legion-windows`）で。

## 検査

- `tools/check.sh godot` が通る。
- テスト: `tests/game/test_steady_frames.gd` の `test_the_camera_guide_follows_the_last_input`（入力に合わせて替わる／板の大きさが同じ）。見せないほうを隠す（visible）作りにすると、板の幅が 282 → 222 に縮んで落ちることを確かめた。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxXmxQuW9ygHa6iBEc
