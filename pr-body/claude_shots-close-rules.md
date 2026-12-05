title: 撮る道具: 盤の場面で、始めの「対戦ルール」の窓を閉じてから撮る
開発の道具（`tools/shots/`）だけの直し。遊ぶ人の画面は変わらない。

迷宮回廊の `stage_*` / `look_*` の場面で、対戦の始めの「対戦ルール」の窓が盤を隠したまま撮れていた。#797 で `scape.` の場面にした直しと同じ形で、窓を閉じてから撮る（`_scene.hide_notice()`）。

## 確かめたこと

`tools/shots/stage_scenes.gd` の場面を全部（30）撮って見た。窓が盤を隠していたのは次の 19 で、どれも直った:

- `stage_labyrinth`・`stage_twin_springs`、`look_*` の全部（平原・迷宮回廊・双子の泉の始め／引き／寄り、岩山・泉の岩山）
- `board_edge`、`spring`・`portal`（寄った絵）、`stronghold_hover`・`stronghold_three`

残りの 11（`wide`・`rotated`・`marks`・`battery*`・`stronghold`・`stronghold_cell`・`portal_cell`・`portal_range`・`portal_menu`・`portal_warped`）は、もとから窓が出ていなかった（番を進めるか、マスを押すので閉じる）。

直す前（上）と直したあと（下）。左上に場面の名前:

![shots_before_sheet](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/03c92cd/shots_before_sheet.jpg)

![shots_after_sheet](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/03c92cd/shots_after_sheet.jpg)

## 範囲の外で見つけたもの（直していない）

- `start`（対戦の始め）の場面も「対戦ルール」の窓が出たまま撮れる。説明（「何も選んでいない」）からは、窓が出ているのが狙いかどうか分からないので触っていない。窓そのものは `rules_notice` などの別の場面が撮る。

## 検査

- `tools/check.sh godot` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxXmxQuW9ygHa6iBEc
