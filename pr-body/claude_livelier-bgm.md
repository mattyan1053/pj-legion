title: 単調な曲を 4 つ替える（草原・結晶の森・尾根の対戦、駐屯地の会話）
**人間に聴いて確かめてほしい PR**（exe は CI の `windows` の成果物 `pj-legion-windows`）。**素材を入れる PR**（CC0 の曲 3 つ）。

Issue #46 の 12/1「冬と夏以外はなんかちょっと単調？」への直し。入っている曲を全部（会話・対戦・タイトル・メニュー・決着）、長さ・大きさの幅（LRA）・強さの幅・音色の変わり方で表にし（`docs/sound.md` の「曲の展開」）、
単調なものから、長く鳴る 4 つを替えた。どれも楽譜から作った曲ではないので、「冬」「夏」の編曲のやり方は使えず、**(a) 生の楽器の CC0 の曲に替えた**。

## 替えた曲（数字は 長さ・LRA・強さの幅・音色の変わり方。参考: 冬（山4）2:05・8.6 LU・6.7 dB・0.67）

| 曲の名前（鳴る所） | 前 | 後 |
| --- | --- | --- |
| `battle`（草原・中央平原、見た目の分からない対戦） | Battle Theme A ループ版 1:32・3.1・3.0・0.66 | **To Battle!**（Umplix）1:31・8.0・8.5・0.81 |
| `battle_crystal`（結晶の森・結晶の祠） | Sigil 4:10・**0.9**・1.2・0.46（いちばん平ら） | **Arcanum**（vitalezzz）2:40・7.4・6.8・1.37 |
| `battle_march`（尾根・採掘場） | The Battlefield 1:52・3.6・2.9・1.07 | **Some Militaristic Tune**（Spring Spring）3:56・6.7・6.0・0.99。BGM の組の候補 A に入っていた曲（新しく入れていない）。The Battlefield は候補 A へ回した |
| `talk_garrison`（連邦の駐屯地・練兵場・砦の日中） | Waiting III ループ版 **0:32**・1.1・2.6・0.25 | **Town Theme RPG**（cynicmusic）1:37・4.1・6.3・1.29 |

- 大きさ: 積分ラウドネスを測って `volume_db` でそろえた（#762 の決まり。対戦 -21.5、会話 -20 LUFS）。To Battle! -14.2 → -7.5 dB で -21.7、Arcanum -15.1 → -6.5 dB で -21.6、Some Militaristic Tune -16.0 → -5.5 dB で -21.5、Town Theme -13.0 → -7.0 dB で -20.0。
- ループ: To Battle!・Arcanum・Town Theme はループ用の曲ではなく、終わりの余韻のあと頭へ戻る（いまの会話の曲の多くと同じ）。Arcanum は終わりがフェードで、つなぎ目の谷が -49 dB（静まってから戻る）。Some Militaristic Tune はそのままつながる（`tools/loop_seam.py`）。
- 見送ったもの（表の「次の候補」）: `battle_knight`（1:02）、`talk_court`（竪琴 1 つ、1:02）、`talk_forest`（LRA 1.9。同じページの変奏は「ほんの少し」と作者）、`talk_bright`・`talk_eerie`（0:41〜0:42）。終わりの 2 話と終盤の曲は、編曲の組では「冬」になるので見送り。
- **消す候補**（どこでも鳴らなくなった。消していない）: `battle_theme_a_loop.ogg` 1.1 MB、`sigil.ogg` 2.5 MB、`waiting_iii_loop.ogg` 0.4 MB。`docs/sound.md` と各 README に書いた。
- 大きさ: `assets/audio/` は 66 → 70 MB（新しい 3 曲で +3.6 MB。Ogg Vorbis 品質 2）。消す候補を消せば 66 MB に戻る。

## 素材（どれも OpenGameArt。CC0 1.0。2026-12-01 に各ページの「License(s)」を開いて確かめた。ライセンスの文の入ったファイルは付いていない）

| ファイル | 曲（作者） | 配布元 | 元のファイル | 改変 |
| --- | --- | --- | --- | --- |
| `assets/audio/oga-battle/to_battle.ogg` | To Battle!（Umplix。いまの尾根・中ボス・騎士の曲と同じ作者。作者の説明は「戦の歌」、Logic Pro の音源と小太鼓） | https://opengameart.org/content/to-battle | `to_battle.wav`（1:31） | 頭と終わりの無音を切り、Ogg Vorbis 品質 2 |
| `assets/audio/oga-battle/arcanum.ogg` | Arcanum（vitalezzz。作者の説明は「Orchestral music」） | https://opengameart.org/content/arcanum | `arcanum.flac`（2:41） | 同じ |
| `assets/audio/oga-talk/town_theme.ogg` | Town Theme RPG（cynicmusic。修練場の竪琴の曲と同じ作者。作者の説明は「竪琴とリコーダーの町の曲」） | https://opengameart.org/content/town-theme-rpg | `TownTheme.mp3`（1:37） | 同じ |

README（出どころ・改変）・`LICENSE.txt`・`game/credits.csv` に足した。ビット音源ではないことは、作者の説明とタグで確かめた（耳では確かめていない）。

## 聴いてほしい順

1. **連邦 1「はじめの一歩」**の「峠の駐屯地」「練兵場の柵」: 駐屯地の新しい曲（Town Theme）。修練場の竪琴の曲（騎士領 1「修練場の門」）と聞き分けられるか。
2. **騎士領 7「岩山越え」**の対戦（盤の見た目が結晶の祠で、`battle_crystal` = Arcanum）。対戦モードなら「双子結晶」。
3. **連邦 7「尾根の小道」**の対戦（`battle_march` = Some Militaristic Tune）。対戦モードなら「尾根」「採掘場」。バラライカが浮かないか。
4. **連邦 4「スキルと必殺技」**の対戦（`battle` = To Battle!）。対戦モードなら「中央平原」。
5. 4 曲とも、ほかの対戦の曲・会話の曲と並べて大きさが揃っているか。頭へ戻る所。

## 確かめたこと

- `tools/check.sh godot` が通る（候補の組の曲は、いまの曲と別、などの検査を含む）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmykrnNHkPXrBKkPhye
