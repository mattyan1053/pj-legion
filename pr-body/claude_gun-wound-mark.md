title: 巻かれた歯車砲の足元に、回る真鍮の歯の輪を出す
**人間に見た目を確かめてほしい PR**: 番外 9 話「巻かれた砲」で、巻き手の隣の歯車砲の足元に歯の輪が回って見えるか。exe は CI の `windows` の成果物 `pj-legion-windows`。

## 見つけたこと

通しの点検（#763〜#775 のあと）。歯車砲が撃てる（隣に巻き手がいる）かは、乗せたときの駒の情報の「巻き」の札でしか分からなかった（#767 で見送りになっていた所）。

## 直したこと

- 隣に味方の巻き手がいて撃てる間、歯車砲の足元に、ゆっくり回る真鍮の歯の輪（8 つの歯。残骸の直る兆しと同じ色）を出す（`UnitView.set_wound_mark`）。巻かれていない砲には出ない。文字は出さない。
- 対戦の画面が立て直すたびに付け直す（`screen_refresh.gd`。巻き手が倒れる・離れると消える）。
- `docs/machines.md` の「画面」に 1 行。

## テスト

- 自動の対戦の場面 `repair` に、巻き手の隣の砲と巻き手のいない砲を足し、輪が巻かれた砲にだけ出ることを確かめる（直す前のコードで `巻かれた砲にだけ歯の輪が出ていない: []` で落ちることを確かめた）。
- `tools/check.sh godot` が通る。

## 絵（`gear_gun`。前 / 後。左上の、巻き手の前の砲）

![gear_gun_before](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/6cc8046e/gear_gun_before.jpg)
![gear_gun_after](https://raw.githubusercontent.com/mattyan1053/pj-legion/screenshots/pr-0/6cc8046e/gear_gun_after.jpg)

コンテナの描画は Windows の実機と違うので、最終の見え方は exe で確かめてほしい。

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_019skPmxM14i62PAN1sNFZuq
