title: 健康診断から「人間に貼ってもらう差分」を外す
人間の 12/5「code-health に人間を組み込むのはなしかな」（Issue #46）を受けて、`docs/code-health.md` から人間に作業を頼む形を外した。文書だけの PR。

## 外したもの

- 「人間に貼ってもらう差分」の節（ワークフロー 2 件: 長い検査を 2 つのジョブに分ける `full-check.yml`・成果物に `CREDITS.txt` を入れる `build.yml`。スキルと `CLAUDE.md` の案 4 件: `CLAUDE.md` の「Git」・`work`・`measure-balance`・`playtest-sweep`）。
- 「消す候補の差分」の節（#865 で消し終えた）。
- 「直す順」の「（人間）」の 2 件。1 は「長い検査で毎回回すものを代表に絞る」（作業の側でできる形）に、2 は「決まった・作業中」に替えた。

## 残したもの（人間がやらないと、そのままで困ること）

新しい節「ワークフローを変えずに抱えること」に 3 行:

- 長い検査は 1 つのジョブのまま（まとまり 480 秒・ジョブ 10 分）。いちばん長いまとまりが 400 秒を越えたら、`check.sh` の側で毎回回すものを絞る。
- main の長い検査は、続けてマージすると取り消される。落ちたら手元の `--full` で、どのコミットからかを確かめる。
- CI の成果物は exe だけ（`CREDITS.txt`・`licenses/` は入らない）。同じ中身は exe の中のクレジットの窓で読める。

## ほかに直した所

- `docs/README.md`: 「ワークフローの差分は…人間に貼ってもらう差分」の 2 か所と、「まずジョブを 2 つに分ける」を、ワークフローを変えない書き方に。
- `docs/credits.md`: 「人間に頼む」を、成果物は exe だけ、という事実に。
- `docs/code-health.md` のほかの所: BGM の組（聴き比べは外すと決まり、別のセッションが作業中）、消す候補（#865 で消した）、話の分かれ（一本道のままと決まった）を、いまに合わせた。

## main を取り込んだとき

- #868（BGM の組をやめた）と `docs/code-health.md` の 4・5 が conflict した。両方を合わせ、BGM の組は「済み（#868）」に、「別のセッションが作業中」の書き方を外した。

## 確かめたこと

- `tools/check.sh godot` が通る。`.claude/`・`CLAUDE.md`・ワークフローには触れていない。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmyJw4efSQm3Vxi7ud5
