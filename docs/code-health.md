# コードの健康診断

コード全体を通しで読んで、継ぎ足しで歪んだ所が無いか、これから入る大きいものを足せる形かを見た記録。6 回目。
基準は 2026-12-02 の main（`3bfedf9`。#843 まで）。途中で入った #844（手札をストーリーに 2）・#845（文書の棚卸し）・#847（PR ごとの検査を縮める。下の 3 の半分）は、最後に見直した。読んで測った。
前の診断は 12/1 の昼（`4726eb7`。#760 まで。文書は #766）。そのあと main に 80 本ほど入った（キーボードだけの操作、リプレイの手札、BGM の総入れ替え・効果音、家の中の背景、手札をストーリーに、漢字一文字の言い換えと検査、読み物の直し、結晶の岩山の抜け道、番外 8・9 話、画面の直し）。
次の診断では、この文書を書き直す（書き足さない。前の版は `git log` に残る）。手順は `code-health` のスキル。

## 全体の診断

1. **いちばん危ないのは、いまも長い検査。** CI の `full-check` は 12/1 に 1 回、いちばん長いまとまりが打ち切り（480 秒）に当たって落ちた。直近でも 408 秒（85%）。2 つのジョブに分ける差分（下の「人間に貼ってもらう差分」）は、いまの main にもそのまま当たる。人間が貼るまで、話・マップ・撮る場面を足すたびに落ちやすくなる。
2. **PR ごとの検査は、#847 で 1 分の内側に戻った**（CI の `check` の段で 78 → 50〜58 秒）。余りは少なく、全部の話を歩くテストが伸びる元。作業ツリーを 2 つ並べると、いちばん長いまとまりが打ち切り（120 秒）の 84% に来る。新しい作業ツリーの最初の検査は、取り込みが打ち切りに当たって、何も言わずに落ちる。
3. **exe が 163 MB に増えた（前 140 MB）。** 取り込んだ資源の 117 MB のうち音が 90 MB。既定の組でどこからも鳴らない ogg が 50 個・62 MB あり、そのうち 23 個（28 MB）と使っていない 3D の形 4 つ（1.3 MB）を消すブランチを作った（人間の返事待ち）。
4. **オプションの「BGM の組」「編曲の版」が、決着の曲のほかは効いていない。**（**済み**。12/5 に組と版をやめ、候補だけの 14 曲と旧夏を消した。`docs/sound.md`） 組が差し替える曲の名前を、いまの話と軍がどれも使わない。画面の注（「編曲はボス戦と最後の戦いだけ」）とも合わない。畳むか作り直すかは人間が決める。
5. **増えた 80 本の作りは、おおむね健康。** キーボードの操作は 1 つの部品（`game/key_nav.gd`）を 12 か所が使い、画面ごとの写しは盤のマスの枠の 2 つだけ。曲を選ぶ道も 1 本（`SceneFlow.music_for`）。撮る道具は全部の場面（325）が作れる。

## 見つけたもの

手間は 小（1 本で半日以内）/ 中（1 本）/ 大（2〜3 本に分ける）。急ぎは いますぐ / 次の大きい機能の前 / そのうち。

| # | 何が | どこに | 放っておくと | 手間 | 急ぎ |
| --- | --- | --- | --- | --- | --- |
| 1 | 長い検査のまとまりが、打ち切りの際（前の 1。1 回落ちた） | CI の `full-check`（12/1 16:26〜21:43 の成功 10 回と失敗 1 回）: いちばん長いまとまりは、どれも `tests_long_story_others` で 255〜445 秒。失敗の 1 回（18:25、`2c0f2fb`）は、そのまとまりが 480 秒で打ち切られた（`tools/check.sh` の `RUN_TIMEOUT`）。12/2 の `a41e11b` は 408 秒。手元（4 コア）は全体 351 秒・いちばん長い 348 秒（前 312 / 308） | 遅い機械に当たるたびに落ちる。話・マップ・撮る場面のどれを足しても伸びる | 小（人間が差分を貼る） | いますぐ（下の「人間に貼ってもらう差分」） |
| 2 | main の長い検査の 8 割が取り消される（前の 2） | 12/1 16:26〜21:43 の 60 回のうち、取り消し 49・失敗 1・成功 10（`full-check.yml` の `concurrency` の `cancel-in-progress: true`） | 続けてマージすると、どのコミットで壊れたかが分からない | 小（人間が差分を貼る） | いますぐ（1 と同じ差分） |
| 3 | PR ごとの検査の余りが少ない | #847 の前は CI の `check` の段 47〜86 秒（中ほど 78 秒、12/1 の 20 回）、ジョブ 63〜110 秒（中ほど 95 秒）。#847 のあと 50〜58 秒（3 回）、ジョブ 63〜79 秒。手元 61 → 55 秒。重いのは、全部の話を歩くテスト（`test_episode_data.gd` 10.7 秒、`test_story.gd` 8.1、`test_sound.gd` 7.4）、`test_steady_frames.gd` 10.4、`test_log_opens_at_latest.gd` 10.6（どれも手元のファイルの合計） | 話を足すと、話を歩くテストが伸びて、また 1 分を越える | 小 | そのうち（越えたら、下の「直す順」の 3） |
| 4 | 作業ツリーを並べたときの検査の打ち切り | `check.sh` の `RUN_TIMEOUT` は PR ごとの検査で 120 秒で、取り込みにも同じ秒数を使う。作業ツリー 2 つで同時に回すと、いちばん長いまとまりが 101 秒（`tests_b`）。新しい作業ツリーの最初の検査は、取り込みが 120 秒を越えて打ち切られ、`check:` の行を 1 つも出さずに落ちる（取り込みのログを出すだけ。12/2 に手元で起きた） | 作業のセッションが「検査が通らない」理由を取り違える。3 つ並べれば打ち切りに当たる | 小 | 次の大きい機能の前 |
| 5 | BGM の組・編曲の版が、ほとんど効かない（**済み**。12/5 にやめた） | `game/sound_catalog.gd` の `MUSIC_SETS`・`ARRANGEMENT_SETS` が差し替える名前（`talk_calm`・`talk`・`battle`・`battle_march`・`battle_climax`・`battle_boss` など）を、いまの話と軍がどれも鳴らさない（効くのは `victory`・`defeat` だけ）。画面の注 `game/text/menus.csv` の `settings.music_set.note` と食い違う | オプションを替えても何も変わらず、壊れていると見える | 小（畳むなら）〜中 | いますぐ（人間が決める） |
| 6 | 鳴らない既定の曲を、検査が見張り続ける | 盤の見た目の曲 `LOOK_MUSIC`（8 曲）、`CLIMAX_MUSIC`、`AFTER_RESULT_MUSIC`・`AFTER_TALK_MUSIC`（`talk_calm`）は、表に無い軍・曲を書かない話の既定で、いまはどれも鳴らない。`tests/game/test_sound.gd` の `test_each_look_has_its_battle_music` などが見張る | 鳴らない曲が exe に残り続ける（11.8 MB ほど）。消すには既定を物語の主題に替えるコードの変更が要る | 小 | そのうち（5 と一緒に） |
| 7 | exe が大きくなった（前の 15） | CI の成果物 `pj-legion-windows`（zip）163.2 MB（前 139.5 MB）。取り込んだ資源 117 MB の内わけ: 音 90.3 MB（`.oggvorbisstr`）、3D の形 16.2 MB（`.scn`）、フォント 6.6 MB、絵 4.1 MB。`assets/audio/` は ogg 116 個・87.2 MB で、既定の組で鳴らないのは 50 個・61.7 MB（`docs/sound.md` の「消す候補」） | 曲を足すたびに増える | 小 | そのうち（消す候補のブランチは作った。下の「消す候補の差分」） |
| 8 | 盤のマスの枠を、2 か所で別々に持つ（**済み**。`game/cell_keys.gd` 1 つに。`tests/game/test_key_nav.gd` の `test_board_cell_frames_use_one_part` が見張る） | キーで選ぶマスの枠: 対戦 `game/battle_screen/screen_keys.gd` の `_key_cell`（矢印 157〜163 行、Tab・Enter 41〜47 行）と、配置の盤 `game/deploy_map.gd` の `_key_cell`（93〜105 行）。ボタンの選び方は `game/key_nav.gd` 1 つに集まっている（12 か所が `KeyNav.new`、18 ファイルが使う） | マスの枠の動き方（端で止まる・回る、カメラを寄せる）を変えるとき、2 か所に手が要る | 小 | そのうち |
| 9 | `rules/hand.gd` に札ごとの `match`（前の 5） | 740 行のまま。札 1 種で書き足す所は前と同じ | 札を足す `rules/` の仕事が、全部このファイルで conflict する | 中 | そのうち（札を大きく増やす前に） |
| 10 | 札の CPU の使い方の書き忘れを、検査が拾わない（前の 4 の残り） | `rules/cpu/cpu_cards.gd` の `_choose`・`_choose_special`。並び `RANK` は `test_hand.gd` が見るが、使い方の枝は見ない | 新しい札が、CPU に使われないまま入る | 小 | 次の大きい機能の前（札を足す前） |
| 11 | 大きいファイルが増え続ける（前の 7。**上の 3 つは分けた**: #852・#853・#854。12/4 の 600 行超はテストを除いて 11、テストを入れて 15） | 600 行超はテストを除いて 14（前 14）、テストを入れて 18（前 17）。`game/autoplay/board_checks.gd` 998（前 942）、`game/deck_screen/deck_editor.gd` 917（908）、`tools/shots/battle_info_scenes.gd` 870（844）、`game/talk_screen.gd` 830（775）、`game/battle_screen/screen_input.gd` 802（792） | 点検と手札の画面と会話の画面に集まり、並べると conflict する | 中 | そのうち |
| 12 | 曲を作る道具が、検査の外で大きくなった（**手順は済み**。`tools/classical_bgm/README.md` の「作り直せるかの確かめ方」。12/4 に `summer_storm` を作り直し、戻した音が一致した。テストは無いまま） | `tools/classical_bgm/`（Python 4,020 行・ファイル 178。楽譜のデータが大半）。出来た ogg はコミットしてあり、道具は手で回す。テストは無い | 曲を作り直すときに道具が壊れていても、作り直す人が気付くまで分からない | 小 | そのうち（作り直す前に、1 曲を作り直せることを確かめる手順を README に） |
| 13 | 話の一本道（前の 12） | 前と同じ（`game/story_parts/story_record.gd` 113 行の `_fill_earlier_clears`、385 行の `next_episode`） | 「答えで次の話が替わる」を入れるなら、全部を一緒に直す | 大 | 次の大きい機能の前（分かれを入れるなら） |
| 14 | 自動の対戦と撮る道具の、物語の直書き（前の 13。12/4 に見たが、見本の物語として 1 つ目を選ぶ所がほとんどで、数だけ減らしても 3 つ目の物語は見張れない。3 つ目を足すときに、物語ごとに回す形にする） | `Story.military()`・`fantasy()`・`campaigns()[`: 自動の対戦 34（前 40）、撮る道具 52（前 46）。軍の二択 `Army.MILITARY`/`FANTASY`: 自動の対戦 17、撮る道具 9 | 3 つ目の軍・物語を足しても、検査と撮る側は 2 つのまま | 小 | 次の大きい機能の前（3 つ目の軍） |
| 15 | 大きい魔物の「1 マス」の残りと、きっかけを読む所が 2 つ（前の 9・10） | 生の `Combat.distance(` は 37（前 37）。中立の縄張りは左上で測る（`rules/neutral.gd` 102 行）。きっかけは `episode_talks.gd` と `episode_joins.gd` | 前と同じ | 小〜中 | 前と同じ |

### 前の診断の「見つけたもの」のその後

| 前の # | いま |
| --- | --- |
| 1 長い検査が打ち切りの際 | 悪くなった（1 回落ちた。上の 1）。ワークフローの差分は、まだ貼られていない |
| 2 長い検査の取り消し | 悪くなった（25 回のうち 15 → 60 回のうち 49。上の 2） |
| 3 演出の部品の写し | 直った（#770。`game/effect_parts.gd` の `strip`・`sweep`・`letterbox`・`flip` を 8 ファイルが使う）。解放の窓の札の光・必殺の見せ場の帯・決着の画面の光は、見た目を変えずには寄せられないので残した |
| 4 札の書き忘れ（CPU・絵） | 絵は直った（#765）。CPU の使い方が残る（上の 10） |
| 5 `rules/hand.gd` の `match` | 変わらない（上の 9） |
| 6 増援の組の鍵 | 直った（#769。`game/episode/join_group.gd`） |
| 7 大きいファイル | 少し増えた（上の 11） |
| 8 撮る道具の作れない場面 | 直った（#778・#783）。`tools/shots_dry_all.sh` で全部（325 場面）が作れる（12/2、手元 4 コアで 8 分） |
| 9 大きい魔物の「1 マス」 | 変わらない（上の 15） |
| 10 きっかけを読む所 | 変わらない（上の 15） |
| 11 出来事を選んで読む所 | 直った（#790。`tests/game/test_event_readers.gd` が、選んで読むファイルの一覧も持つ） |
| 12 話の一本道 | 変わらない（上の 13） |
| 13 軍と物語の直書き | 自動の対戦は減り、撮る道具は増えた（上の 14） |
| 14 小さい部品の写し | `^func _label` 21（前 20）、`^func _button` 11（前 11） |
| 15 exe の大きさ | 悪くなった（上の 7） |

### 健康な所（変えないでよい所）

- **キーボードの操作は 1 つの部品。** `game/key_nav.gd` が、根の下の押せる部品を見て選ぶ先を決める（足したボタンもそのまま選べる）。画面・窓は `KeyNav.new(root)` を 1 つ持ち、入力を渡すだけ（12 か所）。最初に選ぶものだけを `start` で渡す（4 か所）。札の選び（`game/card_keys.gd`）と盤のマス（`game/cell_keys.gd`。上の 8）だけが別。
- **曲を選ぶ道は 1 本。** 場面へ入るときの曲は `SceneFlow.music_for`（`game/scene_flow.gd` 119 行）だけが決め、流れが渡すもの（会話・出撃準備・部隊編成への寄り道・対戦の 6 つのクラス）の `music()` を読む。曲の表は `sound_catalog.gd` と軍の表 `army_look.gd` の 2 つ。どの場面で何が鳴るかは、`test_sound.gd` が全部の話の全部の場面で見る。
- **ルールと画面の境。** `rules/` から `game/` への参照は 0。
- **出来事の読み手の見張り**（前と同じ）。出来事は 60（前 60）。
- **撮る道具は全部の場面が作れる。** `tools/shots_dry_all.sh` が 325 場面を 8 分で通した。
- **テストの揺れは、手元では出なかった。** `test_card_flight.gd`・`test_steady_frames.gd`・`test_finisher.gd`・`test_log_opens_at_latest.gd` を、4 本ずつ並べて 20 回ずつ（80 回）回して、落ちたのは 0 回。CI の `ci` は、12/1〜12/2 の 100 回ほどで失敗 4 回（そのうち揺れと見られるのは `test_steady_frames.gd` の `test_pile_window_fits_every_card` の 1 回）。

## 何かを足すときに触る場所

実際に数えたもの（テストと文書と話・文・マップのデータは除く。`git diff --name-only <マージ>^1 <マージ>`）は、前の表から変わっていない（この 80 本は、部品の足し・中身の入れ替え・データが大半）。
キーボードの操作を新しい画面に足すときは、`KeyNav.new(root)` を 1 つ持ち、`_unhandled_input` で渡すだけ（`docs/keyboard.md`）。

## これから入るものの見立て

### 1. 話・マップ・撮る場面をさらに足す

- 長い検査が先に限界に来る（上の 1）。まず 2 つのジョブに分ける差分を入れる。
- PR ごとの検査は、話を歩くテストが伸びる（上の 3）。

### 2. 札をストーリーに入れる（続き）

- 札を足すなら、CPU の `_choose` の見張り（上の 10）を先に。

### 3. 音

- BGM の組を畳むか作り直すか（上の 5）を人間が決めたら、鳴らない既定（上の 6）も一緒に片付けると、exe はさらに 12 MB ほど減る。

## 検査の時間

| | 手元（4 コア、12/2） | CI |
| --- | --- | --- |
| PR ごとの検査（`check.sh`） | 61 秒（`tests` 58）→ #847 のあと 55 秒（いちばん長い `tests_b` 52） | `check` の段: #847 の前 47〜86 秒（中ほど 78、20 回）、あと 50〜58 秒（3 回） |
| 同じ機械で 2 つの作業ツリーを同時に | 全体 101 秒（`tests_b` 101、`tests` 100。打ち切り 120 秒） | — |
| 長い検査（`--full`。全体 / いちばん長いまとまり） | 351 / 348 秒（`tests_long_story_others`） | 成功 10 回で、いちばん長いまとまり 255〜445 秒。失敗 1 回は 480 秒で打ち切り。12/2 の `a41e11b` は 408 秒 |
| 撮る道具の全部の場面（`tools/shots_dry_all.sh`） | 480 秒、325 場面すべて作れた | 回していない |

- 長い検査は、4 コアに 14 のまとまりを並べているので、全体の時間はまとまりの CPU の時間の合計 ÷ 4 で決まる（前と同じ）。縮めるにはジョブを分ける。

## 人間に貼ってもらう差分

### ワークフロー（前の回と同じもの。いまの main `a41e11b` に `git apply` で当たることを確かめた）

- `full-check.yml`: 長い検査を 2 つのジョブに分け（`check.sh` の `--part=sweeps|rest`）、`concurrency:` のブロックを消す（上の 1・2）。
- `build.yml`: 成果物（`pj-legion-windows`）に、exe の隣に書かれる `CREDITS.txt` と `licenses/` も入れる。

```diff
diff --git a/.github/workflows/build.yml b/.github/workflows/build.yml
--- a/.github/workflows/build.yml
+++ b/.github/workflows/build.yml
@@ -72,5 +72,5 @@ jobs:
       - uses: actions/upload-artifact@v4
         with:
           name: pj-legion-windows
-          path: build/pj-legion.exe
+          path: build/
           retention-days: 14
diff --git a/.github/workflows/full-check.yml b/.github/workflows/full-check.yml
--- a/.github/workflows/full-check.yml
+++ b/.github/workflows/full-check.yml
@@ -8,10 +8,6 @@ on:
     branches: [main]
   workflow_dispatch:
 
-concurrency:
-  group: full-check-${{ github.ref }}
-  cancel-in-progress: true
-
 permissions:
   contents: read
 
@@ -19,6 +15,11 @@ jobs:
   full:
     runs-on: ubuntu-latest
     timeout-minutes: 10
+    strategy:
+      fail-fast: false
+      matrix:
+        part: [sweeps, rest]
+    name: full (${{ matrix.part }})
     env:
       GODOT_VERSION: 4.7.2-stable
     steps:
@@ -39,5 +40,5 @@ jobs:
             "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/Godot_v${GODOT_VERSION}_linux.x86_64.zip"
           unzip -q /tmp/godot.zip -d ~/godot
 
-      - name: Check project (full)
-        run: tools/check.sh --full ~/godot/Godot_v${GODOT_VERSION}_linux.x86_64
+      - name: Check project (full, ${{ matrix.part }})
+        run: tools/check.sh --full --part=${{ matrix.part }} ~/godot/Godot_v${GODOT_VERSION}_linux.x86_64
```

- 取り消しを残したいなら、`concurrency:` の 4 行は消さずに残してよい（分けるだけでも打ち切りの心配は消える）。
- `CREDITS.txt` が CI の書き出しで書かれることは、書き出しのテンプレートがコンテナに無いので確かめていない。

### スキルと `CLAUDE.md`（いまの運用と合わない所）

作業のセッションは `.claude/` と `CLAUDE.md` を触らないので、案だけ置く。いまの運用の事実は `docs/README.md` の「いまの運用」（作業のセッションは GitHub に書き込めず、PR の本文を `screenshots` ブランチの `pr-body/` に置き、メインの見張りが PR を開いてマージする）。

`CLAUDE.md` の「Git」（「進め方」「素材」ではないが、マージの決まりなので人間に）:

```diff
-- **自分で開いた PR は、自分でマージしてよい。** 条件は、CI（`check` と `windows`）が緑で、
-  Codex のレビューの指摘に対応し終えていること。マージ方法は merge commit。
+- **PR は、メインのセッションの見張りが開いて、マージする。** 条件は、CI（`check` と `windows`）が緑で、
+  Codex のレビューの指摘に対応し終えていること。マージ方法は merge commit。
+  作業のセッションは GitHub に書き込まない（PR の渡し方は `docs/README.md` の「いまの運用」）。
```

`.claude/skills/work/SKILL.md`:

```diff
-- **GitHub への書き込み（PR、コメント、マージ、Issue）は MCP の道具で行う。** `gh api` で書き込まない。
+- **GitHub には書き込まない**（PR、コメント、マージ、Issue）。読むのは `gh api`（REST）。PR の渡し方は `docs/README.md` の「いまの運用」。
@@ 終わりの条件
-- ブランチを切って PR を開く。タイトルと本文は日本語、コミットは gitmoji + 英語の命令形。
-- CI（`check` と `windows`）が緑で、PR を開いたときに付く Codex のレビューの指摘に対応し終えたら、merge commit で自分でマージする。
-  **再レビューは頼まない。**
+- ブランチを push し、PR の本文（1 行目は `title: <題>`）を `screenshots` ブランチの `pr-body/<ブランチ名の / を _ に>.md` に置く。
+  タイトルと本文は日本語、コミットは gitmoji + 英語の命令形。メインの見張りが PR を開き、CI が緑で Codex のレビューが済んだらマージする。
+- Codex の指摘（`gh api repos/<owner>/<repo>/pulls/<番号>/comments`）は全部直してから同じブランチに push する。**再レビューは頼まない。**
+- マージを確かめてから、次のブランチを main の上に切る。
```

`.claude/skills/measure-balance/SKILL.md`（#759 の局数と種の決まり。`docs/cpu-ai.md`）:

```diff
-- 軍の勝率 45〜55%（部隊を変えて、盤ごとに 400 局ほど。`docs/cpu-ai.md` の「部隊を変えた集計」）。決まった編成どうしの数字は、めやすに当てない。
+- 軍の勝率・先手・札ごと 45〜55%（部隊を変えて、全体で 2016 局 = 6 盤 × 336 局。盤 1 つで言うなら、その盤で 1008 局。`docs/cpu-ai.md`）。決まった編成どうしの数字は、めやすに当てない。
+- **種は盤ごとに別の範囲から取る**（`--squads=random` の部隊は種で決まるので、盤どうしで同じ範囲を使うと、同じ部隊の組を何度も数える。#759）。
```

`.claude/skills/playtest-sweep/SKILL.md`（撮る道具の入口）:

```diff
 - 場面は `tools/screenshots.sh godot <出力> <場面,…>` で撮る。無い場面は `tools/screenshots.gd` の `SCENES` と、`tools/shots/` の画面ごとのファイルに足す。
+- 撮る場面が全部まだ作れるかは `tools/shots_dry_all.sh godot`（撮らずに作るだけ。4 コアで 8 分ほど。`docs/screenshots.md`）。
```

## 消す候補の差分

ブランチ `claude/prune-unused-assets`（PR は開いていない。人間の「消してよい」を待つ）。既定の組でどこからも鳴らない曲と、使っていない 3D の形を消す。

- 消すもの: 音 23 個・27.9 MB（`oga-talk/` の会話の曲 11、`randommind/` の前の選ぶ画面・決着・会話の曲 5、`oga-battle/` の話に当てていない対戦の曲 4、`oga-bgm-sets/` の `a_legend_will_rise`・`last_journey`、効果音 `mechanical1`）と、3D の形 4 つ・1.3 MB（`YellowDragon`、`Upwards_1`、水車小屋・製材所）。`sound_catalog.gd` の `battle_tense`・`battle_rout`・`battle_undead`・`battle_eve`・`battle_last`・`battle_final` の行も。
- 残すもの: BGM の組の聴き比べの 14 曲、`the_last_horn.ogg`（人間が選んだ曲）、`summer_storm.ogg`（編曲の比べ用）、表に既定として残る曲（上の 6）。
- クレジット: `game/credits.csv` の曲の行を 22 消した（`mechanical1` の行「Mechanical Sounds」は、同じパックの `clank1` が使うので残す。3D の形はパックのほかの形を使うので、行は残す）。`assets/` の README と `LICENSE.txt` の行も消した。
- 消したあと: `assets/audio/` は ogg 93 個・59.3 MB。exe は取り込んだ音のぶん 29 MB ほど減る見込み（成果物の zip では測っていない）。

## 直す順のおすすめ

効き目と手間で並べた。1 本ずつ頼める大きさ。`rules/` に触るものは並べない（いまは別のセッションが手札をストーリーに入れている）。

### ふるまいを変えない仕事

1. **（人間）長い検査を 2 つのジョブに分け、`CREDITS.txt` を成果物に入れる**（上の 1・2。差分は「人間に貼ってもらう差分」）。いちばん先に。スキルと `CLAUDE.md` の差分も、このとき一緒に。
2. **（人間）BGM の組と編曲の版を畳むか作り直すかを決め、消す候補のブランチを開くかを決める**（上の 5・6・7）。
3. **検査の取り込みの打ち切りを分ける**（上の 4。小）。`check.sh` の取り込みに、まとまりと別の長い打ち切りを持たせ、打ち切られたら `check:` の行で言う。PR ごとの検査が 1 分を越えたら、話を歩くテストを 1 つのまとまりにまとめるか、長い検査へ移す（上の 3）。
4. ~~**盤のマスの枠を 1 つの部品に**（上の 8。小）~~ 済み（`game/cell_keys.gd`。#850）。
5. ~~**曲を作る道具の確かめ方を README に**（上の 12。小）~~ 済み（`tools/classical_bgm/README.md` の「作り直せるかの確かめ方」）。
6. ~~**大きいファイルを分ける**（上の 11。中）。`board_checks.gd` と `deck_editor.gd`、`talk_screen.gd` から。~~ 済み（#852 `game/autoplay/result_checks.gd`・`action_checks.gd`、#853 `game/deck_screen/deck_choices.gd`、#854 `game/talk_screen/talk_lines.gd`）。
7. **物語の直書きを減らす**（上の 14。小。3 つ目の物語を足すときに回す）、~~部品の写し（`_label`。小）~~ 中身の同じ 5 つは済み（#855 `UiTheme.colored_label`。ほかは中身が少しずつ違うので残した）。

### ふるまいを変える仕事

8. **鳴らない既定の曲を、物語の主題に替える**（上の 6。小。2 を決めたあと）。
9. **（`rules/`）CPU の `_choose` の見張り**（上の 10。小）と **`rules/hand.gd` を札ごとの表に**（上の 9。中）。札をストーリーに入れる仕事のあと。
10. **（`rules/`）中立の縄張りを大きさで測る**（上の 15。小）。直したら番外の話の釣り合いを測り直す。
11. **話の分かれを入れるなら**、一本道の前提を先に（上の 13。大）。入れるかどうかは人間に。

## 次の健康診断で見るもの・測る数字

同じ物差しで比べる。測り方は `code-health` のスキルと、下の「見方」。

| 物差し | 12/1 の値 | 12/2 の値 | 見方 |
| --- | --- | --- | --- |
| コードの量（ファイル / 行）: ルール、画面、テスト、道具 | 157 / 14,163、257 / 52,290、165 / 32,278、33 / 8,898 | 157 / 14,237、266 / 55,051、170 / 33,834、33 / 9,128 | `git ls-files '<dir>/**.gd' \| xargs cat \| wc -l`。曲を作る道具（Python 4,020 行）は数えていない |
| 600 行を超えるファイル / 500 行を超えるファイル | テストを除いて 14 / 22、テストを入れて 17 / 30 | テストを除いて 14 / 23、テストを入れて 18 / 33 | |
| ルールから画面・ノードへの参照 | 0 | 0 | `grep -rln res://game rules` |
| 出来事の種類（`rules/events/` のファイル） | 60 | 60 | |
| 軍が 2 つである前提の二択（`Army.MILITARY`/`FANTASY`） | `rules/`・`game/` 0、検査 18、撮る道具 10 | `rules/`・`game/` 0（表の行を除く）、自動の対戦 17、撮る道具 9 | |
| 物語の直書き（`Story.military()`・`fantasy()`・`campaigns()[`） | 自動の対戦 40、撮る道具 46 | 自動の対戦 34、撮る道具 52 | |
| 大きい魔物: 生の `Combat.distance(` | 37 | 37 | |
| 同じ形の部品: `_label` / `_button` | 20 / 11 | 21 / 11 | |
| キーボードの選ぶ先の持ち方（初めて測った） | — | `KeyNav.new` 12 か所（使うファイル 18）、別に持つ盤のマスの枠 2 | `grep -rn 'KeyNav.new(' game`、`grep -rln _key_cell game` |
| 曲を選ぶ所（初めて測った） | — | 場面の曲を決める道 1（`SceneFlow.music_for`）、`music()` を持つクラス 6、曲の表 2（`sound_catalog.gd`・`army_look.gd`） | `grep -rn 'func [a-z_]*music[a-z_]*(.*-> StringName' game` |
| 演出の部品 | 横切る光 4 / 帯 3 / 黒い帯 2 | `effect_parts.gd` を使うファイル 8。寄せていないのは 3（上の「その後」の 3） | |
| `check.sh` の時間（手元 4 コア、2 回目） | 53 秒 / 49 秒 | 61 秒 / 58 秒（#847 のあと 55 / 52） | |
| CI の `check` の段 / ジョブ | 段 48〜74 秒、ジョブ 66〜99 秒（25 回） | 段 47〜86 秒（中ほど 78）、ジョブ 63〜110 秒（中ほど 95。20 回）。#847 のあと段 50〜58 秒 | `gh api repos/<repo>/actions/runs/<id>/jobs` の `Check` の段の時刻 |
| 作業ツリー 2 つで同時に回した `check.sh`（初めて測った） | — | 101 秒（打ち切り 120 秒） | 2 つの作業ツリーで同時に `tools/check.sh godot` |
| 長い検査（CI の全体 / いちばん長いまとまり） | 332〜450 秒 / 320〜436 秒（成功 3 回） | いちばん長いまとまり 255〜445 秒（成功 10 回）、打ち切り 1 回。12/2 は 408 秒 | ジョブのログの「掛かった時間」 |
| 長い検査の取り消し・失敗（CI） | 25 回のうち取り消し 15・失敗 5・成功 5 | 60 回のうち取り消し 49・失敗 1・成功 10 | `gh api repos/<repo>/actions/workflows/<full-check の id>/runs` の `conclusion` |
| 長い検査（手元 4 コア。全体 / いちばん長いまとまり） | 312 / 308 秒 | 351 / 348 秒 | |
| テストの揺れ（初めて測った） | — | 手元で 4 ファイル × 20 回、落ちた 0。CI の `ci` は 100 回ほどで失敗 4（揺れと見られるもの 1） | 4 本並べて `run_tests.gd -- --only=<ファイル>` を 20 回ずつ |
| exe（CI の成果物の zip） / 取り込んだ資源 | 139.5 MB / 音 72 MB | 163.2 MB / 117 MB（音 90.3・3D 16.2・フォント 6.6・絵 4.1） | 成果物は `gh api repos/<repo>/actions/artifacts` の `size_in_bytes`（10^6 で割った）。資源は `.godot/imported/` の拡張子ごとの合計（MB は 1,048,576 バイト） |
| `assets/audio/` の ogg / そのうち既定の組で鳴らないもの（初めて測った） | — | 116 個・87.2 MB / 50 個・61.7 MB | 全部の話の場面と、対戦モードの全部の軍 × マップを、`SceneFlow.music_for` で歩いた（使い捨ての道具） |
| 撮る道具: 名前のある場面 / 道具の行 / 全部を撮らずに作る時間 | 312 / 5,065 / 25 分で 117 場面（打ち切った） | 325 / 5,276 / 480 秒で 325 場面すべて | `tools/shots_dry_all.sh godot` |
| 話のファイル / 文の表の行 / マップ | 40 / 1,179 / 9 | 42 / 1,186 / 9 | 話のファイルは `game/story/<物語>/*.txt`（見本を除く） |

## 確かめられなかったこと

- CI で `--part` に分けた時間は測っていない（ワークフローを変えないため）。
- exe の中身は、成果物をコンテナから取れないので、手元の取り込んだ資源の大きさから見積もった。消す候補を消したあとの成果物の大きさも測っていない。
- #847 のあとの CI の `check` は 3 回だけ。
- 12/1 に足した画面の部品（`key_ring.gd`・`room_view.gd`・`reward_marks.gd`・`stat_tile.gd`）に演出の写しが無いかは、通しでは読んでいない。
- 見た目と操作感は見ていない（この診断はコードだけ）。
