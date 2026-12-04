# 軍略

コード: `rules/traits.gd`（`Traits`）、`rules/armies.gd`（軍の表の `traits`・`cpu_traits`）。テスト: `tests/rules/test_traits.gd`、`tests/rules/test_cpu_danger.gd`（危険の読み）、`tests/rules/test_damage_order.gd`、`tests/game/test_armies.gd`・`tests/game/test_army_watch.gd`（軍の表）、`tests/game/test_unit_effects.gd`（効果の札）、`tests/game/test_forecast_matches.gd`（予測）、`tests/game/test_steady_frames.gd`（札の大きさ）、`tests/game/test_match_setup_panel.gd`（編成確認）、`tests/game/test_text.gd`（文）、`tests/game/test_deck_library.gd`（保存）。
画面: `game/deck_screen/deck_choices.gd`（部隊編成の欄）、`game/deck_screen/deck_list.gd`（一覧の行）、`game/deck_preview.gd`（編成確認）、`game/battle_hud/hud_top_bar.gd`（上の帯の札と窓）、`game/unit_view.gd`（`set_trait_mark`）、`game/trait_icon.gd`（印）、`game/trait_tag.gd`（印と名前の札）、`game/trait_card.gd`（対戦中の軍略の窓）、`game/trait_text.gd`（文）、`game/trait_sentence.gd`（文の欄。効果の所だけ色を変える）、
`game/trait_mark.gd`（盤の、頭の上の札）、`game/trait_pip.gd`（足元の小さな印）、`game/trait_links.gd` と `game/battle_screen/screen_rules_view.gd`（盤の輪、誓いの線、動かす先の印）、
`game/battle_playback/playback_skills.gd`（効いたときの札）、`game/unit_effects.gd`（効果の札）、`game/forecast_text.gd`（予測の文）、`game/battle_log/log_fights.gd`（ログ）。

軍ごとに 3 つある軍略から、**部隊ごとに 1 つ選ぶ**（部隊編成）。その部隊で戦う間、いつも効く。入・切は無い
（「軍の特徴とするなら、ON/OFF ができたらおかしい」。人間の言葉。Issue #47 の 11/23）。
対戦の始めの「対戦ルール」には出さない（軍・部隊のものであって、対戦の決まりではない）。デッキ的な要素の 1 つ（Issue #47）。

- 選ばないことはできない。新しい部隊は、その軍の既定（並びの最初）が選ばれている（`Traits.default_of`）。軍略を書いていない取っておいた部隊と、その軍に無い鍵の軍略を選んでいた部隊も既定。
- 1 つの軍略は、**条件 1 つ・効果 1 つ・数 1 つ**。盤の上の印 1 つで「いま効く相手」が見えるものにする。
- 「隣」は上下左右の 1 マス（斜めは数えない）。「味方」は同じ陣営の駒（将も数える）。
- ダメージの増減は**駒の攻撃にだけ**掛かる（`Combat.hit`）。スキルのダメージと樽の爆発、糸喰いが弾けたダメージ（`docs/monsters.md`）には掛からない。糸蜘蛛の攻撃は駒の攻撃なので掛かる。
- 魔物・中立の駒は軍略を持たない。中立の駒にも、攻撃する側の軍略は効く（中立の駒を倒しても仇にはならない）。

## 軍略

画面の名前と文は `game/text/names.csv` の `troop_trait.*`。**文はふつうの語順（条件 → 効果）の 1 文**（「このターン味方が攻撃した敵にダメージ +2」）。鍵の形:

- `troop_trait.<名前>.text`: 1 文。効果の所に `{gain}` を書く（`{medic}` は衛生兵、`{paladin}` はパラディンの名前）。`Names.troop_trait_text` が組み立てる。
- `troop_trait.<名前>.effect`: 効果（数のある所。`{amount}` に調整値）。画面は、文の中のこの所だけ太字で色を変える（`TraitSentence`）。色付けのための印は文に書かない。

| 軍 | 軍略 | 文（画面。太字の所が効果） | 盤の上の印 |
| --- | --- | --- | --- |
| 連邦 | 集中砲火（`Id.FOCUS`。既定） | このターン味方が攻撃した敵に**ダメージ +2** | このターンに攻撃された敵の頭の上に札（+2）、足元に輪。フェーズが替わると消える |
| 連邦 | 隊列（`Id.RANKS`） | 同じ兵種の味方が隣にいる兵は**被ダメージ -4** | 効いている兵の足元に、小さな盾の印。動かす先を選んでいる間は、動けば効くマスに薄い盾 |
| 連邦 | 補給線（`Id.SUPPLY`） | 衛生兵の隣にいる兵はターンの始めに **HP +4** | 効いている兵（衛生兵の隣）の足元に、小さな十字の印。動かす先を選んでいる間は、動けば効くマスに薄い十字 |
| 騎士領 | 仇討ち（`Id.VENGEANCE`。既定） | 味方を倒した敵に**ダメージ +4** | 味方を倒した敵の頭の上に札（+4）、足元に輪。倒れるまで残る |
| 騎士領 | 誓い（`Id.OATH`） | 誓いの相手がこのターン攻撃した敵に**ダメージ +5** | 誓いを結んだ兵を選んでいる（見ている）間だけ、相手との間に細い線（結び目は小さな菱形）。誓いの相手が攻撃した敵の頭の上に札（+5）、足元に輪 |
| 騎士領 | 守護（`Id.GUARD`） | パラディンの隣にいる兵は**被ダメージ -3** | 守られている兵（パラディンの隣）の足元に、小さな盾の印。動かす先を選んでいる間は、動けば守られるマスに薄い盾 |

調整値（文と盤の札の数は、ここから差し込む。`Names.troop_trait_amount`）:

| 値 | いま | 定数 |
| --- | --- | --- |
| 集中砲火で足すダメージ | 2 | `FOCUS_BONUS` |
| 隊列で引くダメージ | 4 | `RANKS_GUARD` |
| 補給線で回復する HP | 4 | `SUPPLY_HEAL` |
| 仇討ちで足すダメージ | 4 | `VENGEANCE_BONUS` |
| 誓いで足すダメージ | 5 | `OATH_BONUS` |
| 守護で引くダメージ | 3 | `GUARD_SHIELD` |
| 1 部隊で結べる誓いの数 | 2 | `MAX_OATHS` |

数の決め方は CPU どうしの実測（`docs/cpu-ai.md` の「軍略」）。隊列は、CPU どうしでは乗る攻撃が少なく弱く見えるが、人が並びを保つと 1 発の半分以上を消すので、強めにしすぎない（4）。
補給線の回復は、増やしても補給線の部隊の勝ちが動かず、長引く局が増えるので小さいまま。「孤立」を条件にする軍略は置かない（スペルブレードは攻撃のほとんどで孤立しているので、条件にならず、いつも乗る）。守護は、パラディンのそばに寄せたときだけ効き、足元の盾の印で効く兵が見える。

- 集中砲火: 自分の攻撃は数えない（アドレナリン注射でもう一度動いて同じ敵を撃っても伸びない）。だれが先に当てても、2 発目から伸びる。
- 隊列: 森の軽減のあとに引く。0 より下にはならない（「最低 1 は通す」にはしない。森・胞子・バリアも 0 まで減らすので、隊列だけ 1 で止めると、そのあとの胞子で 0 になり、決まりが食い違う）。
- 魔物と（`docs/monsters.md`）: 糸茸の胞子（-4）は、足すもの・森・隊列のあとに引く（集中砲火 +2 の駒が糸茸の隣から隊列の兵を撃てば、+2 -4 -4。0 で止まる）。
  隊列で 0 になった攻撃には、胞子の注を出さない。離れた所から狙えない殻蟹には、軍略の印が付いていても、攻撃の相手にも予測にも出ない（隣から叩く味方には効く）。
- 補給線: 自分のフェーズの始め（泉と再生のあと）。最大 HP を超えない。回復役は、自分では回復しない（回復役が 2 体隣り合えば、互いに回復する）。
- 仇討ち: 倒した駒（止めを刺した駒。スキルや樽で倒しても。糸喰いが弾けて倒れた駒は、糸喰いを倒した駒が倒したことにする）に、倒された陣営の仇の印が付く（`Unit.slew_sides`）。印は、その陣営が仇討ちでなくても付く（覚えるだけ）。
- 誓い: 部隊編成で 2 人を結ぶ（1 部隊に 2 組まで、1 体は 1 組まで）。片方が倒れると、残った側の誓いは切れる（何も起きない）。
  誓いを選んでいない部隊の結んだ組は、残るが効かない（誓いに戻すと、また効く）。
- 守護: 攻撃された兵が立っているマスで数える。パラディンどうしが隣り合えば、互いに守る（ひとりのパラディンは守られない）。森の軽減のあとに引き、0 より下にはならない（隊列と同じ）。

**騎士領の 3 つの向き**: 仇討ちは兵を失ってからしか効かず、押されている側を支える。誓いは、騎士領の側から仕掛ける手になる
（2 人で 1 体を落とす）。守護は、パラディンを壁にして後衛と回復役を固める守り。連邦は、集中砲火が攻め、隊列が守り、補給線が持久。

## 起きたこと

- `TraitTriggeredEvent`: ダメージの増減が攻撃 1 回に効いた。`AttackDamagedEvent` の直前。軍略を持つ側の駒（集中砲火・仇討ち・誓いは攻撃した駒、隊列・守護は攻撃された駒）、相手、量。
- `SupplyHealedEvent`（`UnitHealedEvent` の子。`Cause.SUPPLY`）: 補給線で回復した。回復役（`medic_id`）、回復した駒、量。
- ダメージの内訳（`Hit.traits`、`UnitDamagedEvent.traits`）と予測（`Forecast.UnitOutcome.traits`）に、軍略で増えた・減った量が載る。バリアに防がれた攻撃には載せない。

## 対戦を作るとき

- 対戦モード（`Scenario.versus`、`Scenario.on_map`。`Scenario.deck_traits` が真）: 部隊が選んだ軍略（`Deck.trait_id`）を対戦に写す（`MatchSetup.trait_of`、`Traits.arm`）。
  その軍の軍略でなければ、軍の既定。誓いなら、部隊の誓いの組を駒に写す。
- ストーリーの話: 話のファイルが書いた陣営は、その軍略（`Scenario.traits`。書き方は `docs/story.md` の「話のファイル」）。
  人の側は、書いていなくて自分で部隊を選ぶ話なら、部隊の軍略（ストーリー用の部隊は、**教わった軍略から**選ぶ。`DeckRules.trait_for`。`docs/story.md` の「解放」）。
  部隊が決まっている話と敵の側は、書かなければ軍略なし。

## 部隊編成

`docs/deck-screen.md` の「組む画面」。選べる軍略のある部隊（対戦用の部隊と、軍略を 1 つでも教わったストーリー用の部隊）に、必殺技の欄の下に「軍略」の欄（決まった大きさ）: 札 3 枚（印と名前）と、
選んだ軍略の文（2 行まで。札に乗せている間は、その札のもの。札に別のツールチップは付けない）。
ストーリー用の部隊の、まだ教わっていない軍略の札は、押せない（薄い）。
札の名前の字は、いちばん長い名前（「集中砲火」）が札に収まる大きさ（`deck_base.gd` の `TRAIT_NAME_FONT`）。誓いを選んだ部隊だけ、部隊の行に「誓い」のボタンが出る。
保存は `trait` の鍵（`docs/deck-screen.md` の「取っておく形式」）。
一覧で選んだ部隊の「軍・駒の数・コスト」の行（コストのゲージの後ろに、印と名前の札。文の欄とゲージの位置は、どの部隊でも同じ）と、
対戦設定の「編成確認」の見出しの下（印と名前、文。1 行）にも、その軍略を出す
（`TraitText.of_deck`。CPU の軍略も、対戦の前にここで分かる）。

## 対戦の画面

- **盤の上**（`game/battle_screen/screen_rules_view.gd` の `_refresh_traits`）: 効く相手の**頭の上に札**（`game/trait_mark.gd`。増える数「+2」。暗い地に軍略の軍の色。いつもカメラを向き、
  駒・木・拠点の竿に隠れず、画面の上で同じ大きさ）と、足元に軍略の軍の色の外側の輪（`UnitView.set_trait_mark`）。
  足元の輪だけだと、拠点の竿・バリア・選択の輪に埋もれるので、札を主にする。札の左は照準の印（狙うと増える敵。集中砲火・仇討ち・誓い）。
  相手の軍略も同じに出す。
- **隣り合うことで効く軍略（隊列・補給線・守護）は、兵どうしを線で結ばない。** いま効いている兵の足元（円盤の右の縁）に、小さな印を出す
  （`game/trait_pip.gd`。隊列・守護は盾、補給線は十字。軍略の軍の色に暗い縁。動かない。盤の上の大きさなので、引けば小さくなる）。
  守護のパラディン自身は、別のパラディンと隣り合うときだけ印が付く（決まりのとおり）。
  「ここへ動けば効く」は、**動かす先を選んでいる間だけ**見せる: 選んだ兵の移動範囲のうち、立てば軍略が効くマスに、同じ印を薄く置く
  （`game/trait_links.gd` の `set_spots`。問い合わせは `Traits.guard_at` と `Traits.supplier_at`）。
  兵どうしを結ぶ線は使わない。線は兵の上に被さり、密集すると網になる（人間の感想。Issue #46 の 11/28）。
  予測のパネルと駒の情報の札に「守護 被ダメージ -3」が出るので、盤の上は控えめでよい。
- **誓いの線**（`game/trait_links.gd`）は、誓いを結んだ兵を選んでいる（見ている）間だけ出す。離れた相手が誰かは、線でないと分からないため。
  細く、暗い縁、動かない。駒の後ろに隠れる（駒の上に被せない）。真ん中に小さな菱形の結び目（隣どうしの線は円盤に隠れるので、マスの境に来る結び目が目印）。
- **効いた瞬間**: 軍略を持つ側の駒の上に、名前と増減の札（「集中砲火 +2」「隊列 -4」）。補給線は回復の数の上に「補給線 +4」。ログにも 1 行。
- **予測のパネル**: 相手の行の注に、軍略で増える・減るぶん（「集中砲火 +2」「隊列 -4」）。
- **上の帯**: 陣営ごとの欄の下の段に、軍略の印と名前（`game/trait_tag.gd`。名前は軍略の軍の色。幅は、いちばん長い名前で決まる）。
  乗せると、1 行目に名前、2 行目に文。対戦の途中に相手の軍略を見るのは、ここ。
  **クリックすると、軍略 1 つの窓**（`game/trait_card.gd`。印・名前・文。決まった大きさ）が、その札の真下に開く。
  縫い目の様子の札の窓（`docs/battle-view.md` の「縫い目の様子」）と同じ作りで、窓は 1 つずつ（片方を開くと、もう片方は閉じる）。
  出すのは、いま効いている軍略だけ（選ばなかった 2 つは出さない）。自分の側も相手の側も。もう一度クリックか、窓のクリックか、盤のクリックで閉じる。
- 兵の情報の札と「詳細」の窓には、その兵に乗っている効果の札として出す（「集中砲火　被ダメージ +2」。`docs/battle-view.md` の「兵に乗っている効果」）。「対戦ルール」には出さない。

## CPU

- 編成（`CpuDeck.choose_trait`。`docs/cpu-ai.md` の「軍略」）: 部隊の中身から選ぶ。ランダム編成（`game/random_squad.gd`）も同じ選び方（乱数は引かない）。
- 対戦中: 増減は複製の上で手を進めて読むので、そのまま見積もりに入る。立ち位置と、続けて当てる見込みと、仇になる損を足す（`docs/cpu-ai.md` の「軍略」）。

## 軍略を足すとき

いまの軍に、軍略を 1 つ足す（差し替えるときも、触る所は同じ）。ダメージの計算の順は `docs/combat.md`。

### 触るファイル

1. `rules/traits.gd`: `Id` に 1 つ（保存と話のファイルは、列挙の名前の小文字の鍵で持つ）、調整値の定数。
   軍の表 `rules/armies.gd` の、その軍の `traits`（並びが札の並び。先頭が既定）と `cpu_traits`（CPU が合うかを見る順）に足す。
   効き目は、形ごとに:
   - 段の順は `tests/rules/test_damage_order.gd` が固定している。新しい段に入れるなら、そこに場面を足す（予測 = 実際 は `tests/game/test_forecast_matches.gd`）。
   - **攻撃のダメージに足す**: `attack_boosts` に枝と、効く相手を決める関数（`focus_marked`・`vengeance_marked` と同じ形）。
   - **攻撃のダメージを引く**: `guard_at`（隊列・守護。CPU は動いた先で読む）に枝を足し、`shields` に id を足す。`rules/combat.gd` の `hit` は、受ける側の陣営の軍略に引いた量を書き、「助けられた側」は `shields` で決める。
   - **ターンの始めに効く**: `start_phase`（補給線のほかは、すぐ戻る）。呼ぶのは `rules/actions/end_phase_action.gd`（泉 → 再生 → 軍略 → 盤の上の効果 → 状態 → スキルの順）。
     新しい出来事が要る。回復なら `Mend.give` を通し（`docs/battle.md` の「回復を 1 つ足すとき」）、出来事は `SupplyHealedEvent` と同じく `UnitHealedEvent` の子にすると、戦績・予測・CPU の手の価値が、そのまま数える。
2. CPU: 危険の読みは、ダメージの解決（`Combat.hit_from`）が軍略の増減を入れるので、書かなくてよい（`attack_boosts` の覚えは `marks` で渡せる形にする）。
   得になる使い方は、`rules/cpu/cpu_position_value.gd` の `_trait_position_value`、
   `rules/cpu/cpu_outcome_value.gd` の `_trait_value`、`rules/cpu_deck.gd` の `_fits`（部隊の中身に合うか。書かなければ、いつも合う = `cpu_traits` のその位置より後ろは選ばれない）。
3. 文: `game/text/names.csv` の `troop_trait.<鍵>`（名前）・`.effect`（`{amount}`）・`.text`（`{gain}`）。文の形は上の「軍略」。
4. 数: `game/names.gd` の `troop_trait_amount` の表に 1 行。
5. 印: `game/trait_icon.gd` の `_draw` の `match` に 1 つ。
6. 盤の上: `game/battle_screen/screen_rules_view.gd` の `_refresh_traits`（頭の上の札、足元の小さな印、誓いの線）。足元の印の形は `game/trait_pip.gd` の `kind_of`、効くマスは `_trait_covers`。
7. 引く形なら、`Traits.shields` に足せば、予測（`game/forecast_text.gd`）・ログ（`game/battle_log/log_fights.gd`）・効いた瞬間の札（`game/battle_playback/playback_skills.gd`）が「-」で出す。
8. ターンの始めの形で出来事を足したら、`tools/cpu_match.gd` の数える所（補給線は `SupplyHealedEvent` を名指しで数えている）。
9. この文書の表と調整値、`docs/cpu-ai.md` の「軍略」。`tests/rules/test_traits.gd` の `test_each_army_has_three_traits_and_a_default` の一覧。

話のファイル（`[ally]`・`[enemy]` の `trait`）は `Traits.from_key` で読むので、足すものは無い。

### 足し忘れても検査が落ちない所

- **4 つ目の軍略**: 部隊編成の札は、いちばん軍略の多い軍の数だけ並び、欄の幅を等分する（`docs/deck-screen.md`）。名前が札に収まるかは枠の見張りが見る。
- 軍の表の `traits` に無い: どの軍のものでもなくなり、選べない（色は表の最初の軍の色になる）。`cpu_traits` だけに無いのは `tests/game/test_armies.gd` が拾う。
- **CPU の得になる使い方**（上の 2 の `_trait_position_value`・`_trait_value`）: テストが無い。立ち位置を取らず、続けて当てない。`measure-balance` でしか分からない。危険の読み（`test_cpu_danger.gd`）と選び方（`_fits`。`test_traits.gd`）はテストが見る。
- `troop_trait_amount` に無い: 文と盤の札が「+0」。
- `troop_trait.<鍵>` の名前が無い: 鍵の文字がそのまま出る（名前を見るテストは無い）。
- 印の枝が無い: 中が空の暗い丸。盤の上の枝が無い: 札も輪も印も出ない。
- 引く形で `Traits.shields` に足し忘れる: 予測・ログ・効いた瞬間の札が「+N」と出て、足元の印も出ない。

### 確かめ方

- `tools/check.sh <godot>`。テストだけなら `run_tests.gd -- --only=test_traits,test_cpu_danger,test_unit_effects,test_steady_frames,test_wrap_audit,test_text,test_doc_values,test_combat,test_damage_order,test_forecast`
  （`test_steady_frames` は、全部の軍略の文が枠に収まるか、名前の札が同じ大きさかを見る）。
- スクリーンショットの `trait_focus`・`trait_vengeance`（頭の上の札と輪）、`trait_start`（足元の十字と誓いの線）、`trait_guard`（足元の盾）、`trait_marks`（ほかの表示との重なり）、`trait_note`（上の帯の窓）。
- 釣り合い: `tools/cpu_matches.gd -- --traits=<鍵>` と `--traits=random`（`measure-balance`）。
