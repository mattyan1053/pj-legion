**人間に見た目を確かめてほしい PR**: 番の終わりに捨てる札を選ぶ窓。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

## 変えたこと

通しの点検（Issue #46 のコメント）の「番の終わりに捨てる窓: 札が文字のボタンで、手札の帯（縦長の札の顔）と見た目が違う。下の説明の枠は、札に乗せるまで空のまま」を直す。

- 札を、手札の帯と同じ縦長の札（`CardFace`、96×134）で 1 列に並べる。多いときは重ねて詰める（10 枚まで。並べる所の幅は変えない）。
- 乗せた札は少し持ち上がり、選んだ札（捨てる札）はもっと持ち上がって、赤い「破棄」の帯が付く（名前は読める）。
- 下の説明の枠は空のまま出さない: 乗せた札 → 無ければ最後に選んだ札 → それも無ければ最初の札。
- 窓の板は 640×440 の決まった大きさ（前は 640×360）。札を並べる所に `Steady` の印。

| 前 | 後 |
| --- | --- |
| ![discard-before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/d5cd6e6/discard-before.jpg) | ![discard-after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/d5cd6e6/discard-after.jpg) |

（後の絵は「押し出し」を 1 枚選んだところ）

## テスト

- `tests/game/test_steady_frames.gd` に `test_discard_window_keeps_its_size`: 札 4・6・10・14 枚で窓の板が決まった大きさ、札が並べる所と窓からはみ出さない、説明の枠が乗せる前から空でない。窓の高さを縮めると落ちることを見た。
- `tools/check.sh godot`

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmweitHJ1Av1u8Gnvq2
