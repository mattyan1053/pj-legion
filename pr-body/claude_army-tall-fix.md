title: 4:3 の軍選択でカードの並びが大きくならなかったのを直す
**人間に見た目を確かめてほしい PR** です（#754 の続き）。exe は この PR の CI `windows` の成果物 `pj-legion-windows`。

#754 の Codex の指摘のとおり、軍のカードの並びに掛けた倍率を、入れ物（`CenterContainer`）が並べ直すたびに 1 に戻していて、4:3 でも大きくなっていなかった（#754 の「後」の絵も、実は大きくなっていない）。また、部隊編成の画面は木に入る前に組むので、窓の高さが読めていなかった。

- 並べ直したあと（`sort_children`）に倍率を掛け直し、窓の高さもそのときに読む（`game/deck_screen/deck_list_actions.gd`）。
- 縦長で増えた高さを、縦横比だけで決める `ScreenSize.extra_height`（画面の無い検査の小さな窓や、拡大の設定の無い大きな窓でも 0）。話の一覧も同じものを使う。テスト `tests/game/test_screen_size.gd`。
- 16:9 の見た目は変わらない。

後（1024×768。カードの並びが 1.25 倍）:
![deck_army_4x3_fixed](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-754/ac240f4/deck_army_4x3_fixed.jpg)

比べた案は #754 のとおり（採らなかった案: 縦長のとき 2 段に並べ替える）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmvbD2W5X5dayXhmt7L
