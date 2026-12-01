title: 必殺技と必殺の札を「必殺の見せ場」で見せる
**人間に見た目を確かめてほしい PR** です。exe は CI の `windows` の成果物 `pj-legion-windows` から。
見てほしい所: 必殺技（手札なしの対戦・ストーリー）と必殺の札（手札ありの対戦）を使った瞬間の 2 秒ほど。帯の見た目、カメラの寄り・引き、技ごとの動き、音の大きさ。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

## 何をしたか

人間の感想「今の必殺技なんかしょぼい」「華がない」への対応。**数字と効果は変えず、演出だけ**。
手札なしの必殺技（総員突撃・魔力解放）と、必殺の札 14 種で、同じ部品・同じ順に見せる（同時に 2 つの物を動かさない）:

1. **見せ場の帯**（1.2 秒ほど）: 上下に黒い帯が下りて画面が締まり、暗くなる。陣営の色の斜めの帯が左から走り込み（風を切る音）、
   左に**将の姿の切り抜き**（盤の駒と同じ 3D の形を写す。名前のある人物・骸骨の将もそのまま）、右へ**技の名前**（大きな明朝。必殺技の音）、
   上に小さく「{陣営}　必殺技 / 必殺の札」。必殺の札は帯の右に**札の顔**が開く。後ろに軍の紋、帯には光の筋が流れる。この間カメラは将へ寄る。
2. **技の動き**（0.8 秒）: カメラが技の掛かる所が入るまで引いて、技ごとに違う大きな動き（下の表）と技ごとの音。終わると黒い帯が上がる。
3. **効果**: いままでどおりの形（状態の名前、波、金の柱、ダメージ）。見せ終えたらカメラの距離を戻す。

速さは時間の速さ（CPU の番の速さ・早送り）に従い、相手の番のスキップでは見せない（途中で飛ばすと帯もすぐ消える）。リプレイも同じ道。

| 技 | 技の動き | 音 |
| --- | --- | --- |
| 総員突撃（必殺技・札） | 味方の全員が一斉に陣営の色の柱で光り、相手のほうへ 1 歩踏み出して戻る。将から金の輪 | hit_slam |
| 魔力解放（必殺技・札） | 水色の光の壁が盤を走り抜け、通った味方が光る | skill_holy |
| 予備隊 | 本陣に、太鼓の拍のように金の輪が 3 つ、陣営の色の柱 | capture |
| 一斉砲撃 | 空から砲弾が相手の兵へ次々に落ちて弾ける | explosion |
| 大補給 | 味方の全員に空から金の粒、将から輪 | relic |
| 再攻撃命令 | 将から角笛の波（輪 2 つ）、行動を終えた兵から金の粒 | phase |
| 封鎖 | 相手の将のまわりに鉄の格子が落ちて囲み、赤い輪が締まる | blocked |
| 制圧射撃 | 味方から相手へ金の光の線が次々に走る | hit_shot |
| 聖盾 | 味方の全体を包む光の円屋根 | skill_guard |
| 帰還 | 本陣へ空から細い光が降り、粒が昇る | portal |
| 星落とし | 大きな星が尾を引いて狙ったマスへ落ち、大きく弾ける | skill_fire |
| 大縫い留め | 相手の兵を左から順に 1 本の光の糸がつなぐ | skill_wind |
| 鬨の声 | 将から火の色の輪が 3 つ、味方の足元から火の柱 | critical |
| 聖域の砦 | 将の足元に聖なる大きな円と白い柱 | skill_holy |

音は、いまある音の組み合わせだけ（足した素材は無い。`finisher` は既存の風の音を別の大きさで鳴らす名前）。

## 前と後

前（main）: 必殺技は知らせの帯と画面の光だけ / 必殺の札は真ん中で札が開くだけ。

![before_ult_assault](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/before_ult_assault.jpg)
![before_card_starfall](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/before_card_starfall.jpg)

後: 見せ場の帯（必殺技 / 必殺の札）

![after_ult_band](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/after_ult_band.jpg)
![after_card_band](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/after_card_band.jpg)

後: 技の動きの途中（必殺技の総員突撃・魔力解放）

![after_ult_assault_move](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/after_ult_assault_move.jpg)
![after_ult_eruption_move](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/after_ult_eruption_move.jpg)

後: 必殺の札の技の動きの途中（左上から 聖盾・総員突撃・封鎖・一斉砲撃・魔力解放・大縫い留め / 予備隊・大補給・聖域の砦・星落とし・制圧射撃・鬨の声）。
再攻撃命令と帰還は、撮る道具が場面を作れなかった（行動を終えた兵・倒れた兵が要る。#729 と同じ）。聖盾の円屋根と一斉砲撃の砲弾は、この絵のあとに薄く・大きくした。

![moves_1](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/moves_1.jpg)
![moves_2](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/5aa7aa5/moves_2.jpg)

## 自分で決めたこと

- 帯に立たせるのは、その陣営の**将**（必殺技・必殺の札はプレイヤーの行動なので）。将がいなければ帯と名前だけ。
- 必殺の札は飛ばさない（札は見せ場の帯の上で開く。開いて飛ぶのと帯の 2 つが続けて動かないように）。前の「強い知らせ」と画面のフラッシュはやめた（見せ場に置き換え）。
- 長さは帯 1.2 秒 + 技 0.8 秒 + カメラ 0.2 秒。ゆっくり見せたい場合は `FinisherCutIn.HOLD_TIME` で伸ばせる。

## 中身

- `game/finisher_cut_in.gd`（帯）、`game/finisher_moves.gd`（技の動き）、`game/battle_playback/playback_finisher.gd`（順とカメラ。必殺技の再生を `playback_skills.gd` から移した）。
- `game/unit_portrait.gd` に額なしの出し方（`framed`）。
- 撮る道具に `ult.<軍>.<秒>` の場面（`card.<札>.<秒>` と同じ形）。
- 文書: `docs/battle-view.md` に「必殺の見せ場」、`docs/hand-cards.md`・`docs/sound.md`・`docs/ui-theme.md`・`docs/screenshots.md` を合わせた。
- テスト: `tests/game/test_finisher.gd`（どの技にも動きと音がある・動きが消えて残らない・帯の大きさが中身で変わらず名前が 3 つの画面の大きさで収まる・再生の順と音・スキップでは見せない）。
- `rules/` は触っていない。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwQ6ZgnEcmU7WS6uxy
