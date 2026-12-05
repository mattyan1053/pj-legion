# BGM の組の候補から選んだ曲（OpenGameArt の CC0 の曲）

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

もとは、オプションの「BGM の組」で、いまの曲と聴き比べるための曲を置いた所（2026-11-24 に 15 曲）。
組は 12/5 にやめ（Issue #46 の 12/5「もうオプションからの選択肢もいらないかな」）、どこでも鳴らなくなった 14 曲は消した
（作者・ページは下の「消した曲」。人間 12/4「鳴らない曲は消してよい」）。残っているのは、人間が聴いて選び、12/1 までタイトルで鳴っていた 1 曲。

- 配布元: OpenGameArt（下の表のページ。どれも試聴できる）
- ライセンス: CC0 1.0（`LICENSE.txt`）。各曲のページの「License(s)」が CC0。ライセンスの文の入ったファイルは、どの曲にも付いていない
- 取ってきた日・ライセンスを確かめた日: 2026-11-24（各ページを開いて確かめた）
- 改変: Ogg Vorbis（品質 4、約 128 kbps、ステレオ、44.1 kHz）にし、メタデータを落とした。音量は変えていない（表の「改変」）
- The Last Horn は、人間が聴いて選んだ

| ファイル | 役 | 元の曲（作者）— 配布元のページ | 元のファイル | 改変 |
| --- | --- | --- | --- | --- |
| `the_last_horn.ogg` | 12/1 までタイトル（`title`。いまは「キエフの大門」。消す候補）。もとは B のタイトル | The Last Horn（redFireMeat）— https://opengameart.org/content/the-last-horn | `the_last_horn.mp3`（3:47） | 終わりの無音を 1 秒残して切った（3:46） |

## 消した曲（12/5。どれも CC0。組の候補だった）

- Beautiful Forest [Orchestra]（nene）— https://opengameart.org/content/beautiful-forest-orchestra
- Prologue Theme（CleytonKauffman）— https://opengameart.org/content/prologue-theme
- Medieval: King's Feast（RandomMind）— https://opengameart.org/content/medieval-kings-feast
- Hope (Orchestral battle music)（MintoDog）— https://opengameart.org/content/hopeorchestral-battle-music
- Some Militaristic Tune（Spring Spring）— https://opengameart.org/content/some-militaristic-tune
- Final Stand（iamoneabe）— https://opengameart.org/content/final-stand
- Col Legno（Vehicle）— https://opengameart.org/content/col-legno
- Epic Endgame Cinematic（cynicmusic）— https://opengameart.org/content/epic-endgame-cinematic
- Duel of the Dungeons（Umplix）— https://opengameart.org/content/duel-of-the-dungeons
- Victory（Umplix）— https://opengameart.org/content/victory-4
- Victory Fanfare Short（cynicmusic）— https://opengameart.org/content/victory-fanfare-short
- Game Over（Kistol）— https://opengameart.org/content/game-over
- Bittersweet（Emma_MA）— https://opengameart.org/content/bittersweet
- Lose Game Short Music Clip（Robin Lamb。パブリックドメインの生楽器の音源 VSCO 2 CE・VCSL で作ったと作者が書いている）— https://opengameart.org/content/lose-game-short-music-clip

## ループのつなぎ目（測り。耳では確かめていない）

終わりと頭のつなぎ目の、隣り合う標本の差を、まわりの差（99.5 パーセンタイル）と比べた。

- そのままつながる: Hope（作者が「ループできる」）、Some Militaristic Tune、King's Feast（ループ版）。Prologue Theme（作者が「つなぎ目なし」）は差がまわりの 2 倍ほどで、小さな音が出るかもしれない。
- 静かに終わって頭へ戻る: A Legend Will Rise、The Last Horn、Last Journey、Beautiful Forest、Epic Endgame Cinematic、Col Legno。
- 段差があった: Final Stand（作者が「ループできる」。64 秒ちょうど）は端に 0.03 秒のフェードを付けた。Duel of the Dungeons は終わりと頭の大きさも合わないので、終わり 2 秒をフェードで消した。

## 見送ったもの

候補の表（Issue #46 のコメント「[案] CC0 の素材の候補（2 回目）」）の CC0 の曲のうち、次の 2 曲は入れていない（ページは CC0 と確かめた）。

- intense boss battle（haruta）: 作者の説明に楽器が無く、タグも `bgm` だけ。スペクトルで、揺れの無い音の高さが四角く並ぶ（打ち込みの電子音・ビット音源に近い形）。
- Win Fanfare（gchoc）: 作者の説明に楽器が無い。スペクトルで、倍音がきれいに並んだまま高さが滑る（合成音に近い形）。

CC-BY の候補（Epic Orchestral Fantasy Theme、Sylvan Waltz、To arms!、Final Confrontation）は、クレジットの画面の要否を人間が決めるまで入れない。

どの曲をどの場面で鳴らすかは `game/sound_catalog.gd` と `docs/sound.md`。
