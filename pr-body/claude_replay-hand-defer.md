title: リプレイの「相手の手札」を、行動を見せ終えてから替える
#792 の Codex のレビューの指摘への直し（#792 のマージに間に合わなかったので、別の PR にした）。

## 何を

リプレイで行動を見せている途中（引く札の再生の途中など）に「相手の手札」を押すと、対戦はもう行動を当て終えているので、
いま手札の帯を描き直すと、再生の続きが引いた札を扇に足して、札が二重に見え、山の枚数もずれていた。
見せている途中なら、見せ終えて盤を描き直すとき（`_do_all` の終わりの `_refresh`）に替える。止めている間は、いままでどおりすぐ替える。

`game/battle_screen/screen_replay.gd` の `set_replay_foe_hand` だけ。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPn1Ebg6QQ8AQw7xD9a6
