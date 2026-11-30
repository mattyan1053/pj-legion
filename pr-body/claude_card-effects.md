**人間に見た目を確かめてほしい PR**: 札を使ったあとに盤と帯で見えるもの。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は Windows の実機と違うので、最終の見え方（速さ・形の大きさ・色）は exe で。

## 変えたこと

通しの点検（Issue #46 のコメント）の「札を使って、何が起きたか盤で見て分からない札 12 種」と「相手の札が飛ぶ間、手札の帯にも残って見える」を直す。札の効果・数字・ルールは変えていない（`rules/` は触らない。出来事の列に足りないものは無かった）。

- **帯の上で札が動く**（補充・補給・大補給・撹乱・封鎖）: 引く = 山から札が手もとへ滑り込み、扇に入る。捨てさせる = 捨てさせた札の顔が相手の手もとで震えて砕ける。混ぜて戻す = 捨て札から山へ裏の札が流れる。
- **兵の上の短い形**（`game/card_effects.gd`）: 足止め・縫い留め・大縫い留め = 頭の上から針、足元へ締まる糸の輪。瞑想・魔力解放 = 頭の上の時計の針が逆に回り、光が弾ける。制圧射撃 = 針が進み、鎖の輪が締まる。鬨の声 = 立ちのぼる火。
- **掛かっている間ずっと見える印**: 絡みの兵の足元に、糸の縫い目（いまの「状態の輪」に重ねる。何の状態かは乗せたときの兵の情報）。クールダウンは盤に印を置かない（兵の情報とスキルのボタンにある）。
- **全体に掛かる札**（兵 2 体以上）: カメラが掛かった兵へ向いて引き、画面の左から順に短く光らせる（盤を横切る波）。名前の文字は 1 体目だけ。**必殺の札**は兵ごとに金の柱も立つ。
- **相手の札**: 飛び立つときに相手の枚数が減る（前は再生が終わるまで残った）。自分の札も飛び立つときに扇から抜ける。再生の間、山・捨て札・枚数・扇は出来事に合わせて増え減りする。帯の持ち主でない側（相手・リプレイ）の札は、名前の帯「{陣営}　札: {札}」も出す（前は相手を選ぶ札だと兵の上の小さな字だけ）。
- 同時に 2 つの物を動かさない（帯の動きは 1 つずつ、兵は順に）。速さの設定（`Engine.time_scale`）とスキップに従い、リプレイも同じ道（帯が無いので、プレイヤー1 は画面の下、2 は上で同じ動き）。ログの行は起きた順のまま（見せる順を替えても、記録には起きた順に食わせる）。
- 35 種ぜんぶの「使うと何が見えるか」の表を `docs/hand-cards.md` に置いた。

### 作りの分け方

- `game/battle_playback/playback_cards.gd`（新）: 札のイベントの再生を `playback_skills.gd` から移し、札の効果をまとめて見せる `_play_card_effects`。`play_all` が札のすぐあとの効果のイベントを集めて渡す（必殺技の効果のまとめと同じ形）。
- `game/battle_hud/hud_card_moves.gd`（新）: 札が飛ぶ演出を `hud_hand.gd` から移し、帯の上の動き（引く・流れる・砕ける）と、再生の間の枚数と扇。
- 撮る場面 `card.<札>.<秒>`（札を使って、その秒の時点で撮る。`tools/shots/effect_scenes.gd`）。

## 前と後（左が前の main、右がこの PR。同じ秒の時点）

足止め（糸と針、絡み）
![snare](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/snare.jpg)
大縫い留め（必殺。敵全員に順に糸と針と金の柱）
![great_stitch](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/great_stitch.jpg)
瞑想（時計の針が逆に回る）
![meditate](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/meditate.jpg)
制圧射撃（必殺。時計の針が進み、鎖が締まる）
![suppress](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/suppress.jpg)
補充（山から札が滑り込む）
![restock](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/restock.jpg)
封鎖（必殺。相手の手もとで札が砕ける）
![blockade](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/blockade.jpg)
鬨の声（必殺。立ちのぼる火と金の柱）
![warcry](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/e8be781/warcry.jpg)

## 自分で決めたこと

- 「状態の印の決まり」に合わせ、印を新しく置くのは絡みだけ（動けないことは盤で分かってほしい）。奮起・構えなどは、いまの状態の輪のまま。
- 全体の波は、画面の左から右（盤のマスの順ではなく、見えている順）。

## テスト

- `tests/game/test_card_flight.gd`: 帯の上の動き（引く・流れる・砕ける）が、帯あり（持ち主・相手）・帯なしで、終わると何も残さず、動く先が画面の中。再生の間の枚数と扇の増え減り。
- `tools/check.sh godot` と `tools/check.sh --full godot`（手元で通した）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmweitHJ1Av1u8Gnvq2
