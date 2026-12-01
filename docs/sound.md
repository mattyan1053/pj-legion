# 音（BGM と効果音）

コード: `game/sound.gd`（鳴らすところ）、`game/sound_catalog.gd`（音の表）、`game/scene_flow.gd` の `music`（場面ごとの曲）。
音量の設定は `game/settings.gd`（`docs/system-menu.md` の「オプション」）。
テスト: `tests/game/test_sound.gd`。

## 方向

- BGM も効果音も、**ファンタジー寄り**。ビット音源（チップチューン、8bit 風）と電子音は使わない（Issue #51 の人間の決定）。
- 元のゲームの音は持ち込まない。ライセンスに問題の無い、ありものの素材を使う（`CLAUDE.md` の「素材」）。いま入れているものは、クラシックの編曲の曲（CC BY-SA 3.0。下の「BGM の組」）のほかは CC0。
- 出どころ・作者・ライセンス・元のファイル名は、置いたディレクトリ（`assets/audio/<作者>/`）の `README.md` と `LICENSE*` に書く。
  何人かの音をまとめたパックから取ったものは、まとめた人のディレクトリに置き、元の作者を表に書く。
  何人かの曲をこちらで集めたもの（対戦の曲）は、`assets/audio/oga-battle/` に置き、曲ごとの作者を表に書く（作者ごとにディレクトリを分けない）。
- 効果音は短く（長いものは後ろを切ってフェードで消す）、モノラルにする。

## 鳴らす場面

### BGM

| 場面 | 曲の名前 | 鳴らし方 |
| --- | --- | --- |
| タイトル | `title`（主題歌。The Last Horn） | ループ（曲が静かに終わって、頭へ戻る） |
| セーブデータ選択・物語選択・話の一覧・出撃準備・部隊編成・マップ選択・対戦設定 | `menu` | ループ。これらの場面を行き来しても途切れない |
| 話の途中の出撃準備（会話の場面のあと）と、そこから寄り道した部隊編成 | 直前の会話の場面の曲 | 途切れずに続ける（`Story.run_of` が出撃準備に渡す `music`）。対戦の曲なら、会話と同じく小さく。話の頭の出撃準備は、その話の対戦の曲（話の一覧の曲に戻さない。Issue #46 の 11/30） |
| ストーリーの会話（対戦の前） | 話のファイルの `before_music`。無ければ、その話の対戦の曲 | ループ。対戦の曲は小さく鳴らし（`TALK_BATTLE_DB`）、対戦へは同じ曲のまま大きさだけ戻す |
| ストーリーの会話（対戦の後） | 話のファイルの `after_music`。無ければ `talk_calm` | ループ |
| ストーリーの会話（場面の節 `[talk 名前]` の話） | 節の `music`。無ければ、対戦より前で話の盤の前の会話（`place` を書かない）は対戦の曲、ほかは `talk_calm`（`episode_scenes.gd`） | ループ |
| 対戦 | 盤の見た目ごと（下の表）。ストーリーは、話のファイルの `music` があればその曲 | ループ |
| 決着（人が勝った。人どうしなら、いつも） | `victory` | 対戦の曲を短いフェード（`JINGLE_FADE_TIME` 秒）で消し、頭から 1 回だけ鳴らす。鳴り終えたら静かな曲（下の「決着のあと」） |
| 決着（人が勝った。話のファイルの `victory_mood` が `quiet`） | 鳴らさない | 対戦の曲を消して、すぐ静かな曲へ |
| 決着（CPU に負けた、引き分け） | `defeat` | 勝ちと同じ。1 回だけ鳴らし、そのあと静かな曲 |

どの場面でどの曲が鳴るかは、話の流れを通して `tests/game/test_sound.gd` が見る（`test_story_scenes_never_play_the_menu_music`。全部の話の全部の場面の [場面, 曲] の表を作り、会話は会話の曲か、対戦より前ならその話の対戦の曲。出撃準備と寄り道の部隊編成は、直前の会話の曲か、話の頭ならその話の対戦の曲）。
**話の会話と出撃準備には、画面を選ぶ所の曲を置かない**（`SoundCatalog.NOT_FOR_STORY`: `title`・`menu` と、`menu` と同じ曲集の宿屋の曲 `talk`。話のファイルに書くと読み込みが弾く）。会話が話の一覧の曲と同じに聞こえると、話に入った気がしないため（Issue #46 の 11/30）。

会話の曲（話のファイルが選ぶ。どの話がどれを使うかは、話のファイルが正）:

| 曲の名前 | 曲 | 使いどころ |
| --- | --- | --- |
| 対戦の曲（`battle` で始まる名前） | その話の対戦の曲を小さく | 前の会話のふつう。戦いの直前の空気のまま、対戦へつながる |
| `talk` | 酒場の明るい曲（The Old Tower Inn） | **話には置かない**（話の一覧の曲 `menu` と同じ曲集で、同じに聞こえる）。場面の表の会話の既定は `talk_calm` |
| `talk_bright` | 祝いの曲（Rejoicing） | 勝って明るい、あとの会話 |
| `talk_calm` | ピアノと弦の落ち着いた曲（Waiting II） | 戦いのあとの一息、和解。あとの会話の既定 |
| `talk_sad` | 弔いの曲（Lament for a Warrior's Soul） | 倒した亡者を悼む、など |
| `talk_dark` | 不穏な曲（The Confrontation） | 対決、明かされる真実 |
| `talk_aftermath` | 戦いのあとの重い曲（Aftermath） | 倒れた兵を思う、重い結末 |
| `talk_garrison` | 竪琴とリコーダーの町の曲（Town Theme RPG） | 連邦の峠の駐屯地・練兵場・尾根の砦の、朝と日中 |
| `talk_court` | 竪琴の独奏（A New Town） | 騎士領の修練場の、朝と日中 |
| `talk_night` | アコースティックの静かな曲（Wooden Inn） | 夜の詰所・野営・焚き火・夜の見張り。日の終わりのカットシーン |
| `talk_road` | 弦とホルンの穏やかな野の曲（GrassLands Theme） | 道を行く（峠道、森の道、見回りの道）、出立 |
| `talk_mystic` | 風の夜の神秘の曲（Fantasy: Rising Moon） | 縫い目・糸・祠・番人の見せたもの、天裂の語り、見回りで見た分からないもの |
| `talk_forest` | 森の探索の曲（Forest Exploration のループ版） | リュエルの森（森の砦・森の奥・獣道） |
| `talk_eerie` | 亡霊の曲（A Cold Wind） | 古戦場に下りる、亡者の気配、裏の墓の割れ目 |
| `talk_tense` | 出撃の前の曲（Prepare your swords） | 戦いの前の張りつめた会話（囲まれた朝、登る前、少佐を止めに行く前） |
| `talk_finale` | オーケストラの終わりの曲（Ending Scene） | 物語の締め（連邦・騎士領の物語の最後の話、見回りの最後の話の終わりの場面） |

場面の会話の曲の当て方（Issue #46 の 11/30「ストーリーの雰囲気にあった BGM 流さないと」。曲の名前は場面の節の `music`。どの場面がどれかは話のファイルが正）:

- **場所か空気が替わる所でだけ替える。** 同じ場所で続く場面は同じ曲にする（同じ曲が続くときは鳴らし直さない。`sound.gd` の `play_music`）。
  話の中の切り替えは、対戦の曲への出入りを入れて 7 回まで（テストが確かめる）。
- 場所: 連邦の駐屯地・練兵場・砦の日中は `talk_garrison`、騎士領の修練場の日中は `talk_court`、森は `talk_forest`、道を歩く場面は `talk_road`。
- 空気: 夜（見た目が夜、または夜の場面）は場所を問わず `talk_night`。縫い目・糸・番人の見せたものは `talk_mystic`、亡者の気配は `talk_eerie`、
  戦いの前の張りつめた所は `talk_tense`。物語の最後の話の、終わりの数場面は `talk_finale`。
- 対戦のすぐあとの会話（決着の画面のあとの曲になる）は、勝って明るければ `talk_bright`、重ければ `talk_dark`・`talk_sad`・`talk_aftermath`。
  そのまま同じ場所の日常へ続くなら、次の場面の曲（修練場なら `talk_court`）にして、曲を替えずにつなぐ。
- 盤の前の会話（`place` を書かない、対戦の直前）は、前のまま、その話の対戦の曲を小さく。出撃準備は直前の場面の曲を続ける。
- `talk_calm` は、どれにも当たらない、戦いのあとの一息と和解の場面。

- 前の会話に対戦の曲を書くなら、その話の対戦の曲と同じにする（違う戦いの曲へ替わると、戦いの曲が 2 つ続けて鳴る。話の読み込みが弾く）。
- あとの会話には、戦いの曲を当てない（テストが確かめる）。

対戦の曲は、どれもオーケストラの戦いの曲（`assets/audio/oga-battle/`）。メニューは落ち着いた中世の曲のまま、対戦は熱く、と差を付ける。
盤の見た目ごと（`sound_catalog.gd` の `LOOK_MUSIC`。盤の見た目は `stage_look.gd`）:

| 盤の見た目 | 曲の名前 | 曲 |
| --- | --- | --- |
| 草原（中央平原）、表に無い見た目（話のためだけの景色など。話のファイルの `music` で選ぶ）、見た目の分からない対戦 | 小太鼓とホルンの、出陣の戦いの曲。静かな所と山がある（To Battle!） |
| 石の遺跡（迷宮回廊）、月夜の結晶の岩山 | `battle_ruins` | 重く暗い 3 拍子の曲（Great Labyrinth） |
| 結晶の森（双子結晶）、結晶の祠 | `battle_crystal` | 神秘の気配のあるオーケストラの曲。2 分半あり、静まる所と山がある（Arcanum） |
| 尾根・採掘場 | `battle_march` | 金管と軍の太鼓とバラライカの、軍の行進の曲。4 分あり、途中で形が変わる（Some Militaristic Tune） |
| 峠（大岩の峠） | `battle_fields` | 木管と弦と打楽器の、ファンタジーの戦いの曲（Fantasy - Battlegrounds） |
| 演習場・深い森・修練場 | `battle_knight` | 勇ましいが角の立たない、騎士の曲（A Knight's Challenge） |
| 古戦場・縫い目の谷 | `battle_lament` | 合唱と太鼓の、戦の嘆きの曲。4 分近くあり、静かな所と山がある（Laments of the War） |

どの見た目がどの曲かは `LOOK_MUSIC` が正。対戦モードの並び（`versus_fields.gd`）で隣り合うマップは、違う曲にする（テストが確かめる）。

ストーリーの特別な話は、話のファイルの `music` で選ぶ（どの話が使うかは、話のファイルが正。`game/story/<物語>/`）:

| 話 | 曲の名前 | 曲 |
| --- | --- | --- |
| 守り切る | `battle_tense` | 弦の速い刻みと金管。時間に追われる曲（Determined Pursuit） |
| 中ボスの撃破 | `battle_boss` | 巨大な魔物に挑む曲（The Fire Dragon） |
| 全滅させる | `battle_rout` | 攻め込む行進の曲。4 分あり、途中で形が変わる（QaziJamJam） |
| 物語の締めの 1 つ手前（ベルク連邦の物語の最後の話） | `battle_eve` | 決戦へ向かう旅の曲（Last Journey） |
| 物語の締め（リュエル騎士領の物語の最後の話。2 つの物語の締め） | `battle_last` | 物語が佳境に入った、最後の戦いの曲（A Legend Will Rise） |
| 魔物（骸骨の軍） | `battle_undead` | 不気味な軍の行進（The March of Devils Dome）。古戦場の見た目の曲 `battle_lament` も、骸骨の軍の話に使う |

話は、景色の曲（上の表）と特別な話の曲（この表）から選び、**物語の並びで隣り合う話が同じ対戦の曲にならないようにする**（テストが確かめる）。
同じマップを使い回す話（演習場、尾根の小道）は、話のファイルの `music` で曲を替える。

**話ごとの曲のつながり**（12/1。人間の感想「ちょいちょい直前までの会話の雰囲気と戦闘の雰囲気ずれてるのあるような気がする」。Issue #46）:
話の流れは「出撃準備の前の会話（その曲が出撃準備まで続く）→ 盤の前の会話（対戦の曲を小さく）→ 対戦 → 決着（ファンファーレか静か）→ あとの会話」。
対戦の曲は、直前の会話の空気から急に跳ばないものを選ぶ（しんみりした会話のあとに勇ましい曲、亡者を悼む会話のあとに時間に追われる曲、などを避ける）。
勝っても重い・分からないまま終わる話は、勝ったときを静か（`victory_mood = quiet`）にする。表の「空気」は、出撃準備の前の場面を読んで付けた（耳では確かめていない）。
曲の名前は話のファイルが正。この表は 12/1 の当て直しの記録。

| 話 | 出撃準備の前の会話の曲（空気） | 対戦の曲 | 勝ったとき | あとの会話の曲 | 当て直し |
| --- | --- | --- | --- | --- | --- |
| 連邦 1「はじめの一歩」 | `talk_garrison`（練兵場の日常） | `battle_knight` | ファンファーレ | `talk_garrison` |  |
| 連邦 2「撃ち合い」 | `talk_garrison`（新兵を励ます） | `battle_fields` | ファンファーレ | `talk_bright` |  |
| 連邦 3「手当て」 | `talk_road`（坂道。少ししんみり） | `battle_knight` | ファンファーレ | `talk_bright` |  |
| 連邦 4「スキルと必殺技」 | `talk_mystic`（東の柵。磁針が回る） | `battle` | ファンファーレ | `talk_bright` |  |
| 連邦 5「結晶の番人」 | `talk_mystic`（祠の手前。番人を狩る） | `battle_boss` | ファンファーレ | `talk_mystic` |  |
| 連邦 6「本陣を取れ」 | `talk_garrison`（演習の最後の日。名残） | `battle_knight` | ファンファーレ | `talk_bright` | `battle_ruins` → `battle_knight`（重く暗い迷宮の曲が、名残の演習に合わない） |
| 連邦 7「尾根の小道」 | `talk_tense`（石壁の陰。張りつめる） | `battle_march` | ファンファーレ | `talk_bright` |  |
| 連邦 8「尾根の待ち伏せ」 | `talk_tense`（朝の石壁。張りつめる） | `battle` | ファンファーレ | `talk_mystic` |  |
| 連邦 9「尾根の籠城」 | `talk_tense`（囲まれた朝） | `battle_tense` | ファンファーレ | `talk_bright` |  |
| 連邦 10「岩山の掃討」 | `talk_road`（岩山へ歩く） | `battle_rout` | ファンファーレ | `talk_dark` |  |
| 連邦 11「古戦場の亡者」 | `talk_eerie`（古戦場の縁。亡者の気配） | `battle_undead` | 静か | `talk_dark` |  |
| 連邦 12「墓守」 | `talk_eerie`（奥への道。亡者の気配） | `battle_lament` | 静か | `talk_aftermath` |  |
| 連邦 13「もう一人の番人」 | `talk_dark`（峠の下。不穏） | `battle_boss` | 静か | `talk_mystic` |  |
| 連邦 14「最後の演習」 | `talk_tense`（砦を出て急ぐ。かつての仲間） | `battle_tense` | ファンファーレ | `talk_calm` | 盤の見た目の `battle_crystal` → `battle_tense`（急いで少佐を止めに行く。異国風の打楽器が合わない） |
| 連邦 15「縫い目の発破」 | `talk_tense`（樽の並ぶ山。張りつめる） | `battle_eve` | ファンファーレ | `talk_calm` |  |
| 騎士領 1「少数精鋭」 | `talk_mystic`（糸の幻。神秘） | `battle_knight` | ファンファーレ | `talk_court` |  |
| 騎士領 2「火球」 | `battle_undead`（修練場の裏に亡者） | `battle_undead` | ファンファーレ | `talk_court` |  |
| 騎士領 3「盾と祈り」 | `talk_court`（修練場の日常） | `battle_tense` | ファンファーレ | `talk_bright` |  |
| 騎士領 4「影渡り」 | `talk_court`（掟の書。修練場） | `battle_knight` | ファンファーレ | `talk_bright` |  |
| 騎士領 5「魔力解放」 | `talk_mystic`（急ぐな、と諭す） | `battle_fields` | ファンファーレ | `talk_bright` |  |
| 騎士領 6「分かれ道」 | `talk_court`（背丈の柱。修練の最後の日、温かい） | `battle_knight` | ファンファーレ | `talk_court` | `battle_ruins` → `battle_knight`（温かい最後の朝のあとに重く暗い曲） |
| 騎士領 7「岩山越え」 | `talk_tense`（岩山のふもと。張りつめる） | `battle_crystal` | ファンファーレ | `talk_bright` |  |
| 騎士領 8「岩山の合流」 | `talk_calm`（負けて分かれた夜明け。しんみり） | `battle_tense` | ファンファーレ | `talk_bright` | `battle` → `battle_tense`（しんみりした会話のあと、勇ましい曲が頭から鳴っていた。北の仲間を救う急ぎ） |
| 騎士領 9「尾根の砦」 | `talk_tense`（登る前。張りつめる） | `battle_march` | ファンファーレ | `talk_calm` |  |
| 騎士領 10「古戦場の祈り」 | `talk_eerie`（名の無い石。亡者を悼む） | `battle_lament` | 静か | `talk_sad` | `battle_tense` → `battle_lament`（亡者を悼む話。戦の嘆きの曲に） |
| 騎士領 11「亡者の太鼓」 | `talk_eerie`（亡者を送る言葉と太鼓） | `battle_undead` | 静か | `talk_sad` |  |
| 騎士領 12「峠の番人」 | `talk_tense`（大岩の陰。張りつめる） | `battle_boss` | 静か | `talk_dark` |  |
| 騎士領 13「森の守り」 | `talk_tense`（森の掟。張りつめる） | `battle_knight` | ファンファーレ | `talk_calm` |  |
| 騎士領 14「尾根の亡者」 | `talk_tense`（知らせ。地が揺れる） | `battle_undead` | 静か | `talk_aftermath` |  |
| 騎士領 15「墓守の眠り」 | `talk_tense`（最後の荷。帰る約束） | `battle_last` | 静か | `talk_calm` |  |
| 番外 1「岩山の蝙蝠」 | `talk_road`（岩山への道） | `battle_ruins` | ファンファーレ | `talk_calm` |  |
| 番外 2「ほつれた野」 | `talk_eerie`（古戦場の縁） | `battle_undead` | 静か | `talk_dark` |  |
| 番外 3「針の峠」 | `talk_road`（三度目の坂。軽口） | `battle_boss` | ファンファーレ | `talk_calm` |  |
| 番外 4「石喰いの採掘場」 | `talk_road`（帰り道。ノエの父の話） | `battle_march` | ファンファーレ | `talk_calm` |  |
| 番外 5「迎えを待つ谷」 | `talk_calm`（迎えを待つ。くつろぎから一転） | `battle_tense` | ファンファーレ | `talk_bright` |  |
| 番外 6「夜のにじむ森」 | `talk_eerie`（夜の森の縁。不気味） | `battle_boss` | 静か | `talk_mystic` | 勝ったときを静かに（勝っても「分からない」で終わる見回り。ファンファーレのあとに神秘の曲） |
| 番外 7「白い縁の人形」 | `talk_mystic`（夜の白地の縁。動かない人形） | `battle_crystal` | 静か | `talk_mystic` | `battle_tense` → `battle_crystal`（夜の縁の、正体の分からない人形。12/1 に曲を Sigil から神秘の気配の Arcanum に替えたので、なおのこと合う）。勝ったときを静かに |
| 番外 8「月の無い野」 | `talk_eerie`（月の無い野。魔女と狼） | `battle_ruins` | 静か | `talk_mystic` | `battle_boss` → `battle_ruins`（夜の野の魔女と狼。巨大な魔物に挑む曲が合わない） |
| 番外 9「巻かれた砲」 | `talk_tense`（谷の底の砲。張りつめる） | `battle_tense` | 静か | `talk_mystic` |  |

**決着のあと**: ファンファーレのあとは、ループの静かな曲を続ける（ファンファーレのあとの無音で決着の画面を待たせない）。
ストーリーの話は、その話のあとの会話の曲（`after_music`。「次へ」で、そのまま会話へつながる）。対戦モードは `talk_calm`（`AFTER_RESULT_MUSIC`）。
「同じマップで再戦」「新しいマップ」では、対戦の曲へ戻る。
リプレイ（決着の画面の「リプレイ」）は、その対戦の曲を頭から鳴らし直し、リザルトへ戻ると決着の曲を鳴らし直す（`docs/battle-view.md` の「リプレイ」）。

- 勝ったときの調子（`victory_mood`）は、話のファイルが選ぶ。`bright`（明るい。既定）はファンファーレを鳴らす。
  `quiet`（静か）は、亡者を送る話や、重い真実が明かされる話など、明るい曲が合わない話に当てる（どの話かは話のファイルが正）。
- 負けにも、ファンファーレの代わりの負けの曲を鳴らし、そのあと静かな曲（勝ちと同じ流れ。負けの空気を長引かせない）。

**終盤**: 対戦の途中で、どちらかの将の HP が半分以下になったら（倒れたときも）、終盤の曲 `battle_climax`（Epic Boss Battle）へフェードで替わる
（`sound_catalog.gd` の `CLIMAX_MUSIC` と `CLIMAX_KING_HP`、判定は `climax_reached`）。
物語の最後の話は、話のファイルの `climax_music` で、別の終盤の曲 `battle_final`（弦と金管のドラマの曲。The Final Battle）にする。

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

### BGM の組（聴き比べ）

オプションの「BGM の組」で、曲を候補の組に差し替えられる（`sound_catalog.gd` の `MUSIC_SETS`。既定は「いまの組」で、上の表のまま）。
候補の曲は人間が耳で選ぶためのもの（どれも CC0、`assets/audio/oga-bgm-sets/`）。聴いて決まったら、選んだ曲を `MUSIC` へ移し、組は畳む。
タイトルは `MUSIC` の `title`（The Last Horn）で、組では替わらない。残りの役は、まだ聴き比べの途中。

| 曲の名前（鳴る場面） | 候補 A | 候補 B | 候補 C |
| --- | --- | --- | --- |
| `talk_calm`（あとの会話の既定、対戦モードの決着のあと） | Beautiful Forest（nene） | Prologue Theme（CleytonKauffman） | — |
| `talk`（軽い会話） | — | — | King's Feast（RandomMind） |
| `battle`（対戦: 草原。中央平原） | Hope（MintoDog） | Final Stand（iamoneabe） | — |
| `battle_march`（対戦: 尾根・採掘場） | The Battlefield（Umplix。前のいまの曲） | Col Legno（Vehicle） | — |
| `battle_climax`・`battle_boss`（終盤、中ボスの話） | Epic Endgame Cinematic（cynicmusic） | Duel of the Dungeons（Umplix） | — |
| `victory`（勝ち） | Victory（Umplix） | Victory Fanfare Short（cynicmusic） | — |
| `defeat`（負け） | Game Over（Kistol） | Bittersweet（Emma_MA） | Lose Game Short Music Clip（Robin Lamb） |

- 「編曲」の組は、ヴィヴァルディの「冬」第 1 楽章と「夏」第 3 楽章を楽譜のデータから編曲した曲（`assets/audio/classical/`。CC BY-SA 3.0。作り方は `tools/classical_bgm/`）。
  版はオプションの「編曲の版」で選ぶ（`sound_catalog.gd` の `ARRANGEMENT_SETS`。選択肢は短く書く）:
  **山4（既定。選択肢の名前は「冬」）** は、「冬」を暗く重く（伸ばす音の揺れ、旋律を 1 オクターブ下のシンセ、合奏の動機を全部の層のユニゾンで 1 音ずつ区切って打つ。♩=88）組み、
  1 周をゲーム音楽の型（入り → 独奏 → 溜め → サビ = 合奏の動機 → 抜き → 溜め → 2 回目のサビ → 締め → 戻り）に並べて、
  層・音域・刻み・和音の厚さ・左右の広がりで山と谷を作り、2 回目のサビで調を半音上げた版（`tools/classical_bgm/peak.py`。楽器ごとの音源は `tones.py`）。
  人間が聴いて既定に決めた（Issue #46 の 12/1「山４いいんじゃない？これでいこう」）。転調の無い山3 は聴き比べの組から外した（ogg を入れていない。前の設定で山3 を選んでいたら山4 に読み替える。`settings.gd` の `_migrate`）。
  締めのあとに戻りの 1 小節（もとの調の VI → V）を置いて、ループのつなぎ目をほかの小節の境目と区別できない程度にならした（`tools/classical_bgm/seam.py` で測る）。
  夏は、「夏」第 3 楽章を同じ作りで（転調なし）組んだ版。旧夏は前の「夏」（比べ用。強い所だけを切り出して全部 f）。
  山4 では、中ボスの戦い（`battle_boss`）を「夏」にする（人間の感想「夏が一番ボスっぽいかも」「夏は夏で使えそう」。Issue #46 の 11/30。仮の置き方で、人間の返事を待っている）。
  戻すときは `ARRANGEMENT_SETS` の 0 番の `battle_boss` を `winter_peak4.ogg` にするだけ。
  聴き比べて外した版（山1・山2・山3・新重・暗重・重 など）は ogg を入れていない。作り直し方は `assets/audio/classical/README.md`。表記はクレジットの表（`game/credits.csv`）にある。
  どれも `battle_climax`・`battle_boss`・`battle_eve`・`battle_last`・`battle_final` だけを差し替える。
  締めの話は `battle_last` から終盤の `battle_final` へ替わるとき、同じ曲でも頭から鳴らし直す。
  置き場（「BGM の組」が編曲のとき。版ごと）:

  | 役（鳴る場面） | 冬（山4。既定） | 夏 | 旧夏 |
  | --- | --- | --- | --- |
  | `battle_boss`（ストーリーの中ボスの話） | 夏 | 夏 | 旧夏 |
  | `battle_climax`（終盤） | 冬 山4 | 夏 | 旧夏 |
  | `battle_eve`・`battle_last`（物語の終わりの 2 話の戦い） | 冬 山4 | 夏 | 旧夏 |
  | `battle_final`（締めの話の終盤） | 冬 山4 | 夏 | 旧夏 |

- 組に無い曲（「—」と、表に無い曲）は、いまの組のまま鳴る。ループかどうかは、差し替える前の曲と同じ（テストが確かめる）。
- 組を替えると、いま鳴っている曲もその組の曲へフェードでつなぎ直す（決着の曲の間は替えない）。
- 大きさは、上と同じねらいの積分ラウドネスにそろえた（`volume_db`）。

### 効果音

操作の音と、対戦の音。どちらも控えめな大きさで、BGM の下に置く。

#### 操作の音

| 名前 | 鳴るとき |
| --- | --- |
| `ui_click` | ボタンを押した（どの画面のボタンも）。同じフレームにほかの音が鳴るなら、そちらに譲る。会話の文を送った、音量のスライダーを離した、決着の画面の戦績が 1 行出たときも |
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
| `finisher` | 必殺の見せ場の帯が走り込む（`docs/battle-view.md` の「必殺の見せ場」） |
| `ult` | 必殺技・必殺の札を使った（見せ場の帯に技の名前が滑り込む瞬間に 1 回）。技の動きは、技ごとの音（`finisher_moves.gd` の `SOUNDS`） |
| `special_ready` | 必殺の札のゲージが使える量（50%）に届いた（`ult_ready` と同じ鐘を小さく） |
| `ult_ready` | 必殺技のゲージがいっぱいになった |
| `portal` | ポータルで転移した |
| `relic` | 聖遺物を手に入れた。決着の画面の MVP が出たときも |
| `capture` | 拠点の占拠・確保が進んだ（途切れたときは鳴らさない） |
| `level_up` / `evolved` | レベルが上がった、進化した |
| `boss_roar` | 中ボスが現れた（ふつうの中立の駒が湧いたときは鳴らさない） |
| `phase` | 陣営の番が始まった（中立の番は鳴らさない）。増援の組が現れたときも |
| `hit_machine` | 機械の兵（`docs/machines.md`）の攻撃が当たった瞬間。当たり方の音の代わりに、金属を打つ音 |
| `wreck` / `repair` | 機械の兵が倒れて残骸になった（金属の重い当たり）、巻き手が残骸を直した（ぜんまいを巻く） |
| `repair_due` | 残骸に直る兆しが新しく付いた（時計の刻み。控えめに。巻き手が隣に来たとき） |

ストーリーの音（`unlock`）: 話のクリアで増えたものの窓（`unlock_window.gd`）が開いたとき、鐘を 1 度（聖遺物と同じ鐘を少し大きく）。

- 決着は、決着の曲（BGM の `victory` / `defeat`）が知らせるので、別の効果音は鳴らさない。
- 移動（足音）と待機は鳴らさない。駒が何体も続けて動くので、足音は鳴り続けてうるさくなる。
- **重ならないように**: 必殺技の効果（駒ごとの状態）、スキルと爆発のダメージ（駒ごとの被弾）には、駒ごとの音を付けない（スキル・爆発・必殺技の音が 1 回鳴る）。
  そのうえで、表の `gap` の秒数の間は同じ音を鳴らし直さない（泉の回復が何体も続く、など）。
- 大きさは、BGM より少し下、操作の音より少し上にそろえた（素材ごとの大きさを測って `volume_db` で合わせた。下の「大きさ」）。必殺技の見せ場の音だけ少し大きい。

### 大きさ

曲と効果音の大きさを測った値（12/1。`ffmpeg` の `ebur128`）。鳴る大きさ = 測った値 + `volume_db`（設定の音量を掛ける前）。

- 曲は、曲の平均の大きさ（積分ラウドネス）。ねらいは、会話 -20 LUFS・対戦（終盤も）-21.5 LUFS・決着の曲（勝ち・負け）-19.5 LUFS。
  決着の曲は、対戦の曲より少しだけ前に出す（ファンファーレとして聞こえる程度）。
  候補 C の負け（Lose Game Short）は、素材がもう頭打ち（ピーク -0.7 dBFS）なので上げない。
- 効果音は短いので、鳴っている間でいちばん大きい所（0.4 秒の窓の大きさの最大。素材の後ろに 0.5 秒の無音を足して測る）。
  対戦の音は -36〜-21 dB、操作の音は -42〜-28 dB ほど（0.1 秒ほどの短い音は、窓に対して短いので小さく出る）。
  解放の窓の鐘（`unlock`）は曲より大きくならないように、必殺の札のゲージの鐘（`special_ready`）は操作の音に埋もれないようにした。
- 測り直すときは、表の素材に同じ測り方をして、ねらいとの差を `volume_db` に足す。耳では確かめていない。

| 曲 | 素材 | 測った値（LUFS） | `volume_db` | 鳴る大きさ（LUFS） |
| --- | --- | --- | --- | --- |
| `title` | the_last_horn.ogg | -16.6 | -3.0 | -19.6 |
| `menu` | medieval_exploration.ogg | -11.5 | -8.0 | -19.5 |
| `battle` | to_battle.ogg | -14.2 | -7.5 | -21.7 |
| `battle_ruins` | great_labyrinth.ogg | -11.6 | -10.0 | -21.6 |
| `battle_crystal` | arcanum.ogg | -15.1 | -6.5 | -21.6 |
| `battle_fields` | fantasy_battlegrounds.ogg | -11.3 | -10.0 | -21.3 |
| `battle_march` | some_militaristic_tune.ogg | -16.0 | -5.5 | -21.5 |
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
| `talk_bright` | medieval_rejoicing_loop.ogg | -11.4 | -8.5 | -19.9 |
| `talk_calm` | waiting_ii.ogg | -19.1 | -1.0 | -20.1 |
| `talk_sad` | fantasy_lament_for_a_warriors_soul.ogg | -16.6 | -3.5 | -20.1 |
| `talk_dark` | the_confrontation.ogg | -17.8 | -2.0 | -19.8 |
| `talk_aftermath` | aftermath.ogg | -16.5 | -3.5 | -20.0 |
| `talk_garrison` | town_theme.ogg | -13.0 | -7.0 | -20.0 |
| `talk_court` | a_new_town.ogg | -15.7 | -4.5 | -20.2 |
| `talk_night` | wooden_inn.ogg | -23.7 | +3.5 | -20.2 |
| `talk_road` | grasslands.ogg | -13.1 | -7.0 | -20.1 |
| `talk_mystic` | rising_moon.ogg | -13.7 | -6.5 | -20.2 |
| `talk_forest` | forest_exploration_loop.ogg | -15.4 | -4.5 | -19.9 |
| `talk_eerie` | a_cold_wind.ogg | -21.9 | +2.0 | -19.9 |
| `talk_tense` | prepare_your_swords.ogg | -14.5 | -5.5 | -20.0 |
| `talk_finale` | ending_scene.ogg | -18.9 | -1.0 | -19.9 |
| `victory` | medieval_victory_theme.ogg | -10.3 | -9.0 | -19.3 |
| `defeat` | medieval_defeat_theme.ogg | -9.2 | -10.5 | -19.7 |
| `talk_calm`（組） | beautiful_forest.ogg | -15.1 | -5.0 | -20.1 |
| `battle`（組） | hope_orchestral_battle.ogg | -10.0 | -11.5 | -21.5 |
| `battle_march`（組） | the_battlefield.ogg | -17.0 | -4.5 | -21.5 |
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

| 音 | 測った値（dB） | `volume_db` | 鳴る大きさ（dB） |
| --- | --- | --- | --- |
| `ui_click` | -31.9 | -10.0 | -41.9 |
| `ui_confirm` | -20.7 | -12.0 | -32.7 |
| `ui_back` | -22.0 | -6.0 | -28.0 |
| `ui_denied` | -18.2 | -10.0 | -28.2 |
| `deck_hire` | -22.9 | -12.0 | -34.9 |
| `deck_equip` | -17.7 | -17.0 | -34.7 |
| `menu_open` | -35.1 | -2.0 | -37.1 |
| `menu_close` | -18.6 | -12.0 | -30.6 |
| `hit_slam` | -15.1 | -15.0 | -30.1 |
| `hit_slash` | -17.7 | -10.0 | -27.7 |
| `hit_shot` | -21.5 | -12.0 | -33.5 |
| `hit_magic` | -12.8 | -13.0 | -25.8 |
| `hit_plain` | -21.6 | -12.0 | -33.6 |
| `critical` | -10.2 | -15.0 | -25.2 |
| `blocked` | -22.9 | -9.0 | -31.9 |
| `defeated` | -12.4 | -12.0 | -24.4 |
| `explosion` | -11.8 | -18.0 | -29.8 |
| `boss_roar` | -14.1 | -13.0 | -27.1 |
| `heal` | -8.9 | -16.0 | -24.9 |
| `skill_fire` | -11.8 | -18.0 | -29.8 |
| `skill_guard` | -6.5 | -18.0 | -24.5 |
| `skill_holy` | -9.3 | -19.0 | -28.3 |
| `skill_wind` | -8.7 | -17.0 | -25.7 |
| `skill_focus` | -11.8 | -12.0 | -23.8 |
| `finisher` | -8.7 | -12.0 | -20.7 |
| `ult` | -11.6 | -11.0 | -22.6 |
| `special_ready` | -17.2 | -18.0 | -35.2 |
| `ult_ready` | -17.2 | -14.0 | -31.2 |
| `portal` | -13.2 | -14.0 | -27.2 |
| `relic` | -4.9 | -18.0 | -22.9 |
| `unlock` | -4.9 | -16.0 | -20.9 |
| `capture` | -15.6 | -12.0 | -27.6 |
| `level_up` | -11.4 | -12.0 | -23.4 |
| `evolved` | -9.8 | -14.0 | -23.8 |
| `hit_machine` | -18.1 | -7.0 | -25.1 |
| `wreck` | -16.8 | -11.0 | -27.8 |
| `repair` | -31.6 | +0.0 | -31.6 |
| `repair_due` | -28.8 | -3.0 | -31.8 |
| `phase` | -12.2 | -14.0 | -26.2 |

### 曲の展開（単調でないか）

人間の感想「冬と夏以外はなんかちょっと単調？」（Issue #46 の 12/1）を受けて、入っている曲を 1 つずつ測った（12/1。耳では確かめていない）。
物差しは 3 つ: **長さ**（ループの曲はファイル全体を繰り返すので、ループの長さと同じ）、**大きさの幅**（EBU R128 の LRA。山と谷の差）、
**強さの幅**（2 秒ごとの大きさの、上から 10% と下から 10% の差）と**音色の変わり方**（2 秒ごとの帯域の形の、曲の平均からの離れ方。楽器が替わると大きい）。
楽器は、作者の説明とタグから（数えられないものは「—」）。参考に、人間が「単調でない」とした「冬」（山4）は 2:05・LRA 8.6・強さの幅 6.7 dB・音色 0.67、「夏」は 1:19・5.5・4.1・0.52。

**単調と見た目安**: LRA が 4 LU に届かない、またはループが 45 秒より短い、または楽器が 1 つだけ。長い時間鳴る所（対戦、何場面も続く会話）から直した。

| 曲の名前 | 素材 | 長さ | LRA（LU） | 強さの幅（dB） | 音色 | 楽器 | 見立て | 直し方 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `title` | the_last_horn.ogg | 3:46 | 5.8 | 6.5 | 1.15 | — | 長く、山がある | そのまま |
| `menu` | medieval_exploration.ogg | 3:54 | 3.9 | 3.3 | 0.88 | — | 長いが強さは平ら | 見送り（画面を選ぶ間だけ。話には鳴らない） |
| `battle` | ~~battle_theme_a_loop.ogg~~ | 1:32 | 3.1 | 3.0 | 0.66 | 弦と金管 | **単調**（ずっと同じ強さ） | (a) **To Battle!**（Umplix）に替えた: 1:31・8.0・8.5・0.81。小太鼓とホルン。静かな所と山がある |
| `battle_ruins` | great_labyrinth.ogg | 2:13 | 4.7 | 3.7 | 0.98 | — | ふつう | そのまま |
| `battle_crystal` | ~~sigil.ogg~~ | 4:10 | 0.9 | 1.2 | 0.46 | 打楽器の刻み | **いちばん単調**（長いが、強さも音色も動かない） | (a) **Arcanum**（vitalezzz）に替えた: 2:40・7.4・6.8・1.37。オーケストラ |
| `battle_fields` | fantasy_battlegrounds.ogg | 1:34 | 6.3 | 9.4 | 1.02 | 木管・弦・打楽器 | 山がある | そのまま |
| `battle_march` | ~~the_battlefield.ogg~~ | 1:52 | 3.6 | 2.9 | 1.07 | ホルン・小太鼓・シンバル | **単調**（強さが平ら） | (a) **Some Militaristic Tune**（Spring Spring。BGM の組の候補 A に入っていた曲）に替えた: 3:56・6.7・6.0・0.99。金管・軍の太鼓・バラライカ。The Battlefield は候補 A へ回した |
| `battle_knight` | a_knights_challenge.ogg | 1:02 | 5.2 | 3.7 | 0.70 | — | ループが短め | 次の候補（演習場・深い森・修練場で多く鳴る） |
| `battle_lament` | laments_of_the_war.ogg | 3:48 | 8.6 | 9.7 | 1.02 | 合唱と太鼓 | 山がある | そのまま |
| `battle_tense` | determined_pursuit_loop.ogg | 1:48 | 4.0 | 5.2 | 0.62 | 弦の刻みと金管 | ふつう | そのまま |
| `battle_boss` | the_fire_dragon_loop.ogg | 1:51 | 5.6 | 8.5 | 1.22 | — | 山がある | そのまま（編曲の組では「夏」） |
| `battle_rout` | qazijamjam.ogg | 3:52 | 5.6 | 5.1 | 0.80 | オーケストラ | 長く、形が変わる | そのまま |
| `battle_eve` | last_journey.ogg | 1:03 | 5.4 | 7.7 | 0.93 | — | ループが短め | 見送り（1 話だけ。編曲の組では「冬」） |
| `battle_last` | a_legend_will_rise.ogg | 1:10 | 4.3 | 4.3 | 0.58 | オーケストラ | ループが短め | 見送り（1 話だけ。編曲の組では「冬」） |
| `battle_undead` | the_march_of_devils_dome.ogg | 2:12 | 6.9 | 8.3 | 2.59 | — | 山がある | そのまま |
| `battle_climax` | epic_boss_battle_loop.ogg | 2:03 | 4.3 | 3.9 | 0.56 | — | 平ら寄り | 見送り（終盤の数分だけ。編曲の組では「冬」） |
| `battle_final` | the_final_battle.ogg | 2:25 | 11.1 | 11.2 | 1.16 | 弦と金管 | 山がある | そのまま |
| `talk` | medieval_the_old_tower_inn_loop.ogg | 0:50 | 3.3 | 4.5 | 0.67 | — | 短い | 見送り（話には鳴らない） |
| `talk_bright` | medieval_rejoicing_loop.ogg | 0:42 | 4.7 | 5.2 | 0.93 | — | ループが短い | 次の候補（勝ったあとの 1〜2 場面だけ） |
| `talk_calm` | waiting_ii.ogg | 1:37 | 7.4 | 9.0 | 0.75 | ピアノと弦 | 山がある | そのまま |
| `talk_sad` | fantasy_lament_for_a_warriors_soul.ogg | 2:35 | 14.3 | 19.2 | 1.25 | — | 山がある | そのまま |
| `talk_dark` | the_confrontation.ogg | 1:18 | 4.5 | 5.8 | 1.60 | — | ふつう | そのまま |
| `talk_aftermath` | aftermath.ogg | 2:01 | 5.2 | 4.7 | 0.83 | — | ふつう | そのまま |
| `talk_garrison` | ~~waiting_iii_loop.ogg~~ | 0:32 | 1.1 | 2.6 | 0.25 | オーケストラ | **いちばん短く平ら**（連邦の話のほぼ全部で、何場面も続けて鳴る） | (a) **Town Theme RPG**（cynicmusic）に替えた: 1:37・4.1・6.3・1.29。竪琴とリコーダー |
| `talk_court` | a_new_town.ogg | 1:02 | 4.5 | 9.0 | 1.38 | 竪琴の独奏（1 つ） | 楽器が 1 つ、短め | 次の候補（騎士領の修練場で多く鳴る） |
| `talk_night` | wooden_inn.ogg | 3:24 | 4.4 | 5.7 | 0.59 | アコースティック | 長い | そのまま |
| `talk_road` | grasslands.ogg | 2:44 | 6.8 | 8.4 | 0.67 | 弦・ホルン・鐘 | 山がある | そのまま |
| `talk_mystic` | rising_moon.ogg | 3:40 | 5.6 | 15.3 | 1.18 | — | 山がある | そのまま |
| `talk_forest` | forest_exploration_loop.ogg | 1:25 | 1.9 | 2.5 | 0.85 | — | 平ら | 次の候補（同じページの全体版・変奏は「ほんの少しの変奏」と作者。つないでも直らない） |
| `talk_eerie` | a_cold_wind.ogg | 0:41 | 6.4 | 7.0 | 2.61 | — | ループが短い | 次の候補 |
| `talk_tense` | prepare_your_swords.ogg | 1:27 | 6.7 | 6.2 | 1.41 | — | 山がある | そのまま |
| `talk_finale` | ending_scene.ogg | 2:22 | 9.9 | 12.9 | 1.78 | ピアノ・弦・金管 | 山がある | そのまま |
| `victory`・`defeat` | medieval_victory_theme.ogg・medieval_defeat_theme.ogg | 0:32・0:45 | — | — | — | — | 1 回だけ鳴る | そのまま |

- どれも楽譜（MIDI）から作った曲ではないので、「冬」「夏」の編曲のやり方（`tools/classical_bgm/`）は使えない。直したものは、どれも (a) 生の楽器の CC0 の曲に替えた。
  同じ響きでそろうよう、いま使っている作者（Umplix・cynicmusic）を先に探した。ビット音源の曲は選んでいない（作者の説明・タグで確かめた）。
- 大きさは、上の「大きさ」と同じねらい（対戦 -21.5・会話 -20 LUFS）にそろえた。
- 測る道具: `ffmpeg` の `ebur128`（LRA）と、2 秒ごとの帯域の形（使い捨ての道具。コミットしていない）。ループのつなぎ目は `tools/loop_seam.py`。

**消す候補**（替えて、どこでも鳴らなくなった曲。消していない。exe を軽くしたくなったら消す。
`sound_catalog.gd` に path の無いことを確かめてから）: `assets/audio/oga-battle/battle_theme_a_loop.ogg`（1.1 MB）、`assets/audio/oga-battle/sigil.ogg`（2.5 MB）、
`assets/audio/oga-talk/waiting_iii_loop.ogg`（0.4 MB）。合わせて 3.9 MB。消すときは、同じディレクトリの `README.md`・`LICENSE.txt` と `game/credits.csv` の行も消す。
（`the_battlefield.ogg` は BGM の組の候補 A で鳴るので、候補ではない。）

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
