#708 の Codex の指摘（P2）への対応。

- 版 3 の部隊で、山の札は選んだが必殺の札を選んでいないと、`specials` の欄を書いていなかった。読み直すと版 2 までの山と見なされ、山が 7 枚に足され、必殺の札も勝手に入っていた
- 山があれば、必殺の札が空でも `specials` を書く（`game/deck_library.gd`）。版 2 までの山は、その欄が無いことで見分ける
- テスト: `tests/game/test_deck_library.gd` に、必殺の札の無い版 3 の山が、そのまま読み戻ること
- 検査: tools/check.sh 通過

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxvLXW4C5BnEn8R4A5
