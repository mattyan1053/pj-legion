# BMacZero の効果音（ぜんまい・機械）

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

機械の国の兵の音（`docs/asset-candidates.md`）。`clank1` は残骸になった音（`wreck`）、`multiwind2` は巻き手が直した音（`repair`）として鳴らす（`game/sound_catalog.gd`。`docs/machines.md`）。`mechanical1` は、まだどこでも鳴らしていない。

- 作者: BMacZero（OpenGameArt のユーザー。配布元のページの「Author」）
- 配布元: Clock Wind Sounds — https://opengameart.org/content/clock-wind-sounds 、Mechanical Sounds — https://opengameart.org/content/mechanical-sounds （どちらも WAV を 1 つずつ配っている）
- ライセンス: CC0 1.0。配布元のページの「License(s)」が CC0。ライセンスの文は配られていないので、ページの表記を `LICENSE.txt` に書き写した
- 取ってきた日・ライセンスを確かめた日: 2026-11-30
- 改変: 配布元の WAV（44.1 kHz モノラル）を Ogg Vorbis（品質 6）にしただけ。長さ・音量は変えていない

| ファイル | 元のファイル | 中身（配布元の説明と波形の測り） | 使い道の案 |
| --- | --- | --- | --- |
| `multiwind2.ogg` | `multiwind2.wav`（Clock Wind Sounds） | 小さな時計のぜんまいを、何度か続けて巻く。0.93 秒、平均 -32.5 dB・最大 -10.3 dB（小さめ） | 機械の兵が立ち直る・巻き手が直す |
| `mechanical1.ogg` | `mechanical1.wav`（Mechanical Sounds） | 機械の小さな音の連なり（配布元の説明は「機械の当たり・ラチェットなど」）。0.92 秒、最大 0 dB | 機械の兵の動き出し・攻撃の溜め |
| `clank1.ogg` | `clank1.wav`（Mechanical Sounds） | 金属の重い当たり。0.67 秒、最大 -0.1 dB | 機械の兵が倒れる・残骸になる |
