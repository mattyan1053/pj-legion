title: 撮る道具: 弔いの札の途中のコマを撮れるようにする
通しの点検（12/1）の続き。ゲームのふるまいは変えていない（撮る道具だけ）。

## 見つけたこと
- 手札の 35 種の「使うと何が見えるか」（`docs/hand-cards.md`）を絵と突き合わせたとき、`card.mourn.*` と `card.orders.*` が作れなかった。
  札を使う時点（ターン 3 の番の始め）には、味方を倒した敵も、将の近くの行動を終えた兵もいない。

## 直したこと
- 弔い: 撮るためだけに、敵の兵 1 体に「味方を倒した」印（`slew_sides`）を付けてから使う。兵の上に「札: 弔い」とダメージが出る。
- 号令は見送り: ターン 3 では、将から 3 歩以内に味方の兵がいない（行動済みにしても選べない）。撮るには兵を将の隣へ置き直す必要があり、道具が盤をいじりすぎるのでやめた。

![card.mourn.0.8](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/cc1e1b6/card.mourn.0.8.jpg)

## テスト
- `tools/check.sh godot`: OK。`--shots card.mourn.1.0 --dry-run`: 作れた。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmwSJXCnb8jdGjVWC31
