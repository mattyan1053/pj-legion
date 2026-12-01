title: 歯車砲の脅威範囲: 巻き手が巡航・ポータルで隣に来られる場合も数える
#760（歯車砲）の Codex の指摘（P2）への対応。

- 脅威範囲が歯車砲を数えるかの判断（`Monsters.can_be_wound`）が、巻き手のふつうの移動だけを見ていた。巻き手は撃たないので、巡航（攻撃しない長い移動）やポータルで砲の隣に来て巻ける。
  そのとき脅威範囲が砲の届くマスを出さず、「安全だと思ったマスで撃たれる」ことになっていた。
- `Movement.reachable(sim, unit, true, true)`（巡航・ポータル込み。巡航の届くマスはふつうの移動の届くマスを含む）で見るように直した。
- テスト: 巻き手が巡航でだけ届く距離のとき、脅威範囲が砲を数える（`test_threat_counts_a_winder_that_cruises_up`）。文書は `docs/machines.md`。
- 歯車砲のいる話はまだ無いので、対戦モードとほかの話は変わらない。`tools/check.sh godot` が通る。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmy9UoDWpMtk455StDs
