# AntumDeluge の効果音（時計の刻み）

クレジット（タイトルの「クレジット」の窓と、書き出しに添える CREDITS.txt）に出す名前・作者・出どころ・ライセンスは、`game/credits.csv` に 1 行ずつ置いてある（`docs/credits.md`）。ここの素材を足したら、そこにも足す。

機械の国の音（`docs/asset-candidates.md`）。残骸に直る兆しが付いたときの音（`repair_due`。`game/sound_catalog.gd`、`docs/machines.md`）として鳴らす。

- 作者: AntumDeluge（OpenGameArt のユーザー。配布元のページの「Author」）
- 配布元: Ticking Clock — https://opengameart.org/content/ticking-clock-0 （`ticking_clock.zip`。中身は `clock-1.ogg`・`clock-1.wav`・`LICENSE.txt`）
- ライセンス: CC0 1.0。配布元のページの「License(s)」も本文も CC0。zip の `LICENSE.txt`（CC0 1.0 Universal の全文）をそのまま置いた
- 取ってきた日・ライセンスを確かめた日: 2026-11-30
- 改変（2026-12-01）: 4.0 秒を頭の 1.0 秒に切り、後ろ 0.3 秒をフェードで消した。3.5 kHz より上を落とした（高い刻みが、曲（弦・木管）の上で耳につかないように）。Ogg Vorbis（品質 3）に書き直した

| ファイル | 中身（配布元の説明と波形の測り） | 使い道の案 |
| --- | --- | --- |
| `clock-1.ogg` | 時計の刻み。配布元は 4.0 秒、44.1 kHz モノラル、平均 -34.5 dB・最大 -6.0 dB（切ったあとは 1.0 秒） | 工房の町の背景の音、機械の将の番の始まり |
