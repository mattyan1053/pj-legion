title: 騎士領の屋内の場面に部屋を足す（修練場の広間・礼拝堂・書斎）
**人間に見た目を確かめてほしい PR** です。exe は CI の `windows` の成果物 `pj-legion-windows` から入手できます。

見てほしい所:

- 騎士領の演習（「少数精鋭」のあとの修練の話）で、新しい部屋が場面に合っているか（修練場の広間の食卓と上座の空の椀、礼拝堂、書斎と出立の荷）。
- 夜の部屋（`court_hall_night`・`study_night`）が暗すぎず、姿が見えるか。
- 3 つの画面の大きさで、姿・名前の札・文の枠が部屋の家具を隠しすぎていないか。

コンテナの描画（ソフトウェア描画）は Windows の実機と違うので、最終の見え方は exe で確かめてください。

## 変えたこと

家の中の背景（#771）を当てた騎士領の場面が 5 つだけだったので、騎士領の話（本編。騎士領に番外の物語は無い）を読み、
地の文が庭や石壁の上と言っていない屋内の場面を拾って、部屋を足しました。話のファイルは `look =` の行だけ触っています。

### 足した部屋（`game/stage_look/room_looks.gd`）

| `look` | 部屋 |
| --- | --- |
| `court_hall` | 修練場の広間（布を掛けた長い卓と、上座の空の椀。炉。夕べ） |
| `court_hall_night` | 修練場の広間の夜（炉と松明の灯り） |
| `chapel_room` | 礼拝堂の中（祭壇の燭台、細い緑の旗、腰掛けの列。弓形の窓から昼の光） |
| `study` | 書斎（書き物の棚、書き物机、出立の荷。窓から昼の光） |
| `study_night` | 書斎の夜（机の蝋燭の灯りの下で、掟の書を読む） |

### 当てた場面

| 話のファイル | 場面 | 前 | 後 |
| --- | --- | --- | --- |
| `fantasy/trial_ward.txt` | 祈りの手（火ぶくれを祈りでふさぐ） | `trial_court` | `chapel_room` |
| `fantasy/trial_eruption.txt` | 四人の卓 | `trial_court` | `court_hall` |
| `fantasy/trial_eruption.txt` | 五日目の夜（剣を研ぐ） | `court_night` | `court_hall_night` |
| `fantasy/trial_evolution.txt` | 出立の前（知らせが届く） | `trial_court` | `study` |
| `fantasy/trial_evolution.txt` | 最後の夕餉 | `trial_court` | `court_hall` |
| `fantasy/trial_evolution.txt` | 六日目の夜（掟の書を荷の上に置いて眺める） | `knight_hall_night` | `study_night` |
| `fantasy/trial_fireball.txt` | 蔵の戸（蔵の戸が開いて見習いが出てくる） | `trial_court` | `storehouse`（いまの部屋） |
| `fantasy/ridge_bones.txt` | 返す護符（石壁の内側、怪我人が壁にもたれる） | （`ridge_path` の見た目） | `fort_room`（いまの部屋） |

これで騎士領で部屋を当てた場面は 13（もとの 5 + 8）。`knight_hall_night` は森の砦の夜（`mist_forest.txt`）で使い続けます。

当てなかった場面: 地の文が「庭の卓」「庭の隅」「白い壁のそば」「石壁の上」と外を言っている場面（修練場の夕餉と夜の多く、`ridge_siege` の石壁など）は、外の景色のままです。
「支度」（`trial_evolution`）も厩の庭（`stable_yard`）のままにしました（地の文が屋内と言っておらず、厩の中に替えると `stable_yard` を使う場面が無くなるため）。
連邦の側（本編・番外）も読みましたが、屋内なのに外の景色で代用している場面は見つからなかったので、変えていません。

### 素材

KayKit Dungeon Remastered 1.0（Kay Lousberg、CC0 1.0。いま入っているものと同じパック・同じコミット `b0ca9bd`。ライセンスの文が同じことを確かめた）から 8 つ足しました（無改変。約 430 KB）。
`wall_archedwindow_open`・`pillar_decorated`・`banner_thin_green`・`banner_triple_green`・`table_long_tablecloth`・`plate`・`candle_melted`・`trunk_medium_A`。
出どころは `assets/kaykit/dungeon-remastered/README.md` に書き足しました。クレジットの表はパックの行がすでにあるので変えていません。

### コード

- `game/room_view.gd`: 窓の外の光る空の板と差す光を、弓形の窓（`wall_archedwindow_open`）にも付ける（`RoomLooks.WINDOWS`）。
- `tests/game/test_room_view.gd`: どの部屋も組めて、窓の数だけ光る板があることを全部の部屋で見る。騎士領の屋内の場面と部屋の組（`INDOOR_SCENES`）を固定。
- `docs/story.md`「使える背景」: 表に 5 行足し、屋内の場面には部屋を当てることと、組を見るテストを書いた。

## 確かめたこと

- `tools/check.sh godot` が通る。
- `test_room_view`・`test_talk_screen`・`test_cut_script` を長い形（`--full`）で回して通る。
- 通しの点検の長い道（`--autoplay --story-all`）を手元で回した。
- 新しい部屋の場面を 3 つの大きさ（1280×720・1720×720・1280×960）で撮り、自分で見た（重なり・暗さ）。

## スクリーンショット

修練場の広間（夕べ。「四人の卓」）

![court_hall_1280x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/court_hall_1280x720.jpg)
![court_hall_1720x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/court_hall_1720x720.jpg)
![court_hall_1280x960](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/court_hall_1280x960.jpg)

修練場の広間の夜（「五日目の夜」）

![court_hall_night_1280x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/court_hall_night_1280x720.jpg)
![court_hall_night_1720x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/court_hall_night_1720x720.jpg)
![court_hall_night_1280x960](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/court_hall_night_1280x960.jpg)

礼拝堂の中（「祈りの手」）

![chapel_room_1280x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/chapel_room_1280x720.jpg)
![chapel_room_1720x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/chapel_room_1720x720.jpg)
![chapel_room_1280x960](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/chapel_room_1280x960.jpg)

書斎（「出立の前」）

![study_1280x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/study_1280x720.jpg)
![study_1720x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/study_1720x720.jpg)
![study_1280x960](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/study_1280x960.jpg)

書斎の夜（「六日目の夜」）

![study_night_1280x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/study_night_1280x720.jpg)
![study_night_1720x720](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/study_night_1720x720.jpg)
![study_night_1280x960](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/437b70e/study_night_1280x960.jpg)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
