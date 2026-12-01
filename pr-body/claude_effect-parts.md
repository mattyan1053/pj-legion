title: 演出の帯・光・黒帯・札の裏返しを 1 つの部品に
`docs/code-health.md`（5 回目。#766）の「直す順」の 4（見つけたものの 3）。見た目は変えない。

## 何を

演出の描き方を `game/effect_parts.gd` に集めた。

| 部品 | 使う所（前は別々に書いていた） |
| --- | --- |
| `strip`（横の点で色が移る帯。両端へ消える帯の地と縁の線） | 知らせの帯 `banner_band.gd`（地・縁・内側の線）、対戦設定の帯 `versus_banner.gd`（地・上下の線） |
| `sweep`（帯を斜めに横切る光） | 番の知らせの帯 `banner_band.gd` |
| `letterbox`（上下の黒い帯）と、それを出す `Letterbox` の Control | 必殺の見せ場 `finisher_cut_in.gd`（描く）、カットシーン `talk_screen.gd`（前は ColorRect 2 つ） |
| `flip`（札の裏返し: 縮める → 面を替える → 広げる） | 解放の窓 `unlock_window.gd`、手札の必殺の札 `hud_card_moves.gd` |

`docs/code-map.md` に、帯や光を足すときはここから、と 1 行。

### 寄せなかったもの

見た目を変えずには 1 つにできないので、そのまま。

- 解放の窓の札の光（GradientTexture の TextureRect を動かす。札の形に沿った斜めのグラデーション）
- 必殺の見せ場の帯（斜めの平行四辺形。流れる光の筋と、出た瞬間に帯全体が白く光る `_shine`）
- 決着の画面の光（タイトルと同じシェーダー。前から共有できている）

## 確かめたこと

- `tools/check.sh godot` が通る。
- main とこのブランチで同じ場面を撮って比べた（`phase_banner`・`mid_boss`・`story_cut`・`ult_assault`・`setup`・`story_unlock`・`story_unlock_detail`・`hand_special`・`shift_mid`）。
  - カットシーン（`story_cut`）は 1 画素も変わらない。
  - 対戦設定の帯の所は、差が最大 7（256 段階。JPEG の揺れ）。
  - 3D の盤が映る場面は、main どうしで 2 回撮っても揺れる（盤の動き・カメラ）。揺れの範囲で、帯・黒帯・札は目で見て同じ。

上が main、下がこのブランチ。

![phase_banner_before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/phase_banner_before.jpg)
![phase_banner_after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/phase_banner_after.jpg)
![ult_assault_before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/ult_assault_before.jpg)
![ult_assault_after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/ult_assault_after.jpg)
![setup_before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/setup_before.jpg)
![setup_after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/setup_after.jpg)
![story_cut_before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/story_cut_before.jpg)
![story_cut_after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/2f2b874/story_cut_after.jpg)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzS6CjNqqt3Pnk6koz
