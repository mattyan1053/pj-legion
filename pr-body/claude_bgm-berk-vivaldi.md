title: 曲の設計を物語ごとに（段 1: 連邦を「四季」で。教導隊・騎士長・番人の主題と最終章）
**人間に聴いて確かめてほしい PR**（exe は CI の `windows` の成果物 `pj-legion-windows`）。**素材を入れる PR**（楽譜のデータ 2 曲ぶんと、そこから作った曲 2 つ。CC BY-SA 3.0）。

Issue #46 の 12/1 の BGM の方針（https://github.com/mattyan1053/pj-legion/issues/46#issuecomment-7316915627 ）の段 1。
`docs/sound.md` に「物語ごとの曲の設計」を書き、連邦の物語をヴィヴァルディ「四季」（バロック）でそろえ始めた。

## 設計（`docs/sound.md` の「物語ごとの曲の設計」）

- 連邦 = ヴィヴァルディ「四季」（冬を越す燃料の物語。「冬」はもともと連邦の最後の話で鳴っていた。楽譜は 4 曲とも Mutopia に同じ形でそろう）。
  騎士領 = バロックより前（ルネサンスの舞曲・聖歌）を第一の候補に、段 2 で楽譜の取れる所を確かめて決める。番外 = 連邦と同じ。
- 編曲の楽器はゲーム全体で「冬」「夏」の組（`tones.py` の `blend`）。作りもどれも「冬」山4 と同じ型（入り → 独奏 → 溜め → サビ → 抜き → 溜め → 2 回目のサビ → 締め → 戻り）。
- 同じ相手には同じ曲（主題。`sound_catalog.gd` の `THEMES`）。主題の話は終盤でも曲を替えない。最終章だけの曲は物語ごとに 1 つ。
- くり返し出る相手を話から拾った表（教導隊・騎士長イェルダ・番人・ヴァルト少佐・亡者と墓守・セリス・ハーデンの偵察隊・修練の幻・人形と砲・夜の外套の者）と、役ごとの曲の表。

## 当てた曲（段 1）

| 役 | 曲 | 話 |
| --- | --- | --- |
| 教導隊の主題 `battle_drill` | **「春」第 1 楽章**（新しく編曲。`spring_peak.ogg`） | 連邦 1〜4・6・14 |
| 騎士長イェルダの主題 `battle_yelda` | **「秋」第 1 楽章**（新しく編曲。`autumn_peak.ogg`） | 連邦 7・8 |
| 番人の主題 `battle_warden` | 「夏」第 3 楽章（いまの `summer_peak.ogg`） | 連邦 5・13、騎士領 12、番外 3 |
| 連邦の最終章だけの曲 `battle_berk_final` | 「冬」第 1 楽章 山4（いまの `winter_peak4.ogg`） | 連邦 15（終盤も替えない） |

- 話のファイルは `music =`・`climax_music =` の行だけ替えた（文は変えていない）。
- 連邦 9〜12（セリス・亡者）は今の曲のまま（段 2・3。亡者は、どの物語でも同じ主題にする）。
- 使わなくなった曲（消す候補。消していない）: `battle_eve`（Last Journey、0.9 MB）。
- 検査: 主題は物語の並びで続いてよい（ほかは隣の話と替える、のまま）。主題の話と最終章は終盤も同じ曲。最終章だけの曲は 1 話だけ。主題の曲はどれも、どこかの話で鳴る。

## 曲の測り（耳では確かめていない。参考: 冬 山4 = 2:05・LRA 8.6 LU）

| 曲 | 長さ（= ループ） | 積分ラウドネス | LRA | 強さの幅 | 区切りの大きさの差（いちばん強い − 弱い） | つなぎ目の段差 | 楽器 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 「春」`spring_peak.ogg` | 1:44（45 小節、♩=104） | -16.0 LUFS → `volume_db` -5.5 で -21.5 | 6.8 LU | 4.8 dB | 6.8 LU（入り -4.5・抜き -4.7 → サビ +1.6・2 回目 +1.8） | 0.05 | 「冬」「夏」と同じ組（独奏ヴァイオリン・弦・低い弦・コントラバス・合唱・ホルン・金管・ティンパニ・ドラム・シンセの低音とパッド・リード） |
| 「秋」`autumn_peak.ogg` | 1:58（49 小節、♩=100） | 同じ | 5.9 LU | 5.0 dB | 7.3 LU（入り -5.7・抜き -3.6 → サビ +1.6・2 回目 +1.7） | 0.03 | 同じ |

つなぎ目の段差は、まわりの 99.5 パーセンタイルとの比（1 未満ならふだんの差に紛れる。`finish.py`）。どちらも締めのあとに戻りの小節（もとの調の VI → V）を置いた。

## 素材

- 楽譜: Mutopia Project の LilyPond の原稿（浄書「Anonymous」。CC BY-SA 3.0 Unported。原稿の `*-header.ly` の `copyright` と、楽譜に刷られる文で確かめた。2026-12-01）。
  - 「春」Op. 8 No. 1（Mutopia-2010/02/08-301）: https://github.com/MutopiaProject/MutopiaProject/tree/2144afd6f52d56c5b6995b8b589ef1268b3139f0/ftp/VivaldiA/O8/spring/spring-lys
  - 「秋」Op. 8 No. 3（Mutopia-2010/02/08-350）: https://github.com/MutopiaProject/MutopiaProject/tree/2144afd6f52d56c5b6995b8b589ef1268b3139f0/ftp/VivaldiA/O8/autumn/autumn-lys
  - 作曲はヴィヴァルディ（1725 年ごろ）で、作曲の権利は無い。「冬」「夏」と同じ浄書者・同じ形。
- 原稿は手を入れずに `tools/classical_bgm/spring/`・`autumn/` に置いた（`LICENSE.txt` 付き。MIDI に書き出す `*-midi.ly` だけこちらで書いた）。
- 作った曲 `assets/audio/classical/spring_peak.ogg`・`autumn_peak.ogg` は CC BY-SA 3.0（楽譜の改変物）。音源は「冬」「夏」と同じ（FluidR3_GM・MuseScore_General〔MIT〕、AVL Drumkits〔CC BY-SA 3.0〕、VSCO 2 CE〔CC0〕）。
- `assets/audio/classical/LICENSE.txt`・`README.md`・`game/credits.csv` に足した（前の PR で残っていた山3 の記述も直した）。
- 大きさ: `assets/audio/` が 3.2 MB（「春」1.5 MB、「秋」1.7 MB） 増える。

## 聴いてほしい順

1. **連邦 1「はじめの一歩」**の対戦（「春」= 教導隊の主題）。入り（弦のささやき）→ 独奏 → サビ（リトルネロ）→ 鳥の歌の抜き → 嵐の溜め → 2 回目のサビ。
2. **連邦 7「尾根の小道」**の対戦（「秋」= 騎士長イェルダの主題）。サビの踊り（全員で同じ音を打つ）と、酔った人の走りの溜め。
3. **連邦 14「最後の演習」**: 演習の曲（「春」）が、かつての仲間と本気で当たる場面で戻ってくるのが効くか。
4. **連邦 15「縫い目の発破」**: 最終章で初めて「冬」が鳴り、終盤でも替わらない。
5. 連邦 5・13（番人 =「夏」）。終盤で別の曲へ替わらないこと。
6. 「春」「秋」がほかの対戦の曲と大きさで並ぶか（どれも -21.5 LUFS にそろえた）。

## 確かめたこと

- `tools/check.sh godot` と、長い形の `test_sound`・`test_story` が通る。
- `tools/classical_bgm/build.sh` で「冬」山4 を作り直すと、入っている ogg と 1 バイトも違わない（道具が前と同じに動く）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmykrnNHkPXrBKkPhye
