title: 番の知らせに軍の紋: 文字の左右に紋が立ち、光が帯を横切る
**人間に見た目を確かめてほしい PR**です。exe は、この PR の CI `windows` の成果物 `pj-legion-windows`。対戦でもストーリーでも、番が替わるたびに出ます。絵はコンテナの描画で、動き（紋が回りながら開く・光が横切る）は止めた 1 コマなので、exe で見てください。

見てほしい所:
- 番が替わる帯の左右に、その番の軍の紋（ベルク連邦の歯車・リュエル騎士領の結晶。国の色）が出て、どちらの番かが色と紋で分かるか
- 紋が小さいところから回りながら開き（0.32 秒）、そのあと光が帯を左から右へ 1 度横切る（0.5 秒）のが、うるさくないか
- 帯が出ている長さは前と同じ（待ち時間は増やしていない）

## なにを変えたか

11/30 夜の「華がない」の目で画面を見直した仕事の 2 つ目（番が替わる所）。前の番の知らせは、陣営の色の帯に文字だけだった。

- 番の知らせ（`BattleHud.show_phase_banner`）は、文字の左右にその番の軍の紋（`game/crest.gd`。物語の一覧や部隊編成と同じ紋）を立て、帯を光が 1 度横切る。
- 中立の番と、軍の分からない番は、紋も光も出さない（いつもの帯）。聖遺物・必殺技・札の知らせは前のまま。
- 呼ぶ側は、番の知らせの 5 か所を `show_banner` から `show_phase_banner`（陣営を渡す）に替えただけ（`battle_playback.gd` の 2 行を含む）。

## 前と後

前（main）

![before_phase_banner](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f611da9/before_phase_banner.jpg)

後

![after_phase_banner](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f611da9/after_phase_banner.jpg)

## 検査

- `tools/check.sh godot` が通る。
- スクリーンショットの場面 `phase_banner`（番が替わった直後の帯）を足した。
- 文書: `docs/ui-theme.md`（画面の中央の知らせ）。

Issue #46

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwqeDVmTDoGYuWB6t7
