title: 📝 曲を作る道具を作り直せるかの確かめ方を README に書く（健康診断の 12）

`docs/code-health.md`（健康診断 6 回目。#848）の「直す順」5、「見つけたもの」12。ゲームのふるまいは変えていない。

## 直したこと

- `tools/classical_bgm/README.md` に「作り直せるかの確かめ方」を足した。音色の組の音源が要らない `summer_storm` を作り直し、コミットしてある ogg と、戻した音（PCM）のハッシュで比べる。
- 実際に回した: LilyPond 2.24.3・FluidSynth 2.3.4・apt の fluid-soundfont-gm で 2 分 10 秒。戻した音のハッシュが一致した（ogg のファイルは通し番号が違うので `cmp` では違う。大きさは同じ 1,295,224 バイト）。
- 回したときに見つけた引っ掛かり: `WORK=<場所>` に、まだ無いフォルダを渡すと、最初の `cp` で落ちていた。`build.sh` が `WORK` のフォルダも作るようにした（1 行）。
- `docs/code-health.md` の 12 と直す順 5 を済みにした。

## 残したこと

- 道具のテストは足していない（LilyPond・FluidSynth が CI に無く、1 曲 2 分かかるため。手順で確かめる形にした）。
- 音色の組で鳴らす版（MuseScore・AVL・VSCO の音源が要る）は、作り直して確かめていない。

## 確かめたこと

- `tools/check.sh godot` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQMhU67KALxi6ZHk2
