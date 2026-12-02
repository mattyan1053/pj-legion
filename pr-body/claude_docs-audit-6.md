title: 文書の棚卸し（12/1 の 80 本のあと）
12/1 に main へ入った 80 本ほど（#767〜#844）のあとで、`docs/` と `README.md` をいまのコードとテストに照らして直した。ふるまいは変えない（文書だけ）。

## 何を

- **`docs/sound.md`**（いちばん大きい）: 既定の組で実際に鳴る曲を道具で測り直し（全部の話の場面と、対戦モードの全部の軍 × マップ）、表を合わせた。
  - 盤の見た目の曲（`LOOK_MUSIC`）・`battle_climax`・`talk_calm` は、いまの話と軍では鳴らない既定、と書き直した（「`battle_lament` は対戦モードで鳴る」は古かった）。
  - 終盤の曲は、対戦モードは軍ごとの `climax`、ストーリーは話の `climax_music`。
  - 「BGM の組」で実際に替わるのは決着の曲（`victory`・`defeat`）だけ、と事実を書いた。「編曲」の組はいま何も替えない。
  - 「消す候補」を、ファイルの大きさを測って作り直した（ogg 116 個・87.2 MB のうち、鳴らないもの 50 個・61.7 MB）。
  - 経緯（段 N・12/1 まで など）を消した。
- `docs/system-menu.md`: 「BGM の組」「編曲の版」がいま何を替えるか。
- `README.md`: キーボードだけで遊べること（`docs/keyboard.md` を指す）、視点の移動は WASD（矢印はマスの枠）、Enter のターン終了の条件。
- `docs/keyboard.md`: 経緯の言い方 8 か所。
- `docs/story-outline.md`: 番外は本の 5 話と試しの 4 話、全 39 話。
- `docs/tactical-ult.md`: 消えた `ULT_COLORS` を、`ULT_MOVES`・`finisher_moves.gd` に。
- `docs/battle-log.md`・`docs/reinforcements.md`: コードとテストの一覧の抜け。`docs/story.md`・`docs/world.md`: 経緯の言い方。

照らして、直す所が無かったもの: `docs/README.md` の「いまの運用」、`docs/wording.md`、`docs/hand-cards.md`、`docs/reading-time.md`。文書の `` ` `` の名前は全部コードと突き合わせた。

## 触らなかったもの

- `docs/story-hand.md`（手札をストーリーに入れる仕事が続けて書いている）、`docs/cpu-ai.md`（札の釣り合いの仕事が触っている。735〜748 行の表に、いまの札に無い名前がある）。
- `docs/code-health.md` と `docs/README.md` の「検査の分け方」（健康診断の PR が直す）。

## コードのほうで気になったこと（直していない）

- オプションの「BGM の組」「編曲の版」が、決着の曲のほかは効いていない（組が差し替える名前を、いまの話と軍が使わない）。画面の注（`menus.csv` の `settings.music_set.note`「編曲はボス戦と最後の戦いだけ」）も食い違う。畳むか作り直すかは人間が決める。
- `sound_catalog.gd` のコメントに経緯の文が多い。

## 確かめたこと

- `tools/check.sh godot` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxb2fWM9VPrXW8JPiz
