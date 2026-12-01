# Kenney の効果音（操作の音）

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

- 作者: Kenney（https://www.kenney.nl）
- ライセンス: CC0 1.0（`LICENSE.txt` と `LICENSE-rpg.txt`。それぞれのパックの zip に入っていたライセンスの文を、そのまま写した）。クレジットは任意
- 取ってきた日・ライセンスを確かめた日: 2026-11-15（OpenGameArt の各ページの「License(s)」が CC0 で、zip の中の文も CC0）
- 改変: 下の表の「改変」の列（無ければ、配布元の OGG のまま）。ファイル名は元のまま
- 札の音（`book*` の 4 つ）は、2026-12-01 に同じ zip（`RPGsounds_Kenney.zip`）から取り直した。ライセンスは同じ（`LICENSE-rpg.txt`）

| ファイル | 使う音（`game/sound_catalog.gd`） | パック（配布元のページ） | 改変 |
| --- | --- | --- | --- |
| `bookOpen.ogg` | `menu_open`（メニュー・ログを開く） | 50 RPG sound effects — https://opengameart.org/content/50-rpg-sound-effects （`RPGsounds_Kenney.zip` の `OGG/`） | なし |
| `bookClose.ogg` | `menu_close`（閉じる） | 同上 | なし |
| `cloth1.ogg` | `ui_back`（取り消し） | 同上 | なし |
| `dropLeather.ogg` | `ui_denied`（押せない） | 同上 | なし |
| `bookFlip3.ogg` | `card_draw`（札を引いた） | 同上 | モノラル、6 kHz より上を落とす |
| `bookPlace1.ogg` | `card_play`（札を使った） | 同上 | モノラル、-5 dB、6 kHz より上を落とす |
| `bookFlip2.ogg` | `card_discard`（札を捨てた） | 同上 | モノラル、6 kHz より上を落とす |
| `bookFlip1.ogg` | `pile_shuffle`（捨て札が山に戻った） | 同上 | モノラル、-5 dB、6 kHz より上を落とす |

前は `ui_click` に Interface Sounds（https://opengameart.org/content/interface-sounds 、`LICENSE.txt`）の `click_001.ogg` を使っていた。
2026-12-01 に、曲（クラシックの編曲）となじむ木の音（`assets/audio/janschupke/`）に替えて外した（クレジットの表の行は残してある）。

パックの全部は入れていない（使う音だけ）。足すときは、同じ zip から取ってこの表に書き足す。
