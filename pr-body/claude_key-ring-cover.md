title: キーの金の枠: 窓が開いている間は、後ろの画面の枠を出さない
**人間に見た目を確かめてほしい PR**: タイトルで矢印で「クレジット」を選んで Enter → 窓に金の枠が重ならないこと、閉じると「クレジット」に枠が戻ること。exe は CI の `windows` の成果物 `pj-legion-windows`。下の絵はコンテナで撮ったもので、Windows の実機とは描画が違う。

## 見つけた不具合

キーボードで選んでいるものの金の枠（`KeyRing`）は、いちばん上に描く作り（`top_level`・`z_index` 50）なので、
**同じ層に置いた窓の上にも、後ろの画面の枠が重なって見えた**。タイトルで「クレジット」をキーで選んで開くと、クレジットの窓の真ん中に、空の金の枠が浮く。
別の層の窓（終了の確かめ）では、幕の下に暗くなった枠が見えていて、窓の中の枠と 2 つ光っていた。

| 前（main） | 後 | 閉じたあと |
| --- | --- | --- |
| ![credits_before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/1d24c864/credits_before.png) | ![credits_after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/1d24c864/credits_after.png) | ![credits_closed](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/1d24c864/credits_closed.png) |

## 直したこと

- 窓の土台（`game/window_base.gd`）を継ぐ窓は、木に入ると印の組（`KeyRing.COVER`）に入る。
  金の枠は、自分の囲むものの外に、見えている印の窓があれば出さない（`game/key_ring.gd`）。
- 隠すだけで、選びはそのまま。窓を閉じると枠が戻る（窓のあとで「選ぶ先が消える」ことはない）。窓の中で選んでいるものの枠は出す。
- 窓の土台を継ぐもの: 確かめ・クレジット・駒の情報・部隊の中身・初期配置・捨てる札・山札・主人公の名前・対戦設定のパネル。
  どれも開いている間は後ろの画面がキーを受けないので、後ろの枠は出ていても押せなかった（見た目だけの不具合）。
- `docs/keyboard.md` の「決まり」に 1 行足した。

## テスト

- `tests/game/test_key_nav.gd` の `test_the_ring_hides_behind_an_open_window`: ボタンを選んだ画面と同じ層でクレジットの窓を開くと枠が消え、窓の中の枠は出て、閉じると前の選びと枠が戻る。
  直す前のコードでは「窓が開いている間も、後ろの画面の枠が出ている」で落ちることを確かめた。
- `tools/check.sh` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmztLXiGgy8whuvpYXu
