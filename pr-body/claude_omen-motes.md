**人間に見た目を確かめてほしい PR**: 変身の兆しの粒。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で（特に、粒が多すぎてうるさくないか）。

## 変えたこと

通しの点検（Issue #46 のコメント）の「変身の兆しの粒は、白いパラディンの上で夜色の粒が薄い」「番外 6 話の兆しの場面は、手前の味方が長に重なって見えにくい」を直す。機械の「直る」の粒（真鍮色）は変えない。

- 夜色の兆しを 2 層にした（`OmenMotes.night`）:
  - **暗い煙の筋**: 夜の深い紫の、大きく柔らかい粒。明るい駒・雪の盤の上で効く。
  - **縁の暗い明るい粒**: 芯が明るく、縁が暗い丸。暗い駒・夜の盤の上でも、明るい駒の上でも形が切れる。数を増やした（1 マスで 48 → 40 粒 + 煙 26）。
  - どちらも、体の輪郭（駒のまわりの輪の面、高さの 8 割）から出て立ちのぼる（前は体の中の球から）。
- **手前の駒に隠れない**: 明るい粒は、いつも手前に描く（深さを見ない）。長の真下のマスから攻めた味方が、兆しを隠していた。配置やカメラは変えていない（話の勝率に触らない。どの話・どの向きでも効く）。
- 撮る場面を 4 つ足した: `shift_sign_dark`（ソーサラー）、`shift_sign_night`（夜の森の盤）、`shift_sign_snow`（雪の峠の盤）、`shift_sign_behind`（夜の森で、長の手前に味方）。

左が前、右が後（上から: 明るい駒・暗い駒・夜の盤・雪の盤）

![omen-four-boards](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/3cc3139/omen-four-boards.jpg)

長の手前のマスに味方が立つ（左が前、右が後）

![omen-behind-ally](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/3cc3139/omen-behind-ally.jpg)

画面の全体（後）

![omen-after-full](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/3cc3139/omen-after-full.jpg)

## テスト

- `tools/check.sh godot`、足した場面の `--shots … --dry-run`。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmweitHJ1Av1u8Gnvq2
