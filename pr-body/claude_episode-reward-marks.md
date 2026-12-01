title: 話のカードの「クリア報酬:」を、解放の窓と同じ絵柄の印に
**人間に見た目を確かめてほしい PR**: 話の一覧のカードの下（クリアで増えるもの）。exe は CI の `windows` の成果物 `pj-legion-windows`。コンテナの描画は Windows の実機と違うので、最終の見え方は exe で。

Issue #46 の問い 37（12/1 の見送りの 1 つ目）。

## 変えたこと
- 話のカードの「クリア報酬:」と名前の文をやめ、**解放の窓（#710・#744）の札の絵を小さくした印**を並べる（`game/reward_marks.gd`）。
  兵は額、持ち物・軍略は沈んだ地に明るい真鍮の縁の小札、コスト上限は宝石と「+N」。乗せると名前。
  両端に、解放の窓の見出しと同じ真鍮の線（文を置かずに「クリアで手に入るもの」の帯に見せる）。
- 前は文に出ていなかった**軍略**（`[unlock] trait`）も印で出る（第 6 話など）。
- まだ遊べない話は、印を沈める。印の並びの高さは決まっていて、数で変わらない。
- テスト: どの話の印もカードの幅に収まり、増えるもの全部が並ぶ（`test_episode_cards_show_rewards_as_marks`。幅を壊すと落ちるのを確かめた）。

## 案の比べ（1280×720）
- **選んだ: A（印 + 両端の真鍮の線）** — 解放の窓の見出しと同じ形で、カードの絵柄に溶ける。
- 選ばなかった: B（金の縁の箱に印）— 空のボタンのように見え、事務的。

| A（選んだ） | B（選ばなかった） |
|---|---|
| ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_after_1280.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_rejected_b_1280.jpg) |

## 前と後
| | 前 | 後 |
|---|---|---|
| 1280×720 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_before_1280.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_after_1280.jpg) |
| 3440×1440 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_before_3440.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_after_3440.jpg) |
| 1024×768 | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_before_1024.jpg) | ![](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/0b1cadb/a1_after_1024.jpg) |

## 見てほしい所
- 小さい印（34 px）が何か読めるか。コスト「+2」の字が宝石に掛かっていないか。乗せたときの名前の吹き出し。

`tools/check.sh godot` は手元で通した。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwdiMzt1XQH3D9Ewrh
