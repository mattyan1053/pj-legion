title: 読み物の背景に家の中を足す（部屋 8 つ、15 場面に当てる）
**人間に見た目を確かめてほしい PR です。** exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナのソフトウェア描画の絵なので、最終の見え方（灯りの色と明るさ、窓の光、天幕の布）は exe で見てください。

見てほしい所:
- 連邦の「本陣を取れ」（演習の 6 日目）の「教官室」（夕方）と「最後の報告」（夜）
- 連邦の「尾根の籠城」の「本隊の天幕」（少佐の天幕）、「手当て」（演習 3 日目）の「手当ての天幕」と「同じ釜」（炊事の棟）
- 騎士領の「魔力解放」の「蔵の盾」（蔵）、「尾根の亡者」の「砦の卓」（砦の中）、「森の守り」の「森の砦の夜」（広間の夜）
- カメラはゆっくり左右に揺れ、灯りはかすかに揺らぎます。暗すぎないか・揺れが気にならないか

## 何をしたか

- **家の中の背景を出せる作りを足した。** 会話の `look` に部屋の名前を書くと、盤の代わりに、手前の壁の無い部屋（床・奥と左右の壁・家具・小物）を組み、手前から少し見下ろして映す（`game/room_view.gd`）。部屋の形と光は `game/stage_look/room_looks.gd`（形 `LAYOUTS` と光 `LIGHTS` を別に書き、部屋 `ROOMS` はその組。同じ部屋の昼と夜を光だけで作れる）。
  - 光: 蝋燭・松明・炉の灯り（OmniLight。影は 1 つだけ）、窓の外の光る板と、窓から差す光（夕方・昼）。天幕の布と炉の炎はコードで作る。
  - 盤のカットシーンには使えない（読み込みが弾く。兵の動く盤が要る）。
- **部屋 8 つ**: `office`（教官室・夕方）、`office_night`（詰所・教官室の夜）、`command_tent`（少佐の天幕）、`aid_tent`（手当ての天幕・昼）、`mess_hall`（炊事の棟・夕方）、`storehouse`（蔵・昼）、`fort_room`（砦の中・夕べ）、`knight_hall_night`（騎士領の広間の夜）。
- **15 場面に当てた**（`look =` の行だけ。文・曲・節・対戦は変えていない。`place` はそのまま）:
  - 連邦: 本陣を取れ「教官室」「最後の報告」、撃ち合い（演習 2 日目）「夕飯」「二日目の報告」、手当て「手当ての天幕」「同じ釜」「三日目の夜」、スキルと必殺技「四日目の夜」、尾根の籠城「本隊の天幕」、最後の演習「砦の報告」
  - 騎士領: 魔力解放「蔵の盾」、尾根の亡者「砦の卓」、尾根の砦「砦の中」、森の守り「森の砦の夜」、分かれ道「六日目の夜」
  - 文を読んで、はっきり屋内のものだけ。「庭の卓」（修練場の夕餉）・「詰所の外の炉の前」・「寝床へ引き上げたあと。炉のそばに」など外か曖昧なものは、外の景色のまま。
- `docs/story.md` の「使える背景」に、家の中の書き方と部屋の表。「家の中の景色は作らない」の 1 文を消した。

## 2 案の比べ（選んだのは a）

左が (a) 部屋を組んでカメラを寄せる（選んだ）、右が (b) 盤の上に切り欠いた部屋を置いて、いつものカメラで映す（試しに作って撮っただけで、コードには残していない）。
(b) は部屋が野原に置いたおもちゃに見え、外の日の光で屋内に見えない。回るカメラでは天幕の中が布に隠れる。

![zz-compare-drill_capture](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/zz-compare-drill_capture.jpg)
![zz-compare-ridge_hold](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/zz-compare-ridge_hold.jpg)

## 前と後（物語ごと。左が前、右が後）

![mil-1-office](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/mil-1-office.jpg)
![mil-2-office-night](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/mil-2-office-night.jpg)
![mil-3-command-tent](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/mil-3-command-tent.jpg)
![mil-4-aid-tent](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/mil-4-aid-tent.jpg)
![mil-5-mess-hall](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/mil-5-mess-hall.jpg)
![fan-1-storehouse](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/fan-1-storehouse.jpg)
![fan-2-fort-room](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/fan-2-fort-room.jpg)
![fan-3-knight-hall](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/a44f8d5/fan-3-knight-hall.jpg)

3 つの画面の大きさ（1280×720・1720×720・1280×960）で、机と灯りが文の枠・話し手の姿・名前の札に隠れないことを撮って見た。

## 素材

KayKit : Dungeon Remastered 1.0（Kay Lousberg、CC0 1.0。すでに入っている同じパック・同じコミット `b0ca9bd`）から 32 個を足した（床・壁 3 種・机・椅子・腰掛け・棚・蝋燭・松明・寝台・樽・木箱・長持・旗・皿・瓶・剣と盾）。中身は無改変。出どころとファイルの一覧は `assets/kaykit/dungeon-remastered/README.md`。クレジットの表には既に載っている。
増えた大きさ: 素材と取り込みの書き出したテクスチャで約 2 MB。

## 作る時間

背景を作る時間（画面なしで、`Backdrop` を木に入れるまで）: 部屋は 1 ms ほど（2 回目から）、初めの素材の読み込み込みで 20〜130 ms。盤の背景は 25 ms ほど（初回 40〜120 ms）。部屋のほうが速く、長い検査の時間は伸びない。

## 検査

- `tools/check.sh godot` と `tools/check.sh --full godot` が手元で通る。
- `tests/game/test_room_view.gd`: どの部屋も形と光と素材がそろう、部屋の背景は盤を置かず部屋とカメラを組む（夜は灯りが点き昼は点かない）、どの部屋もどこかの話で使う、文書の表に載る。
- `test_episode_data.gd`: 盤のカットシーンに部屋の名前を書くと弾く。

## 見送ったもの

- 使われていない `pit_town`・`castle_court` は、合う場面が見つからず未使用のまま（坑の町は台詞の中で話に出るだけ、城は語りの中だけ）。
- 祠の中: 祠の場面はどれも祠の脇・前で、中の場面が無かった。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmyGq4ZgYFmvYEa7kwG
