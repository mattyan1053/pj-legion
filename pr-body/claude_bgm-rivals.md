title: 曲の設計 段 3 の 1: セリスとハーデンの偵察隊の主題
**人間に聴いて確かめてほしい PR**（exe は CI の `windows` の成果物 `pj-legion-windows`）。**素材を入れる PR**（楽譜のデータ 1 曲ぶんを足し、そこから作った曲 2 つ）。

Issue #46 の 12/1 の BGM の方針の段 3 の 1 つ目（段 1 は #793・#801、段 2 は #817）。設計は `docs/sound.md` の「物語ごとの曲の設計」。

| 相手の主題 | 曲 | 話 |
| --- | --- | --- |
| セリス `battle_celis`（連邦の物語。連邦は「四季」のまま） | ヴィヴァルディ「秋」第 3 楽章「狩り」 | 連邦 9「尾根の籠城」・10「岩山の掃討」 |
| ハーデンの偵察隊 `battle_scouts`（騎士領の物語。騎士領は古典派のまま） | ベートーヴェン 弦楽四重奏曲 第 4 番 ハ短調 作品 18-4 第 1 楽章 | 騎士領 7「岩山越え」・8「岩山の合流」・13「森の守り」 |

- 話のファイルは `music =`・`climax_music =` の行だけ替えた（文は変えていない）。主題の話なので、終盤でも曲を替えない。
- 使わなくなった曲（消す候補。消していない）: `battle_rout`（QaziJamJam）。
- 検査: 「守り切る話は緊迫した曲」を確かめる話を、主題の付いた連邦 9 から、主題の無い番外 5 に替えた。
- 残り（段 3 の 2 つ目から）: ヴァルト少佐（騎士領 9）、番外の魔物、会話の曲、決着の曲。

## 曲の測り（耳では確かめていない。参考: 冬 山4 = 2:05・LRA 8.6 LU）

| 曲 | 長さ（= ループ） | 積分ラウドネス | LRA | 区切りの大きさの差 | つなぎ目の段差 |
| --- | --- | --- | --- | --- | --- |
| 「狩り」`hunt_peak.ogg` | 1:12（♩=132。3/8 の 2 小節を 1 つに） | -16.0 LUFS → `volume_db` -5.5 で -21.5 | 6.2 LU | 7.7 LU | 0.02 |
| 作品 18-4 `quartet_peak.ogg` | 1:40（♩=132） | 同じ | 6.3 LU | 6.7 LU | 0.01 |

楽器はほかの曲と同じ組。「狩り」は長調なので、#801 の長調の和音の決め方で組んだ。

## 素材

- 「狩り」: 楽譜は「秋」第 1 楽章と同じ Mutopia の原稿（Mutopia-2010/02/08-350、浄書「Anonymous」、CC BY-SA 3.0）の第 3 楽章のファイル（`autumn3*.ly`）。曲も CC BY-SA 3.0。
  和音は `\relative` の外にだけあるので、2.24 に直すときに `old-relative` を消しても音の高さは変わらない（確かめた）。
- 作品 18-4: Mutopia-2006/07/30-790（浄書 Stelios Samelis、底本 Breitkopf und Härtel 1862-1865）。浄書者がパブリックドメインにした（`copyright = "Public Domain"`）。
  https://github.com/MutopiaProject/MutopiaProject/tree/2144afd6f52d56c5b6995b8b589ef1268b3139f0/ftp/BeethovenLv/O18/QuartetOpus18_No4_1/QuartetOpus18_No4_1-lys
  2026-12-01 に原稿のヘッダで確かめた。
- **音（ogg）のライセンスの直し（#817 へのメインの指摘）**: 「冬」「夏」と同じく、太鼓に AVL Drumkits（CC BY-SA 3.0）の音を使っているので、
  段 2・段 3 の音（「運命」「アイネ・クライネ」「禿山の一夜」「作品 18-4」）も **CC BY-SA 3.0** で出す、と `LICENSE.txt`・`README.md`・`game/credits.csv` に書き直した
  （前は「運命」「アイネ・クライネ」を CC0 と書いていて食い違っていた）。楽譜のライセンス（パブリックドメイン、「禿山」は CC BY 3.0 の表記）は残した。
- 原稿は手を入れずに `tools/classical_bgm/autumn/`・`quartet18/` に置いた（`LICENSE.txt` 付き）。`*-midi.ly` はこちらで書いた。
- `assets/audio/classical/LICENSE.txt`・`README.md`・`game/credits.csv`（2 行）に足した。
- 大きさ: `assets/audio/` が 2.4 MB 増える（狩り 1.0・作品 18-4 1.4 MB）。

## 聴いてほしい順

1. **連邦 9「尾根の籠城」**（「狩り」。囲まれて守る話に、狩りの角笛が合うか）と、続く**連邦 10「岩山の掃討」**（同じ曲が続く。セリスの隊を追う話）。
2. **騎士領 7「岩山越え」**（作品 18-4。ハーデンの偵察隊と初めて当たる）、**騎士領 13「森の守り」**（ハーデン本人と当たる）。
3. どちらも、ほかの対戦の曲と大きさで並ぶか。

## 確かめたこと

- `tools/check.sh godot` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmykrnNHkPXrBKkPhye
