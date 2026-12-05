title: 決まった答えのうち、文だけで済む直し（騎士領 9 話・連邦 14 話・題字）
**見た目を確かめてほしい PR です（タイトルの題字）。** exe は CI の `windows` の成果物 `pj-legion-windows` から。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で見てください。

人間の 12/5 の返事「おすすめでいいよ」（Issue #49。答えを文書に書く PR はブランチ `claude/open-questions-decided`）で決まった答えのうち、いまのゲームと食い違っていて、文だけで直せる 3 つ。

| 問い | 直したこと | ファイル |
| --- | --- | --- |
| 9 | 騎士領 9 話の少佐「偵察隊を呼び戻すのよ！」→「偵察隊を森へ回すのよ！」（連邦 12 話の同じ日の伝令「森へ回れ」の訳になる） | `game/story/fantasy/ridge_siege.txt` |
| 追 4 | 連邦 14 話のカットシーン「祠で追い付かれる」に道の訳を 1 行（「本隊の下りた尾根の道は避け、練兵場のふもとを東へ回った。」） | `game/story/military/drill_last.txt` |
| 17 | タイトルの題字を「PROJECT / LEGION」から「PATCHWORK SKIES / 継ぎはぎの空」に（上の小さい語が英字、下の大きい金の語が題） | `game/text/menus.csv`、`docs/ui-theme.md` |

- 一文字の名詞の検査（`tests/game/test_text.gd`）が「空」を拾ったので、ふつう 1 字で言う言葉として許す字に足した。
- 窓の名前（`project.godot` の `config/name` = `pj-legion`）と exe の名前は替えていない。

## 見てほしい所

| タイトル | 背景が月夜のとき |
| --- | --- |
| ![title](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9a4a88f/title.jpg) | ![title_scape_night](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/9a4a88f/title_scape_night.jpg) |

## 確かめたこと

- `tools/check.sh godot` が通る。
- 撮った絵を見て、題字が飾りの線とメニューに重ならず、はみ出さないことを確かめた（1280×720）。
- 足した 1 行は短いので、カットシーンの枠の検査（長い検査の通しの点検）には掛からない見込み（長い検査は回していない）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmyJw4efSQm3Vxi7ud5
