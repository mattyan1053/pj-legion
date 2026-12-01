title: 変身の兆しの粒を薄くする（兵が見えるように）
**人間に見た目を確かめてほしい PR**: 変身の兆し（HP が半分を切った夜の民から立ちのぼる夜色の粒）の濃さ。exe は CI の `windows` の成果物 `pj-legion-windows`。

## 何を

人間の 12/1 の感想（Issue #46）「兆し: 前よりはだいぶ良いけど、ちょっとエフェクトが濃いな......兵がよく見えないくらいになってる」への直し（#728 の粒）。
`game/omen_motes.gd` の `night` だけを変えた（残骸の直る兆しの真鍮色の粒はそのまま）。

- 明るい粒: 40 → 20 個、大きさ 0.19 → 0.15、濃さを 1.0 → 0.9・0.8。
- 暗い煙の筋: 26 → 14 本、大きさ 0.42 → 0.36、濃さを 0.55・0.35 → 0.38・0.22。
- 粒の出る輪を、体の輪郭の少し外へ（半径 0.36 → 0.42、内側 75% → 90%）。体の前に重なる粒が減る。
- 2 層の作り（明るい駒・雪の盤でも、暗い駒・夜の盤でも目に入る）と、手前の駒に隠れない描き方はそのまま。

## 前と後（兵に寄った絵。左が前、右が後）

平地・ソーサラー（暗い駒）
![shift_sign_dark_close](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/153b0e9/shift_sign_dark_close.jpg)
雪の峠・パラディン（白い駒）
![shift_sign_snow_close](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/153b0e9/shift_sign_snow_close.jpg)
夜の森・パラディン
![shift_sign_night_close](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/153b0e9/shift_sign_night_close.jpg)
変身の兆しと駒の情報
![shift_sign_close](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/153b0e9/shift_sign_close.jpg)

引いた絵（夜の森で、手前に味方が立って重なる）
![shift_sign_behind](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/153b0e9/shift_sign_behind.jpg)

コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてほしい。まだ濃い・薄すぎるなら、`NIGHT_MOTES`・`NIGHT_WISPS` の数で寄せる。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPn1Ebg6QQ8AQw7xD9a6
