# スキル（共通の決まり）

コード: `rules/skill.gd`（スキル 1 つの定義の親）、`rules/skills.gd`（共通の決まり。スキルの並び）、`rules/skills/`（スキルごとの中身）、
`rules/actions/use_skill_action.gd`、`rules/events/skill_used_event.gd`、`rules/events/skill_ready_event.gd`、
`rules/events/skill_damaged_event.gd`、
`rules/unit.gd`（`skill_cooldown`、`skill_uses`、`move_locked`）、`rules/battle.gd`（`hold_action`）。
テスト: `tests/rules/test_skills.gd`（共通の決まり）、`tests/rules/skills/`（スキルごと）。

駒の種類ごとに 1 つ持つ、クールダウンのある行動。**ここにあるのは、どのスキルにも共通の決まりだけ。**
スキルごとの中身（対象、効果、数値、CPU の使い方）は `docs/skills/` に 1 つずつ置く。どのスキルが入っているかは、そのディレクトリを見る。

## 誰が持つか

- スキルは駒の種類で決まる（`Skills.of_kind(種類)`、`Skills.of(駒)`）。1 種類の駒は、スキルを 1 つだけ持つ。進化しても変わらない。
- 将と中立の駒は持たない（`null`）。魔物は、骸骨術師と骸骨鼓手だけが持つ（`docs/unit-roster.md` の「魔物」）。
- スキルの定義は `Skill` の子のクラスで、状態を持たない。説明に差し込む値（`summary_args`。名前と 1 行の説明の文は、画面の文の表の `skill.<id>`。`docs/text.md`）、
  クールダウン（`cooldown`）、対象のマス（`target_cells`）、効果が及ぶマス（`affected_cells`）、効果（`apply`）を持つ。
  要るスキルだけが、行動を終えるか（`ends_action`）、回数の上限（`max_uses`）、スキルだけの条件（`is_ready`）を書く。

## 行動の流れの中での位置

1 回の行動は「移動（1 回まで。動かなくてもよい）→ 攻撃・回復・**スキル**・待機のどれか」（`docs/turn-phase.md`）。

- **スキルを使うと、行動を終える**（攻撃・回復・待機のかわり。`UnitActedEvent`）。使ったあとは、移動の取り消しもできない。
- **動いたあとでも、動かずにでも使える。巡航で動いた駒は使えない**（攻撃・回復と同じ扱い）。
- 使えるのは、自分のフェーズの、行動済みでない駒（`Battle.can_act`）で、クールダウンが 0 のとき。
- スキルだけの条件（動いていないこと、など）が要るものは、そのスキルが `Skill.is_ready` で足す。

### 行動を終えないスキル

`Skill.ends_action()` が偽のスキル（いまはシャドウステップ）は、**使っても行動を終えない**。1 回の行動が
「移動（1 回まで）→ **スキル** → 攻撃・待機のどれか」になる。

- 使ったあとの駒は、**動いたあとと同じ「行動の途中」**になる（`Battle.hold_action`）。もう動けず、続けて攻撃（駒・樽・盾）か待機で行動を終える。
  ほかの駒は、その間は行動を始められない。行動の途中のままフェーズを終えると、待機したことになる。
- **移動の取り消しはできない**（`Unit.move_locked`。`UndoMoveAction` を断り、`options()` の `can_undo` が偽）。
  歩いてからスキルを使った駒も、歩く前には戻れない。スキルを使う前の状態（クールダウン、相手の位置）には戻せないため。
- `UseSkillAction` のイベントは `SkillUsedEvent` と効果のイベントだけで、`UnitActedEvent` は出ない。
- クールダウンは、ほかのスキルと同じに付く（同じ行動の中で 2 回は使えない）。
- 順番は「移動 → スキル」だけ。スキルのあとには動けない。

### 回数に上限のあるスキル

`Skill.max_uses()` が 1 以上のスキル（いまはアドレナリン注射）は、**1 体の駒が、対戦中にその回数までしか使えない**。

- 使った回数は駒が持つ（`Unit.skill_uses`。どのスキルでも数える）。残りは `Skills.uses_left(駒)`（上限の無いスキルでは -1）。
- 使い切った駒は、クールダウンが 0 でも使えない（`skill_cells` が空）。`SkillReadyEvent` も出ない。
- クールダウンも、ほかのスキルと同じに付く。

## クールダウン

- 駒が「残り」（`Unit.skill_cooldown`）を持つ。0 なら使える。対戦の始めは 0（最初のターンから使える）。
- 使うと、そのスキルのクールダウン（`Skill.cooldown()`）が付く。
- **持ち主のフェーズの始めに 1 減る**（盤の上の効果の期間と同じ数え方。`docs/field-effects.md`）。
  相手のフェーズと中立のフェーズでは減らない。使ったフェーズの中では減らない。0 より下がらない。
- つまり、クールダウン N のスキルは、**使ったターンの N ターン後にまた使える**。
  ターン 1 に使ったクールダウン 4 のスキルは、ターン 2・3・4 の始めに 3・2・1 と減り、ターン 5 の始めに 0 になって、ターン 5 に使える。
- フェーズの始めに起きることの順は、`PhaseStartedEvent`、変身、回復の泉、再生の特性、軍略、盤の上の効果（聖域の回復、残りが減る）、
  駒の状態の残りが減る（`Statuses.start_phase`）、クールダウン（`Skills.start_phase`）、必殺技のゲージ、増援、手札を引く（`EndPhaseAction`。`docs/turn-phase.md`）。
  クールダウンが 0 になった駒に `SkillReadyEvent` が出る（駒の番号の順）。
- 必殺技（魔力解放）で、軍の全員のクールダウンが 0 になることもある（`docs/tactical-ult.md`）。
- 倒れた駒は盤にいないので、何も起きない。

## 対象

- 行動は `UseSkillAction.new(駒の番号, 対象のマス)` の 1 種類。どのスキルかは駒の種類で決まる。
- **対象は、いつもマスで指す。** マスを選ぶスキルはそのマス、駒を選ぶスキルはその駒のいるマス、自分に使うスキルは自分のマス。
  画面と CPU は、どのスキルも同じ形（対象のマスの並びから 1 つ選ぶ）で扱える。
- いまの位置から選べるマスは `Skills.target_cells(対戦, 駒)`（上の行から、左の列から）。使えない駒では空。
  スキルの射程と測り方（マンハッタン距離か、周り 8 マスか）は、スキルごとに決める。
- 対象を選んだときに効果が及ぶマスは `Skill.affected_cells(対戦, 駒, 対象)`（範囲のスキルの広がり。画面が塗る）。

## イベント

`UseSkillAction` が返すイベントは順に、

1. `SkillUsedEvent`（使った駒、スキル（`Skill.Id`）、対象のマス、付いたクールダウン）
2. スキルの効果のイベント（盾が置かれた、など。スキルごとの文書）
3. `UnitActedEvent`（行動を終えないスキルでは出ない）

このあとに、ほかの行動と同じく、行動のあとに決まること（決着、占拠の途切れ。`Battle.settle`）と、
必殺技のゲージがいっぱいになった知らせ（`UltReadyEvent`）が続くことがある。

| イベント | 中身 |
| --- | --- |
| `SkillUsedEvent` | 駒がスキルを使った。効果のイベントは、このあとに続く |
| `SkillReadyEvent` | 駒のクールダウンが 0 になった（駒、スキル）。持ち主のフェーズの始め |
| `SkillDamagedEvent` | 駒がスキルでダメージを受けた（`UnitDamagedEvent` の子。`cause` は `SKILL`。使った駒、スキル） |

## ダメージのあるスキル

駒にダメージを与えるスキルは、効果（`Skill.apply`）の中で共通の入口 `Skills.deal_damage(対戦, 使った駒, [[駒, 量], ...])` を呼ぶ。
どの駒にいくつ与えるか（範囲、敵だけか、量）はスキルが決め、与え方はここで決める。

- ダメージは、駒の攻撃や樽の爆発と同じ解決（`Hit`。`docs/combat.md` の「ダメージの解決」）を通る。
  バリアのある駒には 0 で、バリアが消える（`StatusRemovedEvent`。全員のダメージのあと、撃破の前）。
- 並べた駒の全員に**同時に**当たる。駒ごとの `SkillDamagedEvent` が、並べた順に、間にほかのイベントをはさまずに続く。
  量は、残りの HP より多くてもそのまま（攻撃と同じ）。
- HP が 0 になった駒は、全員のダメージのあとに、同じ並びで取り除く（`UnitDefeatedEvent`）。将が倒れたときの決着は、ほかの行動と同じ。
- 必殺技のゲージは、駒の攻撃と同じに、実際に減った HP のぶんたまる（`Ults.charge_hit`。`docs/tactical-ult.md`）。
- 使った駒に経験値が入る。相手ごとに駒の攻撃と同じ表（`Growth.damage_experience`: 当たって生き残れば 10（`Growth.HIT_EXPERIENCE`）、
  倒せば 50（`Growth.DEFEAT_EXPERIENCE`）、中立の駒は 30（`Growth.NEUTRAL_DEFEAT_EXPERIENCE`）、中ボスは 60（`Growth.MID_BOSS_DEFEAT_EXPERIENCE`））で数え、
  **いちばん多く入る 1 体ぶんだけ**（何体に当てても 1 回）。誰にも当たらなければ入らない。
- 予測（`Skills.preview`）、画面の見込みと再生、CPU は、`SkillDamagedEvent` を `UnitDamagedEvent` として読むので、
  ダメージのあるスキルを足しても、そのまま乗る。

## 選べること

`Battle.options()` の `skill_cells` に、いまの位置からスキルの対象に選べるマスが載る（`docs/battle.md`）。
`Battle.can_apply(UseSkillAction)` が受け付けるマスと一致する。`actions()` には、マスごとに 1 つ、回復のあと・待機の前に並ぶ。

## 予測（計算と適用の分離）

- `Skills.preview(対戦, 駒の番号, 対象)` は、使ったら起きることをイベントの列で返す。**状態は変えない**（乱数も進めない）。
  中身は戦闘予測（`Forecast.of`。`docs/battle-forecast.md`）で、実際に使うのと同じ処理を複製の上で走らせるので、結果は必ず実際と一致する。
  使えなければ空。駒ごとにまとめた形（ダメージ、状態、移る先）が要るなら `Forecast` を直に使う。
- ダメージや回復のあるスキルは、返ってきた `UnitDamagedEvent` / `UnitHealedEvent` を読めば、相手ごとの量とあとの HP が分かる。
- 画面の見込み（`docs/battle-view.md`）と CPU（下）が、これと同じ読み方を使う。

## CPU

- CPU は、スキルの手も、ほかの手と同じに複製の上で使ってみて、起きたイベントから価値を読む（`docs/cpu-ai.md`）。
  ダメージ・回復・経験値のイベントで価値が決まるスキルは、それだけで使えるようになる。
- 盤に何かを置く、駒に状態を付ける（`docs/unit-statuses.md`）など、イベントだけでは価値が決まらないスキルは、
  `rules/cpu/<スキル>_cpu.gd`（`CpuSkillEstimate` の子。1 スキル 1 ファイル）の `value` に見積もりを書く。見積もり方は、スキルごとの文書に書く。
- スキルを使うために立つマスも探す（「どこに立って、どこを対象に使うか」の組を、動く手・攻撃する手と比べる）。
  試す対象は、同じファイルの `targets`（選ぶ価値のありそうなマス）で絞る。
  スキルを足すときは、このファイルを作り、`CpuSkillEstimate.ESTIMATES` に 1 行足す（無ければ、選べる対象をすべて試すので、対象の多いスキルでは遅くなる。
  `tests/rules/test_enum_tables.gd` が載せ忘れを見つける）。

## 自分に使うスキル

- 対象のマス（`target_cells`）に、自分のマスだけを返す。行動は、ほかのスキルと同じ `UseSkillAction.new(駒の番号, 自分のマス)`。
- 駒に状態を付けるスキルは、効果（`Skill.apply`）で `Statuses.add` を呼び、返ってきた `StatusAppliedEvent` を返す（`docs/unit-statuses.md`）。
- 「このターンに動いていないこと」のような、スキルだけの条件は `Skill.is_ready` に書く（精密照準）。

## スキルを足すとき

1. `Skill.Id` に 1 つ足す。
2. `rules/skills/` に `Skill` の子のクラスを書く（調整値は、そのファイルの先頭に置く）。
   名前と 1 行の説明は、画面の文の表（`game/text/names.csv`）に `skill.<id>` と `skill.<id>.summary` の 2 行を足す（調整値は `summary_args` で `{名前}` に差し込む）。
3. `Skills.ALL` に 1 つ並べる。
4. 行動を終えないなら `ends_action` を、回数に上限があるなら `max_uses` を書く（面倒は `Skills` が見る）。
5. 効果に新しいイベントが要れば、`docs/battle.md` の「出来事を 1 つ足すとき」をたどる（再生・ログ・読む所）。
   駒へのダメージは `Skills.deal_damage` を呼べば足り、イベントを足さなくてよい。
6. CPU の見積もりを `rules/cpu/<スキル>_cpu.gd` に書き、`CpuSkillEstimate.ESTIMATES` に 1 行足す（`targets` は必ず。
   イベントだけで価値が決まらなければ `value` も）。
   ダメージを届けるか、使ったあとに移った先から攻撃できるなら、`threat_damage` / `threat_origins` を書く
   （脅威範囲と CPU の危険の見積もりが読む。`docs/threat-range.md`）。
7. 使った駒の足元の輪と効果の色を、`game/battle_effects.gd` の `SKILL_COLORS` に 1 つ（無いと `tests/game/test_battle_effects.gd` が落ちる）。
8. `docs/skills/` に文書、`tests/rules/skills/` にテストを置く。

画面の操作（駒のそばのメニューのスキルの項目、対象を選ぶ、見込み）と、選べること、複製、クールダウンは、足したスキルにそのまま効く。
