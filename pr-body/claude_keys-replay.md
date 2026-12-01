title: キーボードだけで操作: リプレイの帯
キーボードだけで全部の画面を操作できるようにする仕事の最後（〜#827）。リプレイの操作の置き場の PR（#792・#799）が入ったあとに。

## 何をしたか

リプレイは Space で止める・進めるだけがキーで、帯のほかのボタン（前・次のターン、速さ、相手の手札、リザルトへ）は選べなかった。

- リプレイの間、矢印・Tab で帯のボタンを選び、Enter で押す（`key_nav.gd`。金の枠）。選んでいる間の Esc は選ぶのをやめる（もう一度 Esc でメニュー）。マウスを動かしたらやめる。
- 自動の対戦の場面 `replay` の「止める」を、Tab で帯の「一時停止」を選んで Enter にした（キーだけの道を毎回通す）。
- 表 `docs/keyboard.md` の「リプレイ」を「行ける」に。これで表の全部の画面が「行ける」。

## テスト

自動の対戦 `replay`。`tools/check.sh` 通過。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
