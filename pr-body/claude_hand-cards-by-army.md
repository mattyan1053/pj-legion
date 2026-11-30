**人間に見た目を確かめてほしい PR です。** exe は CI の `windows` の成果物 `pj-legion-windows`。見てほしい所: 部隊編成の「山」の窓（共通・軍・必殺の 3 列）、対戦の右下の「必殺」の欄（ゲージ 50% で 1 枚、1 ターン 1 枚）。コンテナの描画は実機と違うので、最終の見え方は exe で。札の見た目と演出の作り直しは次の PR。

![deck_pile_window](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-708/69af7fa/deck_pile_window.jpg)
![hand_special](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-708/69af7fa/hand_special.jpg)

Issue #47 の 11/30 夜の人間の案（共通 7・軍 7 から山 7、必殺 7 から 3）の形にした。対戦中の形（3 枚まで・構え・山切れ）は変えていない。

- 札: 共通 7（押し出し・引き寄せ・入れ替え・退却・足止め・補充・撹乱）、連邦 7（砲撃・土嚢・発破・号令・整列・観測・補給）、騎士領 7（駆け付け・加護・ほころび・名乗り・弔い・縫い留め・瞑想）。数字を ± するだけの札（封印・気勢・残響など 14 種）は外した
- 必殺の札: 連邦（総員突撃・予備隊・一斉砲撃・大補給・再攻撃命令・封鎖・制圧射撃）、騎士領（魔力解放・聖盾・帰還・星落とし・大縫い留め・鬨の声・聖域の砦）。山に入らず手もとに別枠、1 回きり
- 必殺技との関係（人間の返事で決まり）: 手札ありの対戦では、必殺技は必殺の札に替わり、ゲージは札を使う元手（50% で 1 枚）。総員突撃・魔力解放は札の 1 枚として選べる。選ばなかった案と訳は docs/hand-cards.md の「必殺技との関係」
- 手札なし（対戦モードの「なし」とストーリー）は 1 手も変わらない: `--games=12 --seed=1 --list=1 --rules=stronghold,seam` の GAME 行が main と同じ
- 軍の札・必殺の札の並びは軍の表（rules/armies.gd）。CPU は札ごとの単純な決まりで、必殺の札も使う（rules/cpu/cpu_cards.gd）
- セーブ（部隊）の版 2 → 3: 前の山は、残った札に CPU の決め方で足して組み直し、必殺の札は CPU の決め方
- 数値（ダメージ・ゲージ量）はまだ仮。CPU どうしの実測での調整は後の PR
- 検査: tools/check.sh 通過（53 秒）、tools/sweep.sh versus 通過

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxvLXW4C5BnEn8R4A5
