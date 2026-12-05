title: 番外「北の兆し」（連邦の側。3 話）: 天裂と工房の町
**人間に見た目を確かめてほしい PR です。** exe は CI の `windows` の成果物 `pj-legion-windows` にあります。
見てほしい所: 1 話「裂ける空」の締め（天裂のカットシーン）、2 話「人のいない工房」の新しいマップ「工房の町」の見え方と、工房の階段の夜の場面、3 話「だれの縫い目」の北の騎士・オルロの測り手の姿。
コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてください。確かめるときは F5（確かめ用の解放）で、縫い代の見回りをクリアしなくても選べます。

Issue #49 の 12/5 の決まり（番外を 2 つ足す）のうち、連邦の側の番外「北の兆し」です。骨組み（`docs/concept-shifters-machines.md` の「5. 物語の置き場」の 5 つ）を 3 話に締めました。

![物語を選ぶ場面](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/story_campaigns.jpg)

## 話

本編 15 話と縫い代の見回りのあと（冬の入り）。縫い代の見回り 7・9 話の帳面の続き（10 頁目から）。縫い代の見回りをクリアすると開きます（`after = berk_patrol`）。

1. **裂ける空**（尾根の小道 / 夜明けまで 10 ターン守る / 機械の兵。ターン 3・5 に縁から増援）: 9 州のうわさを抱えて北の尾根へ。人形は灯りではなく、隊の懐の石に寄ってくる。夜明けに空が裂け、夕方の空ごと、人のいない町が着く。9 州ではなかった。
2. **人のいない工房**（新しいマップ「工房の町」 / 全滅させる / 機械の兵。歯車砲 2 と、ターン 3 に工房から増援）: 5 人だけで新しい縫い代を渡る。止まった人形が石に寄って動きだす。工房を止めると、話のできる巻き手が 1 体残り、作り手を待っていると言う。ドーソンが議会の 9 つの空席の話を巻き手にする（待つ者どうし）。
3. **だれの縫い目**（裂け目の渡し / いつもの勝ち方 / 騎士領の北の見張り。山 7 枚）: 本隊が石の量を測りに上がると返事。渡しで騎士領の北の見張りに「人形を置いて退け」と言われ、断って戦う。見張りの騎士は谷の約束を聞いていた。そこへオルロの測り手が来て、若い縫い目なら裁てる、と杭を打つ。だれの縫い目か、少尉は帳面に書けない。

山と谷: 1 話は天裂の景色で上げて終わり、2 話は工房の階段の静かな夜で下げ、3 話は 3 つの土地がそろう所で問いを残して終える。

![1 話 盤の前（夜）](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_rift.3.1.jpg)
![1 話 天裂](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_rift.5.jpg)
![1 話 裂けたあと](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_rift.6.1.jpg)
![2 話 人のいない通り](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_workshop.2.0.jpg)
![工房の町（対戦）](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/scape.workshop_town.wide.jpg)
![2 話 工房の階段](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_workshop.4.3.jpg)
![2 話 空いた席](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_workshop.5.10.jpg)
![3 話 渡しの騎士](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_seam.2.2.jpg)
![3 話 杭](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/144fbf8/talk.north_sign.north_seam.5.6.jpg)

## 変えたもの

- `game/story/north_sign/`（物語のファイルと 3 話）。`game/maps/workshop_town.txt`（工房の町。17 x 22、家並みの間の通り。見た目は石の壁の景色。対戦モードには出さない）。
- `game/story/voices.txt`: 名を出さない 2 人（北の騎士、測り手）の節。`game/sound_catalog.gd`: 会話の曲の組に `north_sign`（連邦と同じヴィヴァルディ）。
- `game/campaign_list_screen.gd`・`game/text/story.csv`: 番外のあとに開く番外の「未解放」の行を「未解放: 縫い代の見回りのあと」に（「番外　縫い代の見回りのクリアで開く」は小さいカードからはみ出し、`test_steady_frames` が落とした）。
- 文書: `docs/story-outline.md`（番外　北の兆し）、`docs/story.md`（物語の数、番外の物語、敵の強さ）、`docs/story-hand.md`、`docs/world.md`（北の土地が着いた）、`docs/concept-shifters-machines.md`、`docs/cpu-ai.md`（いまの集計）。`tests/game/test_episode_data.gd`（物語の並び）。

`rules/` は触っていません。新しい兵の種類と素材は使っていません。対戦モードは変わりません（マップを対戦モードの一覧に入れていない）。

## 自分で決めたこと

- **3 話にした。** 骨組みの 1・2 の頭 → 1 話、2・3・4 → 2 話、5 → 3 話。人形が「石に寄る」のは 1 話から見せた（尾根で懐の石に寄ってくる。だから石を捨てられず、夜明けまで守る）。
- **勝ち方を話ごとに変えた**: 守り切る（機械）→ 全滅（機械）→ いつもの勝ち方（騎士）。曲は機械の兵が `battle_brass`（縫い代の見回り 7・9 話と同じ相手なので同じ曲）、北の見張りは `battle_knight`（いまある曲。名のある騎士の主題は使わない）。
- 3 話の敵を騎士領の見張りにした（骨組みの 5 は「着く」だけで、戦うとは書いていない）。谷の約束は隊どうしなので、知らない隊とはぶつかりうる、とした。戦いのあと、見張りの騎士はイェルダの文で少尉の名を知っている。
- 北の土地の名（トルク）は話の中で言わない（連邦の隊は知らない）。測り手の姿は、オルロの兵が無いのでソーサラーの形を借りた（仮）。
- **「この話で覚えること」（`lesson`）は書かなかった**: 書くと話の一覧で「（演習）」と付くため。教えることは盤の前の会話と途中の台詞で言う。
- 手札は縫い代の見回りと同じ扱い（1 話目のクリアで山の 7 枚と総員突撃）。**残りの札は 2 話目のクリアで全部**（最後の話のクリアで札を解放しても使い道が無い。加えて、最後の話のクリアで解放があると、通しの点検の道具が話の一覧へ戻る所で落ちた。下の「範囲の外」）。
- コスト上限は 22 から（縫い代の見回りと同じ。対戦より低い、を検査が見る）。1・2 話目で 2 ずつ。選択肢は置いていない。

## 敵の強さ（人の側も CPU。部隊を局ごとに変える。`--episode=<鍵> --squads=random --list=1`）

| 話 | めやす | 人の側 | 局 |
| --- | --- | --- | --- |
| 裂ける空 | 90% 以上 | 94.8% / 100% | 96（1〜96）+ 48（97〜144） |
| 人のいない工房 | 85% 前後 | 86.5% | 96（1〜96）。うち 7 局が 60 ターンの打ち切り（負けに数える） |
| だれの縫い目 | 70〜80%（最後の話） | 79.2% / 83.3%（合わせて 81.2%） | 48（1〜48）+ 48（97〜144） |

寄せ方（下書き → 採った形。試した形の表は `docs/cpu-ai.md` の「北の兆し」）:

- 裂ける空: 人形は遅いので、尾根の奥から始めると 10 体でも 100%。同じ顔ぶれを尾根の人の側の半ばから始めて寄せた。
- 人のいない工房: 下書き（巻き手 4、ターン 3・5 の増援）は 37.5%（打ち切り 12/48）。通りの巻き手と増援の巻き手を外し、ターン 5 の組を外して 86.5%。
- だれの縫い目: 下書き（騎士 4 体）は 64.6%。スペルブレードを外し、札を 2 話で全部そろえる形にしたうえで、パラディンとソーサラーをレベル 2 から始めて 81.2%（めやすの上の端。ソーサラーを足すと 60.4%）。

## 検査

- `tools/check.sh godot`: OK（手元で 62 秒）。
- `tools/check.sh --full godot`: OK（通しの点検の長い道に、北の兆しの 3 話が入る。`--story-all` は遊べる物語を全部通すので、足すだけで入る）。

## 確かめられなかったこと

- 見た目と操作感（exe で）。特に工房の町の景色（石の壁の見た目を流用。家並みに見えるか）と、天裂のカットシーンの背景（縫い目の谷の景色の光る裂け目を、北の尾根の盤に当てた）。
- 読み物の長さ（下書き。1 話 4〜5 分ほど）。

## 範囲の外で見つけたもの（直していない）

- 通しの点検の道具（`game/autoplay/scene_walk.gd` の `_finish_episode`）は、物語の最後の話のクリアで解放があると、知らせだけの会話の場面が消えたあとに `_leave` へ消えた場面を渡して止まる（いまの物語には最後の話の解放が無いので起きない）。この PR は最後の話に解放を置かない形で避けた。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxbrH8XP8i1UP81FbN
