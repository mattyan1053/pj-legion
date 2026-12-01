# コードの地図

コード全体がどうつながっているかと、何かを足すときにどの文書を読むか。新しい作業のセッションは、ここから入る。
細かい決まりは、それぞれの機能の文書にある（この文書は道筋だけを書く。行の番号は書かない）。

## 置き場所

| 場所 | 持つもの | 持たないもの |
| --- | --- | --- |
| `rules/` | ルール。ノードに依存しないクラス。行動を受けて、起きたこと（出来事）の列を返す。調整値は、そのクラスの先頭の定数 | 文（列挙と、差し込む値だけ）、`game/` への参照、ノード |
| `game/` | 画面。ルールに聞いて塗り、行動をルールに渡し、返った出来事を再生する。話・マップを読む所、セーブ、音 | ルールの計算（動けるマス・ダメージは `rules/` に聞く）、直書きの文 |
| `game/story/`・`game/maps/`・`game/text/` | データ。物語と話のファイル、手で作ったマップ、画面の文の表 | コード |
| `tests/` | `rules/` の下は ルール、`game/` の下は 画面のノードに依存しない所、`docs/` の下は 文書の数とコードの突き合わせ、`tools/` の下は 道具、`support/` の下は テストの道具（控えた CPU どうしの 1 局 `cpu_game.gd`、文書の表を読む `doc_tables.gd` など） | 画面の見た目（自動の対戦とスクリーンショットが見る） |
| `tools/` | 検査（`check.sh`）、通しの点検の長い道（`sweep.sh`）、CPU どうしの実測（`cpu_matches.gd`。別の版と比べる `cpu_match.gd` と `rivals/`）、台本・声・折り返しの点検、話ごとの読む時間のめやす（`reading_time.gd`。`docs/reading-time.md`）、道具の引数の打ち間違いを止める `tool_args.gd`、スクリーンショット（`screenshots.sh`、場面は `shots/`、置き場所へ上げる `publish_screenshots.sh`。`docs/screenshots.md`）、兵のアイコン、編曲の曲を作る `classical_bgm/` とループのつなぎ目を測る `loop_seam.py`（`docs/sound.md`） | 遊ぶときに使うもの |

`game/app.gd` が場面を切り替える（場面の表は `game/scene_flow.gd`。`docs/scene-flow.md`）。画面をまたぐものは `game/app_context.gd` の 1 つ。autoload は無い。

大きな画面・ルール・道具は、同じ名前のディレクトリに役割ごとのファイルを置き、`*_base.gd` から継いで積む（継ぐ順はもとのファイルの頭。`docs/README.md` の「コードの分け方」）。
いま分けてあるもの: `game/` の `battle_screen/`・`battle_hud/`・`battle_playback/`・`battle_log/`・`board_view/`・`deck_screen/`・`match_setup_panel/`・`result_screen/`・`sortie_screen/`・`talk_screen/`・`episode/`・`story_parts/`・`stage_look/`・`autoplay/`、`rules/cpu/`、`tools/shots/`。
役割ごとのクラスを並べるだけのディレクトリ（継いで積まない）: `rules/actions/`・`rules/events/`・`rules/skills/`・`rules/ults/`、`game/cut_events/`（盤のカットシーンの台本の出来事）、`game/looks/`（兵の見た目の組。`docs/look-set-intake.md`）。

## 画面の部品

- 重なる窓（確かめ・クレジット・兵の詳細・名前を聞く窓など）は `game/window_base.gd` を継ぐ（`docs/ui-theme.md` の「窓」）。開いている重なる画面の積み上げは `game/overlay_stack.gd`。
- カードを並べて選ぶ一覧（物語・話・マップ・セーブデータの選択）は `game/card_picker.gd`（`docs/ui-theme.md` の「一覧の画面」）。
- 兵の詳細の窓は `game/unit_detail.gd`（中身は `game/unit_sheet.gd`）。クレジットの窓は `game/credits_panel.gd`（表は `game/credits.csv`。`docs/credits.md`）。
- 手札の札の顔は `game/card_face.gd`（絵は `game/card_art.gd`、枠と色は `game/card_looks.gd`、盤の兵に掛かる形は `game/card_effects.gd`。`docs/hand-cards.md` の「画面」）。
  札を使ったときの帯の上の動きは `game/battle_hud/hud_card_moves.gd`、札の出来事の再生は `game/battle_playback/playback_cards.gd`。
- 必殺の見せ場は、帯 `game/finisher_cut_in.gd`、技ごとの動き `game/finisher_moves.gd`、再生 `game/battle_playback/playback_finisher.gd`（`docs/battle-view.md` の「必殺の見せ場」）。
- 演出の部品（両端へ消える帯、帯を横切る光、上下の黒い帯、札の裏返し）は `game/effect_parts.gd`。知らせの帯・対戦設定の帯・必殺の見せ場・カットシーン・解放の窓・手札の必殺の札が使う。帯や光を足すときは、まずここの部品で描く。
- 画面の中央の知らせの帯は `game/banner_band.gd`。長押しで別のことをするボタン（会話の「スキップ」）は `game/hold_button.gd`。
- 話のクリアで増えたものを見せる窓は `game/unlock_window.gd`（`docs/story.md` の「解放」）。
- 盤と読み物の背景の見た目は `game/stage_look.gd`（定義は `game/stage_look/` に、マップ `map_looks.gd` と背景 `scape_looks.gd`）。

## 対戦の 1 手

1. **入力** `game/battle_screen/screen_input.gd`: クリックやメニューを行動（`rules/actions/` の `BattleAction` の子）にして `_do` に渡す。
   行動は兵を番号で指すので、写しにもそのまま当てられる。
2. **ルール** `screen_sides.gd` の `_do_all` が `battle.apply(action)` を呼ぶ。遊ぶときの道で対戦の状態を変えるのはここだけ。
   `Battle.apply`（`rules/battle.gd`）: `can_apply` → `action.execute` → 勝ち負けの判定 → `ActionResult`（受け付けたか、出来事の列）。
3. **出来事** `rules/events/`: 起きた時点の値を持つ。ダメージは原因が何でも `rules/hit.gd` を通り、段の順は `rules/combat.gd` の `hit_from`（`docs/combat.md`）。
   回復は原因が何でも `rules/mend.gd` を通る（`docs/battle.md` の「回復を 1 つ足すとき」）。駒の HP を書き換えるのは、この 2 つと駒を作る所・最大 HP に合わせる所だけ（`tests/rules/test_mend.gd` が見張る）。
4. **読む側**（`_do_all` が順に渡す）:
   - 戦績 `rules/battle_stats.gd`（`docs/battle-stats.md`）
   - 再生 `game/battle_playback.gd` の `play_all` → `battle_playback/playback_base.gd` の `event_players()`（種類 → 再生の関数）。再生と同時にログ `game/battle_log.gd` の `readers()` へ（`docs/battle-log.md`）。
     再生は対戦を読まない。行動をルールに渡す前に写した盤（再生の盤 `game/replay_board.gd`）に、再生しながら出来事を食わせて読む（`docs/battle-view.md` の「再生の盤」）。
     音は再生の関数から鳴らす（`docs/sound.md`）。中立の番は `game/neutral_playback.gd` がまとめる。
     対戦モードのリプレイは、記録（`game/battle_record.gd`。始めの写しと受け付けられた行動）を見えない対戦へ当て直して、同じ道で見せる（`game/battle_screen/screen_replay.gd`。`docs/battle-view.md` の「リプレイ」）。
     盤のカットシーンは、対戦なしで同じ再生を回す（台本 `game/cut_script.gd` → 台本の出来事 `game/cut_events/` → 舞台 `game/cut_stage.gd`。`docs/battle-view.md` の「盤のカットシーン」）。
   - 話の途中の台詞 `game/battle_cues.gd`（ストーリーだけ）
   - 終わると、ルールに聞き直して画面を作り直し（`_refresh`）、CPU の番なら次の手へ。
5. **写しの上で同じ道を走るもの**: 予測 `rules/forecast.gd`（`Battle.clone()` に同じ行動を当てて、出た出来事を読む。`docs/battle-forecast.md`）と、
   CPU `rules/cpu_player.gd`（候補ごとに写しへ当てて、出来事に値を付ける。`docs/cpu-ai.md`）。写しは `rules/state_copy.gd` が変数を名前で拾う。
   別の計算を持つのは脅威範囲（`rules/threat.gd`。届くマス）だけ。CPU の危険の読み（`rules/cpu/cpu_threats.gd`）は、脅威範囲の攻撃の候補を
   ダメージの解決（`Combat.hit_from`）に聞く。
6. **自動の対戦** `game/autoplay.gd`: 人と同じ入口を通して全部の場面を回す。1 度も再生されなかった出来事があると落ちる。

出来事を種類ごとに読む所は、どれも足し忘れをテストが拾う（再生・ログ・戦績・予測・CPU の手の価値・実測の道具・中立の再生・再生の盤。`docs/battle.md` の「出来事を 1 つ足すとき」）。

## 話の 1 話

1. **話のファイル** `game/story/<物語>/<話>.txt`。物語のフォルダは置くだけで並び、話は `story.txt` の `[episodes]` で並ぶ（`game/campaign.gd`、`game/episode.gd`。書き方は `docs/story.md`）。
   会話の 1 行は `game/episode/talk_line.gd`、対戦の途中の台詞は `game/episode/talk_cue.gd`（欄を名前で読む。`docs/story.md` の「会話の 1 行（コードの形）」）。
   増援の節 `[join 名前]` は `game/episode/episode_joins.gd`（ルールは `rules/reinforcement.gd`。いつ加わるかは、途中の台詞と同じきっかけの表 `rules/moment.gd`。`docs/reinforcements.md`）。
2. **流れを組む** 話は場面の列（`Episode.scenes`、`game/episode/story_scene.gd`。`[before]`・`[after]` の話は 出撃準備 → 会話（前）→ 対戦 → 会話（後）、場面の節 `[talk 名前]`・`[sortie]`・`[battle]` の話は書いた順。`game/episode/episode_scenes.gd`）で持つ。
   話の一覧で選ぶと、`Story.run_now` → `run_of` がその列を順に流れ（`game/run.gd`）へ並べ、`app.gd` が順に場面を出す（`docs/story.md` の「場面の列」）。
   読みかけの話なら、しおりの場面から始める（`Story.resume_reading`、`Run.start_at`。`docs/save-slots.md` の「保存する所（オートセーブ）」）。
   流れは、その話で読んだ文の控え（`game/story_transcript.gd`）を 1 つ作って会話と対戦に渡す。会話のログ（`game/talk_log.gd`）は、これを場面をまたいで読む。
3. **出撃準備** `game/sortie_screen.gd`: 部隊を選ぶ（部隊編成への寄り道あり。寄り道に渡すのは `game/deck_detour.gd`）。流れが渡すのは `game/sortie_scene.gd`。戦いの定義は `game/story_battle.gd`（`docs/scenario.md`）。
4. **会話** `game/talk_screen.gd`（前と後で同じ画面）。流れが渡すのは `game/talk_scene.gd`（`TalkScene`。名前の付いた欄と、場面の型 `shape`。
   型は話のファイルの節で決まる `StoryScene.talk_shape()`。型を読む所は `tests/game/test_talk_shapes.gd` が見張る）。
   画面の部品は `game/talk_screen/` に、継ぐ順で並ぶ（順は `talk_base.gd` の頭）: 話し手の姿 `talk_figures.gd`、終わり方と行き先 `talk_choice.gd`、
   選択肢 `talk_ask.gd`、主人公の名前を聞く行 `talk_naming.gd`、盤のカットシーン `talk_board.gd`。選んだ答えと名前は記録（`game/story_parts/story_record.gd`）に覚える。
   足し方は、下の「何かを足すとき」の「話の場面の型」「会話の行の種類」「盤のカットシーンの台本の行」。
5. **対戦** 上の「対戦の 1 手」と同じ。勝つと `StoryBattle.record_win` → `Story.clear` が記録する（対戦の無い話は、最後の会話を読み終えたとき）。
6. **記録** `game/story_parts/story_record.gd`（`Story` が継ぐ）の記録は、流れの場面を抜けたときと、会話の場面を始めたとき（読み物の続き）にスロットへ書く（`docs/save-slots.md`）。あとの会話から次の話へ進める。

## 何かを足すとき

足す手順は、機能の文書の「足すとき」の節にある。どの手順も、**触るファイル**・**足し忘れても検査が落ちない所**・**確かめ方**の順に書いてある。

| 足すもの | 手順 |
| --- | --- |
| 軍 | `docs/unit-roster.md` の「軍を足すとき」 |
| 兵（いまの軍に） | `docs/unit-roster.md` の「兵を足すとき」 |
| 魔物 | `docs/monsters.md` の「魔物を足すとき」（2x2・3x3 を占める大きい駒は `docs/big-monsters.md`） |
| 軍略 | `docs/troop-traits.md` の「軍略を足すとき」 |
| 状態・ダメージの段 | `docs/unit-statuses.md` の「状態を足すとき」（段の順は `docs/combat.md`） |
| 持ち物 | `docs/player-loadout.md` の「持ち物を足すとき」 |
| スキル | `docs/active-skills.md` の「スキルを足すとき」 |
| 必殺技 | `docs/tactical-ult.md` の「必殺技を足すとき」 |
| 出来事 | `docs/battle.md` の「出来事を 1 つ足すとき」（読む所 8 つの足し忘れは見張りが拾う） |
| 回復の原因 | `docs/battle.md` の「回復を 1 つ足すとき」（戦績で数えるかは `tests/rules/test_battle_stats.gd` の `HEAL_COUNTED`） |
| 手札の札 | `docs/hand-cards.md` の「札を足すとき」 |
| 話・物語 | `docs/story.md` の「話を 1 つ足す」「物語を 1 つ足す」 |
| 変身（話の敵が手負いで姿を変える） | `docs/shifters.md`（変わる先は魔物。`docs/monsters.md` の「魔物を足すとき」） |
| 機械の兵（倒れると残骸、巻き手が直す） | `docs/machines.md`（種類は魔物。`docs/monsters.md` の「魔物を足すとき」） |
| 増援（話の途中から加わる兵の組） | 話のファイルの `[join 名前]`（`docs/story.md` の「増援」。ルールは `docs/reinforcements.md`） |
| きっかけ（増援と途中の台詞の「いつ」） | `rules/moment.gd` の `Kind` と `WORDS`、`is_met` に 1 つずつ（`docs/reinforcements.md` の表。どちらも同じ表を読む） |
| 話の場面の型（カットシーンのようなもの） | `docs/story.md` の「場面の型を 1 つ足すとき」 |
| 盤のカットシーンの台本の行 | `docs/story.md` の「台本の行を 1 つ足すとき」 |
| 会話の行の種類（台詞・地の文のようなもの） | `docs/story.md` の「会話の行の種類を 1 つ足すとき」 |
| 話の分かれ（次の話が替わる） | まだ入っていない。前提の 5 か所は `docs/story.md` の「話の一本道」 |
| マップ | `docs/hand-map.md` の「マップを足すとき」 |
| 画面の文 | `docs/text.md` の「文を足すとき」（言葉は `docs/wording.md`、枠は `docs/ui-theme.md` の「枠の大きさ」） |
| 対戦モードの場面・画面 | `docs/scene-flow.md` の「場面の足し方」、`docs/battle-source.md` の「モードを足すとき」 |
| 窓（重なる画面）・一覧の画面 | `docs/ui-theme.md` の「窓（重なる画面）」「一覧の画面」 |
| 選べる決まり（対戦設定） | `docs/match-setup.md` の「選べる決まり」 |
| 自動の対戦の場面 | `docs/battle-view.md` の「検査」（`game/autoplay.gd` の `SCENES` と `GROUPS`） |
| 兵の見た目の組 | `docs/look-set-intake.md` |
| 素材（絵・音・フォント） | `add-asset` のスキル |

**どれを足しても、最後は `tools/check.sh <godot>`。** ルールや数値に触ったら、釣り合いを `measure-balance` で測る
（CPU の読みは検査が守っていない所が多く、実測でしか分からない）。

## いまの前提

- 軍は 2 つ（`UnitKind.Army` の MILITARY と FANTASY）。それぞれ役割ごとに 1 種で 4 種、軍略 3 つ、必殺技 1 つ。
- 軍で決まるものは、軍の表（ルールは `rules/armies.gd`、見た目は `game/army_look.gd`）から読む。軍を足す手順は `docs/unit-roster.md` の「軍を足すとき」。
  まだ 2 軍のままの所も、そこに書いてある。
- 同じ軍に 5 種目の兵を足すのは、この前提の外（`docs/unit-roster.md` の「兵を足すとき」）。
- 話は物語の中で一本道（次の話が 1 つに決まっている）。前提の 5 か所と、分かれる話を入れるときに要ることは `docs/story.md` の「話の一本道」。
