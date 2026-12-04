# 音（BGM と効果音）

コード: `game/sound.gd`（鳴らすところ）、`game/sound_catalog.gd`（音の表）、`game/scene_flow.gd` の `music`（場面ごとの曲）。
対戦モードの軍ごとの曲は `game/army_look.gd`。クラシックの編曲の曲を作る道具は `tools/classical_bgm/`。
音量の設定は `game/settings.gd`（`docs/system-menu.md` の「オプション」）。
テスト: `tests/game/test_sound.gd`。

## 方向

- BGM も効果音も、**ファンタジー寄り**。ビット音源（チップチューン、8bit 風）と電子音は使わない（Issue #51 の人間の決定）。
- 元のゲームの音は持ち込まない。ライセンスに問題の無い、ありものの素材を使う（`CLAUDE.md` の「素材」）。いま入れているものは、クラシックの編曲の曲（CC BY-SA 3.0。タイトル・選ぶ画面・決着の 4 曲は CC BY-SA 4.0。`assets/audio/classical/`）のほかは CC0。
- 出どころ・作者・ライセンス・元のファイル名は、置いたディレクトリ（`assets/audio/<作者>/`）の `README.md` と `LICENSE*` に書く。
  何人かの音をまとめたパックから取ったものは、まとめた人のディレクトリに置き、元の作者を表に書く。
  何人かの曲をこちらで集めたもの（対戦の曲）は、`assets/audio/oga-battle/` に置き、曲ごとの作者を表に書く（作者ごとにディレクトリを分けない）。
- 効果音は短く（長いものは後ろを切ってフェードで消す）、モノラルにする。

## 鳴らす場面

### BGM

| 場面 | 曲の名前 | 鳴らし方 |
| --- | --- | --- |
| タイトル | `title`（ムソルグスキー「展覧会の絵」の「キエフの大門」） | ループ |
| セーブデータ選択・物語選択・話の一覧・出撃準備・部隊編成・マップ選択・対戦設定 | `menu` | ループ。これらの場面を行き来しても途切れない |
| 話の途中の出撃準備（会話の場面のあと）と、そこから寄り道した部隊編成 | 直前の会話の場面の曲 | 途切れずに続ける（`Story.run_of` が出撃準備に渡す `music`）。対戦の曲なら、会話と同じく小さく。話の頭の出撃準備は、その話の対戦の曲（話の一覧の曲に戻さない。Issue #46 の 11/30） |
| ストーリーの会話（対戦の前） | 話のファイルの `before_music`。無ければ、その話の対戦の曲 | ループ。対戦の曲は小さく鳴らし（`TALK_BATTLE_DB`）、対戦へは同じ曲のまま大きさだけ戻す |
| ストーリーの会話（対戦の後） | 話のファイルの `after_music`。無ければ `talk_calm` | ループ |
| ストーリーの会話（場面の節 `[talk 名前]` の話） | 節の `music`。無ければ、対戦より前で話の盤の前の会話（`place` を書かない）は対戦の曲、ほかは `talk_calm`（`episode_scenes.gd`） | ループ |
| 対戦 | 対戦モードは人の軍ごと（下の「対戦モードの曲」）。ストーリーは、話のファイルの `music`（無ければ盤の見た目の曲） | ループ |
| 決着（人が勝った。人どうしなら、いつも） | `victory` | 対戦の曲を短いフェード（`JINGLE_FADE_TIME` 秒）で消し、頭から 1 回だけ鳴らす。鳴り終えたら静かな曲（下の「決着のあと」） |
| 決着（人が勝った。話のファイルの `victory_mood` が `quiet`） | 鳴らさない | 対戦の曲を消して、すぐ静かな曲へ |
| 決着（CPU に負けた、引き分け） | `defeat` | 勝ちと同じ。1 回だけ鳴らし、そのあと静かな曲 |

どの場面でどの曲が鳴るかは、話の流れを通して `tests/game/test_sound.gd` が見る（`test_story_scenes_never_play_the_menu_music`。全部の話の全部の場面の [場面, 曲] の表を作り、会話は会話の曲か、対戦より前ならその話の対戦の曲。出撃準備と寄り道の部隊編成は、直前の会話の曲か、話の頭ならその話の対戦の曲）。
**話の会話と出撃準備には、画面を選ぶ所の曲を置かない**（`SoundCatalog.NOT_FOR_STORY`: `title`・`menu` と、`menu` と同じ曲集の宿屋の曲 `talk`。話のファイルに書くと読み込みが弾く）。会話が話の一覧の曲と同じに聞こえると、話に入った気がしないため（Issue #46 の 11/30）。

### 会話の曲

人間の方針（Issue #46 の 12/1）に合わせ、会話の曲も物語ごとに作曲家・時代をそろえ、戦いの曲と同じ楽器の組で作った。
作りは `tools/classical_bgm/quiet.py`（戦いの曲の `peak.py` と同じ楽譜の読み方・同じ音源。層を少なく、♩=40〜96 と遅く、太鼓なし（緊迫の 2 曲だけティンパニを小節の頭にごく弱く）、楽譜の長さのまま）。
曲と楽譜の出どころは `assets/audio/classical/README.md`。**耳では聴いていない。**

| 役 | 連邦・番外（ヴィヴァルディ） | 騎士領（古典派） |
| --- | --- | --- |
| 日常（駐屯地・練兵場・修練場の日中、一息、和解、森の昼） | `talk_berk_day`（「冬」第 2 楽章。暖炉のそば） | `talk_ruel_day`（「アイネ・クライネ」第 2 楽章 Romanze。修練の幻の主題と同じ曲） |
| 夜（詰所・野営・焚き火・夜の見張り。騎士領は糸の幻・神秘も） | `talk_berk_night`（「秋」第 2 楽章。眠る酔った人） | `talk_ruel_night`（「月光」第 1 楽章） |
| 緊迫・不穏（戦いの前の張りつめた会話、対決、明かされる真実） | `talk_warden`（「夏」第 2 楽章。下の番人の静かな形と同じ曲） | `talk_ruel_tense`（K.421 第 1 楽章） |
| 悲しみ・戦いのあとの重さ | `talk_berk_sad`（作品 3 第 6 番 Largo） | `talk_ruel_sad`（「悲愴」第 2 楽章） |
| 勝って明るい・道を行く（出発）| `talk_berk_bright`（「春」第 3 楽章。田園の踊り） | `talk_ruel_bright`（「アイネ・クライネ」第 3 楽章 Menuetto） |
| 物語の締め | `talk_berk_bright`（冬を越えた春） | `talk_ruel_day` |

相手の主題の静かな形（どの物語でも。`SoundCatalog.THEME_TALKS`）:

| 曲の名前 | 曲 | 使いどころ |
| --- | --- | --- |
| `talk_warden` | 「夏」第 2 楽章（番人の主題「夏」第 3 楽章と同じ協奏曲） | 縫い目・糸・祠・番人の見せたもの（連邦・番外）、**番人と戦う話の出撃準備の前の会話**（騎士領でも）。連邦の緊迫も、この曲 |
| `talk_dead` | 「禿山の一夜」の終わり（夜明け。亡者の主題と同じ曲） | 亡者の気配・古戦場（どの物語でも）、**亡者と戦う話の出撃準備の前の会話** |

- 話のファイルは、その物語の組（`SoundCatalog.STORY_TALKS`。物語の id = `game/story/` のディレクトリの名前）と、相手の主題の静かな形からだけ選ぶ（テストが確かめる。`test_each_story_talks_in_its_own_composer`）。
- **会話 → 出撃準備 → 対戦を、同じ作曲家でつなぐ**: 出撃準備は直前の会話の曲を続け、盤の前の会話から対戦の曲を小さく鳴らす。番人・亡者と戦う話は、出撃準備の前の会話をその主題の静かな形にする（テストが確かめる）。
  連邦の話の会話はヴィヴァルディ、対戦も「四季」（か、番人・亡者の主題）。騎士領は古典派の会話から古典派の対戦（番人・亡者の話は主題の静かな形から主題へ）。
  番外の魔物の主題（ロマン派）は会話（ヴィヴァルディ）と作曲家が違うので、出撃準備の前の会話から対戦の曲を小さく鳴らす（対戦の曲の静かな入り）。騎士領 9 のヴァルト少佐（「コリオラン」）も同じ。
- 決着のあとは、あとの会話の曲（`after_music`）へつながる。対戦モードの決着のあとは、人の軍の物語の日常の会話の曲（下の「対戦モードの曲」）。
- `talk`（酒場の曲）は話に置かない（話の一覧の曲 `menu` と同じ曲集。`NOT_FOR_STORY`）。`talk_calm` は、話のファイルが曲を書かないときの既定（いまの話は、どれも書いている）。

場面の会話の曲の当て方（Issue #46 の 11/30「ストーリーの雰囲気にあった BGM 流さないと」。曲の名前は場面の節の `music`。どの場面がどれかは話のファイルが正）:

- **場所か空気が替わる所でだけ替える。** 同じ場所で続く場面は同じ曲にする（同じ曲が続くときは鳴らし直さない。`sound.gd` の `play_music`）。
  話の中の切り替えは、対戦の曲への出入りを入れて 7 回まで（テストが確かめる）。
- 日中の駐屯地・練兵場・砦・修練場・森は日常の曲、道を歩く場面は明るい曲（出発）。夜（見た目が夜、または夜の場面）は場所を問わず夜の曲。
  縫い目・糸・番人の見せたものは `talk_warden`（騎士領の糸の幻は夜の曲）、亡者の気配は `talk_dead`、戦いの前の張りつめた所は緊迫の曲。物語の最後の話の、終わりの数場面は締めの曲。
- 対戦のすぐあとの会話（決着の画面のあとの曲になる）は、勝って明るければ明るい曲、重ければ緊迫・悲しみの曲。
  そのまま同じ場所の日常へ続くなら、次の場面の曲にして、曲を替えずにつなぐ。
- 盤の前の会話（`place` を書かない、対戦の直前）は、前のまま、その話の対戦の曲を小さく。出撃準備は直前の場面の曲を続ける。

- 前の会話に対戦の曲を書くなら、その話の対戦の曲と同じにする（違う戦いの曲へ替わると、戦いの曲が 2 つ続けて鳴る。話の読み込みが弾く）。
- あとの会話には、戦いの曲を当てない（テストが確かめる）。

### 対戦の曲・決着・終盤

#### 対戦モードの曲

Issue #46 の 12/1 の方針「アレンジはゲーム全体で似た楽器」に合わせ、対戦モードも、物語の曲と同じ設計にした（軍の表 `game/army_look.gd` の `battles`・`climax`・`after_result`、`match_choice.gd` の `music`）:

| 人の軍（人どうしならプレイヤー 1 の軍） | 対戦の曲（マップの並びで順に回す） | 終盤の曲 | 決着のあと |
| --- | --- | --- | --- |
| 連邦 | 教導隊「春」1・騎士長イェルダ「秋」1・セリス「秋」3（ヴィヴァルディ） | 番人の主題「夏」3 | `talk_berk_day`（「冬」2） |
| 騎士領 | 修練の幻「アイネ・クライネ」1・ハーデンの偵察隊 作品 18-4（古典派） | ヴァルト少佐の主題「コリオラン」 | `talk_ruel_day`（Romanze） |

- 組はマップの並び（`VersusFields.all_ids()` の順）で回すので、並びで隣り合うマップは違う曲になる（テストが確かめる）。「新しいマップ」で替わる。
- 終盤（どちらかの将の HP が半分以下。下の「終盤」）の仕組みはそのまま。終盤の曲は、組に無い軍の主題にして、必ず曲が替わって盛り上がるようにした。最終章だけの曲（「冬」山4・「運命」）は使わない。
- 表に無い軍（いまは無い）のときだけ、下の盤の見た目の曲（CC0）。ストーリーで話のファイルが `music` を書かない話も、盤の見た目の曲。

盤の見た目ごとの曲（`sound_catalog.gd` の `LOOK_MUSIC`。盤の見た目は `stage_look.gd`）は、表に無い軍のときと、話のファイルが曲を書かない話の既定。
**いまの軍と話では鳴らない**（どの軍も表にあり、どの話も曲を書いている。下の「消す候補」）。どれもオーケストラの戦いの曲（CC0。`assets/audio/oga-battle/`）:

| 盤の見た目 | 曲の名前 | 曲 |
| --- | --- | --- |
| 草原（中央平原）、表に無い見た目（話のためだけの景色など。話のファイルの `music` で選ぶ）、見た目の分からない対戦 | `battle` | 弦と金管の勇ましい曲（Battle Theme A のループ版） |
| 石の遺跡（迷宮回廊）、月夜の結晶の岩山 | `battle_ruins` | 重く暗い 3 拍子の曲（Great Labyrinth） |
| 結晶の森（双子結晶）、結晶の祠 | `battle_crystal` | 打楽器の刻みが続く、異国風の曲（Sigil） |
| 尾根・採掘場 | `battle_march` | ホルンと小太鼓の、軍の行進のような曲（The Battlefield） |
| 峠（大岩の峠） | `battle_fields` | 木管と弦と打楽器の、ファンタジーの戦いの曲（Fantasy - Battlegrounds） |
| 演習場・深い森・修練場 | `battle_knight` | 勇ましいが角の立たない、騎士の曲（A Knight's Challenge） |
| 古戦場・縫い目の谷 | `battle_lament` | 合唱と太鼓の、戦の嘆きの曲。4 分近くあり、静かな所と山がある（Laments of the War） |

どの見た目がどの曲かは `LOOK_MUSIC` が正。生成のマップの見た目どうしは違う曲にし、対戦モードの並び（`versus_fields.gd`）で隣り合うマップの見た目の曲も違う（テストが確かめる）。

ストーリーの話は、話のファイルの `music` で、相手の主題か物語の最終章だけの曲を選ぶ（下の「物語ごとの曲の設計」）。
**物語の並びで隣り合う話は、主題のほかは同じ対戦の曲にしない**（主題は続いてよい。テストが確かめる）。
`MUSIC` には、どの話にも当てていない対戦の曲（`battle_tense`・`battle_boss`・`battle_rout`・`battle_eve`・`battle_last`・`battle_undead`・`battle_final`）も残っている（下の「消す候補」）。

**話ごとの曲のつながり**（人間の感想「ちょいちょい直前までの会話の雰囲気と戦闘の雰囲気ずれてるのあるような気がする」。Issue #46 の 12/1）:
話の流れは「出撃準備の前の会話（その曲が出撃準備まで続く）→ 盤の前の会話（対戦の曲を小さく）→ 対戦 → 決着（ファンファーレか静か）→ あとの会話」。
対戦の曲は、直前の会話の空気から急に跳ばないものを選ぶ（しんみりした会話のあとに勇ましい曲、亡者を悼む会話のあとに時間に追われる曲、などを避ける）。
勝っても重い・分からないまま終わる話は、勝ったときを静か（`victory_mood = quiet`）にする。表の「空気」は、出撃準備の前の場面を読んで付けた（耳では確かめていない）。
曲の名前は話のファイルが正。表の右の列は、下の「物語ごとの曲の設計」の主題。

| 話 | 出撃準備の前の会話の曲（空気） | 対戦の曲 | 勝ったとき | あとの会話の曲 | 主題 |
| --- | --- | --- | --- | --- | --- |
| 連邦 1「はじめの一歩」 | `talk_berk_day`（練兵場の日常） | `battle_drill` | ファンファーレ | `talk_berk_day` | 教導隊の主題 |
| 連邦 2「撃ち合い」 | `talk_berk_day`（新兵を励ます） | `battle_drill` | ファンファーレ | `talk_berk_bright` | 教導隊の主題 |
| 連邦 3「手当て」 | `talk_berk_bright`（坂道。少ししんみり） | `battle_drill` | ファンファーレ | `talk_berk_bright` | 教導隊の主題 |
| 連邦 4「スキルと必殺技」 | `talk_warden`（東の柵。磁針が回る） | `battle_drill` | ファンファーレ | `talk_berk_bright` | 教導隊の主題 |
| 連邦 5「結晶の番人」 | `talk_warden`（祠の手前。番人を狩る） | `battle_warden` | ファンファーレ | `talk_warden` | 番人の主題 |
| 連邦 6「本陣を取れ」 | `talk_berk_day`（演習の最後の日。名残） | `battle_drill` | ファンファーレ | `talk_berk_bright` | 教導隊の主題 |
| 連邦 7「尾根の小道」 | `talk_warden`（石壁の陰。張りつめる） | `battle_yelda` | ファンファーレ | `talk_berk_bright` | 騎士長イェルダの主題 |
| 連邦 8「尾根の待ち伏せ」 | `talk_warden`（朝の石壁。張りつめる） | `battle_yelda` | ファンファーレ | `talk_warden` | 騎士長イェルダの主題 |
| 連邦 9「尾根の籠城」 | `talk_warden`（囲まれた朝） | `battle_celis` | ファンファーレ | `talk_berk_bright` | セリスの主題 |
| 連邦 10「岩山の掃討」 | `talk_berk_bright`（岩山へ歩く） | `battle_celis` | ファンファーレ | `talk_warden` | セリスの主題 |
| 連邦 11「古戦場の亡者」 | `talk_dead`（古戦場の縁。亡者の気配） | `battle_dead` | 静か | `talk_warden` | 亡者の主題 |
| 連邦 12「墓守」 | `talk_dead`（奥への道。亡者の気配） | `battle_dead` | 静か | `talk_berk_sad` | 亡者の主題 |
| 連邦 13「もう一人の番人」 | `talk_warden`（峠の下。不穏） | `battle_warden` | 静か | `talk_warden` | 番人の主題 |
| 連邦 14「最後の演習」 | `talk_warden`（砦を出て急ぐ。かつての仲間） | `battle_drill` | ファンファーレ | `talk_berk_day` | 教導隊の主題（相手が本気になった教導隊） |
| 連邦 15「縫い目の発破」 | `talk_warden`（樽の並ぶ山。張りつめる） | `battle_berk_final` | ファンファーレ | `talk_berk_day` | 最終章だけの曲（「冬」山4） |
| 騎士領 1「少数精鋭」 | `talk_ruel_night`（糸の幻。神秘） | `battle_trial` | ファンファーレ | `talk_ruel_day` | 修練の幻の隊の主題 |
| 騎士領 2「火球」 | `battle_dead`（修練場の裏に亡者） | `battle_dead` | ファンファーレ | `talk_ruel_day` | 亡者の主題 |
| 騎士領 3「盾と祈り」 | `talk_ruel_day`（修練場の日常） | `battle_trial` | ファンファーレ | `talk_ruel_bright` | 修練の幻の隊の主題 |
| 騎士領 4「影渡り」 | `talk_ruel_day`（掟の書。修練場） | `battle_trial` | ファンファーレ | `talk_ruel_bright` | 修練の幻の隊の主題 |
| 騎士領 5「魔力解放」 | `talk_ruel_night`（急ぐな、と諭す） | `battle_trial` | ファンファーレ | `talk_ruel_bright` | 修練の幻の隊の主題 |
| 騎士領 6「分かれ道」 | `talk_ruel_day`（背丈の柱。修練の最後の日、温かい） | `battle_trial` | ファンファーレ | `talk_ruel_day` | 修練の幻の隊の主題 |
| 騎士領 7「岩山越え」 | `talk_ruel_tense`（岩山のふもと。張りつめる） | `battle_scouts` | ファンファーレ | `talk_ruel_bright` | ハーデンの偵察隊の主題 |
| 騎士領 8「岩山の合流」 | `talk_ruel_day`（負けて分かれた夜明け。しんみり） | `battle_scouts` | ファンファーレ | `talk_ruel_bright` | ハーデンの偵察隊の主題 |
| 騎士領 9「尾根の砦」 | `battle_wald`（登る前。張りつめる） | `battle_wald` | ファンファーレ | `talk_ruel_day` | ヴァルト少佐の主題 |
| 騎士領 10「古戦場の祈り」 | `talk_dead`（名の無い石。亡者を悼む） | `battle_dead` | 静か | `talk_ruel_sad` | 亡者の主題 |
| 騎士領 11「亡者の太鼓」 | `talk_dead`（亡者を送る言葉と太鼓） | `battle_dead` | 静か | `talk_ruel_sad` | 亡者の主題 |
| 騎士領 12「峠の番人」 | `talk_warden`（大岩の陰。張りつめる） | `battle_warden` | 静か | `talk_ruel_tense` | 番人の主題 |
| 騎士領 13「森の守り」 | `talk_ruel_tense`（森の掟。張りつめる） | `battle_scouts` | ファンファーレ | `talk_ruel_day` | ハーデンの偵察隊の主題 |
| 騎士領 14「尾根の亡者」 | `talk_dead`（知らせ。地が揺れる） | `battle_dead` | 静か | `talk_ruel_sad` | 亡者の主題 |
| 騎士領 15「墓守の眠り」 | `talk_ruel_tense`（最後の荷。帰る約束） | `battle_ruel_final` | 静か | `talk_ruel_day` | 最終章だけの曲（「運命」） |
| 番外 1「岩山の蝙蝠」 | `battle_beasts`（岩山への道） | `battle_beasts` | ファンファーレ | `talk_berk_day` | 縫い代の魔物の主題 |
| 番外 2「ほつれた野」 | `talk_dead`（古戦場の縁） | `battle_dead` | 静か | `talk_warden` | 亡者の主題 |
| 番外 3「針の峠」 | `talk_warden`（三度目の坂。軽口） | `battle_warden` | ファンファーレ | `talk_berk_day` | 番人の主題 |
| 番外 4「石喰いの採掘場」 | `battle_beasts`（帰り道。ノエの父の話） | `battle_beasts` | ファンファーレ | `talk_berk_day` | 縫い代の魔物の主題 |
| 番外 5「迎えを待つ谷」 | `battle_beasts`（迎えを待つ。くつろぎから一転） | `battle_beasts` | ファンファーレ | `talk_berk_bright` | 縫い代の魔物の主題 |
| 番外 6「夜のにじむ森」 | `battle_cloaks`（夜の森の縁。不気味） | `battle_cloaks` | 静か | `talk_warden` | 黒外套の主題 |
| 番外 7「白い縁の人形」 | `battle_brass`（夜の白地の縁。動かない人形） | `battle_brass` | 静か | `talk_warden` | 真鍮の人形の主題 |
| 番外 8「月の無い野」 | `battle_cloaks`（月の無い野。魔女と狼） | `battle_cloaks` | 静か | `talk_warden` | 黒外套の主題 |
| 番外 9「巻かれた大砲」 | `battle_brass`（谷の底の砲。張りつめる） | `battle_brass` | 静か | `talk_warden` | 真鍮の人形の主題 |

**決着のあと**: ファンファーレのあとは、ループの静かな曲を続ける（ファンファーレのあとの無音で決着の画面を待たせない）。
ストーリーの話は、その話のあとの会話の曲（`after_music`。「次へ」で、そのまま会話へつながる）。対戦モードは、人の軍の物語の日常の会話の曲（`army_look.gd` の `after_result`。表に無い軍は `talk_calm`）。
「同じマップで再戦」「新しいマップ」では、対戦の曲へ戻る。
リプレイ（決着の画面の「リプレイ」）は、その対戦の曲を頭から鳴らし直し、リザルトへ戻ると決着の曲を鳴らし直す（`docs/battle-view.md` の「リプレイ」）。

- 勝ったときの調子（`victory_mood`）は、話のファイルが選ぶ。`bright`（明るい。既定）はファンファーレを鳴らす。
  `quiet`（静か）は、亡者を送る話や、重い真実が明かされる話など、明るい曲が合わない話に当てる（どの話かは話のファイルが正）。
- 負けにも、ファンファーレの代わりの負けの曲を鳴らし、そのあと静かな曲（勝ちと同じ流れ。負けの空気を長引かせない）。

**終盤**: 対戦の途中で、どちらかの将の HP が半分以下になったら（倒れたときも）、終盤の曲へフェードで替わる
（`sound_catalog.gd` の `CLIMAX_KING_HP`、判定は `climax_reached`）。終盤の曲は、対戦モードは軍ごと（上の「対戦モードの曲」の表。`army_look.gd` の `climax`）、
ストーリーは話のファイルの `climax_music`。いまの話は、どれも対戦の曲と同じ曲を書いて、終盤でも替えない（主題の話と物語の最終章。同じ曲なら鳴らし直さない。曲そのものの 2 回目のサビで盛り上げる。下の「物語ごとの曲の設計」）。
`climax_music` を書かない話と表に無い軍は `battle_climax`（Epic Boss Battle。`CLIMAX_MUSIC`）だが、いまは鳴る所が無い。

- 1 対戦に 1 回だけ。替えたら戻さない（新しい対戦を始めると、その対戦の曲に戻る）。決着がついたあとは替えない（決着の曲を消さない）。
- どちらの将かは問わない。曲が形勢（どちらが優勢か）を告げると気が散るので、「戦いが山場に来た」ことだけを知らせる。
- 必殺技が使えるようになったことは合図にしない（ゲージは両陣営で何度もたまり、山場と重ならない）。

- 曲は、どの場面で鳴らすかを次の順で決める: 流れが渡すもの（対戦の `battle_source.gd` の `music`、会話（`talk_scene.gd`）の `music()`）が決めていればその曲、
  決めていなければ場面の表の曲（`scene_flow.gd` の `music_for`）。対戦の画面は、新しい対戦を始めるたびに `music` の曲にする
  （「新しいマップ」で見た目が替われば曲も替わる。同じ曲なら鳴らし直さない）。
- 曲の大きさは、曲の平均の大きさ（EBU R128 の積分ラウドネス）を測ってそろえた。対戦の曲（終盤の曲も）は -21.5 LUFS、会話の曲は -20 LUFS、決着の曲は -19.5 LUFS ほど
  （会話の間の対戦の曲は、そこから `TALK_BATTLE_DB` 下げる。測った値は下の「大きさ」）
  （`volume_db` = ねらい - 測った値）。効果音（下の「対戦の音」）が埋もれないよう、対戦の曲を上げすぎない。耳では確かめていない。
- 曲が替わるときは、消える曲と入る曲を `Sound.FADE_TIME` 秒重ねてつなぐ（場面の切り替えの暗転と同じころ）。**同じ曲なら鳴らし直さない。**
- 優勢・劣勢で曲を替えることはしない（じっくり考えるゲームで、曲が形勢を告げると気が散る）。替えるのは上の「終盤」だけ。
- 曲ごとの大きさの釣り合いは、表の `volume_db` で取る。

### 物語ごとの曲の設計

人間の方針（Issue #46 の 12/1。https://github.com/mattyan1053/pj-legion/issues/46#issuecomment-7316915627 ）:
「同じ作曲家の曲をベースにしたものを同じ物語にまとめる」「同じ敵なら曲あわせる」「最終章だけで使う曲を用意してそこは盛り上がるように」
「同じ作曲家でなくても、バロックとかみたいに時代を揃えて、物語ごとに曲の特徴がある」「アレンジはゲーム全体を通して似たような楽器を使う」。

**元の曲**: 作曲の権利の切れた曲の楽譜のデータ（データそのものも再配布できるライセンスのもの。出どころとライセンスは `assets/audio/classical/README.md` と `tools/classical_bgm/<曲>/LICENSE.txt`）から、
「冬」「夏」と同じ道具（`tools/classical_bgm/`）で編曲して作る。演奏の録音は、再配布のはっきりしたものだけ。

| 物語 | 元にする作曲家・時代 | 訳 | 主役の楽器・テンポ |
| --- | --- | --- | --- |
| 連邦（ベルク） | ヴィヴァルディ「四季」（バロック。1725 年ごろ） | 冬を越すための燃料の物語で、最後の話は「冬」。楽譜は 4 曲とも Mutopia に、同じ浄書者・同じ形（独奏と弦の 5 つのパート、CC BY-SA 3.0）でそろう | 独奏ヴァイオリンと弦・金管。♩=88〜104 |
| 騎士領（リュエル） | 古典派（モーツァルト・ベートーヴェン。1785〜1808 年） | 修練場の掟と礼節の物語。バロックの連邦と時代で分かれる。ルネサンスは、Mutopia にあるのが短い歌ばかりで、戦いの 1 周（1〜2 分）の素材にならない | 同じ楽器の組。テンポは ♩=132〜144 |
| 番外（連邦の見回り） | 会話は連邦と同じ「四季」、魔物の主題はロマン派（グリーグ・シューベルト・チャイコフスキー。1820〜1878 年） | 見回りの隊は連邦の兵。相手は縫い代から出た魔物で、連邦とも騎士領とも違う「外」の者なので、時代を分けた。会話と作曲家が違うので、出撃準備の前の会話から対戦の曲を小さく鳴らしてつなぐ（`INTRO_THEMES`。テストが確かめる） | 同じ楽器の組。♩=120〜138 |
| どの物語でも出る相手（亡者・番人） | 相手の主題を、物語の時代より優先する | 「同じ敵なら曲あわせる」 | 同じ |
| タイトル・選ぶ画面・決着（どの物語でもない額縁） | ムソルグスキー「展覧会の絵」（ロマン派。1874 年） | ゲームの顔なので、2 つの物語のどちらの作曲家・時代にも寄らない曲。絵から絵へ歩く「プロムナード」を選ぶ画面に、終わりの「キエフの大門」をタイトルと勝ちに、「カタコンベ」を負けに。亡者の主題「禿山」と同じ作曲家。楽譜は CC BY-SA 4.0（音も CC BY-SA 4.0） | 同じ楽器の組。タイトルは戦いの曲と同じ作り（♩=104）、選ぶ画面は会話の曲と同じ静かな作り（♩=80）、決着は 1 回だけ鳴らす短い形（20 秒あまり） |

- **編曲の楽器はゲーム全体で同じ組**（`tools/classical_bgm/tones.py` の `blend`: 独奏ヴァイオリン・弦・低い弦・コントラバス・合唱・ホルン・金管・ティンパニ・ドラム・シンセの低音とパッド・リード。会話の曲のためにピッツィカートの弦を足した）。
  物語の違いは、元の曲と、組の中で前に出す楽器とテンポで出す。戦いの曲の作りはどれも「冬」（山4）と同じ型（入り → 独奏 → 溜め → サビ → 抜き → 溜め → 2 回目のサビ → 締め → 戻り。`peak.py`）。
  会話の曲は、同じ組から少ない楽器を選んだ静かな作り（`quiet.py`。上の「会話の曲」）。
- **同じ相手には同じ曲（主題）**。物語の並びを越えて、その相手と戦う話には同じ曲を当てる（`sound_catalog.gd` の `THEMES`。主題は隣り合う話に続けて当たってよい）。
  主題の話は、終盤の曲へ替えない（`climax_music` に同じ曲。曲の 2 回目のサビで盛り上げる）。
- **最終章だけの曲**を物語ごとに 1 つ。最終章のほかでは鳴らさない（テストが確かめる）。いちばん盛り上がる作り（連邦は、2 回目のサビで調が上がる「冬」山4）。
- 対戦モードは、人の軍の物語の主題を回す（上の「対戦モードの曲」）。

くり返し出る相手（話を読んで拾った。主題を決めたものは太字）:

| 相手 | 出る話 | 主題 |
| --- | --- | --- |
| **教導隊**（連邦の稽古相手。最後は本気で道をふさぐ） | 連邦 1〜4・6・14 | **「春」第 1 楽章**（`battle_drill`） |
| **騎士長イェルダの隊**（連邦の物語で） | 連邦 7・8 | **「秋」第 1 楽章**（`battle_yelda`） |
| **番人**（祠と峠の古い番人。どの物語でも） | 連邦 5・13、騎士領 12、番外 3 | **「夏」第 3 楽章**（`battle_warden`） |
| **亡者・墓守**（どの物語でも） | 連邦 11・12、騎士領 2・10・11・14、番外 2（騎士領 15 は最終章の曲） | **ムソルグスキー「禿山の一夜」**（`battle_dead`。ピアノ編の楽譜から） |
| **修練の幻の隊**（騎士領の修練場） | 騎士領 1・3〜6 | **モーツァルト「アイネ・クライネ・ナハトムジーク」第 1 楽章**（`battle_trial`） |
| **ヴァルト少佐** | 連邦 15（最終章）、騎士領 9・12 | 連邦では最終章の曲、騎士領 12 は番人の主題。騎士領 9 は **ベートーヴェン「コリオラン」序曲**（`battle_wald`） |
| **セリス**（連邦の物語で） | 連邦 9・10 | **ヴィヴァルディ「秋」第 3 楽章「狩り」**（`battle_celis`。連邦は「四季」のまま） |
| **ハーデンの偵察隊**（騎士領の物語で） | 騎士領 7・8・13 | **ベートーヴェン 弦楽四重奏曲 作品 18-4 第 1 楽章**（`battle_scouts`。騎士領は古典派のまま） |
| **縫い代の魔物**（蝙蝠・石喰い・蟹と茸） | 番外 1・4・5 | **グリーグ「山の魔王の宮殿にて」**（`battle_beasts`） |
| **真鍮の人形**（巻かれた人形と歯車砲。機械） | 番外 7・9 | **チャイコフスキー「木の兵隊の行進」**（`battle_brass`。同じ。巻かれて動く兵隊の行進） |
| **黒い外套の一隊**（竜・悪魔・狼に姿を変える） | 番外 6・8 | **シューベルト「魔王」**（`battle_cloaks`。同じ。夜の野で姿を変えて迫る者） |

場面の役ごとの曲:

| 役 | 連邦（「四季」） | 騎士領（古典派） | 番外 |
| --- | --- | --- | --- |
| 対戦（相手の主題） | 教導隊 =「春」1、騎士長イェルダ =「秋」1、セリス =「秋」3、番人 =「夏」3、亡者 =「禿山」 | 修練の幻 =「アイネ・クライネ」1、ハーデンの偵察隊 = 作品 18-4、番人 =「夏」3、亡者 =「禿山」 | 番人 =「夏」3、亡者 =「禿山」 |
| 対戦（ほか） | （無し） | ヴァルト少佐 =「コリオラン」 | 縫い代の魔物 =「山の魔王」、黒外套 =「魔王」、真鍮の人形 =「木の兵隊」 |
| 最終章だけ | 「冬」1 山4（`battle_berk_final`。連邦 15。終盤も替えない） | 「運命」1（`battle_ruel_final`。騎士領 15。終盤も替えない） | — |
| 終盤 | 替えない（どの話も主題か最終章の曲） | 同じ | 同じ |
| 出撃準備 | 直前の会話の曲を続ける（上の表） | 同じ | 同じ |
| 会話（日常・夜・緊迫・悲しみ・明るい） | 「冬」2・「秋」2・「夏」2・作品 3-6 の Largo・「春」3（上の「会話の曲」） | 「アイネ・クライネ」2・「月光」1・K.421 1・「悲愴」2・「アイネ・クライネ」3 | 連邦と同じ |
| 会話（番人・亡者） | 番人 =「夏」2、亡者 =「禿山」の夜明け | 同じ | 同じ |
| 決着（勝ち・負け） | 「展覧会の絵」の「キエフの大門」の終わり・「カタコンベ」（どの物語でも同じ。下の表） | 同じ | 同じ |
| タイトル・選ぶ画面 | 「キエフの大門」・「プロムナード」（どの物語にも寄らない額縁） | 同じ | 同じ |

### BGM の組（聴き比べ）

オプションの「BGM の組」で、曲を候補の組に差し替えられる（`sound_catalog.gd` の `MUSIC_SETS`。既定は「いまの組」で、上の表のまま）。
候補の曲は人間が耳で選ぶためのもの（どれも CC0、`assets/audio/oga-bgm-sets/`）。聴いて決まったら、選んだ曲を `MUSIC` へ移し、組は畳む。
タイトルは `MUSIC` の `title` で、組では替わらない。

**いま、組を替えて鳴る曲が替わるのは、決着の曲（`victory`・`defeat`）だけ。** 組が差し替えるほかの名前（`talk_calm`・`talk`・`battle`・`battle_march`・`battle_climax`・`battle_boss`）は、
いまの軍と話では、どの組でも鳴る所が無い（会話と対戦の曲は、物語ごとの曲。上の「対戦モードの曲」と「物語ごとの曲の設計」）。

| 曲の名前（鳴る場面） | 候補 A | 候補 B | 候補 C |
| --- | --- | --- | --- |
| `talk_calm`（あとの会話の既定、表に無い軍の決着のあと。いまは鳴らない） | Beautiful Forest（nene） | Prologue Theme（CleytonKauffman） | — |
| `talk`（話に置かない。いまは鳴らない） | — | — | King's Feast（RandomMind） |
| `battle`（盤の見た目の曲: 草原。いまは鳴らない） | Hope（MintoDog） | Final Stand（iamoneabe） | — |
| `battle_march`（盤の見た目の曲: 尾根・採掘場。いまは鳴らない） | Some Militaristic Tune（Spring Spring） | Col Legno（Vehicle） | — |
| `battle_climax`・`battle_boss`（終盤の既定、中ボス。いまは鳴らない） | Epic Endgame Cinematic（cynicmusic） | Duel of the Dungeons（Umplix） | — |
| `victory`（勝ち） | Victory（Umplix） | Victory Fanfare Short（cynicmusic） | — |
| `defeat`（負け） | Game Over（Kistol） | Bittersweet（Emma_MA） | Lose Game Short Music Clip（Robin Lamb） |

- 「編曲」の組は、ヴィヴァルディの「冬」第 1 楽章と「夏」第 3 楽章を楽譜のデータから編曲した曲（`assets/audio/classical/`。CC BY-SA 3.0。作り方は `tools/classical_bgm/`）。
  版はオプションの「編曲の版」で選ぶ（`sound_catalog.gd` の `ARRANGEMENT_SETS`。選択肢は短く書く）:
  **山4（既定。選択肢の名前は「冬」）** は、「冬」を暗く重く（伸ばす音の揺れ、旋律を 1 オクターブ下のシンセ、合奏の動機を全部の層のユニゾンで 1 音ずつ区切って打つ。♩=88）組み、
  1 周をゲーム音楽の型（入り → 独奏 → 溜め → サビ = 合奏の動機 → 抜き → 溜め → 2 回目のサビ → 締め → 戻り）に並べて、
  層・音域・刻み・和音の厚さ・左右の広がりで山と谷を作り、2 回目のサビで調を半音上げた版（`tools/classical_bgm/peak.py`。楽器ごとの音源は `tones.py`）。
  人間が聴いて既定に決めた（Issue #46 の 12/1「山４いいんじゃない？これでいこう」）。転調の無い山3 は聴き比べの組に無い（ogg を入れていない。前の設定で山3 を選んでいたら山4 に読み替える。`settings.gd` の `_migrate`）。
  締めのあとに戻りの 1 小節（もとの調の VI → V）を置いて、ループのつなぎ目をほかの小節の境目と区別できない程度にならした（`tools/classical_bgm/seam.py` で測る）。
  夏は、「夏」第 3 楽章を同じ作りで（転調なし）組んだ版。旧夏は前の「夏」（比べ用。強い所だけを切り出して全部 f）。
  聴き比べて外した版（山1・山2・山3・新重・暗重・重 など）は ogg を入れていない。作り直し方は `assets/audio/classical/README.md`。表記はクレジットの表（`game/credits.csv`）にある。
  どれも `battle_climax`・`battle_boss`・`battle_eve`・`battle_last`・`battle_final` だけを差し替える。**いまは、どの名前も鳴る所が無いので、「編曲」の組と「編曲の版」を選んでも、鳴る曲は「いまの組」と同じ。**
  「冬」山4 と「夏」は、組と関係なく、連邦の最終章の曲（`battle_berk_final`）と番人の主題（`battle_warden`）として鳴る。
  置き場（「BGM の組」が編曲のとき。版ごと）:

  | 役 | 冬（山4。既定） | 夏 | 旧夏 |
  | --- | --- | --- | --- |
  | `battle_boss`（中ボス） | 夏 | 夏 | 旧夏 |
  | `battle_climax`（終盤の既定） | 冬 山4 | 夏 | 旧夏 |
  | `battle_eve`・`battle_last`・`battle_final` | 冬 山4 | 夏 | 旧夏 |

- 組に無い曲（「—」と、表に無い曲）は、いまの組のまま鳴る。ループかどうかは、差し替える前の曲と同じ（テストが確かめる）。
- 組を替えると、いま鳴っている曲もその組の曲へフェードでつなぎ直す（決着の曲の間は替えない）。
- 大きさは、上と同じねらいの積分ラウドネスにそろえた（`volume_db`）。

### 消す候補（exe を軽くする）

音は exe の中でいちばん大きい（`assets/audio/` の ogg 116 個、87.2 MB）。既定の組で、ゲームのどこからも鳴らない曲・音を数えた
（全部の物語の全部の話の場面と、対戦モードの全部の軍 × 全部のマップ、タイトル・選ぶ画面・決着。MB は 1,048,576 バイト）。合わせて 50 個、61.7 MB。
**消すかは人間が決める**（ここは一覧だけ。消すときは、ファイルと `sound_catalog.gd` の行と `assets/` の README・`game/credits.csv` の行を一緒に）。

- **BGM の組の候補 A・B・C だけが使う曲（14 曲、14.7 MB）。** 既定の組では鳴らない。組を選んで鳴るのは決着の曲の 5 曲（1.1 MB）だけで、
  ほかの 9 曲（13.6 MB）は、どの組でも鳴らない（上の「BGM の組」）。どれも `assets/audio/oga-bgm-sets/`。

  | ファイル | 大きさ | 組 |
  | --- | --- | --- |
  | `some_militaristic_tune.ogg` | 4.4 MB | A の `battle_march` |
  | `epic_endgame_cinematic.ogg` | 1.3 MB | A の `battle_climax`・`battle_boss` |
  | `kings_feast_loop.ogg` | 1.2 MB | C の `talk` |
  | `beautiful_forest.ogg` | 1.2 MB | A の `talk_calm` |
  | `prologue_theme.ogg` | 1.2 MB | B の `talk_calm` |
  | `final_stand.ogg` | 1.2 MB | B の `battle` |
  | `duel_of_the_dungeons.ogg` | 1.1 MB | B の `battle_climax`・`battle_boss` |
  | `hope_orchestral_battle.ogg` | 1.1 MB | A の `battle` |
  | `col_legno.ogg` | 1.0 MB | B の `battle_march` |
  | `bittersweet.ogg` | 0.5 MB | B の `defeat`（組を選べば鳴る） |
  | `game_over_kistol.ogg` | 0.2 MB | A の `defeat`（同じ） |
  | `victory_fanfare_short.ogg` | 0.2 MB | B の `victory`（同じ） |
  | `victory_umplix.ogg` | 0.1 MB | A の `victory`（同じ） |
  | `lose_game_short.ogg` | 0.1 MB | C の `defeat`（同じ） |

- **どの話にも当てていない対戦の曲（7 曲、9.6 MB）。** `MUSIC` に残っているが、話のファイルが選ばない。
  `oga-battle/qazijamjam.ogg`（`battle_rout`、2.6 MB）・`oga-battle/the_march_of_devils_dome.ogg`（`battle_undead`、1.5 MB）・`oga-battle/the_final_battle.ogg`（`battle_final`、1.3 MB）・
  `oga-battle/determined_pursuit_loop.ogg`（`battle_tense`、1.2 MB）・`oga-battle/the_fire_dragon_loop.ogg`（`battle_boss`、1.1 MB）・
  `oga-bgm-sets/a_legend_will_rise.ogg`（`battle_last`、1.0 MB）・`oga-bgm-sets/last_journey.ogg`（`battle_eve`、0.9 MB）。
  `battle_boss`・`battle_eve`・`battle_last`・`battle_final` は、BGM の組と「編曲」の組が差し替える名前でもある（差し替えても鳴らない）。
- **盤の見た目の曲と、終盤の既定の曲（8 曲、11.8 MB）。** どれも `oga-battle/`: `laments_of_the_war.ogg`（`battle_lament`、2.7 MB）・`sigil.ogg`（`battle_crystal`、2.4 MB）・
  `epic_boss_battle_loop.ogg`（`battle_climax`、1.5 MB）・`great_labyrinth.ogg`（`battle_ruins`、1.4 MB）・`fantasy_battlegrounds.ogg`（`battle_fields`、1.1 MB）・
  `battle_theme_a_loop.ogg`（`battle`、1.0 MB）・`the_battlefield.ogg`（`battle_march`、1.0 MB）・`a_knights_challenge.ogg`（`battle_knight`、0.6 MB）。
  表に無い軍・曲を書かない話の既定（上の「対戦モードの曲」と「終盤」）として表に残してある。消すなら、既定を物語の主題に替えてから（コードの変更）。
- **会話の曲の既定と、酒場の曲（2 曲、1.6 MB）。** `oga-talk/waiting_ii.ogg`（`talk_calm`、1.0 MB。あとの会話の曲を書かない話・表に無い軍の決着のあとの既定）と、
  `randommind/medieval_the_old_tower_inn_loop.ogg`（`talk`、0.7 MB。話の一覧の曲と同じ曲集なので話に置かない）。どちらも、いまは鳴る所が無い。
- **`MUSIC` から外した、CC0 の会話の曲（13 曲、14.7 MB）。** 会話の曲を物語ごとの曲（上の「会話の曲」）にしたので、表に無い。ファイルと README・クレジットの行は残してある。
  `oga-talk/` の `rising_moon.ogg`（2.1 MB）・`wooden_inn.ogg`（2.1 MB）・`grasslands.ogg`（1.7 MB）・`ending_scene.ogg`（1.5 MB）・`aftermath.ogg`（1.3 MB）・
  `forest_exploration_loop.ogg`（1.0 MB）・`prepare_your_swords.ogg`（0.8 MB）・`the_confrontation.ogg`（0.8 MB）・`a_new_town.ogg`（0.6 MB）・`waiting_iii_loop.ogg`（0.3 MB）・`a_cold_wind.ogg`（0.3 MB）、
  `randommind/` の `fantasy_lament_for_a_warriors_soul.ogg`（1.6 MB）・`medieval_rejoicing_loop.ogg`（0.5 MB）。
- **`MUSIC` から外した、前のタイトル・選ぶ画面・決着の曲（4 曲、8.0 MB）。** `oga-bgm-sets/the_last_horn.ogg`（前の `title`、3.4 MB。人間が聴いて選んだ曲。戻すなら `sound_catalog.gd` の `title` の `path` だけ）・
  `randommind/medieval_exploration.ogg`（前の `menu`、3.6 MB）・`randommind/medieval_defeat_theme.ogg`（前の `defeat`、0.6 MB）・`randommind/medieval_victory_theme.ogg`（前の `victory`、0.4 MB）。
- **「編曲」の組の比べ用（1 曲、1.2 MB）。** `classical/summer_storm.ogg`（旧夏）。組を選んでも鳴らない（上の「BGM の組」）。`classical/` のほかの曲は、どれも鳴る。
- **どこからも鳴らない効果音（1 つ、15 KB）。** `assets/audio/bmaczero/mechanical1.ogg`（機械の兵の動き出しの候補として入れた。表に無い）。

**音のほかに exe を軽くできる所**（どれも消すかは人間が決める）:

- 使っていない 3D の形（4 つ、1.3 MB）。どれも構想（機械の国・変身する種族）の候補として入れ、まだ使っていない（`assets/` の README に「まだ使っていない」とある）:
  `assets/quaternius/cute/YellowDragon.fbx`・`YellowDragon_Texture.png`（1.0 MB）、`assets/quaternius/turrets/Upwards_1.fbx`（37 KB）、
  `assets/kaykit/medieval-hexagon/building_lumbermill_yellow`・`building_watermill_yellow`（`.gltf`・`.bin`。0.3 MB）。
- KayKit の人物（`assets/kaykit/adventurers/` の 5 つ、`skeletons/` の 4 つ）は、取り込んだ形が 1 つ 1.2〜1.8 MB（合わせて 13.7 MB）。大半は同梱の動きの数。
  使わない動きを取り込みの設定で外せば軽くなる見込み（どれだけ減るかは測っていない。見た目と動きに触るので、別の仕事）。
- 絵（2.8 MB）とフォント（7 MB。3 つとも使っている）は小さいか、使っている。

### 効果音

操作の音と、対戦の音。どちらも控えめな大きさで、BGM の下に置く。曲がクラシックの編曲（弦・木管・太鼓）なので、効果音も木・紙・布・金属・鐘・魔法の、生の音にそろえる（電子音・ビット音源は使わない）。

#### 画面と出来事ごとの表

「鳴る音」の名前は `game/sound_catalog.gd` の `EFFECTS`。大きさ・長さは下の「大きさ」の表。「—」は鳴らさない（理由を書く）。

| 画面・出来事 | 鳴る音 |
| --- | --- |
| ボタンに乗る | — （マウスを動かすだけで鳴り続けるので鳴らさない。乗せた見た目と説明で分かる） |
| ボタンを押す | `ui_click`（同じフレームにほかの音が鳴るなら譲る）。決める・戻るボタンは `ui_confirm`・`ui_back`（下の「操作の音」） |
| 押せないボタンを押す | `ui_denied` |
| 戻る（右クリック・Esc） | `ui_back` |
| キーボードで選ぶ先が動く（矢印・Tab） | `ui_move`（ごく小さい。ボタン・カード・盤のマスの枠・会話の答え） |
| 窓が開く・閉じる | `menu_open`・`menu_close`（システムメニュー・ログ）。ほかの窓は開くときだけ `menu_open` |
| 会話の送り | `ui_click`。1 つ前の文へは `ui_back`、最後まで送ったら `ui_confirm` |
| 兵の選択・決定 | `ui_confirm` |
| 兵の移動・待機 | — （何体も続けて動くので、足音は鳴り続けてうるさくなる） |
| 攻撃が当たる・被弾 | `hit_*`（当たり方ごと）。機械の兵は `hit_machine`。クリティカル・防いだは `critical`・`blocked` を重ねる |
| 倒れる | `defeated`。機械の兵は `wreck` |
| 回復 | `heal` |
| スキル | `skill_*`（系統ごと） |
| 札を引く・使う・捨てる | `card_draw`・`card_play`・`card_discard`。捨て札が山に戻ったら `pile_shuffle` |
| 必殺の見せ場 | `finisher`（帯）→ `ult`（技の名前）→ 技ごとの音（`finisher_moves.gd` の `SOUNDS`） |
| 必殺のゲージ | `special_ready`（必殺の札が使える）・`ult_ready`（必殺技がいっぱい） |
| 番の帯 | `phase`（中立の番は鳴らさない） |
| 増援 | `phase` |
| 変身 | `boss_roar` |
| 修理 | `repair_due`（兆し）・`repair`（直った） |
| 大砲（機械の兵の攻撃） | `hit_machine` |
| 勝利・敗北 | 決着の曲（BGM の `victory`・`defeat`）。決着の画面の DEFEAT が落ちたときに `hit_slam`、MVP で `relic`、戦績の行で `ui_click` |
| 解放の窓 | `unlock` |
| セーブ | — （オートセーブは場面の替わり目に起き、替わり目の音と重なるので鳴らさない。隅の保存の印で知らせる） |

#### 操作の音

| 名前 | 鳴るとき |
| --- | --- |
| `ui_click` | ボタンを押した（どの画面のボタンも）。同じフレームにほかの音が鳴るなら、そちらに譲る。会話の文を送った、音量のスライダーを離した、決着の画面の戦績が 1 行出たとき、捨てる札の窓で札を選んだ・外したとき（マウスでもキーでも）も |
| `ui_move` | キーボードで選ぶ先が動いた: 画面・窓のボタンを矢印・Tab で選び替えた（`key_nav.gd` の `moved_sound`）、一覧の画面のカード（`card_picker.gd`）、盤のマスの金の枠、会話の答えの印。同じフレームにほかの音が鳴るなら譲る |
| `ui_confirm` | 決めた: 盤の上で駒・行動を決めた、タイトルの「ストーリー」「対戦」、セーブデータ・物語・話・マップのカード（キーで決めたときも）、対戦設定の「対戦開始」、出撃準備の「出撃」、部隊編成の「編成完了」と軍の札、決着の画面の行き先のボタン、会話の選択肢、主人公の名前の「決定」、会話を最後まで送った |
| `ui_back` | 1 つ戻した: 盤の上の右クリック・Esc で何かを戻した、システムメニューの中で戻った（確かめ・オプション → メニュー）、確かめの窓でやめた、会話で 1 つ前の文へ戻った、カードの並ぶ画面と出撃準備を右クリック・Esc で戻った |
| `ui_denied` | 押せない（灰色の）ボタンを押した |
| `deck_hire` / `deck_equip` | 部隊編成で兵を雇った（鎧の当たる音）、持ち物を持たせた（刃を収める音）。部隊から外す・持ち物を減らすは `ui_back` |
| `menu_open` / `menu_close` | システムメニュー・ログを開いた、閉じた。`menu_open` は、ほかの窓（駒の詳しい情報、捨て札、札の山から選ぶ窓、会話の選択肢・問い、主人公の名前）を開いたときも |

- 同じフレームに同じ音は 1 回だけ鳴らす。

#### 対戦の音

対戦の再生（`battle_playback.gd`）と演出の起点（`battle_effects.gd`）が、演出の出る瞬間に鳴らす。**再生の待ち時間は、音のために変えない。**

| 名前 | 鳴るとき |
| --- | --- |
| `hit_slam` / `hit_slash` / `hit_shot` / `hit_magic` / `hit_plain` | 攻撃が当たった瞬間。当たり方（`battle_effects.gd` の `Style`）ごとに、叩く・斬る・撃つ・魔法・そのほか。`hit_slam` は、決着の画面の DEFEAT が落ちて止まったときにも鳴る |
| `critical` | クリティカル。当たった音に重ねる |
| `blocked` | 状態（バリアなど）が攻撃を防いだ。当たった音に重ねる |
| `defeated` | 駒が倒れた |
| `explosion` | 樽が爆発した |
| `heal` | 回復した（回復役・泉・再生・聖域） |
| `skill_fire` / `skill_guard` / `skill_holy` / `skill_wind` / `skill_focus` | スキルの形が対象に届いた瞬間。系統ごと（`battle_effects.gd` の `SKILL_SOUNDS`）: 炎、守り（バリケード・ディバインシールド・骨太鼓）、聖（聖域・骨起こし）、風と影（スモークグレネード・シャドウステップ）、集中（照準・アドレナリン注射） |
| `card_draw` / `card_play` / `card_discard` / `pile_shuffle` | 札を引いた（本をめくる）、札を使った（札が飛び立つ瞬間。紙を置く）、札を捨てた・捨てさせられた、捨て札が山に戻った。必殺の札は `card_play` を鳴らさず、見せ場の音だけ |
| `finisher` | 必殺の見せ場の帯が走り込む（`docs/battle-view.md` の「必殺の見せ場」） |
| `ult` | 必殺技・必殺の札を使った（見せ場の帯に技の名前が滑り込む瞬間に 1 回）。技の動きは、技ごとの音（`finisher_moves.gd` の `SOUNDS`） |
| `special_ready` | 必殺の札のゲージが使える量（50%）に届いた（`ult_ready` と同じ鐘を小さく） |
| `ult_ready` | 必殺技のゲージがいっぱいになった |
| `portal` | ポータルで転移した |
| `relic` | 聖遺物を手に入れた。決着の画面の MVP が出たときも |
| `capture` | 拠点の占拠・確保が進んだ（途切れたときは鳴らさない） |
| `level_up` / `evolved` | レベルが上がった、進化した |
| `boss_roar` | 中ボスが現れた（ふつうの中立の駒が湧いたときは鳴らさない）。話の敵が変身した |
| `phase` | 陣営の番が始まった（中立の番は鳴らさない）。増援の組が現れたときも |
| `hit_machine` | 機械の兵（`docs/machines.md`）の攻撃が当たった瞬間。当たり方の音の代わりに、金属を打つ音 |
| `wreck` / `repair` | 機械の兵が倒れて残骸になった（金属の重い当たり）、巻き手が残骸を直した（ぜんまいを巻く） |
| `repair_due` | 残骸に直る兆しが新しく付いた（時計の刻み。控えめに。巻き手が隣に来たとき） |

ストーリーの音（`unlock`）: 話のクリアで増えたものの窓（`unlock_window.gd`）が開いたとき、鐘を 1 度（聖遺物と同じ鐘を少し大きく）。

- 決着は、決着の曲（BGM の `victory` / `defeat`）が知らせるので、別の効果音は鳴らさない。
- 移動（足音）と待機は鳴らさない。駒が何体も続けて動くので、足音は鳴り続けてうるさくなる。
- **重ならないように**（同時に鳴って濁らないように。`game/sound.gd` の `play`）:
  - 必殺技の効果（駒ごとの状態）、スキルと爆発のダメージ（駒ごとの被弾）には、駒ごとの音を付けない（スキル・爆発・必殺技の音が 1 回鳴る）。
  - 表の `gap` の秒数の間は、同じ音を鳴らし直さない（泉の回復が何体も続く、など）。キーを押しっぱなしで選ぶ先が続けて動く音（`ui_move`）、番の始めに札を何枚も引く音（`card_draw`）も。
  - **同じ音は、同時に 2 つ（`game/sound.gd` の SAME_LIMIT。表の `limit` で替えられる）までしか鳴らさない。** 範囲の攻撃・手札の決まりで味方の全員が続けて被弾する、などで、同じ音が何重にも重ならない。
  - **同じフレームに違う音がいくつも鳴るとき**（被弾とクリティカルと倒れた、など）は、2 つ目から 0.03 秒（`game/sound.gd` の STAGGER）ずつ遅らせる（3 つ目までずらす）。頭の打音が 1 点に重なって割れないように。
  - **必殺の見せ場の音（`finisher`・`ult`）を鳴らしてから 1.2 秒は、札・ゲージ・操作の小さい音を 9 dB 下げる**（表の `hush`・`hushable`、`HUSH_DB`）。必殺の札が飛び立つ所で、札を引く・捨てる音とゲージの鐘が見せ場に重なって濁らないように。技ごとの音（当たった音など）は下げない。
  - 効果音の声は 10（`game/sound.gd` の EFFECT_VOICES）。空いている声から使い、鳴っている声は、全部ふさがっているときだけ、いちばん前のものを譲る。
- 大きさは、BGM より少し下、操作の音より少し上にそろえた（素材ごとの大きさを測って `volume_db` で合わせた。下の「大きさ」）。必殺技の見せ場の音だけ少し大きい。

### 大きさ

曲と効果音の大きさを測った値（`ffmpeg` の `ebur128`）。鳴る大きさ = 測った値 + `volume_db`（設定の音量を掛ける前）。

- 曲は、曲の平均の大きさ（積分ラウドネス）。ねらいは、会話 -20 LUFS・対戦（終盤も）-21.5 LUFS・決着の曲（勝ち・負け）-19.5 LUFS。
  決着の曲は、対戦の曲より少しだけ前に出す（ファンファーレとして聞こえる程度）。
  候補 C の負け（Lose Game Short）は、素材がもう頭打ち（ピーク -0.7 dBFS）なので上げない。
- 効果音は短いので、鳴っている間でいちばん大きい所（0.4 秒の窓の大きさの最大。素材の後ろに 0.5 秒の無音を足して測る）。
  対戦の音は -36〜-21 dB、操作の音は -46〜-34 dB ほど（0.1 秒ほどの短い音は、窓に対して短いので小さく出る）。
  解放の窓の鐘（`unlock`）は曲より大きくならないように、必殺の札のゲージの鐘（`special_ready`）は操作の音に埋もれないようにした。
- **操作の音（`ui_` と `menu_` で始まる音）は、会話の静かな曲の上でうるさくないように、どれも -33.6 dB（`sound_catalog.gd` の UI_CEILING_DB）以下にした**（テストが表と比べる）。
  会話の曲のいちばん静かな所（曲ごとに、3 秒の窓の大きさの下から 1 割の所。`volume_db` を足す）は、静かな会話（`talk_calm` の Waiting II）で -25.6 LUFS（`sound_catalog.gd` の TALK_QUIET_LUFS）、
  クラシックの編曲の会話の曲で -24〜-22 LUFS。そこから 8 dB 下を上限にした。ボタンの音（`ui_click`）は -41 dB、選ぶ先が動いた音（`ui_move`）は -46 dB で、さらに下。
- 長さは、決まった所でしか鳴らない鐘（`relic`・`unlock`）と竪琴（`level_up`）のほかは 1.4 秒以下。高すぎる音・長すぎる音と電気の弾ける音は使わない（同じ集まりの中の音に替えるか、切る。`assets/audio/*/README.md`）。
- 測り直すときは、表の素材に同じ測り方をして、ねらいとの差を `volume_db` に足す。耳では確かめていない。

| 曲 | 素材 | 測った値（LUFS） | `volume_db` | 鳴る大きさ（LUFS） |
| --- | --- | --- | --- | --- |
| `title` | gate_peak.ogg | -16.0 | -3.5 | -19.5 |
| `menu` | menu_promenade.ogg | -16.0 | -3.5 | -19.5 |
| `battle` | battle_theme_a_loop.ogg | -10.4 | -11.0 | -21.4 |
| `battle_ruins` | great_labyrinth.ogg | -11.6 | -10.0 | -21.6 |
| `battle_crystal` | sigil.ogg | -17.7 | -4.0 | -21.7 |
| `battle_fields` | fantasy_battlegrounds.ogg | -11.3 | -10.0 | -21.3 |
| `battle_march` | the_battlefield.ogg | -17.0 | -4.5 | -21.5 |
| `battle_knight` | a_knights_challenge.ogg | -13.3 | -8.0 | -21.3 |
| `battle_lament` | laments_of_the_war.ogg | -10.9 | -10.5 | -21.4 |
| `battle_tense` | determined_pursuit_loop.ogg | -12.9 | -8.5 | -21.4 |
| `battle_boss` | the_fire_dragon_loop.ogg | -13.4 | -8.0 | -21.4 |
| `battle_rout` | qazijamjam.ogg | -12.9 | -8.5 | -21.4 |
| `battle_last` | a_legend_will_rise.ogg | -10.2 | -11.5 | -21.7 |
| `battle_eve` | last_journey.ogg | -12.9 | -8.5 | -21.4 |
| `battle_undead` | the_march_of_devils_dome.ogg | -11.5 | -10.0 | -21.5 |
| `battle_climax` | epic_boss_battle_loop.ogg | -6.9 | -14.5 | -21.4 |
| `battle_final` | the_final_battle.ogg | -13.9 | -7.5 | -21.4 |
| `talk` | medieval_the_old_tower_inn_loop.ogg | -17.5 | -2.5 | -20.0 |
| `talk_calm` | waiting_ii.ogg | -19.1 | -1.0 | -20.1 |
| `talk_berk_day` | talk_winter2.ogg | -16.0 | -4.0 | -20.0 |
| `talk_berk_night` | talk_autumn2.ogg | -16.0 | -4.0 | -20.0 |
| `talk_berk_bright` | talk_spring3.ogg | -16.0 | -4.0 | -20.0 |
| `talk_berk_sad` | talk_op3.ogg | -16.0 | -4.0 | -20.0 |
| `talk_warden` | talk_summer2.ogg | -16.0 | -4.0 | -20.0 |
| `talk_ruel_day` | talk_romanze.ogg | -16.0 | -4.0 | -20.0 |
| `talk_ruel_night` | talk_moonlight.ogg | -16.0 | -4.0 | -20.0 |
| `talk_ruel_bright` | talk_menuetto.ogg | -16.0 | -4.0 | -20.0 |
| `talk_ruel_tense` | talk_k421.ogg | -16.0 | -4.0 | -20.0 |
| `talk_ruel_sad` | talk_pathetique.ogg | -16.0 | -4.0 | -20.0 |
| `talk_dead` | talk_dawn.ogg | -16.0 | -4.0 | -20.0 |
| `battle_wald` | coriolan_peak.ogg | -16.0 | -5.5 | -21.5 |
| `battle_beasts` | mountain_peak.ogg | -16.0 | -5.5 | -21.5 |
| `battle_cloaks` | erlking_peak.ogg | -16.0 | -5.5 | -21.5 |
| `battle_brass` | soldiers_peak.ogg | -16.0 | -5.5 | -21.5 |
| `victory` | victory_gate.ogg | -16.0 | -3.5 | -19.5 |
| `defeat` | defeat_catacombae.ogg | -16.0 | -3.5 | -19.5 |
| `talk_calm`（組） | beautiful_forest.ogg | -15.1 | -5.0 | -20.1 |
| `battle`（組） | hope_orchestral_battle.ogg | -10.0 | -11.5 | -21.5 |
| `battle_march`（組） | some_militaristic_tune.ogg | -16.0 | -5.5 | -21.5 |
| `battle_climax`（組） | epic_endgame_cinematic.ogg | -12.9 | -8.5 | -21.4 |
| `battle_boss`（組） | epic_endgame_cinematic.ogg | -12.9 | -8.5 | -21.4 |
| `victory`（組） | victory_umplix.ogg | -11.0 | -8.5 | -19.5 |
| `defeat`（組） | game_over_kistol.ogg | -18.4 | -1.0 | -19.4 |
| `talk_calm`（組） | prologue_theme.ogg | -19.3 | -0.5 | -19.8 |
| `battle`（組） | final_stand.ogg | -14.6 | -7.0 | -21.6 |
| `battle_march`（組） | col_legno.ogg | -13.8 | -7.5 | -21.3 |
| `battle_climax`（組） | duel_of_the_dungeons.ogg | -12.6 | -9.0 | -21.6 |
| `battle_boss`（組） | duel_of_the_dungeons.ogg | -12.6 | -9.0 | -21.6 |
| `victory`（組） | victory_fanfare_short.ogg | -10.9 | -8.5 | -19.4 |
| `defeat`（組） | bittersweet.ogg | -21.2 | +1.5 | -19.7 |
| `talk`（組） | kings_feast_loop.ogg | -20.8 | +1.0 | -19.8 |
| `defeat`（組） | lose_game_short.ogg | -21.9 | +0.0 | -21.9 |
| 編曲（終盤・中ボスなど） | summer_peak.ogg | -16.0 | -5.5 | -21.5 |
| 編曲（終盤・中ボスなど） | winter_peak4.ogg | -16.0 | -5.5 | -21.5 |
| 編曲（終盤・中ボスなど） | summer_storm.ogg | -16.0 | -5.5 | -21.5 |

| 音 | 測った値（dB） | `volume_db` | 鳴る大きさ（dB） | ピーク（dBFS。`volume_db` を足したもの） | 長さ（秒） | 素材 |
| --- | --- | --- | --- | --- | --- | --- |
| `ui_click` | -26.5 | -14.5 | -41.0 | -17.1 | 0.16 | janschupke/wood-bowl-spoon-04.ogg |
| `ui_move` | -29.9 | -16.0 | -45.9 | -21.5 | 0.12 | janschupke/wood-bowl-spoon-03.ogg |
| `ui_confirm` | -20.7 | -13.5 | -34.2 | -13.5 | 0.25 | rubberduck/item_gem_01.ogg |
| `ui_back` | -22.0 | -12.0 | -34.0 | -15.5 | 0.66 | kenney/cloth1.ogg |
| `ui_denied` | -18.2 | -16.0 | -34.2 | -16.1 | 0.42 | kenney/dropLeather.ogg |
| `deck_hire` | -22.9 | -12.0 | -34.9 | -13.5 | 0.24 | rubberduck/bfh1_metal_hit_01.ogg |
| `deck_equip` | -17.7 | -17.0 | -34.7 | -18.2 | 0.29 | rubberduck/blade_01.ogg |
| `menu_open` | -35.1 | -2.0 | -37.1 | -13.5 | 0.15 | kenney/bookOpen.ogg |
| `menu_close` | -18.6 | -16.5 | -35.1 | -15.6 | 0.23 | kenney/bookClose.ogg |
| `hit_slam` | -15.1 | -15.0 | -30.1 | -12.9 | 0.46 | untamedpixels/impact_punch_heavy_002.ogg |
| `hit_slash` | -17.7 | -10.0 | -27.7 | -11.2 | 0.29 | rubberduck/blade_01.ogg |
| `hit_shot` | -21.5 | -12.0 | -33.5 | -13.6 | 0.25 | rubberduck/bfh1_wood_hit_01.ogg |
| `hit_magic` | -12.8 | -13.0 | -25.8 | -12.9 | 0.63 | rubberduck/spell_01.ogg |
| `hit_plain` | -21.6 | -12.0 | -33.6 | -14.2 | 0.39 | rubberduck/bfh1_hit_08.ogg |
| `critical` | -10.2 | -15.0 | -25.2 | -9.9 | 1.00 | janschupke/sword-clash-04.ogg |
| `blocked` | -22.9 | -9.0 | -31.9 | -10.5 | 0.24 | rubberduck/bfh1_metal_hit_01.ogg |
| `defeated` | -12.4 | -12.0 | -24.4 | -14.1 | 0.74 | rubberduck/bfh1_metal_falling_02.ogg |
| `explosion` | -11.8 | -18.0 | -29.8 | -15.1 | 1.30 | untamedpixels/fire_spell_impact_4.ogg |
| `boss_roar` | -14.1 | -13.0 | -27.1 | -14.3 | 1.04 | rubberduck/creature_roar_02.ogg |
| `heal` | -8.9 | -16.0 | -24.9 | -12.5 | 1.00 | untamedpixels/healing_spell_impact_10.ogg |
| `skill_fire` | -11.8 | -18.0 | -29.8 | -15.1 | 1.30 | untamedpixels/fire_spell_impact_4.ogg |
| `skill_guard` | -6.5 | -18.0 | -24.5 | -14.3 | 1.20 | untamedpixels/earth_spell_impact_4.ogg |
| `skill_holy` | -18.9 | -9.5 | -28.4 | -11.1 | 1.30 | untamedpixels/healing_spell_impact_15.ogg |
| `skill_wind` | -8.7 | -17.0 | -25.7 | -13.4 | 1.20 | untamedpixels/wind_spell_impact_5.ogg |
| `skill_focus` | -11.8 | -12.0 | -23.8 | -9.8 | 1.00 | untamedpixels/ice_spell_impact_5.ogg |
| `finisher` | -8.7 | -12.0 | -20.7 | -8.4 | 1.20 | untamedpixels/wind_spell_impact_5.ogg |
| `ult` | -14.3 | -8.5 | -22.8 | -10.9 | 1.40 | untamedpixels/earth_spell_impact_2.ogg |
| `special_ready` | -17.2 | -18.0 | -35.2 | -18.3 | 0.53 | rubberduck/bell_02.ogg |
| `ult_ready` | -17.2 | -14.0 | -31.2 | -14.3 | 0.53 | rubberduck/bell_02.ogg |
| `portal` | -13.2 | -14.0 | -27.2 | -14.5 | 0.55 | rubberduck/spell_02.ogg |
| `relic` | -4.9 | -18.0 | -22.9 | -17.9 | 1.78 | rubberduck/bell_03.ogg |
| `unlock` | -4.9 | -16.0 | -20.9 | -15.9 | 1.78 | rubberduck/bell_03.ogg |
| `capture` | -15.6 | -12.0 | -27.6 | -15.5 | 1.19 | rubberduck/gong_02.ogg |
| `level_up` | -11.4 | -12.0 | -23.4 | -11.6 | 1.80 | spring-spring/health_restore.ogg |
| `evolved` | -15.3 | -8.5 | -23.8 | -11.2 | 1.40 | untamedpixels/healing_spell_impact_7.ogg |
| `hit_machine` | -18.1 | -7.0 | -25.1 | -7.6 | 0.81 | rubberduck/sfx100v2_metal_hit_01.ogg |
| `wreck` | -16.8 | -11.0 | -27.8 | -11.1 | 0.67 | bmaczero/clank1.ogg |
| `repair` | -31.6 | +0.0 | -31.6 | -10.4 | 0.93 | bmaczero/multiwind2.ogg |
| `repair_due` | -29.7 | -2.0 | -31.7 | -8.6 | 1.00 | antumdeluge/clock-1.ogg |
| `card_draw` | -31.2 | -5.0 | -36.2 | -9.2 | 0.23 | kenney/bookFlip3.ogg |
| `card_play` | -22.4 | -6.5 | -28.9 | -7.6 | 0.28 | kenney/bookPlace1.ogg |
| `card_discard` | -33.3 | -3.0 | -36.3 | -11.1 | 0.43 | kenney/bookFlip2.ogg |
| `pile_shuffle` | -28.2 | -4.0 | -32.2 | -7.2 | 0.77 | kenney/bookFlip1.ogg |
| `phase` | -12.2 | -14.0 | -26.2 | -13.9 | 1.42 | rubberduck/gong_01.ogg |

## 音量

オプションの区分「音」: 全体・BGM・効果音（0〜100%、5% 刻み）。BGM と効果音の行には、消す・戻すのボタン（スピーカーの印）。値はその場で効き、`user://settings.json` に残る。

- 音のバスは 3 つ: `Master`（全体）の下に `Music`（BGM）と `Effects`（効果音）。設定の値はバスに掛ける。
- 割合は 2 乗してから dB にする（50% で約 -12 dB）。耳で半分くらいに聞こえるようにするため。0% はバスを消す。
- 消す・戻すのボタンは、その行のバス（`Music` か `Effects`）を消す（音量の値はそのまま）。消している行は、印が × になり、スライダーと値が沈む。

## 足し方

- **効果音を足す**: 素材を `assets/audio/<作者>/` に置いて `README.md` に書き、`sound_catalog.gd` の `EFFECTS` に 1 行足す。
  鳴らす側は `context.play_sound(&"名前")`（場面）か `Sound.play(&"名前")`。続けて起きる出来事の音には、表に `gap`（同じ音を鳴らし直さない秒数）を書く。
  **表に無い名前・素材の無い名前は、黙って何もしない**。書き間違いで黙らないよう、画面の側のコードが名前で鳴らす音は表にあることを、テストが確かめる。
- **ボタンの音を替える**: ボタンに `set_meta(&"sound", &"名前")`。何も書かなければ `ui_click`。
- **曲を差し替える**: `sound_catalog.gd` の `MUSIC` の `path` を替える。対戦の曲の次点（試聴できる配布元の URL）は `assets/audio/oga-battle/README.md`。
- **場面の曲を替える・足す**: `scene_flow.gd` の場面の `music` に、`sound_catalog.gd` の `MUSIC` の名前を書く。曲を差し替えるだけなら、`MUSIC` の `path` を替える。
- **盤の見た目を足す**: `sound_catalog.gd` の `LOOK_MUSIC` に、見た目の名前と曲の名前を 1 行足す（無ければ `battle`）。
- **話の曲を選ぶ**: 話のファイル（`game/story/<物語>/`）の `[episode]` に `music`（対戦）、`before_music`（前の会話）、`after_music`（あとの会話）を書く。場面の節の話は、`before_music`・`after_music` の代わりに節（`[talk 名前]` など）の `music` に書く（`docs/story.md`）。
- 形式は Ogg Vorbis にそろえる（MP3 はループの継ぎ目に隙間が出やすく、WAV は大きい）。ループは表の `loop` で決める（取り込みの設定ではなく）。

## 検査

- 画面なし（`--headless`。CI、コンテナ）では、どの曲・どの音を選ぶかまでを同じに動かし、**鳴らしはしない**（`Sound._audible`）。
  画面なしの音のドライバは音を流さないので、止めた再生が片付かずに残り、終わるときにエラーになるため。
- アプリを終えるときは、音を止めて手放してから終える（`context.quit`）。鳴らしたまま終えると、再生が残ったと言われる。
- Windows の書き出し（CI の `windows`）は、すべての資源を入れる（`export_presets.cfg` の `all_resources`）ので、`assets/audio/` の音も入る。
  クラシックの編曲の曲は CC BY-SA 3.0 で表記が要るので、その文（`assets/audio/classical/LICENSE.txt`）も `include_filter` で exe に入れる（フォントのライセンスの文と同じ）。
