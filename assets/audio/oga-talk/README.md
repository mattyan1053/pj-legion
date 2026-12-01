# 会話の曲（OpenGameArt の CC0 の曲を、何人かから集めた）

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

- 配布元: OpenGameArt（下の表のページ。どれも試聴できる）
- ライセンス: どれも CC0 1.0（`LICENSE.txt`）。各曲のページの「License(s)」が CC0。ライセンスの文の入ったファイルは、どの曲にも付いていない
- 取ってきた日・ライセンスを確かめた日: 2026-11-21（各ページを開いて確かめた）。場面の会話の曲（表の `waiting_iii_loop.ogg` から下）は 2026-12-01
- 改変: Ogg Vorbis（品質 2、約 95 kbps、ステレオ、44.1 kHz）にし、メタデータを落とした。頭と終わりの無音を切った（表の「改変」）。
  音量は変えていない（大きさは `sound_catalog.gd` の `volume_db` でそろえる）。ループ用の曲（表の「ループ版」）のほかは、終わりの余韻のあと頭へ戻る

| ファイル | 使う場面（`game/sound_catalog.gd`） | 元の曲（作者）— 配布元のページ | 元のファイル | 改変 |
| --- | --- | --- | --- | --- |
| `waiting_ii.ogg` | ストーリーの会話: 落ち着いた（`talk_calm`） | Waiting II（Kistol。ピアノと弦）— https://opengameart.org/content/waiting-ii | `Waiting II_0.ogg`（1:38） | 終わりの無音 1 秒を切った（1:37） |
| `the_confrontation.ogg` | ストーリーの会話: 不穏（`talk_dark`） | The Confrontation（Umplix。作者の説明は「対決、突然の真実、闇への転落」）— https://opengameart.org/content/the-confrontation | `i_killed_your_brother_0.wav`（1:20） | 頭の無音 0.2 秒と終わりの無音を切った（1:18） |
| `aftermath.ogg` | ストーリーの会話: 戦いのあとの重さ（`talk_aftermath`） | Aftermath（indieteur。作者のタグは ending・war・sad）— https://opengameart.org/content/aftermath | `Aftermath.wav`（2:04） | 終わりの無音を切った（2:01） |
| `waiting_iii_loop.ogg` | **使っていない（消す候補。12/1 に Town Theme RPG へ替えた。`docs/sound.md` の「曲の展開」）**。前は場面の会話: 連邦の駐屯地・砦・練兵場の日常 | Waiting III（Kistol。オーケストラの町の曲。ループ版は「つなぎ目無しで繰り返す」と作者）— https://opengameart.org/content/waiting-iii | `Waiting III Looped.ogg`（0:32） | なし（ループ版のまま） |
| `a_new_town.ogg` | 場面の会話: 騎士領の修練場の日常（`talk_court`） | A New Town (RPG Theme)（cynicmusic。竪琴の独奏。作者の説明は「新しい町を見つけたときの、澄んで気高い曲」）— https://opengameart.org/content/a-new-town-rpg-theme | `025_A_New_Town.mp3`（1:02） | 頭と終わりの無音を切った（1:02） |
| `wooden_inn.ogg` | 場面の会話: 夜の詰所・野営・焚き火（`talk_night`） | Wooden Inn（Indieteur。アコースティック。作者のタグは log・cabin・woods・slow・calm）— https://opengameart.org/content/wooden-inn | `Wooden Inn_0.mp3`（3:25） | 頭と終わりの無音を切った（3:24） |
| `grasslands.ogg` | 場面の会話: 道を行く（`talk_road`） | GrassLands Theme（DST。弦・ホルン・鐘。作者の説明は「穏やかな中世の野の曲」）— https://opengameart.org/content/grasslands-theme | `DST-GrassLands.mp3`（2:44） | 頭の無音を切り、終わりを 2 秒でフェードアウト（曲が鳴ったまま切れていたため） |
| `rising_moon.ogg` | 場面の会話: 縫い目・糸・祈り・番人の見せたもの（`talk_mystic`） | Fantasy: Rising Moon（RandomMind。作者の説明は「風の吹く夜の、ファンタジーの曲」。タグは mystical・arcane）— https://opengameart.org/content/fantasy-rising-moon | `Rising_Moon_0.mp3`（3:45） | 頭と終わりの無音を切った（3:40） |
| `forest_exploration_loop.ogg` | 場面の会話: 森（`talk_forest`） | Forest Exploration（Tsorthan Grove。森の探索の曲）— https://opengameart.org/content/forest-exploration | `forest_exploration_loop.flac`（1:25。ループ版） | 48 kHz を 44.1 kHz にした。長さはそのまま |
| `a_cold_wind.ogg` | 場面の会話: 亡者の気配・古戦場（`talk_eerie`） | A Cold Wind（Umplix。作者の説明は「幽霊・霊に」）— https://opengameart.org/content/a-cold-wind | `a_cold_wind.wav`（0:43） | 頭と終わりの無音を切った（0:41） |
| `prepare_your_swords.ogg` | 場面の会話: 出撃の前の緊迫（`talk_tense`） | "Prepare your swords"（Bojidar Marinov。MuseScore で書いたファンタジーの曲。ループ用ではない）— https://opengameart.org/content/prepare-your-swords | `prepare_your_swords_0.ogg`（1:28） | 頭と終わりの無音を切った（1:27） |
| `ending_scene.ogg` | 場面の会話: 物語の締め（`talk_finale`） | Ending Scene（nene。ピアノ・弦・金管。オーケストラ版）— https://opengameart.org/content/ending-scene | `ending_scene_orchestral.wav`（2:26） | 頭と終わりの無音を切った（2:22） |
| `town_theme.ogg` | 場面の会話: 連邦の駐屯地・砦・練兵場の日常（`talk_garrison`） | Town Theme RPG（cynicmusic。作者の説明は「竪琴とリコーダーの、RPG の町の曲」。タグは town・calm・Fantasy）— https://opengameart.org/content/town-theme-rpg | `TownTheme.mp3`（1:37） | 頭と終わりの無音を切った（1:37）。取ってきた日・ライセンスを確かめた日: 2026-12-01 |

## 測った値（場面の会話の曲。耳では確かめていない）

ねらいは会話の曲の -20 LUFS（`volume_db` = -20 − 積分ラウドネス。0.5 dB 刻み）。つなぎ目は `tools/loop_seam.py`（ループの終わり → 頭の前後 0.5 秒の、
大きさの差と音色の差。括弧は、曲の中の 0.5 秒ごとの所と比べた順位で、100% がいちばん目立つ。谷は、つなぎ目の前後 0.25 秒の中の 20 ms の大きさの最小で、曲の中央値との差）。
いまの会話の曲（`waiting_ii.ogg` など、ループ用でない曲）も、終わりの余韻のあと頭へ戻るので、大きさの差は 100% 近く、谷は -40〜-95 dB。

| ファイル | 長さ | 積分ラウドネス | 幅（LRA） | 頂点 | `volume_db` | 頭 / 終わり（中央値との差） | つなぎ目の大きさの差 | 音色の差 | 谷 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `waiting_iii_loop.ogg` | 0:32 | -18.7 LUFS | 1.1 LU | -9.7 dBFS | -1.5 | +0.9 / +1.1 | 1.7 dB（71%） | 44.6（88%） | -6.1 dB |
| `a_new_town.ogg` | 1:02 | -15.7 | 4.5 | -0.1 | -4.5 | +3.9 / -24.4 | 33.8（100%） | 105.4（97%） | -46.9 |
| `wooden_inn.ogg` | 3:24 | -23.7 | 4.4 | -6.0 | +3.5 | +1.5 / -3.4 | 13.6（99%） | 48.7（99%） | -34.7 |
| `grasslands.ogg` | 2:44 | -13.1 | 6.8 | +0.5 | -7.0 | -9.6 / -18.3 | 14.3（100%） | 15.2（24%） | -59.4 |
| `rising_moon.ogg` | 3:40 | -13.7 | 5.6 | -0.3 | -6.5 | -21.4 / -44.2 | 20.0（100%） | 28.3（75%） | -50.6 |
| `forest_exploration_loop.ogg` | 1:25 | -15.4 | 1.9 | -0.5 | -4.5 | +0.9 / -1.6 | 3.2（95%） | 59.6（87%） | -3.7 |
| `a_cold_wind.ogg` | 0:41 | -21.9 | 6.4 | -7.1 | +2.0 | +1.0 / -29.5 | 34.2（100%） | 90.4（100%） | -45.0 |
| `prepare_your_swords.ogg` | 1:27 | -14.5 | 6.7 | +0.1 | -5.5 | -2.7 / -28.3 | 37.5（100%） | 89.9（100%） | -49.4 |
| `ending_scene.ogg` | 2:22 | -18.9 | 9.9 | -6.3 | -1.0 | -1.7 / -34.2 | 36.6（100%） | 66.1（100%） | -63.4 |
| `town_theme.ogg` | 1:37 | -13.0 | 4.1 | +0.2 | -7.0 | -0.7 / -6.0 | 5.7（97%） | 107.3（99%） | -31.3 |

- つなぎ目が目立たないのは、ループ版の 2 曲（`waiting_iii_loop.ogg`・`forest_exploration_loop.ogg`。谷が浅い）。ほかは曲の終わりの余韻のあと頭へ戻る。
- 次点（入れていない。どれも CC0）: Dark Forest Theme（cynicmusic。暗い森の、ギターと弦）、
  Aria・Prelude in F# Minor・Sadness（Kistol）、Revelation・Long Winter（Indieteur）、Cathedral・The Lord's Court（Umplix）、
  A Small Fire Will Do（Trex0n。焚き火のギターのループ）、New Sunrise・Hero's Reprise（nene）、Another August（cynicmusic）。
  差し替えは `sound_catalog.gd` の `path` と `volume_db` だけ。

どの曲をどの場面で鳴らすかは `game/sound_catalog.gd` と `docs/sound.md`。
