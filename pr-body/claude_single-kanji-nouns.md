title: 画面と話の文で、名詞を漢字一文字に縮めない（将 → 大将、砲 → 大砲 など）
**見た目を確かめてほしい PR です。** 文が長くなった所（札の説明、兵の情報、勝利条件の札、出撃準備、部隊編成の「大将」と「山札」、上の帯の「相手: プレイヤー」）が枠に収まっているか、exe で見てください。exe は CI の `windows` の成果物 `pj-legion-windows` にあります。下の絵はコンテナで撮ったもので、Windows の実機とは描画が違います。

Issue #46 の 12/1 のコメント「将とか砲とか。日本語で先ず使わない表現」から。

## 言い換え（`docs/wording.md` の「一文字の名詞」に表と決まりを足した）

| 縮めた言い方 | 言い換え | 所 |
| --- | --- | --- |
| 将 | **大将**（兵の名前、札・勝利条件・決着・ログの文、演習の「覚えること」、遊び方を教える台詞）。**指揮官**（騎士領の人がハーデンなど連邦の指揮を執る人を指す台詞。`voices.txt` も） | 表 25 か所、話 約 50 か所 |
| 砲 | **大砲**（番外 9 話「巻かれた大砲」の題と台詞。「歯車砲」「砲台」「集中砲火」はそのまま） | 話 |
| 山（手札の） | **山札**（人間の言い方「山札にするのを 7 枚選ぶ」に合わせた） | 表 |
| 盤 | **マップ**（「マップに表示」「マップの縮図」「小さなマップ」、クレジットの見出し）・**盤上**（「盤上の兵」） | 表 |
| 人（対戦相手） | **プレイヤー**（「相手: プレイヤー」。対戦モードの「プレイヤー1（青）」にそろえた） | 表 |
| 長（話の「覚えること」） | 黒外套の長 | 話 |
| 1 撃 | 攻撃を 1 回 | 話 |

「将軍」にしなかったのは、連邦が階級で呼ぶ決まりなので、少尉の部隊の要が「将軍」だと階級に聞こえるため。「大将」は「お山の大将」「大将を討つ」のように、群れの頭の意味でふつうに使う。

## 洗い出し（機械的に拾って、目で分けた）

拾い方: 表（`game/text/*.csv`）と話（`game/story/`）とコードの文字から、前後に漢字・カタカナの無い漢字 1 字を拾った。

- **縮めた言い方（直した）**: 上の表のもの。
- **ふつう 1 字で言う言葉（そのまま）**: 景色と物（山・森・岩・泉・道・壁・盾・樽・旗・砦・祠・竜・狼・糸・針・椀・塊・卓・隊）、位置（上・下・左・右・隣・間・前）、色（青・赤・緑）、季節（夏・冬）、数え方（体・枚・回・本・個・倍）、敵・軍・話・音・曲・文・形・版。台詞の「長」（おさ）。
- **前に決めた言葉（変えていない。人間に聞く問い）**:
  - **兵**（11/23「基本の呼び方は兵でいい」）。「兵 5 / 6」「雇える兵」
  - **札**（縫い目の様子と手札の 1 枚）。「札「補給」」「軍の札」
  - **番**（「相手の番」「番の始めに」「番の知らせ」）
  - → **問い**: この 3 つも 1 字の名詞です。このままでよいですか？ 言い換えるなら、案は 兵 → 兵士、札 → カード、番 → 手番 です。
- **`rules/` の中の文**: 画面に出る文は無かった（コメントだけ。触っていない）。
- 文書（`docs/`）とコードの中の名前・コメントの「将」「山」はそのまま（しくみの言葉。`docs/wording.md` に書いた）。画面の文を引いている所（`docs/hand-cards.md`・`docs/deck-screen.md`・`docs/unit-roster.md`・話の題）は直した。

## 検査

- `tests/game/test_text.gd` の `test_texts_do_not_shorten_nouns_to_one_kanji`: 表の文と、話の題・「覚えること」の 1 字の漢字を拾い、許す字（`SINGLE_KANJI_OK`）の外なら落とす。新しい 1 字が入ったら、ふつうの言葉なら足し、縮めた言い方なら言い換える。表を 1 回なめるだけなので、PR ごとの検査はほぼ遅くならない。話の台詞は見ない（数が多く、ふつうの 1 字がほとんど）。
- 上の帯の「相手:」の幅の検査（`setup_checks.gd`）を、いちばん長い「相手: プレイヤー」で見るようにした。
- `tools/check.sh` が通る。`--full` も通した（1 つの長いテストは画面の撮影と並べて時間切れになったので、単独で回し直した）。

## 絵（1280×720、横長 1720×720、縦長 1280×960 で撮った。崩れは無かった）

![rules_notice](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f7ab06d/rules_notice.jpg)
![hand](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f7ab06d/hand.jpg)
![deck_built](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f7ab06d/deck_built.jpg)
![setup](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f7ab06d/setup.jpg)
![story_sortie_wide](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f7ab06d/story_sortie_wide.jpg)
![info_status_tall](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/f7ab06d/info_status_tall.jpg)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmyu788Lxhd53cP3XfR
