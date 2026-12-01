extends RefCounted
## 鳴らす音の表（名前 -> 素材のファイルと、鳴らし方）。ノードに依存しない。
##
## 鳴らすのは sound.gd。場面ごとの BGM は scene_flow.gd の表（"music"）が、ここの曲の名前で決める。
## 対戦の曲は、盤の見た目ごと（LOOK_MUSIC）。ストーリーの話は、話のファイルで選び直せる（docs/sound.md）。
## **音を 1 つ足すのは、素材を assets/audio/ に置き（README.md と LICENSE を書く）、ここに 1 行足すだけ。**
## 鳴らす側は名前で頼む（sound.gd の play）。表に無い名前・ファイルの無い名前は、黙って何もしない
## （画面の側（game/）のコードが名前で鳴らす音が表にあることは、tests/game/test_sound.gd が確かめる）。

## 曲（BGM と決着の曲）。
## - path: 素材。loop: 終わったら頭へ戻るか（場面の曲）。偽なら 1 回だけ鳴らして止まる（決着の曲）。
## - volume_db: 曲ごとの大きさの釣り合い（設定の音量の前に掛ける）。
## - 大きさは、曲の平均の大きさ（EBU R128 の積分ラウドネス）を測ってそろえた。対戦の曲は -21.5 LUFS、会話の曲は -20 LUFS ほどに
##   なるように（volume_db = ねらい - 測った値）。決着の曲（勝ち・負け）は対戦の曲より少しだけ前に出す -19.5 LUFS。
##   測った値の表は docs/sound.md の「大きさ」。耳では確かめていない。
## - メニューと会話は落ち着いた曲（RandomMind の中世の連作）、対戦は戦いの曲（オーケストラ。assets/audio/oga-battle/）。
##   対戦の曲を差し替えるときは、path を替えるだけ（次点の曲は assets/audio/oga-battle/README.md）。
const StageLook := preload("res://game/stage_look.gd")
const ArmyLook := preload("res://game/army_look.gd")
## 聴き比べの候補の曲の置き場所（MUSIC_SETS）。選ばれた曲も、ここに置いたまま鳴らす。
const BGM_SETS_DIR := "res://assets/audio/oga-bgm-sets/"
## クラシックの編曲の曲の置き場所（ARRANGEMENT_SETS）。楽譜のデータから tools/classical_bgm/ で作った。
const CLASSICAL_DIR := "res://assets/audio/classical/"
const MUSIC := {
	## タイトル（ゲームの顔）。どの物語にも寄らない「額縁」として、ムソルグスキー「展覧会の絵」の「キエフの大門」を、戦いの曲と同じ作り・同じ楽器の組で
	## （tools/classical_bgm/。docs/sound.md の「物語ごとの曲の設計」。12/1 の段 4 の 3 つ目。それまでは The Last Horn）。
	&"title": {"path": CLASSICAL_DIR + "gate_peak.ogg", "loop": true, "volume_db": -3.5},
	## 選んでいる間（セーブデータ選択・物語選択・話の一覧・出撃準備・部隊編成・マップ選択・対戦設定）。「展覧会の絵」の「プロムナード」を、会話の曲と同じ静かな作りで。
	&"menu": {"path": CLASSICAL_DIR + "menu_promenade.ogg", "loop": true, "volume_db": -3.5},
	## 対戦（草原。弦と金管の勇ましい戦いの曲）。盤の見た目が分からないときの対戦の曲も、これ。
	&"battle": {"path": "res://assets/audio/oga-battle/battle_theme_a_loop.ogg", "loop": true, "volume_db": -11.0},
	## 対戦（石の遺跡。重く暗い 3 拍子の戦いの曲）。
	&"battle_ruins": {"path": "res://assets/audio/oga-battle/great_labyrinth.ogg", "loop": true, "volume_db": -10.0},
	## 対戦（結晶の森・結晶の祠。打楽器の刻みが続く、異国風の戦いの曲）。
	&"battle_crystal": {"path": "res://assets/audio/oga-battle/sigil.ogg", "loop": true, "volume_db": -4.0},
	## 対戦（峠。木管と弦と打楽器の、ファンタジーの戦いの曲）。
	&"battle_fields": {"path": "res://assets/audio/oga-battle/fantasy_battlegrounds.ogg", "loop": true, "volume_db": -10.0},
	## 対戦（尾根・採掘場。ホルンと小太鼓の、軍の行進のような戦いの曲）。
	&"battle_march": {"path": "res://assets/audio/oga-battle/the_battlefield.ogg", "loop": true, "volume_db": -4.5},
	## 対戦（演習場・深い森・修練場。勇ましいが角の立たない、騎士の戦いの曲）。
	&"battle_knight": {"path": "res://assets/audio/oga-battle/a_knights_challenge.ogg", "loop": true, "volume_db": -8.0},
	## 魔物（古戦場・縫い目の谷。合唱と太鼓の、戦の嘆きの曲。4 分近くあり、静かな所と山がある）。
	&"battle_lament": {"path": "res://assets/audio/oga-battle/laments_of_the_war.ogg", "loop": true, "volume_db": -10.5},
	## 守り切る戦い（弦の速い刻みと金管。時間に追われる曲）。話のファイルの music で選ぶ。
	&"battle_tense": {"path": "res://assets/audio/oga-battle/determined_pursuit_loop.ogg", "loop": true, "volume_db": -8.5},
	## 中ボスを倒す戦い（巨大な魔物に挑む曲）。
	&"battle_boss": {"path": "res://assets/audio/oga-battle/the_fire_dragon_loop.ogg", "loop": true, "volume_db": -8.0},
	## （使っていない。消す候補。12/1 まで連邦の「岩山の掃討」の曲。いまはセリスの主題 battle_celis）QaziJamJam。
	&"battle_rout": {"path": "res://assets/audio/oga-battle/qazijamjam.ogg", "loop": true, "volume_db": -8.5},
	## （使っていない。消す候補。12/1 まで騎士領の物語の最後の話の曲。いまは battle_ruel_final）A Legend Will Rise。
	&"battle_last": {"path": BGM_SETS_DIR + "a_legend_will_rise.ogg", "loop": true, "volume_db": -11.5},
	## （使っていない。消す候補。12/1 まで連邦の物語の最後の話の曲。いまは battle_berk_final。docs/sound.md の「物語ごとの曲の設計」）Last Journey。
	&"battle_eve": {"path": BGM_SETS_DIR + "last_journey.ogg", "loop": true, "volume_db": -8.5},
	## （使っていない。消す候補。12/1 まで亡者の話の曲。いまは亡者の主題 battle_dead）The March of Devils Dome。
	&"battle_undead": {"path": "res://assets/audio/oga-battle/the_march_of_devils_dome.ogg", "loop": true, "volume_db": -10.0},
	## 終盤（どちらかの将の HP が半分を切った）。対戦の途中で、この曲へフェードで替わる（CLIMAX_MUSIC）。
	&"battle_climax": {"path": "res://assets/audio/oga-battle/epic_boss_battle_loop.ogg", "loop": true, "volume_db": -14.5},
	## （使っていない。消す候補。12/1 まで騎士領の最後の話の終盤。いまは battle_ruel_final のまま替えない）The Final Battle。
	&"battle_final": {"path": "res://assets/audio/oga-battle/the_final_battle.ogg", "loop": true, "volume_db": -7.5},
	## ---- 物語ごとの曲（docs/sound.md の「物語ごとの曲の設計」。Issue #46 の 12/1）----
	## 連邦（ベルク）の物語は、ヴィヴァルディ「四季」（バロック）から、「冬」「夏」と同じ編曲（tools/classical_bgm/）で作る。
	## 大きさは、書き出しで -16 LUFS にそろえてあるので、対戦のねらい -21.5 LUFS との差 -5.5。
	## 教導隊（演習の相手）の主題。「春」第 1 楽章。連邦の演習の話と、教導隊と戦う「最後の演習」。
	&"battle_drill": {"path": CLASSICAL_DIR + "spring_peak.ogg", "loop": true, "volume_db": -5.5},
	## 騎士長イェルダの主題（連邦の物語で、騎士長の隊と戦う話）。「秋」第 1 楽章。
	&"battle_yelda": {"path": CLASSICAL_DIR + "autumn_peak.ogg", "loop": true, "volume_db": -5.5},
	## 番人（結晶の番人・大岩の峠の番人。どの物語でも同じ）の主題。「夏」第 3 楽章。
	&"battle_warden": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
	## 連邦の物語の最終章だけの曲。「冬」第 1 楽章（山4。2 回目のサビで調が上がる）。終盤でも替えない（話のファイルの climax_music も、この曲）。
	&"battle_berk_final": {"path": CLASSICAL_DIR + "winter_peak4.ogg", "loop": true, "volume_db": -5.5},
	## 騎士領（リュエル）の物語は、古典派（モーツァルト・ベートーヴェン）から。段 2。
	## 修練の幻の隊の主題。モーツァルト「アイネ・クライネ・ナハトムジーク」第 1 楽章。騎士領の修練場の話。
	&"battle_trial": {"path": CLASSICAL_DIR + "kleine_peak.ogg", "loop": true, "volume_db": -5.5},
	## 騎士領の物語の最終章だけの曲。ベートーヴェン「運命」第 1 楽章。終盤でも替えない。
	&"battle_ruel_final": {"path": CLASSICAL_DIR + "fate_peak.ogg", "loop": true, "volume_db": -5.5},
	## 亡者の主題（どの物語でも）。ムソルグスキー「禿山の一夜」。
	&"battle_dead": {"path": CLASSICAL_DIR + "nobm_peak.ogg", "loop": true, "volume_db": -5.5},
	## セリスの主題（連邦の物語で、セリスの隊と戦う話）。ヴィヴァルディ「秋」第 3 楽章「狩り」。段 3。
	&"battle_celis": {"path": CLASSICAL_DIR + "hunt_peak.ogg", "loop": true, "volume_db": -5.5},
	## ハーデンの偵察隊の主題（騎士領の物語で、連邦の偵察隊と戦う話）。ベートーヴェン 弦楽四重奏曲 作品 18-4 第 1 楽章。段 3。
	&"battle_scouts": {"path": CLASSICAL_DIR + "quartet_peak.ogg", "loop": true, "volume_db": -5.5},
	## ---- 段 4 の 2 つ目（相手の主題の残り）。作りは同じ（peak.py）。ogg は品質 3（exe を軽くする）----
	## ヴァルト少佐の主題（騎士領の物語で、尾根の砦を守る少佐の隊と戦う話）。ベートーヴェン「コリオラン」序曲。
	&"battle_wald": {"path": CLASSICAL_DIR + "coriolan_peak.ogg", "loop": true, "volume_db": -5.5},
	## 番外（連邦の見回り）の相手は、ロマン派でそろえる。
	## 縫い代の魔物（蝙蝠・石喰い・蟹と茸）の主題。グリーグ「山の魔王の宮殿にて」。
	&"battle_beasts": {"path": CLASSICAL_DIR + "mountain_peak.ogg", "loop": true, "volume_db": -5.5},
	## 黒い外套の一隊（竜・悪魔・狼に姿を変える者たち）の主題。シューベルト「魔王」。
	&"battle_cloaks": {"path": CLASSICAL_DIR + "erlking_peak.ogg", "loop": true, "volume_db": -5.5},
	## 真鍮の人形（巻かれて動く機械と歯車砲）の主題。チャイコフスキー「木の兵隊の行進」。
	&"battle_brass": {"path": CLASSICAL_DIR + "soldiers_peak.ogg", "loop": true, "volume_db": -5.5},
	## ストーリーの会話（話のファイルの before_music・after_music で選ぶ。docs/sound.md）。前の会話は、ふつうは対戦の曲を小さく（TALK_BATTLE_DB）。
	## 軽い会話（酒場の曲。演習の始まりなど）。
	&"talk": {"path": "res://assets/audio/randommind/medieval_the_old_tower_inn_loop.ogg", "loop": true, "volume_db": -2.5},
	## 落ち着いた会話（ピアノと弦。Waiting II）。対戦モードの決着のあと（AFTER_RESULT_MUSIC）と、話のファイルが曲を書かないときの既定。
	&"talk_calm": {"path": "res://assets/audio/oga-talk/waiting_ii.ogg", "loop": true, "volume_db": -1.0},
	## ---- 物語ごとの会話の曲（docs/sound.md の「会話の曲」。Issue #46 の 12/1）----
	## 戦いの曲と同じ楽譜の読み方・同じ楽器の組で、静かに編曲した（tools/classical_bgm/quiet.py）。層を少なく・遅く・打楽器なし。
	## 大きさは、書き出しで -16 LUFS にそろえてあるので、会話のねらい -20 LUFS との差 -4.0。
	## 連邦（ベルク）と番外（連邦の見回り）: ヴィヴァルディ。
	## 日常（駐屯地・練兵場・砦の日中、一息、和解）。「冬」第 2 楽章（暖炉のそば）。
	&"talk_berk_day": {"path": CLASSICAL_DIR + "talk_winter2.ogg", "loop": true, "volume_db": -4.0},
	## 夜（詰所・野営・焚き火・夜の見張り）。「秋」第 2 楽章（眠る酔った人）。
	&"talk_berk_night": {"path": CLASSICAL_DIR + "talk_autumn2.ogg", "loop": true, "volume_db": -4.0},
	## 勝って明るい・道を行く・物語の締め。「春」第 3 楽章（田園の踊り）。
	&"talk_berk_bright": {"path": CLASSICAL_DIR + "talk_spring3.ogg", "loop": true, "volume_db": -4.0},
	## 悲しみ・戦いのあとの重さ。作品 3 第 6 番の Largo。
	&"talk_berk_sad": {"path": CLASSICAL_DIR + "talk_op3.ogg", "loop": true, "volume_db": -4.0},
	## 番人の主題（「夏」第 3 楽章）の静かな形。「夏」第 2 楽章。縫い目・糸・番人の見せたもの（どの物語でも）、番人の戦いの前、
	## 連邦の物語の緊迫・不穏（張りつめた会話、対決、明かされる真実）。
	&"talk_warden": {"path": CLASSICAL_DIR + "talk_summer2.ogg", "loop": true, "volume_db": -4.0},
	## 騎士領（リュエル）: 古典派（モーツァルト・ベートーヴェン）。
	## 日常（修練場の日中、一息、和解、物語の締め）。「アイネ・クライネ」第 2 楽章 Romanze（修練の幻の主題と同じ曲）。
	&"talk_ruel_day": {"path": CLASSICAL_DIR + "talk_romanze.ogg", "loop": true, "volume_db": -4.0},
	## 夜・神秘（糸の幻）。「月光」第 1 楽章。
	&"talk_ruel_night": {"path": CLASSICAL_DIR + "talk_moonlight.ogg", "loop": true, "volume_db": -4.0},
	## 勝って明るい・道を行く。「アイネ・クライネ」第 3 楽章 Menuetto。
	&"talk_ruel_bright": {"path": CLASSICAL_DIR + "talk_menuetto.ogg", "loop": true, "volume_db": -4.0},
	## 緊迫・不穏。弦楽四重奏曲 K.421 第 1 楽章（ニ短調）。
	&"talk_ruel_tense": {"path": CLASSICAL_DIR + "talk_k421.ogg", "loop": true, "volume_db": -4.0},
	## 悲しみ・戦いのあとの重さ。「悲愴」第 2 楽章。
	&"talk_ruel_sad": {"path": CLASSICAL_DIR + "talk_pathetique.ogg", "loop": true, "volume_db": -4.0},
	## 亡者の主題（「禿山の一夜」）の静かな形（どの物語でも）。同じ曲の終わりの夜明け。亡者の気配・古戦場、亡者の戦いの前。
	&"talk_dead": {"path": CLASSICAL_DIR + "talk_dawn.ogg", "loop": true, "volume_db": -4.0},
	## 決着の曲（1 回だけ鳴らす）。「展覧会の絵」から: 勝ちは「キエフの大門」の終わり、負けは「カタコンベ」の頭の重い和音（同じ楽器の組。段 4 の 3 つ目）。
	&"victory": {"path": CLASSICAL_DIR + "victory_gate.ogg", "loop": false, "volume_db": -3.5},
	&"defeat": {"path": CLASSICAL_DIR + "defeat_catacombae.ogg", "loop": false, "volume_db": -3.5},
}

## 主題（同じ相手と戦う話に、物語の並びを越えて同じ曲を当てる。docs/sound.md の「物語ごとの曲の設計」）。曲の名前 -> 相手。
## 主題の曲は、物語の並びで隣り合う話に続けて当たってもよい（ほかの対戦の曲は、隣り合う話で替える）。
const THEMES := {
	&"battle_drill": &"drill_corps",  # 教導隊
	&"battle_yelda": &"yelda",  # 騎士長イェルダ
	&"battle_warden": &"warden",  # 番人
	&"battle_trial": &"trial_phantoms",  # 修練の幻の隊
	&"battle_dead": &"the_dead",  # 亡者
	&"battle_celis": &"celis",  # セリス（連邦の物語で）
	&"battle_scouts": &"harden_scouts",  # ハーデンの偵察隊（騎士領の物語で）
	&"battle_wald": &"wald",  # ヴァルト少佐（騎士領の物語で）
	&"battle_beasts": &"seam_beasts",  # 縫い代の魔物（番外）
	&"battle_cloaks": &"black_cloaks",  # 黒い外套の一隊（番外。姿を変える）
	&"battle_brass": &"brass_dolls",  # 真鍮の人形（番外。機械）
}
## 物語ごとの会話の曲（物語の id（game/story/ のディレクトリの名前）-> 会話の曲）。話のファイルは、その物語の組と THEME_TALKS から選ぶ（テストが確かめる）。
## 連邦と番外（連邦の見回り）はヴィヴァルディ、騎士領は古典派。docs/sound.md の「会話の曲」。
const BERK_TALKS: Array[StringName] = [&"talk_berk_day", &"talk_berk_night", &"talk_berk_bright", &"talk_berk_sad", &"talk_warden"]
const STORY_TALKS := {
	&"military": BERK_TALKS,
	&"berk_patrol": BERK_TALKS,
	&"fantasy": [&"talk_ruel_day", &"talk_ruel_night", &"talk_ruel_bright", &"talk_ruel_tense", &"talk_ruel_sad"],
}
## 相手の主題の静かな形（会話の曲 -> その主題の対戦の曲）。どの物語でも使う。主題の相手と戦う話は、出撃準備の前の会話をこの曲にして、
## 会話 → 出撃準備 → 対戦を同じ曲（同じ作曲家）でつなぐ（テストが確かめる）。
const THEME_TALKS := {&"talk_warden": &"battle_warden", &"talk_dead": &"battle_dead"}
## 会話の組と作曲家が違う主題（番外の魔物の主題はロマン派、会話は連邦と同じヴィヴァルディ）。この主題と戦う話は、出撃準備の前の会話から
## 対戦の曲を小さく鳴らし（対戦の曲の静かな入り）、会話 → 出撃準備 → 対戦を同じ曲でつなぐ（テストが確かめる）。
const INTRO_THEMES: Array[StringName] = [&"battle_beasts", &"battle_cloaks", &"battle_brass"]
## 物語ごとの最終章だけの曲（その物語の最後の話のほかでは鳴らさない。テストが確かめる）。
const FINALS := [&"battle_berk_final", &"battle_ruel_final"]
## 終盤の曲。対戦の途中で、どちらかの将の HP が CLIMAX_KING_HP（最大 HP に対する割合）以下になったら（倒れたときも）、
## この曲へ替わる（battle_screen.gd）。ストーリーの話は、話のファイルの climax_music で選び直せる（battle_source.gd の climax_music）。戻らない。新しい対戦を始めると、その対戦の曲に戻る。
const CLIMAX_MUSIC := &"battle_climax"
const CLIMAX_KING_HP := 0.5

## 会話の場面で対戦の曲（名前が battle で始まる曲）を鳴らすときに、表の大きさから下げる dB（台詞を読む間は控えめに）。
## 前の会話から対戦へ同じ曲で入ると、鳴らし直さずに、表の大きさへフェードで戻る。
const TALK_BATTLE_DB := -6.0
## 前の会話・あとの会話の曲を話のファイルが書かないときの、あとの会話の曲。前の会話は、その話の対戦の曲。
const AFTER_TALK_MUSIC := &"talk_calm"
## 決着の曲（ファンファーレ）が鳴り終えたあとに続ける曲（ループ）。ストーリーの話は、その話のあとの会話の曲（そのまま会話へつながる）。
const AFTER_RESULT_MUSIC := &"talk_calm"
## 話の会話・出撃準備に置かない曲: 画面を選ぶ所の曲（タイトル・話の一覧）と、話の一覧の曲と同じ曲集の宿屋の曲（talk）。
## Issue #46 の 11/30「会話中の BGM がチャプター選択とおなじになった？」。会話は、その場面の雰囲気に合う曲（talk_ で始まる会話の曲か、その話の対戦の曲）。
const NOT_FOR_STORY := [&"title", &"menu", &"talk"]

## 勝ったときの調子（話のファイルの victory_mood）。明るい: ファンファーレを鳴らしてから、静かな曲へ。
## 静か: ファンファーレを鳴らさず、対戦の曲を消して静かな曲へ（敵討ちのあと、弔いの話など）。
const MOOD_BRIGHT := &"bright"
const MOOD_QUIET := &"quiet"
const MOODS: Array[StringName] = [MOOD_BRIGHT, MOOD_QUIET]

## 必殺の見せ場（表の hush のある音）が鳴っている間に、hushable の音を下げる dB。
const HUSH_DB := -9.0
## 会話の曲のうち、いちばん静かな所の大きさ（LUFS。曲ごとの短い窓（3 秒）の大きさの下から 1 割の所に、表の volume_db を足したもの）。
## いちばん静かなのは talk_calm（Waiting II）。測り方は docs/sound.md の「大きさ」。
const TALK_QUIET_LUFS := -25.6
## 操作の音（ui_ で始まる音と menu_ の音）の、鳴っている間でいちばん大きい所の上限（TALK_QUIET_LUFS より 8 dB 下）。
const UI_CEILING_DB := -33.6

## 効果音。
## - path: 素材。volume_db: 音ごとの大きさ（操作の音は控えめに、BGM の下に置く）。
## - weak: 真なら、同じフレームにほかの操作の音が鳴ったら鳴らさない（ボタンの音。押した結果の音のほうを聞かせる）。
## - limit: 同じ音を同時に鳴らす数の上限（無ければ sound.gd の SAME_LIMIT）。
## - hush（秒）: 鳴らしたら、その間は hushable の音を HUSH_DB 下げる（必殺の見せ場の上で、札・ゲージ・操作の小さい音が濁らないように）。
## - 大きさ（docs/sound.md の「大きさ」）: 操作の音は、会話の静かな曲の静かな所（TALK_QUIET_LUFS）より 8 dB 以上下（UI_CEILING_DB）。
##   ボタンの音（ui_click）と、キーで選ぶ先が動いた音（ui_move）は、さらに下。
const EFFECTS := {
	## ボタンを押した（どのボタンも。ほかの音が鳴るなら譲る）。
	&"ui_click": {"path": "res://assets/audio/janschupke/wood-bowl-spoon-04.ogg", "volume_db": -14.5, "weak": true, "gap": 0.04, "hushable": true},
	## キーボードで選ぶ先が動いた（矢印・Tab。ボタン・カード・盤のマスの枠・会話の答え）。木を軽く叩く、ごく小さい音。押しっぱなしの連続でも刻みすぎない。
	&"ui_move": {"path": "res://assets/audio/janschupke/wood-bowl-spoon-03.ogg", "volume_db": -16.0, "gap": 0.06, "limit": 1, "weak": true, "hushable": true},
	## 決めた（駒を選ぶ、対戦を始める、確かめて進む）。
	&"ui_confirm": {"path": "res://assets/audio/rubberduck/item_gem_01.ogg", "volume_db": -13.5},
	## 1 つ戻した（右クリック・Esc で戻す、確かめをやめる）。
	&"ui_back": {"path": "res://assets/audio/kenney/cloth1.ogg", "volume_db": -12.0},
	## 押せないものを押した（灰色のボタン）。
	&"ui_denied": {"path": "res://assets/audio/kenney/dropLeather.ogg", "volume_db": -16.0},
	## 部隊編成で兵を雇った（鎧の当たる音）、持ち物を持たせた（刃を収める音）。
	&"deck_hire": {"path": "res://assets/audio/rubberduck/bfh1_metal_hit_01.ogg", "volume_db": -12.0, "gap": 0.08},
	&"deck_equip": {"path": "res://assets/audio/rubberduck/blade_01.ogg", "volume_db": -17.0, "gap": 0.08},
	## メニュー・ログを開いた、閉じた。
	&"menu_open": {"path": "res://assets/audio/kenney/bookOpen.ogg", "volume_db": -2.0},
	&"menu_close": {"path": "res://assets/audio/kenney/bookClose.ogg", "volume_db": -16.5},

	## ---- 対戦の中の出来事（docs/sound.md の「対戦の音」）----
	## 大きさは、素材の大きさ（鳴っている間の平均）から、BGM より少し下にそろえた（耳では確かめていない）。
	## gap（秒）: その間は同じ音を鳴らし直さない（続けて起きる回復・被弾などが連打に聞こえないように）。

	## 攻撃が当たった（当たり方ごと。battle_effects.gd の STYLE_SOUNDS）。
	&"hit_slam": {"path": "res://assets/audio/untamedpixels/impact_punch_heavy_002.ogg", "volume_db": -15.0, "gap": 0.08},
	&"hit_slash": {"path": "res://assets/audio/rubberduck/blade_01.ogg", "volume_db": -10.0, "gap": 0.08},
	&"hit_shot": {"path": "res://assets/audio/rubberduck/bfh1_wood_hit_01.ogg", "volume_db": -12.0, "gap": 0.08},
	&"hit_magic": {"path": "res://assets/audio/rubberduck/spell_01.ogg", "volume_db": -13.0, "gap": 0.08},
	&"hit_plain": {"path": "res://assets/audio/rubberduck/bfh1_hit_08.ogg", "volume_db": -12.0, "gap": 0.08},
	## 当たった音に重ねる: クリティカル（金属の高い響き）、状態が防いだ（金属を叩く短い音）。
	&"critical": {"path": "res://assets/audio/janschupke/sword-clash-04.ogg", "volume_db": -15.0, "gap": 0.1},
	&"blocked": {"path": "res://assets/audio/rubberduck/bfh1_metal_hit_01.ogg", "volume_db": -9.0, "gap": 0.1},
	## 駒が倒れた（鎧が崩れ落ちる）。
	&"defeated": {"path": "res://assets/audio/rubberduck/bfh1_metal_falling_02.ogg", "volume_db": -12.0, "gap": 0.25},
	## 樽が爆発した。
	&"explosion": {"path": "res://assets/audio/untamedpixels/fire_spell_impact_4.ogg", "volume_db": -18.0, "gap": 0.3},
	## 中ボスが現れた（吠える）。
	&"boss_roar": {"path": "res://assets/audio/rubberduck/creature_roar_02.ogg", "volume_db": -13.0, "gap": 0.5},

	## 回復（回復役・泉・再生・聖域）。
	&"heal": {"path": "res://assets/audio/untamedpixels/healing_spell_impact_10.ogg", "volume_db": -16.0, "gap": 0.6},
	## スキル（系統ごと。battle_effects.gd の SKILL_SOUNDS）。形が対象に届いた瞬間に鳴る。
	&"skill_fire": {"path": "res://assets/audio/untamedpixels/fire_spell_impact_4.ogg", "volume_db": -18.0, "gap": 0.3},
	&"skill_guard": {"path": "res://assets/audio/untamedpixels/earth_spell_impact_4.ogg", "volume_db": -18.0, "gap": 0.3},
	&"skill_holy": {"path": "res://assets/audio/untamedpixels/healing_spell_impact_15.ogg", "volume_db": -9.5, "gap": 0.3},
	&"skill_wind": {"path": "res://assets/audio/untamedpixels/wind_spell_impact_5.ogg", "volume_db": -17.0, "gap": 0.3},
	&"skill_focus": {"path": "res://assets/audio/untamedpixels/ice_spell_impact_5.ogg", "volume_db": -12.0, "gap": 0.3},
	## 必殺の見せ場の帯が走り込む（風を切る音。docs/battle-view.md の「必殺の見せ場」）。
	&"finisher": {"path": "res://assets/audio/untamedpixels/wind_spell_impact_5.ogg", "volume_db": -12.0, "gap": 0.5, "hush": 1.2},
	## 必殺技・必殺の札を使った（見せ場の帯に技の名前が滑り込む瞬間に 1 回だけ。効果の掛かった駒ごとには鳴らさない）。
	&"ult": {"path": "res://assets/audio/untamedpixels/earth_spell_impact_2.ogg", "volume_db": -8.5, "gap": 0.5, "hush": 1.2},
	## 必殺の札のゲージが、使える量（50%）に届いた（ゲージがいっぱいの鐘より小さく）。
	&"special_ready": {"path": "res://assets/audio/rubberduck/bell_02.ogg", "volume_db": -18.0, "gap": 0.5, "hushable": true},
	## 必殺技のゲージがいっぱいになった。
	&"ult_ready": {"path": "res://assets/audio/rubberduck/bell_02.ogg", "volume_db": -14.0, "gap": 0.5, "hushable": true},

	## ポータルで転移した。
	&"portal": {"path": "res://assets/audio/rubberduck/spell_02.ogg", "volume_db": -14.0, "gap": 0.3},
	## 聖遺物を手に入れた。
	&"relic": {"path": "res://assets/audio/rubberduck/bell_03.ogg", "volume_db": -18.0, "gap": 1.0},
	## 話のクリアで増えたものの窓（unlock_window.gd）。聖遺物と同じ鐘を、少し大きく。
	&"unlock": {"path": "res://assets/audio/rubberduck/bell_03.ogg", "volume_db": -16.0, "gap": 0.5},
	## 拠点の占拠が進んだ。
	&"capture": {"path": "res://assets/audio/rubberduck/gong_02.ogg", "volume_db": -12.0, "gap": 0.5},
	## レベルが上がった（竪琴）、進化した（光が満ちる音）。
	&"level_up": {"path": "res://assets/audio/spring-spring/health_restore.ogg", "volume_db": -12.0, "gap": 0.6},
	&"evolved": {"path": "res://assets/audio/untamedpixels/healing_spell_impact_7.ogg", "volume_db": -8.5, "gap": 0.6},
	## 機械の兵（docs/machines.md）。大きさは、素材の平均の大きさから、ほかの対戦の音（-32 dB ほど）にそろえた（耳では確かめていない）。
	## 機械の兵の攻撃が当たった（金属を打つ音。当たり方の音の代わり）。
	&"hit_machine": {"path": "res://assets/audio/rubberduck/sfx100v2_metal_hit_01.ogg", "volume_db": -7.0, "gap": 0.08},
	## 倒れた機械の兵が、残骸になった（金属の重い当たり）。
	&"wreck": {"path": "res://assets/audio/bmaczero/clank1.ogg", "volume_db": -11.0, "gap": 0.25},
	## 巻き手が残骸を直した（ぜんまいを巻く）。
	&"repair": {"path": "res://assets/audio/bmaczero/multiwind2.ogg", "volume_db": 0.0, "gap": 0.3},
	## 残骸に直る兆しが付いた（時計の刻み。控えめに）。
	&"repair_due": {"path": "res://assets/audio/antumdeluge/clock-1.ogg", "volume_db": -2.0, "gap": 2.0},
	## ---- 札（手札。docs/hand.md）。紙の音（本をめくる・置く）。続けて引く・捨てるときに刻みすぎないよう gap を置く ----
	## 札を引いた（番の始めの引き、札の効果で引く）。
	&"card_draw": {"path": "res://assets/audio/kenney/bookFlip3.ogg", "volume_db": -5.0, "gap": 0.12, "limit": 1, "hushable": true},
	## 札を使った（札が飛び立つ瞬間。必殺の札は見せ場の音だけ）。
	&"card_play": {"path": "res://assets/audio/kenney/bookPlace1.ogg", "volume_db": -6.5, "gap": 0.2},
	## 札を捨てた・捨てさせられた。
	&"card_discard": {"path": "res://assets/audio/kenney/bookFlip2.ogg", "volume_db": -3.0, "gap": 0.12, "limit": 1, "hushable": true},
	## 捨て札が山に戻った（山切れの再構築・補給）。
	&"pile_shuffle": {"path": "res://assets/audio/kenney/bookFlip1.ogg", "volume_db": -4.0, "gap": 0.5, "hushable": true},
	## 陣営の番が始まった（中立の番は鳴らさない）。
	&"phase": {"path": "res://assets/audio/rubberduck/gong_01.ogg", "volume_db": -14.0},
}


## BGM の組（オプションの「BGM の組」。settings.gd の MUSIC_SET の値が番号）。聴き比べのための候補の曲。
## タイトルは候補 B に決まったので、組に無い（MUSIC の title）。
## 組は「曲の名前 -> 差し替える曲（MUSIC と同じ形）」。組に無い曲は、いまの組（MUSIC）のまま鳴る。0 番がいまの組（何も差し替えない。既定）。
## 候補の曲は assets/audio/oga-bgm-sets/（どれも CC0。聴いていない）。大きさは MUSIC と同じねらい（LUFS）にそろえた
## （会話 -20、対戦・終盤 -21.5、勝ち・負け -19.5。Lose Game Short は頭打ちのため -22 のまま）。
const MUSIC_SETS: Array[Dictionary] = [
	{},
	## 候補 A
	{
		&"talk_calm": {"path": BGM_SETS_DIR + "beautiful_forest.ogg", "loop": true, "volume_db": -5.0},
		&"battle": {"path": BGM_SETS_DIR + "hope_orchestral_battle.ogg", "loop": true, "volume_db": -11.5},
		&"battle_march": {"path": BGM_SETS_DIR + "some_militaristic_tune.ogg", "loop": true, "volume_db": -5.5},
		&"battle_climax": {"path": BGM_SETS_DIR + "epic_endgame_cinematic.ogg", "loop": true, "volume_db": -8.5},
		&"battle_boss": {"path": BGM_SETS_DIR + "epic_endgame_cinematic.ogg", "loop": true, "volume_db": -8.5},
		&"victory": {"path": BGM_SETS_DIR + "victory_umplix.ogg", "loop": false, "volume_db": -8.5},
		&"defeat": {"path": BGM_SETS_DIR + "game_over_kistol.ogg", "loop": false, "volume_db": -1.0},
	},
	## 候補 B
	{
		&"talk_calm": {"path": BGM_SETS_DIR + "prologue_theme.ogg", "loop": true, "volume_db": -0.5},
		&"battle": {"path": BGM_SETS_DIR + "final_stand.ogg", "loop": true, "volume_db": -7.0},
		&"battle_march": {"path": BGM_SETS_DIR + "col_legno.ogg", "loop": true, "volume_db": -7.5},
		&"battle_climax": {"path": BGM_SETS_DIR + "duel_of_the_dungeons.ogg", "loop": true, "volume_db": -9.0},
		&"battle_boss": {"path": BGM_SETS_DIR + "duel_of_the_dungeons.ogg", "loop": true, "volume_db": -9.0},
		&"victory": {"path": BGM_SETS_DIR + "victory_fanfare_short.ogg", "loop": false, "volume_db": -8.5},
		&"defeat": {"path": BGM_SETS_DIR + "bittersweet.ogg", "loop": false, "volume_db": 1.5},
	},
	## 候補 C（3 曲目のある役だけ。ほかは、いまの組のまま）
	{
		&"talk": {"path": BGM_SETS_DIR + "kings_feast_loop.ogg", "loop": true, "volume_db": 1.0},
		&"defeat": {"path": BGM_SETS_DIR + "lose_game_short.ogg", "loop": false, "volume_db": 0.0},
	},
	## 編曲（ヴィヴァルディの編曲。どの版を鳴らすかは ARRANGEMENT_SETS と、オプションの「編曲の版」）。
	{},
]
## BGM の組の「編曲」の番号（MUSIC_SETS の中で、ARRANGEMENT_SETS から中身を取る組）。
const ARRANGEMENT_SET := 4
## 編曲の版（オプションの「編曲の版」。settings.gd の ARRANGEMENT の値が番号）。BGM の組が「編曲」のときだけ鳴る。
## ヴィヴァルディの編曲（assets/audio/classical/README.md）。並びは 山4（既定）・夏・旧夏。
## 山4: 「冬」第 1 楽章を、1 周「入り → 独奏 → 溜め → サビ（動機）→ 抜き → 溜め → 2 回目のサビ → 締め → 戻り」の型に並べ、
## 層・音域・刻み・和音の厚さ・左右の広がりで山と谷を作り、2 回目のサビで調を半音上げた版（tools/classical_bgm/peak.py）。人間が聴いて既定に選んだ（Issue #46 の 12/1）。
## 夏: 「夏」第 3 楽章を、山4 と同じ作りで（転調なし）。旧夏: 前の「夏」（比べ用。強い所だけを切り出して全部 f）。
## 聴き比べて外した版（山1・山2・山3・新重・暗重・重 など）は、tools/classical_bgm/ で作り直せる（assets/audio/classical/README.md）。
## 終盤・中ボス・物語の終わりの 2 話の戦い（と、締めの話の終盤）だけ。ほかは、いまの組のまま。
## 山4 では、中ボス（battle_boss）は「夏」、物語の終わりの戦いと終盤は「冬」（Issue #46 の 11/30「夏が一番ボスっぽいかも」。置き場の表は docs/sound.md）。
## 大きさは、書き出しで -16 LUFS にそろえてある（tools/classical_bgm/finish.py）ので、対戦のねらい -21.5 LUFS との差。
const ARRANGEMENT_SETS: Array[Dictionary] = [
	{
		&"battle_climax": {"path": CLASSICAL_DIR + "winter_peak4.ogg", "loop": true, "volume_db": -5.5},
		&"battle_boss": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
		&"battle_eve": {"path": CLASSICAL_DIR + "winter_peak4.ogg", "loop": true, "volume_db": -5.5},
		&"battle_last": {"path": CLASSICAL_DIR + "winter_peak4.ogg", "loop": true, "volume_db": -5.5},
		&"battle_final": {"path": CLASSICAL_DIR + "winter_peak4.ogg", "loop": true, "volume_db": -5.5},
	},
	{
		&"battle_climax": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
		&"battle_boss": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
		&"battle_eve": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
		&"battle_last": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
		&"battle_final": {"path": CLASSICAL_DIR + "summer_peak.ogg", "loop": true, "volume_db": -5.5},
	},
	{
		&"battle_climax": {"path": CLASSICAL_DIR + "summer_storm.ogg", "loop": true, "volume_db": -5.5},
		&"battle_boss": {"path": CLASSICAL_DIR + "summer_storm.ogg", "loop": true, "volume_db": -5.5},
		&"battle_eve": {"path": CLASSICAL_DIR + "summer_storm.ogg", "loop": true, "volume_db": -5.5},
		&"battle_last": {"path": CLASSICAL_DIR + "summer_storm.ogg", "loop": true, "volume_db": -5.5},
		&"battle_final": {"path": CLASSICAL_DIR + "summer_storm.ogg", "loop": true, "volume_db": -5.5},
	},
]
## いまの BGM の組の番号（sound.gd の apply_settings が設定から入れる）。
static var music_set := 0
## いまの編曲の版の番号（同じく）。
static var arrangement := 0

## 対戦モードの曲（段 4 の 4 つ目。docs/sound.md の「対戦モードの曲」）: 人の軍（人どうしならプレイヤー 1 の軍）ごとの組は、軍の表（army_look.gd の
## battles・climax・after_result）。組はマップの並びの番号で順に回す（対戦モードの並びで隣り合うマップは違う曲）。


## 対戦モードの、軍 army・マップの並びの番号 index の対戦の曲。表に無い軍は空（呼ぶ側が盤の見た目の曲にする）。
static func army_battle_music(army: int, index: int) -> StringName:
	var pool: Array = ArmyLook.battles(army)
	return pool[posmod(index, pool.size())] if not pool.is_empty() else &""


## 盤の見た目（stage_look.gd の THEMES の鍵）-> 対戦の曲。表に無い見た目は battle。
const LOOK_MUSIC := {
	StageLook.GRASSLAND: &"battle",
	StageLook.STONE_WALLS: &"battle_ruins",
	StageLook.CRYSTAL_FOREST: &"battle_crystal",
	StageLook.QUARRY: &"battle_march",
	StageLook.SEAM: &"battle_lament",
	StageLook.BARROW: &"battle_lament",
	StageLook.PASS: &"battle_fields",
	StageLook.RIDGE: &"battle_march",
	StageLook.DEEP_FOREST: &"battle_knight",
	StageLook.DRILL_YARD: &"battle_knight",
	StageLook.CRYSTAL_NIGHT: &"battle_ruins",
	StageLook.SHRINE: &"battle_crystal",
	StageLook.TRIAL_COURT: &"battle_knight",
}


## 盤の見た目 look_name の対戦の曲。
static func battle_music(look_name: StringName) -> StringName:
	return LOOK_MUSIC.get(look_name, &"battle")


## 対戦の初めの将（両陣営の UnitKind.Id.KING）の番号。終盤の判定（climax_reached）に渡す。
static func kings_of(battle: Battle) -> Array[int]:
	var ids: Array[int] = []
	for unit in battle.units:
		if unit.kind == UnitKind.Id.KING and unit.side != Unit.Side.NEUTRAL:
			ids.append(unit.id)
	return ids


## 終盤に入ったか: 初めにいた将（king_ids）のどれかの HP が、最大 HP の CLIMAX_KING_HP 以下になった（倒れたときも）。
## どちらの将かは問わない（曲が形勢を告げないように）。決着がついたあとは偽（決着の曲を消さない）。
static func climax_reached(battle: Battle, king_ids: Array[int]) -> bool:
	if battle.is_over():
		return false
	for id in king_ids:
		var king := battle.unit_by_id(id)
		if king == null or king.hp <= king.max_hp() * CLIMAX_KING_HP:
			return true
	return false


## 対戦の曲か（名前が battle で始まる）。会話の場面では、小さくして鳴らす（TALK_BATTLE_DB）。
static func is_battle_music(track: StringName) -> bool:
	return String(track).begins_with("battle")


## 会話の場面で曲 track を鳴らすときの、表の大きさからの差（dB）。
static func talk_offset_db(track: StringName) -> float:
	return TALK_BATTLE_DB if is_battle_music(track) else 0.0


static func has_music(track: StringName) -> bool:
	return MUSIC.has(track)


## 曲 track の、いまの BGM の組（music_set）での中身（path・loop・volume_db）。組が差し替えていなければ MUSIC のまま。
static func music_entry(track: StringName) -> Dictionary:
	var of_set: Dictionary = MUSIC_SETS[music_set] if music_set >= 0 and music_set < MUSIC_SETS.size() else {}
	if music_set == ARRANGEMENT_SET:
		of_set = ARRANGEMENT_SETS[arrangement] if arrangement >= 0 and arrangement < ARRANGEMENT_SETS.size() else {}
	return of_set.get(track, MUSIC.get(track, {}))


static func has_effect(name: StringName) -> bool:
	return EFFECTS.has(name)


## 表の曲・効果音のうち、素材のファイルが無いもの（res:// の道）。検査用。
static func missing_files() -> Array[String]:
	var missing: Array[String] = []
	for table: Dictionary in [MUSIC, EFFECTS] + MUSIC_SETS + ARRANGEMENT_SETS:
		for entry: Dictionary in table.values():
			if not ResourceLoader.exists(entry["path"]):
				missing.append(entry["path"])
	return missing
