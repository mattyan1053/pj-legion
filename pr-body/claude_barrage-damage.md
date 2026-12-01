title: 砲撃のダメージを 5 から 4 にする
## 何を変えたか

- `Card.BARRAGE_DAMAGE`: 5 → 4（届く歩数 `BARRAGE_RANGE` 5 と効果の形はそのまま）。
- `docs/hand-cards.md` の札の表・調整値・決め方、`docs/cpu-ai.md` の「いまの集計」に「砲撃のダメージを 5 → 4 にしたとき」。

## なぜ

#759 で決めた物差し（2016 局を 2 組。盤ごとに別の種）で、35 枚のうち 2 組ともめやすの外だったのは砲撃だけ（56.6% / 58.2%、合わせて 57.4%）。砲撃は連邦だけの札。

## 測り方と結果

版 `7d0e4ab`、`--pairings=mixed --squads=random --list=1`、6 つの盤を 336 局ずつ（盤ごとに別の種。1 組目と同じ種）。そのうち砲撃を山に入れた部隊のいる局だけを、数を変えて回し直した（同じ局・同じ部隊どうしの比べ）。

| 砲撃（届く歩数 / ダメージ） | 局 | 砲撃を入れた部隊の勝率 |
| --- | --- | --- |
| 5 / 5（前） | 988 | 56.6% |
| **5 / 4（この PR）** | **990** | **54.7%** |
| 4 / 5 | 987 | 56.9% |

- 届く歩数では下がらなかった。動かす数のいちばん少ないダメージ 4 を採った。
- 54.7% はめやすの上の端に近い。最後に、この版で全体（2016 局）を取り直して確かめる（別の PR で「いまの集計」に書く）。

## ふるまいが変わらないこと

- 手札が切: `--games=12 --seed=1 --list=1 --rules=stronghold,seam` の `GAME` 行が main と同じ。
- 話: `--episode=gorge_crossing`・`--episode=patrol_crags` の 12 局（シード 1）の `GAME` 行が main と同じ。
- `tools/check.sh --full godot` が手元で通った。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPn15j8Ts5WUnNXrPdMy
