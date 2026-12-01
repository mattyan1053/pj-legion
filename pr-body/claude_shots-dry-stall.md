title: 全部の場面の確かめで、演出の待ちで止まった場面を取り違えない
#778 の Codex の指摘への対応（#778 は指摘の前にマージされた）。撮る道具だけ。ゲームのふるまいは変えない。

## 何を

- `tools/screenshots.gd`: 撮らずに作るとき、「場面 X を作れた」を、演出の待ち（`is_busy()` が済むまで）の**あと**に出す。
  前は待ちの前に出していたので、待ちで止まると、`tools/shots_dry_all.sh` が次の場面を止まった場面として飛ばしていた。
- `tools/shots_dry_all.sh`: 終わりのまとめ（`OK` か「作れなかった場面」）が出ずに終わったまとまりは、残りが無くても失敗にする
  （前は、最後の場面の待ちで止まって打ち切ると、残りが空なので OK と出していた）。

## 確かめたこと

- 「作れた」を出してから止まる偽のエンジンで、場面 1 つ（前は OK と出た）→ 失敗、場面 2 つ → 2 つ目を止まった場面として出す。
- `STALL=5` で重い場面（`ult`）→ 止まった場面として出す。`title,setup,cpu_watch` → OK。
- `tools/check.sh godot` が通る（`--full` の撮らずに作る場面も同じ出力を使うが、行を読む所は無い）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmzS6CjNqqt3Pnk6koz
