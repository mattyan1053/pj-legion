title: オプションの曲の聴き比べ（BGM の組・編曲の版）をやめ、鳴らない 15 曲を消す
人間の 12/5 の返事（Issue #46）「BGMは冬関連についてはもうある程度決まったと思ってた、もうオプションからの選択肢もいらないかな」から。

## 変えたこと

- オプションの「BGM の組」「編曲の版」の 2 行を外した。曲は、いま鳴っている割り当て（`game/sound_catalog.gd` の `MUSIC`。「冬」は山4 で、連邦の最終章 `battle_berk_final`）だけで鳴る。
  - `sound_catalog.gd` の `MUSIC_SETS`・`ARRANGEMENT_SETS`・`music_set`・`arrangement` と、組を替えたときに曲をつなぎ直す `Sound.refresh_music` を消した。
  - 画面の文（`game/text/menus.csv` の `settings.music_set*`・`settings.arrangement*`）を消した。
- **古い保存**: 設定の版を 3 → 4 に上げ、`_migrate` で `music_set`・`arrangement` を捨てる。古いファイルに選びが残っていても、ほかの設定はそのまま読め、書き直すときに消える（`tests/game/test_settings.gd` の `test_dropped_music_choices_in_old_files_are_ignored`）。
- **消した曲（どこでも鳴らなくなった 15 曲、15.9 MB）**: `assets/audio/oga-bgm-sets/` の聴き比べの 14 曲（健康診断 6 で「聴き比べ中の 14 曲」として残したもの）と、編曲の比べ用の旧夏 `assets/audio/classical/summer_storm.ogg`。
  `assets/audio/` の ogg は 93 個・59.3 MB → 78 個・43.3 MB。作者とページは各 README の「消した曲」に残し、`game/credits.csv` の 14 行を消した（旧夏の音源の注「all but summer_storm」も外した）。
- `the_last_horn.ogg`（12/1 までのタイトル）は、この PR では残した（タイトルの曲を替える次の PR で扱う）。
- `tools/classical_bgm/` の道具は残した。道具の確かめ方（旧夏を作り直して比べる）は、比べる元をコミット 0cf0f18 から取る形に直した。
- 文書: `docs/sound.md`（「BGM の組」の節を、やめた経緯の 4 行に。消す候補の数を 27 個・33.8 MB → 12 個・17.9 MB に）、`docs/system-menu.md`、`README.md`、`docs/code-health.md`（5 を済みに）、`assets/` の README と LICENSE。

## 確かめたこと

- `tools/check.sh godot` が通る。
- 音は聴いていない。鳴る曲は変えていない（`MUSIC` の行は触っていない）。
