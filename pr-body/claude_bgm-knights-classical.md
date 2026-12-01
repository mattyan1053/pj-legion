title: 曲の設計 段 2: 騎士領を古典派に（修練の幻の主題・最終章「運命」）、亡者の主題「禿山の一夜」
**人間に聴いて確かめてほしい PR**（exe は CI の `windows` の成果物 `pj-legion-windows`）。**素材を入れる PR**（楽譜のデータ 3 曲ぶんと、そこから作った曲 3 つ。うち 1 つは CC BY 3.0）。

Issue #46 の 12/1 の BGM の方針の段 2（段 1 は #793・#801）。設計は `docs/sound.md` の「物語ごとの曲の設計」。

## 決めたこと

- **騎士領 = 古典派**（モーツァルト・ベートーヴェン）。連邦のバロック（ヴィヴァルディ）と時代で分かれる。
  ルネサンスも探したが、Mutopia にあるのは短い歌（1 声〜4 声で数十小節）ばかりで、戦いの 1 周（1〜2 分）の素材にならなかった。
- **亡者の主題は、どの物語でも同じ曲**（「同じ敵なら曲あわせる」を物語の時代より先に）。ムソルグスキー「禿山の一夜」（死霊が集まる夜の曲）。
- 楽器の組と作りは、ゲーム全体で同じ（「冬」山4 と同じ。転調なし）。

| 役 | 曲 | 話 |
| --- | --- | --- |
| 修練の幻の隊の主題 `battle_trial` | モーツァルト「アイネ・クライネ・ナハトムジーク」第 1 楽章 | 騎士領 1・3〜6 |
| 亡者の主題 `battle_dead` | ムソルグスキー「禿山の一夜」（チェルノフのピアノ編から） | 連邦 11・12、騎士領 2・10・11・14、番外 2 |
| 騎士領の最終章だけの曲 `battle_ruel_final` | ベートーヴェン「運命」第 1 楽章 | 騎士領 15（墓守。終盤も替えない） |

- 話のファイルは `music =`・`climax_music =` の行だけ替えた（文は変えていない）。
- 残り（段 3）: セリス（連邦 9・10）、ハーデンの偵察隊（騎士領 7・8・13）、ヴァルト少佐（騎士領 9）、番外の魔物、会話の曲、決着の曲。
- 使わなくなった曲（消す候補。消していない）: `battle_undead`（The March of Devils Dome）、`battle_last`（A Legend Will Rise、1.1 MB）、`battle_final`（The Final Battle）。`docs/sound.md` の「消す候補」に足した。
- 検査: 最終章だけの曲は物語ごとに 1 話だけ（`SoundCatalog.FINALS`）。主題に「修練の幻」「亡者」を足した。

## 曲の測り（耳では確かめていない。参考: 冬 山4 = 2:05・LRA 8.6 LU、春 6.8、秋 6.0）

| 曲 | 長さ（= ループ） | 積分ラウドネス | LRA | 区切りの大きさの差 | つなぎ目の段差 |
| --- | --- | --- | --- | --- | --- |
| 「運命」`fate_peak.ogg` | 1:35（♩=144。2/4 の 2 小節を 1 つに） | -16.0 LUFS → `volume_db` -5.5 で -21.5 | 6.2 LU | 6.5 LU | 0.10 |
| 「アイネ・クライネ」`kleine_peak.ogg` | 1:16（♩=132） | 同じ | 6.2 LU | 7.2 LU | 0.02 |
| 「禿山の一夜」`nobm_peak.ogg` | 1:22（♩=132） | 同じ | 6.1 LU | 7.0 LU | 0.00 |

楽器は「冬」「夏」と同じ組（独奏ヴァイオリン・弦・低い弦・コントラバス・合唱・ホルン・金管・ティンパニ・ドラム・シンセの低音とパッド・リード）。
「アイネ・クライネ」は長調なので、#801 の長調の和音の決め方で組んだ。「禿山」はピアノ編なので、右手を独奏とヴァイオリン、左手をヴィオラとチェロの層に当てた。

## 素材（どれも Mutopia Project の LilyPond の原稿。2026-12-01 に原稿のヘッダで確かめた）

| 曲 | 原稿 | 浄書 | ライセンス |
| --- | --- | --- | --- |
| ベートーヴェン 交響曲第 5 番 第 1 楽章（弦の 4 パートだけ置いた） | Mutopia-2017/11/05-941 https://github.com/MutopiaProject/MutopiaProject/tree/2144afd6f52d56c5b6995b8b589ef1268b3139f0/ftp/BeethovenLv/O67/Symphony5_1/Symphony5_1-lys | Stelios Samelis（Johannes Heinecke が 2.16.2 に） | パブリックドメイン（浄書者が置いた。`license = "Public Domain"`） |
| モーツァルト K. 525 第 1 楽章 | Mutopia-2007/01/01-900 https://github.com/MutopiaProject/MutopiaProject/tree/2144afd6f52d56c5b6995b8b589ef1268b3139f0/ftp/MozartWA/KV525/eine-kleine-nachtmusik-mvt1/eine-kleine-nachtmusik-mvt1-lys | Anonymous | パブリックドメイン（同じ。`copyright = "Public Domain"`） |
| ムソルグスキー「禿山の一夜」（チェルノフ編。チェルノフは 1937 年没） | Mutopia-2017/11/24-1892 https://github.com/MutopiaProject/MutopiaProject/tree/2144afd6f52d56c5b6995b8b589ef1268b3139f0/ftp/MussorgskyM/nobm | Robert Clausecker | **CC BY 3.0**（`license = "Creative Commons Attribution 3.0"`。表記が要る） |

- 原稿は手を入れずに `tools/classical_bgm/fate/`・`kleine/`・`nobm/` に置いた（`LICENSE.txt` 付き。「禿山」は CC BY 3.0 の条文も）。MIDI に書き出す `*-midi.ly` はこちらで書いた（「禿山」は原稿の写しの最後の `\score` だけ替えたもの）。
- 作った曲: `fate_peak.ogg`・`kleine_peak.ogg` はパブリックドメイン（CC0）、`nobm_peak.ogg` は CC BY 3.0。音源は「冬」「夏」と同じ。
- `assets/audio/classical/LICENSE.txt`・`README.md`・`game/credits.csv`（3 行）に足した。
- 大きさ: `assets/audio/` が 3.6 MB 増える（運命 1.3・アイネ 1.1・禿山 1.2 MB）。消す候補 4 曲を消せば、ほぼ戻る。

## 聴いてほしい順

1. **騎士領 15「墓守の眠り」**の対戦（「運命」。最終章で初めて鳴り、終盤も替わらない）。
2. **騎士領 1「少数精鋭」**の対戦（「アイネ・クライネ」= 修練の幻の主題。騎士領 3〜6 でも同じ曲）。修練場の空気に合うか、軽すぎないか。
3. **騎士領 10「古戦場の祈り」**か**連邦 11「古戦場の亡者」**（「禿山」= 亡者の主題）。ピアノ編から組んだので、ほかの曲より音が混み合っていないか。
4. 連邦 11・12 と騎士領 10・11 で、亡者の主題が続けて鳴ること（主題なので、わざと替えていない）。

## 確かめたこと

- `tools/check.sh godot` と `tools/check.sh --full godot` が通る。
- 「アイネ・クライネ」の MIDI は、`build.sh` の中で作ったものと、手で作ったものが 1 バイトも違わない。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmykrnNHkPXrBKkPhye
