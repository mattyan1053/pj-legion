title: 検査の取り込みに、別の打ち切りを持たせる
健康診断 6 回目（`docs/code-health.md`）の「直す順」の 3（見つけたものの 4）。ふるまいは変えない（検査の道具だけ）。

## 何を

- `tools/check.sh` の取り込み（`--import`）の打ち切りを、まとまりの打ち切り（`RUN_TIMEOUT`。PR ごとの検査で 120 秒）から分けた。既定 900 秒（環境変数 `IMPORT_TIMEOUT`）。
  新しい作業ツリーの最初の検査は素材を全部取り込むので、手元の 4 コアで 120 秒を越えることがあった（12/2 に、消す候補のブランチの作業ツリーで起きた）。
- 取り込みが打ち切られた・失敗したときに、`check:` の行でそう言う（前は取り込みのログを出すだけで、何で落ちたかの行が無かった）。
- `docs/README.md` の「検査の分け方」に 1 行。

## 確かめたこと

- `tools/check.sh godot` が通る。
- `IMPORT_TIMEOUT=1 tools/check.sh godot` が「check: 取り込みが 1 秒で終わらなかった（IMPORT_TIMEOUT で延ばせる）」で止まる。
- 新しい作業ツリーで最初の検査が通る（このときの取り込みは 16 秒で、打ち切りまでは届かなかった）。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxb2fWM9VPrXW8JPiz
