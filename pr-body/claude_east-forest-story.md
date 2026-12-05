title: 番外「東の森」の 3 話を足す（夜の民の名が出る騎士領の番外）

**人間に見た目を確かめてほしい PR です。** 新しい 3 話の会話・出撃準備・対戦（2 話目で味方の夜騎士が目の前で姿を変える、3 話目で名代が竜になる）。
exe は CI の `windows` の成果物 `pj-legion-windows` から。騎士領の本編をクリアすると開きます（確かめるだけなら F5 で全部の話が開きます）。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。

![story_east_sortie](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fc46f6a/story_east_sortie.jpg)
![talk.east_forest.east_dark_wood.4.1](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fc46f6a/talk.east_forest.east_dark_wood.4.1.jpg)
![talk.east_forest.east_seam_dead.4.2](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fc46f6a/talk.east_forest.east_seam_dead.4.2.jpg)
![talk.east_forest.east_envoy.2.1](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fc46f6a/talk.east_forest.east_envoy.2.1.jpg)
![talk.east_forest.east_envoy.3.1](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fc46f6a/talk.east_forest.east_envoy.3.1.jpg)
![after.east_forest.east_envoy.0.0](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/fc46f6a/after.east_forest.east_envoy.0.0.jpg)

## 何をしたか

Issue #49 の 12/5「続きの置き場として番外を 2 つ足す」の、騎士領の側の番外「東の森」（入れ物は #878）。骨組みは `docs/concept-shifters-machines.md` の「5. 物語の置き場」。

| 話 | マップ | 勝ち方・敵 | 曲 |
| --- | --- | --- | --- |
| 1 夜騎士の森 | リュエルの森 | 全滅させる。夜の狼 3・大蝙蝠 3 | `battle_beasts`（縫い代の魔物の主題） |
| 2 にじみの縁 | 古戦場 | 10 ターン守る。亡者の群れ（ターン 4・6 に増援）。ターン 2 に夜騎士イズが手負いで味方に加わり、次の番に夜の小魔に変わる | `battle_dead`（亡者の主題） |
| 3 夜伯の名代 | 縫い目の谷 | 全滅させる。名代（2x2 の竜に）・騎士（小魔に）・魔女 2（狼に）・大蝙蝠。山 7 枚 | `battle_cloaks`（黒外套の主題） |

あらすじ（3 話で 1 つの山と谷。筋は `docs/story-outline.md` の「番外　東の森」）:
1. 東の森が昼でも暗い。獣を追い払ったあと、ヨルガ夜伯領の夜騎士イズが名乗り、「境の石から内へ刃を向けぬ」と契りを交わす。イェルダは掟の書に初めて「ヨルガ」と書く。
2. 縫い代から亡者。イズが契りの文を破って石を越え、手負いで加わり、目の前で角と翼の姿に変わる（戻らない）。ティオはこわがり、イェルダは掟の書の行を白いまま閉じる。
3. 名代モルヴァが、砦の灯りの糸が境の縫い目から引かれていたことを責めに来る。行き違いから一戦、名代は竜になる。イェルダは灯りを 1 つ消すと決める。にじみの止め方は、どちらも知らない。

- 手札: 1 話目は手札なし。1 話目のクリアで騎士領の本編の 1 話目と同じ 8 枚、2 話目のクリアで残り全部（本編で解放済みの札を戻す形）。
- コスト上限は 16 から（対戦より低い、の検査に合わせた）、1・2 話目で 2 ずつ。駒 4 種類・持ち物 7 つ・軍略 3 つは最初から。
- 魔物・素材は増やしていない（夜の狼・夜の小魔・夜の竜・大蝙蝠・骸骨。姿はいまの仮のもの）。3 話目のイズの会話の姿は夜の小魔（2 話目で変わったので）。

### 足した仕組み（データの書き方 2 つ）

- **味方の増援の変身**: `[join]` の味方の兵にも `shift 種類` を書けるようにした（1 マスのまま変わる形だけ。人の部隊 `[ally]` と、大きくなる変身は弾く）。ルールはもとから陣営を見ていなかった。
- **手負いで加わる増援**: `[join]` の兵に `hp 30`（最大 HP の割合）。`rules/reinforcement.gd` の `add` に `hp_percent`（既定 100。手札の帰還と同じく、置いたばかりの兵の HP を書く所として `test_mend` の表に足した）。
  変身は増援より先に見るので、加わった番には変わらず、次の番の始めに変わる。2 話目で「目の前で変わる」を必ず見せるため。
- 対戦モードは変わらない: `--games=12 --list=1 --seed=1` の `GAME` 行が main と同じ。

## 敵の強さ（`--episode=<鍵> --games=48 --squads=random --list=1`、シード 1〜48 / 49〜96）

めやすは縫い代の見回りと同じく 1〜3 話目を本編の 1〜3 話目に見た。

| 話 | めやす | 部隊を変えた人の側 | 既定の編成（24 局） | 寄せ方 |
| --- | --- | --- | --- | --- |
| 夜騎士の森 | 90% 以上 | 93.8 / 93.8 | 100 | 下書きのまま |
| にじみの縁 | 85% 前後 | 87.5 / 83.3 | 83.3 | 下書き 97.9%（途中）→ 亡者を足す 100%（28 局）→ さらに足す 96.7%（30 局）→ 10 ターン・ターン 6 の増援・味方の増援をイズだけ 91.7 / 93.8 → 骸骨重兵 2 体を Lv2 から 87.5 / 83.3 |
| 夜伯の名代 | 75〜85% | 81.2 / 70.8 | 75.0 | 下書き（名代 Lv2・大蝙蝠 2）65.9%（途中）→ 名代 Lv1 で 91.7% → 名代 Lv2・大蝙蝠 1 で 81.2 / 70.8 |

数は `docs/cpu-ai.md` の「ストーリーの話」に置いた。

## 自分で決めたこと

- 1 話目の題は「夜騎士の森」（「東の森の見回り」「昼の無い森」は、1 字の名詞の検査に掛かった）。
- 2 話目は勝ち方を守り切る、1・3 話目は全滅させる。将のいない敵の話で、名代は将にできない（変身は将に掛からない）ので、3 話目は全滅。
- 3 話目の行き違いの種は「砦の灯りの糸」（騎士領も境の縫い目から糸を引いてきた。本編の「自分たちもゆるめてきた」の続き）。終わりは灯りを 1 つ消すだけで、国としては何も決めない。
- 2 話目の味方は、最初はイズと魔女の 2 体にしたが、守りが楽すぎたのでイズだけにした。
- 終わり方を話ごとに変えた（1 話: 掟の書に名を書くカットシーン、2 話: 行を白いまま閉じる会話、3 話: 白い行を埋めるカットシーン）。

## Codex の指摘への対応

- 「加わった番にイズを治すと、変身が飛ぶ」（P2）: 直した。手負いで加わった変身する増援の兵は、治されても兆しが残り、次の自分の番の始めに必ず変わる（`Unit.shift_omen`。`Shift.is_due` が読む）。
  テスト `test_a_wounded_ally_reinforcement_shifts_even_if_healed`。対戦モードには増援が無いので変わらない。

## 確かめられなかったこと

- 実機の見え方（夜の小魔の会話の姿が丸い魔物で、人の言葉を話して見えるか）。

## 検査

- `tools/check.sh godot`: OK（55 秒）／ `tools/check.sh --full godot`: OK（346 秒。通しの点検と「どの話も勝てる」に 3 話が入る）
- 足したテスト: 味方の増援の変身と手負い（`test_episode_joins.gd`）、手負いで加わって次の番に変わる（`test_shifters.gd`）

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmyEvxPmEcXJArnATT4
