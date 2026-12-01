title: exe を軽くできる所の一覧（消す候補。消さない）
`docs/code-health.md`（5 回目。#766）の「見つけたもの」の 15（exe の大きさ）。**何も消さない**。消すかは人間が決める。
一覧は `docs/sound.md` の「消す候補（exe を軽くする）」に置いた（12/1 の main で数えた）。

## 消す候補: ゲームのどこからも鳴らない曲・音（合わせて 15.4 MB）

**BGM の組の候補 A・B・C だけが鳴らす曲（14 曲、15.4 MB）。** 既定の組では鳴らず、オプションの「BGM の組」で候補を選んだときだけ鳴る。どれも `assets/audio/oga-bgm-sets/`。

| ファイル | 大きさ | 組 |
| --- | --- | --- |
| `some_militaristic_tune.ogg` | 4.6 MB | A の `battle_march` |
| `epic_endgame_cinematic.ogg` | 1.4 MB | A の `battle_climax`・`battle_boss` |
| `kings_feast_loop.ogg` | 1.3 MB | C の `talk` |
| `beautiful_forest.ogg` | 1.2 MB | A の `talk_calm` |
| `prologue_theme.ogg` | 1.2 MB | B の `talk_calm` |
| `final_stand.ogg` | 1.2 MB | B の `battle` |
| `duel_of_the_dungeons.ogg` | 1.2 MB | B の `battle_climax`・`battle_boss` |
| `hope_orchestral_battle.ogg` | 1.1 MB | A の `battle` |
| `col_legno.ogg` | 1.0 MB | B の `battle_march` |
| `bittersweet.ogg` | 0.5 MB | B の `defeat` |
| `game_over_kistol.ogg` | 0.2 MB | A の `defeat` |
| `victory_fanfare_short.ogg` | 0.2 MB | B の `victory` |
| `victory_umplix.ogg` | 0.1 MB | A の `victory` |
| `lose_game_short.ogg` | 0.1 MB | C の `defeat` |

**どこからも鳴らない効果音（1 つ、16 KB）:** `assets/audio/bmaczero/mechanical1.ogg`（表に無い）。

同じ場所の `the_last_horn.ogg`（タイトル）・`a_legend_will_rise.ogg`・`last_journey.ogg` は、いまの組で鳴るので候補ではない。

## 候補から外したもの（人間が聴き比べ中）

「編曲」の組の 3 曲（4.2 MB）: `winter_peak4.ogg`（冬 山4。既定の版）・`summer_peak.ogg`（夏）・`summer_storm.ogg`（旧夏。比べ用）。山3 は main で既に外れていた。

## 音のほかに軽くできる所

- 使っていない 3D の形 4 つ（1.4 MB）。どれも構想の候補として入れたもの: `quaternius/cute/YellowDragon`（1.1 MB）、`quaternius/turrets/Upwards_1.fbx`、`kaykit/medieval-hexagon/building_lumbermill_yellow`・`building_watermill_yellow`。
- KayKit の人物 9 つは、取り込んだ形が 1 つ 1.2〜1.8 MB（合わせて 13.7 MB）。大半は同梱の動き。使わない動きを取り込みの設定で外せば減る見込み（測っていない。別の仕事）。
- 絵（2.8 MB）とフォント（7 MB）は、どれも使っている。

## 数え方

`assets/` の音・形・絵のファイルの名前を、書き出しに入るコードとデータ（`game/`・`project.godot` など。`tests/`・`tools/` を除く）から探し、
音は `sound_catalog.gd` の `MUSIC`・`EFFECTS`（いつも鳴る）、`MUSIC_SETS`（候補の組）、`ARRANGEMENT_SETS`（編曲）のどこにあるかで分けた。
glb が書き出した絵（`*_texture.png` など）は、形が使うので数えていない。

`tools/check.sh godot` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzS6CjNqqt3Pnk6koz
