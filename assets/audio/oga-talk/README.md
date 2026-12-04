# 会話の曲（OpenGameArt の CC0 の曲を、何人かから集めた）

話の会話の曲は、物語ごとのクラシックの編曲（`assets/audio/classical/` の `talk_*.ogg`）。ここに残すのは、表に無い軍・曲を書かない話の既定の `waiting_ii.ogg`（`talk_calm`）だけ。

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

- 配布元: OpenGameArt（下の表のページ。どれも試聴できる）
- ライセンス: どれも CC0 1.0（`LICENSE.txt`）。各曲のページの「License(s)」が CC0。ライセンスの文の入ったファイルは、どの曲にも付いていない
- 取ってきた日・ライセンスを確かめた日: 2026-11-21（ページを開いて確かめた）
- 改変: Ogg Vorbis（品質 2、約 95 kbps、ステレオ、44.1 kHz）にし、メタデータを落とした。頭と終わりの無音を切った（表の「改変」）。
  音量は変えていない（大きさは `sound_catalog.gd` の `volume_db` でそろえる）。ループ用の曲（表の「ループ版」）のほかは、終わりの余韻のあと頭へ戻る

| ファイル | 使う場面（`game/sound_catalog.gd`） | 元の曲（作者）— 配布元のページ | 元のファイル | 改変 |
| --- | --- | --- | --- | --- |
| `waiting_ii.ogg` | ストーリーの会話: 落ち着いた（`talk_calm`） | Waiting II（Kistol。ピアノと弦）— https://opengameart.org/content/waiting-ii | `Waiting II_0.ogg`（1:38） | 終わりの無音 1 秒を切った（1:37） |

どの曲をどの場面で鳴らすかは `game/sound_catalog.gd` と `docs/sound.md`。
