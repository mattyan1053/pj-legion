# 全 37 話の [場面, 曲] の表（claude/scene-talk-music の時点）

「前」は main の曲。変わった所だけ書く。曲の名前は `game/sound_catalog.gd`、どの曲がどれかは `docs/sound.md` の「会話の曲」。
同じ曲が続く場面は鳴らし直さない（`sound.gd` の `play_music`）。「切り替え」は、その話の中で曲が替わる回数（対戦の曲への出入りを含む）。

## まとめ

- 変わった場面: 273 / 428
- 曲ごとの場面の数: `talk_night` 72、`talk_road` 37、`talk_tense` 34、`talk_court` 33、`talk_calm` 31、`talk_garrison` 30、`talk_mystic` 28、`talk_eerie` 20、`talk_dark` 15、`battle_undead` 14、`talk_bright` 12、`battle_boss` 12、`battle_tense` 11、`battle_knight` 10、`talk_sad` 10、`talk_forest` 9、`talk_finale` 9、`battle` 8、`battle_ruins` 6、`battle_march` 6、`battle_fields` 5、`talk_aftermath` 4、`battle_crystal` 3、`battle_last` 3、`battle_rout` 2、`battle_lament` 2、`battle_eve` 2
- 話ごとの切り替え: drill_first_steps 6、drill_sniper 7、drill_medic 5、drill_skills 6、drill_shrine 6、drill_capture 4、ridge_path 6、ridge_ambush 4、ridge_hold 4、gorge_rout 5、barrow_rout 4、barrow_knight 5、warden_twin 5、drill_last 6、quarry_blast 3、trial_first_steps 5、trial_fireball 5、trial_ward 5、trial_shadow_step 4、trial_eruption 6、trial_evolution 6、gorge_crossing 5、gorge_rejoin 5、ridge_siege 5、barrow_vigil 4、crag_drums 5、boulder_warden 5、mist_forest 4、ridge_bones 5、vale_keeper 4、patrol_crags 3、patrol_knots 4、patrol_needles 4、patrol_eaters 3、patrol_shells 4、patrol_night 2、patrol_clockwork 2


## drill_first_steps

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:天裂のあと | `talk_mystic` | `talk_calm` |
| talk:峠の駐屯地 | `talk_garrison` | `talk_calm` |
| talk:ふもとへの道 | `talk_road` | `talk_calm` |
| talk:練兵場の柵 | `talk_garrison` | `talk_calm` |
| sortie | `talk_garrison` | `talk_calm` |
| talk:練兵場 | `battle_knight` |  |
| battle | `battle_knight` |  |
| talk:稽古のあと | `talk_garrison` | `talk_calm` |
| talk:柵の外 | `talk_garrison` | `talk_calm` |
| talk:駐屯地に戻って | `talk_garrison` | `talk_calm` |
| talk:夜の詰所 | `talk_night` | `talk_calm` |
| talk:一日目の終わり | `talk_night` | `talk_calm` |

## drill_sniper

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:二日目の朝 | `talk_garrison` | `talk_calm` |
| talk:新兵 | `talk_garrison` | `talk_calm` |
| talk:峠道 | `talk_road` | `talk_calm` |
| talk:盾の後ろ | `battle_fields` |  |
| talk:柵のそば | `talk_garrison` | `talk_calm` |
| sortie | `talk_garrison` | `talk_calm` |
| talk:撃ち合い | `battle_fields` |  |
| battle | `battle_fields` |  |
| talk:当たった | `talk_bright` |  |
| talk:夕飯 | `talk_garrison` | `talk_calm` |
| talk:二日目の報告 | `talk_night` | `talk_calm` |

## drill_medic

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:三日目の朝 | `talk_garrison` | `talk_calm` |
| talk:包帯の稽古 | `talk_garrison` | `talk_calm` |
| talk:手当ての天幕 | `talk_garrison` | `talk_calm` |
| talk:峠への坂 | `talk_road` | `talk_calm` |
| sortie | `talk_road` | `talk_calm` |
| talk:手当て | `battle_knight` |  |
| battle | `battle_knight` |  |
| talk:全員帰ってきた | `talk_bright` |  |
| talk:巻き直し | `talk_garrison` | `talk_calm` |
| talk:同じ釜 | `talk_garrison` | `talk_calm` |
| talk:三日目の夜 | `talk_night` | `talk_calm` |

## drill_skills

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:号令の稽古 | `talk_garrison` | `talk_calm` |
| talk:朝の炊事場 | `talk_garrison` | `talk_calm` |
| talk:東の端へ | `talk_road` | `talk_calm` |
| talk:東の柵 | `talk_mystic` | `talk_calm` |
| sortie | `talk_mystic` | `talk_calm` |
| talk:東の端 | `battle` |  |
| battle | `battle` |  |
| talk:号令のあと | `talk_bright` |  |
| talk:柵の内側 | `talk_garrison` | `talk_calm` |
| talk:四日目の夜 | `talk_night` | `talk_calm` |
| talk:寝つけない新兵 | `talk_night` | `talk_calm` |

## drill_shrine

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:出発の朝 | `talk_garrison` | `talk_calm` |
| talk:練兵場の外 | `talk_road` | `talk_calm` |
| talk:東への道 | `talk_road` | `talk_calm` |
| talk:祠の手前 | `talk_mystic` | `talk_calm` |
| sortie | `talk_mystic` | `talk_calm` |
| talk:祠の前 | `battle_boss` |  |
| battle | `battle_boss` |  |
| talk:聖遺物 | `talk_mystic` | `talk_calm` |
| talk:祠のそば | `talk_mystic` | `talk_calm` |
| talk:帰り道 | `talk_road` | `talk_calm` |
| talk:五日目の夜 | `talk_night` | `talk_calm` |
| talk:五日目の終わり | `talk_night` | `talk_calm` |

## drill_capture

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:六日目の朝 | `talk_garrison` | `talk_calm` |
| talk:旗竿の下 | `talk_garrison` | `talk_calm` |
| sortie | `talk_garrison` | `talk_calm` |
| talk:仕上げ | `battle_ruins` |  |
| battle | `battle_ruins` |  |
| talk:演習の終わり | `talk_bright` |  |
| talk:柵の外 | `talk_garrison` | `talk_calm` |
| talk:教官室 | `talk_garrison` | `talk_calm` |
| talk:その夜 | `talk_night` | `talk_calm` |
| talk:東の端の夜 | `talk_night` | `talk_calm` |
| talk:最後の報告 | `talk_night` | `talk_calm` |
| talk:六日目の終わり | `talk_night` | `talk_calm` |

## ridge_path

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:峠の朝 | `talk_garrison` | `talk_calm` |
| talk:尾根へ | `talk_road` | `talk_calm` |
| talk:石壁の手前 | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:尾根の入り口 | `battle_march` |  |
| battle | `battle_march` |  |
| talk:尾根のあと | `talk_bright` |  |
| talk:石壁の陰 | `talk_calm` |  |
| talk:尾根の日暮れ | `talk_night` | `talk_calm` |
| talk:見張りの番 | `talk_night` | `talk_calm` |
| talk:七日目の終わり | `talk_night` | `talk_calm` |

## ridge_ambush

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:尾根の夜 | `talk_night` | `talk_calm` |
| talk:夜明け前 | `talk_night` | `talk_calm` |
| talk:朝の石壁 | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:尾根の中ほど | `battle` |  |
| talk:迎え撃つ | `battle` |  |
| battle | `battle` |  |
| talk:名を知る | `talk_mystic` | `talk_calm` |
| talk:騎士の去ったあと | `talk_mystic` | `talk_calm` |
| talk:八日目の夜 | `talk_night` | `talk_calm` |
| talk:八日目の終わり | `talk_night` | `talk_calm` |

## ridge_hold

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:九日目の夜明け | `talk_tense` | `talk_calm` |
| talk:石壁の内側 | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:囲まれた尾根 | `battle_tense` |  |
| battle | `battle_tense` |  |
| talk:本隊が着く | `talk_bright` |  |
| talk:石壁の砦 | `talk_garrison` | `talk_calm` |
| talk:先駆けの兵 | `talk_garrison` | `talk_calm` |
| talk:本隊の天幕 | `talk_garrison` | `talk_calm` |
| talk:炉の数 | `talk_night` | `talk_calm` |
| talk:遠眼鏡 | `talk_night` | `talk_calm` |
| talk:九日目の終わり | `talk_night` | `talk_calm` |

## gorge_rout

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:砦の朝 | `talk_garrison` | `talk_calm` |
| talk:岩山へ | `talk_road` | `talk_calm` |
| talk:岩山のふもと | `talk_road` | `talk_calm` |
| sortie | `talk_road` | `talk_calm` |
| talk:岩山の前 | `battle_rout` |  |
| battle | `battle_rout` |  |
| talk:散らしたあと | `talk_dark` |  |
| talk:岩山の北の端 | `talk_dark` |  |
| talk:遠眼鏡の顔 | `talk_calm` |  |
| talk:岩山の夜 | `talk_night` | `talk_calm` |
| talk:火の番 | `talk_night` | `talk_calm` |
| talk:十日目の終わり | `talk_night` | `talk_calm` |

## barrow_rout

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:岩山の北の朝 | `talk_tense` | `talk_calm` |
| talk:谷へ下りる | `talk_eerie` | `talk_dark` |
| talk:古戦場の縁 | `talk_eerie` | `talk_dark` |
| sortie | `talk_eerie` | `talk_dark` |
| talk:立ち上がる者 | `battle_undead` |  |
| talk:亡者の群れ | `battle_undead` |  |
| battle | `battle_undead` |  |
| talk:墓守の名 | `talk_dark` |  |
| talk:崩れた盾 | `talk_dark` |  |
| talk:古戦場の夜 | `talk_night` | `talk_calm` |
| talk:夜更けの火 | `talk_night` | `talk_calm` |
| talk:十一日目の終わり | `talk_night` | `talk_calm` |

## barrow_knight

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:十二日目の朝 | `talk_eerie` | `talk_dark` |
| talk:奥への道 | `talk_eerie` | `talk_dark` |
| sortie | `talk_eerie` | `talk_dark` |
| talk:墓守 | `battle_lament` |  |
| battle | `battle_lament` |  |
| talk:留めていた者 | `talk_aftermath` |  |
| talk:少佐の伝令 | `talk_aftermath` |  |
| talk:命令と条件 | `talk_dark` |  |
| talk:崩れた所 | `talk_sad` | `talk_calm` |
| talk:古戦場の二晩目 | `talk_night` | `talk_calm` |
| talk:背中 | `talk_night` | `talk_calm` |
| talk:十二日目の終わり | `talk_night` | `talk_calm` |

## warden_twin

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:森のあと | `talk_forest` | `talk_calm` |
| talk:森のはずれ | `talk_forest` | `talk_calm` |
| talk:獣道 | `talk_road` | `talk_calm` |
| talk:峠の下 | `talk_dark` |  |
| sortie | `talk_dark` |  |
| talk:二体の番人 | `battle_boss` |  |
| talk:大岩の峠 | `battle_boss` |  |
| battle | `battle_boss` |  |
| talk:番人の記憶 | `talk_mystic` | `talk_dark` |
| talk:峠の石 | `talk_mystic` | `talk_dark` |
| talk:夜の道 | `talk_night` | `talk_calm` |
| talk:休みの間 | `talk_night` | `talk_calm` |
| talk:峠の夜 | `talk_night` | `talk_calm` |

## drill_last

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:砦の門 | `talk_tense` | `talk_dark` |
| talk:砦の報告 | `talk_dark` |  |
| talk:門の見張り | `talk_dark` |  |
| talk:祠で追い付かれる | `talk_tense` | `talk_dark` |
| sortie | `talk_tense` | `talk_dark` |
| talk:最後の演習 | `talk_tense` | `talk_dark` |
| battle | `battle_crystal` |  |
| talk:道を空ける | `talk_calm` |  |
| talk:祠の番人 | `talk_mystic` | `talk_calm` |
| talk:手当て | `talk_mystic` | `talk_calm` |
| talk:宛先の無い報告 | `talk_night` | `talk_calm` |
| talk:祠の夜 | `talk_night` | `talk_calm` |

## quarry_blast

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:夜明けの揺れ | `talk_tense` | `talk_dark` |
| talk:分かれる前 | `talk_tense` | `talk_dark` |
| talk:樽の並ぶ山 | `talk_tense` | `talk_dark` |
| sortie | `talk_tense` | `talk_dark` |
| talk:少佐の前 | `battle_eve` |  |
| battle | `battle_eve` |  |
| talk:樽を下ろす | `talk_calm` |  |
| talk:樽の数 | `talk_calm` |  |
| talk:数える役目 | `talk_calm` |  |
| talk:樽が下りた日 | `talk_finale` | `talk_calm` |
| talk:名簿の裏 | `talk_finale` | `talk_calm` |
| talk:谷の奥へ | `talk_finale` | `talk_calm` |

## trial_first_steps

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:森の道 | `talk_forest` | `talk_calm` |
| talk:修練場の門 | `talk_court` | `talk_calm` |
| talk:背丈の柱 | `talk_court` | `talk_calm` |
| talk:糸の幻 | `talk_mystic` | `talk_calm` |
| sortie | `talk_mystic` | `talk_calm` |
| talk:幻の前 | `battle_knight` |  |
| battle | `battle_knight` |  |
| talk:稽古のあと | `talk_court` | `talk_calm` |
| talk:糸を返す | `talk_court` | `talk_calm` |
| talk:夕餉 | `talk_court` | `talk_calm` |
| talk:一日目の夜 | `talk_night` | `talk_calm` |
| talk:一日目の終わり | `talk_night` | `talk_calm` |

## trial_fireball

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:二日目の朝 | `talk_court` | `talk_calm` |
| talk:夜明けの稽古 | `talk_court` | `talk_calm` |
| talk:修練場の裏 | `battle_undead` |  |
| talk:蔵の鍵 | `battle_undead` |  |
| sortie | `battle_undead` |  |
| talk:亡者の前 | `battle_undead` |  |
| battle | `battle_undead` |  |
| talk:焼いたあと | `talk_court` | `talk_calm` |
| talk:蔵の戸 | `talk_court` | `talk_calm` |
| talk:裏の見回り | `talk_eerie` | `talk_calm` |
| talk:掟の余白 | `talk_court` | `talk_calm` |
| talk:二日目の夜 | `talk_night` | `talk_calm` |
| talk:二日目の終わり | `talk_night` | `talk_calm` |

## trial_ward

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:三日目の朝 | `talk_eerie` | `talk_calm` |
| talk:幻の銃 | `talk_court` | `talk_calm` |
| talk:祈りの手 | `talk_court` | `talk_calm` |
| sortie | `talk_court` | `talk_calm` |
| talk:幻の狙撃 | `battle_tense` |  |
| battle | `battle_tense` |  |
| talk:耐えたあと | `talk_bright` |  |
| talk:木立の根もと | `talk_court` | `talk_calm` |
| talk:支度 | `talk_court` | `talk_calm` |
| talk:三人の卓 | `talk_court` | `talk_calm` |
| talk:三日目の夜 | `talk_night` | `talk_calm` |
| talk:三日目の終わり | `talk_night` | `talk_calm` |

## trial_shadow_step

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:門を通らぬ客 | `talk_court` | `talk_calm` |
| talk:修練場の客 | `talk_court` | `talk_calm` |
| talk:掟の書 | `talk_court` | `talk_calm` |
| sortie | `talk_court` | `talk_calm` |
| talk:盾の奥 | `battle_knight` |  |
| battle | `battle_knight` |  |
| talk:誘い | `talk_bright` |  |
| talk:閉じたあと | `talk_court` | `talk_calm` |
| talk:五つめの椀 | `talk_court` | `talk_calm` |
| talk:四日目の夜 | `talk_night` | `talk_calm` |
| talk:四日目の終わり | `talk_night` | `talk_calm` |

## trial_eruption

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:朝の庭 | `talk_court` | `talk_calm` |
| talk:急ぐな | `talk_mystic` | `talk_calm` |
| sortie | `talk_mystic` | `talk_calm` |
| talk:満ち | `battle_fields` |  |
| battle | `battle_fields` |  |
| talk:解き放ったあと | `talk_bright` |  |
| talk:蔵の盾 | `talk_court` | `talk_calm` |
| talk:隊の形 | `talk_court` | `talk_calm` |
| talk:四人の卓 | `talk_court` | `talk_calm` |
| talk:五日目の夜 | `talk_night` | `talk_calm` |
| talk:五日目の終わり | `talk_tense` | `talk_calm` |

## trial_evolution

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:六日目の朝 | `talk_court` | `talk_calm` |
| talk:最後の朝 | `talk_court` | `talk_calm` |
| talk:背丈の柱 | `talk_court` | `talk_calm` |
| sortie | `talk_court` | `talk_calm` |
| talk:仕上げ | `battle_ruins` |  |
| battle | `battle_ruins` |  |
| talk:選んだ道 | `talk_court` | `talk_calm` |
| talk:柵の上から | `talk_court` | `talk_calm` |
| talk:出立の前 | `talk_tense` | `talk_calm` |
| talk:支度 | `talk_tense` | `talk_calm` |
| talk:最後の夕餉 | `talk_court` | `talk_calm` |
| talk:六日目の夜 | `talk_night` | `talk_calm` |
| talk:修練の終わり | `talk_road` | `talk_calm` |

## gorge_crossing

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:領の外へ | `talk_forest` | `talk_calm` |
| talk:森の道 | `talk_forest` | `talk_calm` |
| talk:森の砦 | `talk_forest` | `talk_calm` |
| talk:岩山のふもと | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:岩山の前 | `battle_crystal` |  |
| battle | `battle_crystal` |  |
| talk:越えたあと | `talk_bright` |  |
| talk:追わぬ訳 | `talk_calm` |  |
| talk:斥候の足あと | `talk_calm` |  |
| talk:岩の上の昼餉 | `talk_calm` |  |
| talk:尾根へ | `talk_road` | `talk_calm` |

## gorge_rejoin

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:尾根のあと | `talk_sad` |  |
| talk:岩山の南 | `talk_sad` |  |
| talk:夜明け前の岩陰 | `talk_sad` |  |
| talk:見送る二人 | `talk_calm` |  |
| sortie | `talk_calm` |  |
| talk:岩山の北 | `battle` |  |
| talk:北と南 | `battle` |  |
| battle | `battle` |  |
| talk:合流 | `talk_bright` |  |
| talk:北の台地 | `talk_calm` |  |
| talk:五つの椀 | `talk_calm` |  |
| talk:岩山の夜 | `talk_night` | `talk_calm` |

## ridge_siege

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:尾根の下へ | `talk_road` | `talk_calm` |
| talk:尾根の下の朝 | `talk_road` | `talk_calm` |
| talk:登る前 | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:砦の前 | `battle_march` |  |
| battle | `battle_march` |  |
| talk:砦を取ったあと | `talk_calm` |  |
| talk:石壁の上 | `talk_calm` |  |
| talk:砦の中 | `talk_calm` |  |
| talk:椀と石壁 | `talk_calm` |  |
| talk:石壁の夜 | `talk_night` | `talk_calm` |
| talk:旗を畳む | `talk_road` | `talk_calm` |

## barrow_vigil

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:谷へ | `talk_eerie` | `talk_sad` |
| talk:谷への下り道 | `talk_eerie` | `talk_sad` |
| talk:名の無い石 | `talk_eerie` | `talk_sad` |
| sortie | `talk_eerie` | `talk_sad` |
| talk:あの日の号令 | `battle_tense` |  |
| talk:祈りの前 | `battle_tense` |  |
| battle | `battle_tense` |  |
| talk:交代 | `talk_sad` |  |
| talk:祈りの息 | `talk_sad` |  |
| talk:祈りのあと | `talk_sad` |  |
| talk:二つめの椀 | `talk_sad` |  |
| talk:谷の夜 | `talk_night` | `talk_calm` |
| talk:眠れない坊や | `talk_night` | `talk_calm` |
| talk:谷の夜明け | `talk_road` | `talk_calm` |

## crag_drums

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:峠への道 | `talk_road` | `talk_calm` |
| talk:軽い荷 | `talk_road` | `talk_calm` |
| talk:送る言葉 | `talk_eerie` | `talk_calm` |
| sortie | `talk_eerie` | `talk_calm` |
| talk:太鼓の隊列 | `battle_undead` |  |
| battle | `battle_undead` |  |
| talk:太鼓のあと | `talk_sad` |  |
| talk:破れた太鼓 | `talk_sad` |  |
| talk:下り坂 | `talk_road` | `talk_calm` |
| talk:岩山の夕餉 | `talk_road` | `talk_calm` |
| talk:岩山の夜 | `talk_night` | `talk_calm` |
| talk:峠へ | `talk_night` | `talk_calm` |

## boulder_warden

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:峠 | `talk_mystic` | `talk_calm` |
| talk:峠の上り | `talk_tense` | `talk_calm` |
| talk:大岩の陰 | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:番人の前 | `battle_boss` |  |
| battle | `battle_boss` |  |
| talk:番人の記憶 | `talk_dark` |  |
| talk:糸の端 | `talk_dark` |  |
| talk:森への道 | `talk_dark` |  |
| talk:借りた壁 | `talk_dark` |  |
| talk:森へ急ぐ夜 | `talk_night` | `talk_calm` |
| talk:森へ | `talk_tense` | `talk_dark` |

## mist_forest

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:森の砦 | `talk_tense` | `talk_calm` |
| talk:森の掟 | `talk_tense` | `talk_calm` |
| sortie | `talk_tense` | `talk_calm` |
| talk:森の入り口 | `battle_knight` |  |
| battle | `battle_knight` |  |
| talk:退けたあと | `talk_calm` |  |
| talk:森の奥 | `talk_forest` | `talk_calm` |
| talk:鉄の人の椀 | `talk_forest` | `talk_calm` |
| talk:獣道の先 | `talk_forest` | `talk_calm` |
| talk:森の砦の夜 | `talk_night` | `talk_calm` |
| talk:獣道へ | `talk_night` | `talk_calm` |

## ridge_bones

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:森を出る | `talk_road` | `talk_calm` |
| talk:知らせ | `talk_tense` | `talk_dark` |
| sortie | `talk_tense` | `talk_dark` |
| talk:砦の前 | `battle_undead` |  |
| battle | `battle_undead` |  |
| talk:太鼓が止んで | `talk_aftermath` |  |
| talk:返す護符 | `talk_aftermath` |  |
| talk:砦の卓 | `talk_calm` |  |
| talk:石壁の上 | `talk_night` | `talk_calm` |
| talk:谷を見下ろす | `talk_night` | `talk_calm` |
| talk:谷へ | `talk_night` | `talk_calm` |

## vale_keeper

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:谷の口 | `talk_mystic` | `talk_dark` |
| talk:谷への下り | `talk_mystic` | `talk_dark` |
| talk:最後の荷 | `talk_tense` | `talk_dark` |
| sortie | `talk_tense` | `talk_dark` |
| talk:並ぶ隊 | `battle_last` |  |
| talk:墓守の前 | `battle_last` |  |
| battle | `battle_last` |  |
| talk:眠り | `talk_calm` |  |
| talk:送ったあと | `talk_calm` |  |
| talk:谷の卓 | `talk_calm` |  |
| talk:谷の番 | `talk_finale` | `talk_calm` |
| talk:余白の名前 | `talk_finale` | `talk_calm` |
| talk:静けさ | `talk_finale` | `talk_calm` |

## patrol_crags

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:見回りへ | `talk_road` | `talk_calm` |
| talk:岩山への道 | `talk_road` | `talk_calm` |
| talk:岩山のふもと | `talk_road` | `talk_calm` |
| sortie | `talk_road` | `talk_calm` |
| talk:岩山の前 | `battle_ruins` |  |
| battle | `battle_ruins` |  |
| talk:群れのあと | `talk_calm` |  |
| talk:岩山の割れ目 | `talk_calm` |  |
| talk:岩山の野営 | `talk_night` | `talk_calm` |
| talk:焚き火のそば | `talk_night` | `talk_calm` |
| talk:見張りの交代 | `talk_night` | `talk_calm` |
| talk:一日目の終わり | `talk_night` | `talk_calm` |

## patrol_knots

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:二日目 | `talk_road` | `talk_calm` |
| talk:くしゃみ岩 | `talk_road` | `talk_calm` |
| talk:古戦場の縁 | `talk_eerie` | `talk_dark` |
| sortie | `talk_eerie` | `talk_dark` |
| talk:古戦場の外れ | `talk_eerie` | `talk_dark` |
| talk:野の前 | `battle_undead` |  |
| battle | `battle_undead` |  |
| talk:旗のあと | `talk_dark` |  |
| talk:倒れた旗 | `talk_dark` |  |
| talk:古戦場の野営 | `talk_night` | `talk_calm` |
| talk:火の番 | `talk_night` | `talk_calm` |
| talk:二日目の終わり | `talk_night` | `talk_calm` |

## patrol_needles

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:三日目 | `talk_road` | `talk_calm` |
| talk:三度目の坂 | `talk_road` | `talk_calm` |
| sortie | `talk_road` | `talk_calm` |
| talk:峠の手前 | `battle_boss` |  |
| talk:峠の前 | `battle_boss` |  |
| battle | `battle_boss` |  |
| talk:峠のあと | `talk_calm` |  |
| talk:針のあいだ | `talk_mystic` | `talk_calm` |
| talk:峠の野営 | `talk_night` | `talk_calm` |
| talk:包帯の数 | `talk_night` | `talk_calm` |
| talk:帳面の三頁目 | `talk_night` | `talk_calm` |
| talk:三日目の終わり | `talk_night` | `talk_calm` |

## patrol_eaters

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:四日目 | `talk_road` | `talk_calm` |
| talk:帰りの道 | `talk_road` | `talk_calm` |
| sortie | `talk_road` | `talk_calm` |
| talk:採掘場の前 | `battle_march` |  |
| battle | `battle_march` |  |
| talk:採掘場のあと | `talk_calm` |  |
| talk:かじられた石 | `talk_calm` |  |
| talk:坑道の口 | `talk_calm` |  |
| talk:最後の野営 | `talk_night` | `talk_calm` |
| talk:火の残り | `talk_night` | `talk_calm` |
| talk:四日目の終わり | `talk_night` | `talk_calm` |

## patrol_shells

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:五日目 | `talk_road` | `talk_calm` |
| talk:谷の上 | `talk_calm` |  |
| talk:昼を待つ | `talk_calm` |  |
| sortie | `talk_calm` |  |
| talk:谷の水場 | `battle_tense` |  |
| battle | `battle_tense` |  |
| talk:迎えの荷車 | `talk_bright` |  |
| talk:荷を積む間 | `talk_finale` | `talk_bright` |
| talk:荷車のそば | `talk_finale` | `talk_calm` |
| talk:帰り道 | `talk_finale` | `talk_bright` |

## patrol_night

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:東の縁 | `talk_eerie` | `talk_calm` |
| talk:暗い森の縁 | `talk_eerie` | `talk_calm` |
| sortie | `talk_eerie` | `talk_calm` |
| talk:黒い外套 | `battle_boss` |  |
| battle | `battle_boss` |  |
| talk:森のあと | `talk_mystic` | `talk_calm` |
| talk:帳面の 6 頁目 | `talk_mystic` | `talk_calm` |

## patrol_clockwork

| 場面 | 曲 | 前 |
| --- | --- | --- |
| talk:北の尾根 | `talk_mystic` | `talk_calm` |
| talk:白地の縁 | `talk_mystic` | `talk_calm` |
| sortie | `talk_mystic` | `talk_calm` |
| talk:動きだす | `battle_tense` |  |
| battle | `battle_tense` |  |
| talk:止まった縁 | `talk_mystic` | `talk_calm` |
| talk:帳面の 7 頁目 | `talk_mystic` | `talk_calm` |
