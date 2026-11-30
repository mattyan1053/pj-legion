#!/usr/bin/env python3
"""曲の形（山と谷）を測る（耳の代わりの物差し。README.md の「山と谷の物差し」）。

使い方:
  shape.py <MIDI> <音（ogg・wav）> [<区切りのファイル（.sections）>]      窓ごと・区切りごとの値
  shape.py --compare <名前>=<MIDI>,<音> ...                              曲ごとの「動きの幅」を 1 行ずつ

人間が「同じテンションに聞こえる」と言った版（暗重・新重）と、「緩急がある」と言った版（夏）を分けられる物差しを探すために作った。
大きさだけを見ると、夏の幅（1.8 LU）は暗重（5.7 LU）より小さく、分けられない（Issue #46 の 11/28 の 3 回目のあと）。
そこで、同じ窓（WINDOW 秒）ごとに次の値を出し、曲の中でどれだけ動くかを見る。

- 大きさ: 窓の積分ラウドネス（LUFS）。
- 層: 音を出している楽器（MIDI のトラック。打楽器は 1 つ）の数。区切りごとに出すときは、1 小節ほどの窓ごとに数えた平均。
- 音域: 鳴っている音の高さ（打楽器を除く。同じ高さは 1 つと数える）の、低い所から高い所までの幅（半音。5〜95 パーセンタイル）。
  音の数で重みを付けると、刻み直した弦の多い所に寄るので、高さの種類で数える。
- 刻み: 音の立ち上がり（全部の楽器。10 ms で同じとみなす）の 1 秒あたりの数。
- 伴奏の刻み: 同じ数え方を、旋律の楽器（独奏とリード）を除いて。独奏の速い走句は「刻み」を上げるが、曲の勢いの刻みとは別なので分けて見る。
- 和音の厚さ: 同時に鳴っている音（打楽器を除く、高さの違うもの）の数の平均（1/16 秒ごと）。
- 広がり: 左右の差の力 ÷ 真ん中の力（dB）。
- 旋律の高さ: 旋律の楽器（独奏とリード）の音の高さの平均（MIDI の番号）。
- 旋律の動き: 窓の中の旋律の高さの幅（半音）。
- 旋律の速さ: 旋律の線（いちばん上の音）が動いた幅の合計（半音 / 秒）。
- 和声の変わり: いちばん低い音の高さの種類（12 で割った余り）が変わる回数 / 秒（1/8 秒ごとに見る）。

--compare は、窓ごとの値の 90 − 10 パーセンタイル（幅）と、隣の窓との差の平均（動き）を、物差しごとに出す。
"""
import sys

import mido
import numpy as np
import pyloudnorm
import soundfile

WINDOW = 5.0
MELODY = ("solo", "saw_lead", "lead", "lead2")


def read(path):
    """[(トラックの名前, [(始まりの秒, 終わりの秒, 高さ)])]、曲の長さ（ループの終わりの秒）。"""
    mid = mido.MidiFile(path)
    tempo = 500000
    for m in mid.tracks[0]:
        if m.type == "set_tempo":
            tempo = m.tempo
            break
    sec = tempo / 1e6 / mid.ticks_per_beat
    loop_end = None
    tick = 0
    for m in mid.tracks[0]:
        tick += m.time
        if m.type == "marker" and m.text == "loop_end":
            loop_end = tick * sec
    tracks = []
    for tr in mid.tracks[1:]:
        name, tick, on, notes = None, 0, {}, []
        for m in tr:
            tick += m.time
            if m.type == "track_name":
                name = m.name
            elif m.type == "note_on" and m.velocity > 0:
                on.setdefault(m.note, []).append(tick)
            elif m.type in ("note_off", "note_on") and on.get(m.note):
                start = on[m.note].pop(0)
                notes.append((start * sec, tick * sec, m.note))
        if notes:
            tracks.append((name or "?", notes))
    return tracks, loop_end or max(e for (_, ns) in tracks for (_, e, _) in ns)


def windows(tracks, audio, rate, total, spans):
    """spans: [(始まり, 終わり)]。それぞれの窓の値の辞書の列。"""
    meter = pyloudnorm.Meter(rate)
    out = []
    pitched = [(n, ns) for (n, ns) in tracks if n != "drums"]
    melody = [x for (n, ns) in tracks if n in MELODY for x in ns]
    every = [x for (_, ns) in tracks for x in ns]
    for (a, b) in spans:
        i, j = int(a * rate), int(b * rate)
        piece = audio[i:j]
        row = {}
        row["大きさ"] = meter.integrated_loudness(piece) if j - i > 0.5 * rate else float("nan")
        row["層"] = sum(1 for (_, ns) in tracks if any(s < b and e > a for (s, e, _) in ns))
        sounding = sorted({p for (_, ns) in pitched for (s, e, p) in ns if s < b and e > a})
        row["音域"] = float(np.percentile(sounding, 95) - np.percentile(sounding, 5)) if sounding else 0.0
        starts = sorted({round(s, 2) for (s, e, p) in every if a <= s < b})
        row["刻み"] = len(starts) / (b - a)
        backing = sorted({round(s, 2) for (n, ns) in tracks if n not in MELODY for (s, e, p) in ns if a <= s < b})
        row["伴奏の刻み"] = len(backing) / (b - a)
        times = np.arange(a, b, 1 / 16)
        thick, lows = [], []
        for t in times:
            now = {p for (_, ns) in pitched for (s, e, p) in ns if s <= t < e}
            thick.append(len(now))
        row["和音の厚さ"] = float(np.mean(thick))
        for t in np.arange(a, b, 1 / 8):
            now = [p for (_, ns) in pitched for (s, e, p) in ns if s <= t < e]
            lows.append(min(now) % 12 if now else None)
        changes = sum(1 for x, y in zip(lows, lows[1:]) if x is not None and y is not None and x != y)
        row["和声の変わり"] = changes / (b - a)
        mid = (piece[:, 0] + piece[:, 1]) / 2
        side = (piece[:, 0] - piece[:, 1]) / 2
        row["広がり"] = 10 * np.log10((np.mean(side ** 2) + 1e-12) / (np.mean(mid ** 2) + 1e-12))
        mel = [p for (s, e, p) in melody if s < b and e > a]
        row["旋律の高さ"] = float(np.mean(mel)) if mel else float("nan")
        row["旋律の動き"] = float(max(mel) - min(mel)) if mel else 0.0
        # 旋律の速さ: 旋律の線（その時刻のいちばん上の音）が動いた幅の合計（半音 / 秒）。1/16 秒ごとに見る。
        tops = []
        for t in times:
            now = [p for (s, e, p) in melody if s <= t < e]
            if now:
                tops.append(max(now))
        row["旋律の速さ"] = float(np.sum(np.abs(np.diff(tops)))) / (b - a) if len(tops) > 1 else 0.0
        out.append(row)
    return out


KEYS = ["大きさ", "層", "音域", "刻み", "伴奏の刻み", "和音の厚さ", "広がり", "旋律の高さ", "旋律の動き", "旋律の速さ", "和声の変わり"]


def load(midi, sound):
    tracks, total = read(midi)
    audio, rate = soundfile.read(sound, always_2d=True)
    if audio.shape[1] == 1:
        audio = np.repeat(audio, 2, axis=1)
    total = min(total, len(audio) / rate)
    return tracks, audio, rate, total


def spread(values):
    v = np.array([x for x in values if not np.isnan(x)])
    return float(np.percentile(v, 90) - np.percentile(v, 10)), float(np.mean(np.abs(np.diff(v))))


def main():
    args = sys.argv[1:]
    if args and args[0] == "--compare":
        print("| 版 | " + " | ".join(f"{k}（幅 / 動き）" for k in KEYS) + " |")
        print("| --- |" + " --- |" * len(KEYS))
        for item in args[1:]:
            name, paths = item.split("=", 1)
            midi, sound = paths.split(",")
            tracks, audio, rate, total = load(midi, sound)
            spans = [(t, t + WINDOW) for t in np.arange(0, total - WINDOW + 1e-6, WINDOW)]
            rows = windows(tracks, audio, rate, total, spans)
            cells = []
            for k in KEYS:
                w, m = spread([r[k] for r in rows])
                cells.append(f"{w:.1f} / {m:.1f}")
            print(f"| {name} | " + " | ".join(cells) + " |")
        return
    if len(args) not in (2, 3):
        raise SystemExit(__doc__)
    tracks, audio, rate, total = load(args[0], args[1])
    if len(args) == 3:
        sections = [line.split() for line in open(args[2])]
        # 区切りの秒は小数 4 桁に丸めてあるので、終わりを 1 ms 縮める（次の区切りの頭の音を数えないように）。
        spans = [(float(a), float(b) - 0.001) for (a, b, *_r) in sections]
        labels = [f"{s[3]} {s[2]}" for s in sections]
    else:
        spans = [(t, t + WINDOW) for t in np.arange(0, total - WINDOW + 1e-6, WINDOW)]
        labels = [f"{a:.0f}〜{b:.0f} 秒" for (a, b) in spans]
    rows = windows(tracks, audio, rate, total, spans)
    for row, (a, b) in zip(rows, spans):
        k = max(1, round((b - a) / 2.7))
        subs = windows(tracks, audio, rate, total, [(a + (b - a) * i / k, a + (b - a) * (i + 1) / k) for i in range(k)])
        row["層"] = float(np.mean([r["層"] for r in subs]))
    whole = pyloudnorm.Meter(rate).integrated_loudness(audio[:int(total * rate)])
    print("| 区切り | " + " | ".join(KEYS) + " |")
    print("| --- |" + " --- |" * len(KEYS))
    rows = [dict(r, 大きさ=r["大きさ"] - whole) for r in rows]
    for label, r in zip(labels, rows):
        print(f"| {label} | {r['大きさ']:+.1f} LU | {r['層']:.1f} | {r['音域']:.0f} | {r['刻み']:.1f} | {r['伴奏の刻み']:.1f} | {r['和音の厚さ']:.1f} | "
              f"{r['広がり']:.1f} dB | {r['旋律の高さ']:.0f} | {r['旋律の動き']:.0f} | {r['旋律の速さ']:.1f} | {r['和声の変わり']:.1f} |")

    if len(args) == 3:
        check([s[2] for s in sections], rows)


CHECK = ["大きさ", "層", "音域", "伴奏の刻み", "和音の厚さ", "広がり"]


def check(modes, rows):
    """サビ（peak・peak2）が、どの物差しでもほかの区切りより上か。2 回目のサビ（peak2）が 1 回目（peak）以上か。"""
    # 締め（end。2 回目のサビの終わりの 1 小節の一撃）は、どちらにも入れない。
    peaks = [r for m, r in zip(modes, rows) if m in ("peak", "peak2")]
    others = [r for m, r in zip(modes, rows) if m not in ("peak", "peak2", "end")]
    if not peaks or not others:
        return
    print()
    print("| 物差し | サビのいちばん下 | ほかのいちばん上（区切り） | サビが上か | 1 回目 → 2 回目のサビ |")
    print("| --- | --- | --- | --- | --- |")
    for k in CHECK:
        low = min(r[k] for r in peaks)
        top_i = max(range(len(others)), key=lambda i: others[i][k])
        top_mode = [m for m in modes if m not in ("peak", "peak2", "end")][top_i]
        first = [r[k] for m, r in zip(modes, rows) if m == "peak"]
        second = [r[k] for m, r in zip(modes, rows) if m == "peak2"]
        # サビが何か所かに分かれている曲（「夏」）は、区切りの値の平均で比べる。
        a, b = (float(np.mean(first)), float(np.mean(second))) if first and second else (0.0, 0.0)
        step = f"{a:.1f} → {b:.1f}（{'上' if b >= a else '下'}）" if first and second else "—"
        print(f"| {k} | {low:.1f} | {others[top_i][k]:.1f}（{top_mode}） | {'○' if low > others[top_i][k] else '×'} | {step} |")


if __name__ == "__main__":
    main()
