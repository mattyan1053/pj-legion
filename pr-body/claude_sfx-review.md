title: 効果音を BGM のクラシックの編曲に合わせて見直す（表・足りない音・重なり・大きさ）
**人間に聴いて確かめてほしい PR です。** 耳では聴いていません。選んだ根拠は数字（大きさ・長さ・明るさ）と配布元の説明だけです。
exe は CI の `windows` の成果物 `pj-legion-windows` から。

## 聴いてほしい順

1. **会話でのボタンの音**（物語の会話で、文を送る・1 つ前へ戻る・ログを開いて閉じる）。前は戻る（`ui_back`）・閉じる（`menu_close`）が静かな会話の曲とほぼ同じ大きさでした。いまは曲の静かな所より 8 dB 以上下。小さすぎないか。
2. **ボタンの音 `ui_click`**: Kenney の Interface Sounds の電子的なクリックから、木の器を匙で軽く叩く音（Jan Schupke の Tinysized SFX）に替えました。曲（弦・木管）になじむか。
3. **キーボードで選ぶ先が動く音 `ui_move`（新しい）**: 矢印・Tab で、ボタン・カード・盤のマスの枠・会話の答えが動いたとき。同じ木の音を短く暗くして、ボタンの音よりさらに 5 dB 下。押しっぱなしでうるさくないか。
4. **札の音（新しい）**: 引く（本をめくる）・使う（紙を置く）・捨てる（めくる、小さく）・捨て札が山に戻る（ぱらぱらめくる）。Kenney の 50 RPG sound effects。前は札を使ったときに操作の決定音（宝石の音）が鳴っていました。
5. **必殺の見せ場**: 必殺技の音 `ult` を電気の弾ける音（Lightning Spell Impact 3）から、土の魔法の重い響き（Earth Spell Impact 2）に替えました。見せ場の 1.2 秒は、札・ゲージの鐘・操作の小さい音を 9 dB 下げます。
6. **進化（`evolved`）・聖域（`skill_holy`）**: 高くて長い光の音（1.8 秒・1.6 秒）を、同じパックの低めで短い光の音（1.4 秒・1.3 秒）に。
7. **修理の兆し（`repair_due`）**: 4 秒の時計の刻みを 1 秒に切り、高い所を落としました。

すぐ戻せる所: 素材は `game/sound_catalog.gd` の `EFFECTS` の `path`、大きさは `volume_db`。外した素材（`click_001.ogg`・`healing_spell_impact_11.ogg`・`healing_spell_impact_3.ogg`・`lightning_spell_impact_3.ogg`）は、このコミットの前の main にあります。

## 1. 表（`docs/sound.md` の「画面と出来事ごとの表」「大きさ」）

画面と出来事ごとに、鳴る音・鳴らさない所（と理由）を表にし、全部の効果音の大きさ（0.4 秒の窓の最大）・ピーク・長さを測り直して載せました。

鳴っていなかった所: 札を引く・捨てる・山に戻る、キーボードで選ぶ先が動く → 足した。
鳴らさないままにした所: ボタンに乗る（マウスを動かすだけで鳴り続ける）、兵の移動・待機（足音が鳴り続ける）、セーブ（オートセーブは場面の替わり目に起き、替わり目の音と重なる。隅の印で知らせる）。

## 2. 足した音と、重なりの直し

| 音 | 素材 | 鳴る大きさ | 長さ |
| --- | --- | --- | --- |
| `ui_move` | Jan Schupke / Tinysized SFX `wood-bowl-spoon-03`（頭の 1 打、3.5 kHz より上を落とす） | -45.9 dB | 0.12 秒 |
| `card_draw` | Kenney / 50 RPG sound effects `bookFlip3` | -36.2 dB | 0.23 秒 |
| `card_play` | 同 `bookPlace1` | -28.9 dB | 0.28 秒 |
| `card_discard` | 同 `bookFlip2` | -36.3 dB | 0.43 秒 |
| `pile_shuffle` | 同 `bookFlip1` | -32.2 dB | 0.77 秒 |

重なり（`game/sound.gd` の `play`）:
- **同じ音は同時に 2 つまで**（`SAME_LIMIT`、表の `limit`）。範囲の攻撃・手札の決まりで味方の全員が続けて被弾する所で、同じ被弾の音が何重にもならない。
- **同じフレームの違う音は、2 つ目から 0.03 秒ずつずらす**（被弾 + クリティカル + 倒れた、など。3 つ目まで）。
- **必殺の見せ場の上では、小さい音を 9 dB 下げる**（`finisher`・`ult` の `hush` 1.2 秒、`hushable` の音: 札・ゲージ・ボタン・選ぶ先）。技ごとの音（当たった音など）は下げない。
- 声は空いているものから使う（前は順番に使い回し、鳴っている長い音を途中で切ることがあった）。
- 連打: `ui_click` に 0.04 秒、`ui_move` に 0.06 秒、札を引く・捨てるに 0.12 秒の間。

## 3. 替えた音と、大きさの釣り合い

会話の曲のいちばん静かな所（曲ごとに 3 秒の窓の大きさの下から 1 割。`volume_db` を足す）:

| 曲 | 静かな所（LUFS） |
| --- | --- |
| `talk_calm`（Waiting II） | -25.6 |
| クラシックの編曲の会話の曲 11 曲 | -24.1（月光）〜 -21.1 |

操作の音は、どれも -25.6 - 8 = **-33.6 dB 以下**（`UI_CEILING_DB`。テストが `docs/sound.md` の表と比べる）:

| 音 | 前 | いま |
| --- | --- | --- |
| `ui_click` | -41.9 | -41.0（素材を替えた） |
| `ui_move` | — | -45.9 |
| `ui_confirm` | -32.7 | -34.2 |
| `ui_back` | **-28.0** | -34.0 |
| `ui_denied` | **-28.2** | -34.2 |
| `menu_open` | -37.1 | -37.1 |
| `menu_close` | **-30.6** | -35.1 |

替えた・切った音（明るさは周波数の重心の中央値）:

| 音 | 前 | いま |
| --- | --- | --- |
| `ui_click` | Interface Sounds `click_001`（電子的なクリック） | 木の器を匙で叩く 0.16 秒、重心 2.9 kHz |
| `ult` | Lightning Spell Impact 3（電気の弾ける音）1.8 秒 | Earth Spell Impact 2、1.4 秒、2.9 kHz |
| `evolved` | Healing Spell Impact 3、1.8 秒、7.6 kHz | Healing Spell Impact 7、1.4 秒、4.9 kHz |
| `skill_holy` | Healing Spell Impact 11、1.6 秒、6.7 kHz | Healing Spell Impact 15、1.3 秒、5.4 kHz |
| `repair_due` | 時計の刻み 4.0 秒、11 kHz | 頭の 1.0 秒、3.5 kHz より上を落とす |

鳴る大きさは、どれも前とそろえた（替えた音は前の鳴る大きさに合わせて `volume_db` を決めた）。

## 素材

- どれも CC0。前から使っているパック（Kenney / 50 RPG sound effects、Jan Schupke / Tinysized SFX、Untamed Pixels / 150 Combat Sound Effects、AntumDeluge / Ticking Clock）の中から取り直したので、クレジットの表（`game/credits.csv`）に足す行はありません。出どころと改変は各 `assets/audio/*/README.md`。
- Kenney の Interface Sounds は使わなくなりましたが、クレジットの表の行は残しました（表は行を足すだけ、の申し合わせ。消すなら別に）。
- 大きさ: 足した素材 85.5 KB、外した素材 62.1 KB（差 +23 KB）。

## 確かめ

- `tools/check.sh godot`、`tools/check.sh --full godot` が通る。
- テストを足した: 同じ音の数の上限、同じフレームの音がどれも鳴り空いた声を使う、見せ場の間に小さい音を下げる、操作の音が会話の曲の静かな所より 8 dB 以上下（文書の表と `volume_db` の突き合わせも）、キーで選ぶ先が動いたら鳴る（端で止まったら鳴らない）。
- 耳では確かめていません。数字は `ffmpeg` の `ebur128` と `aspectralstats` で測りました。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwgLcq2NtcTMwvN7D1
