title: キーボードだけで操作: 決着の画面の行き先
キーボードだけで全部の画面を操作できるようにする仕事の続き（〜#824）。

## 何をしたか

決着の画面は、Enter で決まった行き先（次へ・同じマップで再戦・タイトルへ）だけがキーで選べ、ほかの行き先（新しいマップ・対戦設定・部隊を選び直す・リプレイ）と、戦績の表の切り替え・詳細は選べなかった。

- 出そろったら、矢印・Tab で画面のボタンを選び、Enter で押す（`key_nav.gd`。金の枠）。「新しいマップ」で替わるマップの名前の並びも同じ。
- 何も選ばずに Enter なら、前と同じ決まった行き先。出そろう前（と、飛ばしたあとの押し間違いの守りの間）は選ばない。
- マウスを動かしたら、キーでの選びをやめる。
- 表 `docs/keyboard.md` の「決着」の行。

## テスト

`tests/game/test_result_actions.gd` に 1 つ（出そろう前は選ばない、Tab で「新しいマップ」→ Enter でマップの並び）。`tools/check.sh` 通過。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmym6S2SN4QhSYkjKHe
