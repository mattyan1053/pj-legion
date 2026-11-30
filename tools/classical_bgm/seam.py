#!/usr/bin/env python3
"""ループのつなぎ目（終わり -> 頭）が、ほかの小節の境目と区別できるかを測る（耳の代わりの物差し。README.md の「つなぎ目」）。

使い方: seam.py <音（ogg・wav。ループ 1 周ぶん）> <区切りのファイル（.sections）> [<拍子（既定 4）>] [--clip <書き出す WAV>]

人間の感想（Issue #46 の 11/30）は「リピートのつなぎ目がちょっと不自然」。耳では確かめられないので、
「つなぎ目が、曲の中のほかの小節の境目と比べて目立つか」を数にする。ループを 2 周つないだ音で、小節の境目ごとに、
境目の前と後ろの WINDOW 秒を比べる:

- 大きさの差: 短期ラウドネス（LUFS。後ろ − 前）。
- 低音の差: 200 Hz 未満の力の差（dB）。
- 明るさの差: 2 kHz 以上 ÷ 200 Hz 未満の差（dB）。
- 音色の差: 帯域ごとの力（対数。1/3 オクターブ）の形の差（両方の平均を引いてからの距離）。
- 和声の差: 12 の音の高さの力（クロマ）の距離（1 − 余弦）。前の拍の終わりと後ろの拍の頭（JUST 秒ずつ）。
- 刻みの差: 音の立ち上がり（スペクトルの増え分の山）の 1 秒あたりの数の差。

それぞれ、つなぎ目の値（絶対値）が、ほかの境目の中で何番目に大きいか（順位のパーセンタイル。100 なら いちばん目立つ）を出す。
「区別できない」の目安: どの物差しでも、つなぎ目がいちばん上（100）でなく、区切りの境目（役の変わる所）の幅に収まること。
--clip を付けると、つなぎ目の前後 CLIP 秒を WAV に書き出す（聴く人のため）。
"""
import sys

import numpy as np
import pyloudnorm
import soundfile

WINDOW = 2.0
JUST = 0.4
CLIP = 4.0


def bands(x, rate):
    """1/3 オクターブの帯域ごとの力（dB）。"""
    spec = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2
    freqs = np.fft.rfftfreq(len(x), 1 / rate)
    edges = 40 * 2 ** (np.arange(0, 28) / 3)
    return np.array([10 * np.log10(spec[(freqs >= a) & (freqs < b)].sum() + 1e-12) for a, b in zip(edges, edges[1:])]), spec, freqs


def chroma(x, rate):
    spec = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2
    freqs = np.fft.rfftfreq(len(x), 1 / rate)
    keep = (freqs > 55) & (freqs < 2000)
    pcs = np.round(12 * np.log2(freqs[keep] / 440.0)).astype(int) % 12
    out = np.zeros(12)
    np.add.at(out, pcs, spec[keep])
    return out / (np.linalg.norm(out) + 1e-12)


def onsets(x, rate):
    """スペクトルの増え分（23 ms ごと）の山の数。"""
    hop = 1024
    frames = [np.abs(np.fft.rfft(x[i:i + 2048] * np.hanning(2048))) for i in range(0, len(x) - 2048, hop)]
    if len(frames) < 3:
        return 0
    flux = np.array([np.sum(np.maximum(0, np.log1p(b) - np.log1p(a))) for a, b in zip(frames, frames[1:])])
    thr = np.median(flux) + 0.5 * np.std(flux)
    peaks = [i for i in range(1, len(flux) - 1) if flux[i] > thr and flux[i] >= flux[i - 1] and flux[i] >= flux[i + 1]]
    return len(peaks) / (len(x) / rate)


def features(audio, rate, t):
    """境目 t（秒）の前と後ろの差。"""
    meter = pyloudnorm.Meter(rate, block_size=0.4)
    w, j = int(WINDOW * rate), int(JUST * rate)
    i = int(t * rate)
    before, after = audio[i - w:i], audio[i:i + w]
    mb, ma = before.mean(axis=1), after.mean(axis=1)
    row = {}
    row["大きさ"] = meter.integrated_loudness(after) - meter.integrated_loudness(before)
    bb, spec_b, freqs = bands(mb, rate)
    ba, spec_a, _ = bands(ma, rate)

    def low_high(spec):
        return spec[freqs < 200].sum() + 1e-12, spec[freqs >= 2000].sum() + 1e-12
    lb, hb = low_high(spec_b)
    la, ha = low_high(spec_a)
    row["低音"] = 10 * np.log10(la / lb)
    row["明るさ"] = 10 * np.log10(ha / la) - 10 * np.log10(hb / lb)
    row["音色"] = float(np.sqrt(np.mean(((ba - ba.mean()) - (bb - bb.mean())) ** 2)))
    row["和声"] = float(1 - np.dot(chroma(audio[i - j:i].mean(axis=1), rate), chroma(audio[i:i + j].mean(axis=1), rate)))
    row["刻み"] = onsets(ma, rate) - onsets(mb, rate)
    return row


KEYS = ["大きさ", "低音", "明るさ", "音色", "和声", "刻み"]


def main():
    args = sys.argv[1:]
    clip = None
    if "--clip" in args:
        k = args.index("--clip")
        clip = args[k + 1]
        del args[k:k + 2]
    if len(args) not in (2, 3):
        raise SystemExit("使い方: seam.py <音> <.sections> [<拍子>] [--clip <WAV>]")
    audio, rate = soundfile.read(args[0], always_2d=True)
    beats = int(args[2]) if len(args) == 3 else 4
    sections = [line.split() for line in open(args[1]) if line.strip()]
    loop = len(audio) / rate
    total = float(sections[-1][1])
    bar = None
    # 区切りのファイルの小節の数から、1 小節の秒数を出す。
    bars = 0
    for (a, b, mode, rng) in sections:
        lo, hi = (int(x) for x in rng.split("-"))
        bars += hi - lo + 1
    bar = total / bars
    twice = np.vstack([audio, audio, audio])  # 2 周目の前後に余白（最後の小節の後ろの窓が 3 周目にかかる）
    edges = {float(a) for (a, b, mode, rng) in sections}  # 区切りの境目（役の変わる所）
    rows = []
    for k in range(bars):
        t = k * bar
        at = t + loop  # どの境目も 2 周目で見る（つなぎ目 = 2 周目の頭の前には、1 周目の終わりがある）
        kind = "つなぎ目" if k == 0 else ("区切り" if any(abs(t - e) < 1e-3 for e in edges) else "小節")
        rows.append((kind, t, features(twice, rate, at)))
    seam = rows[0][2]
    print(f"ループ {loop:.2f} 秒、{bars} 小節（1 小節 {bar:.3f} 秒、{beats} 拍）。境目の前後 {WINDOW:.0f} 秒ずつを比べる")
    print("| 物差し | つなぎ目 | 順位（全部の境目の中） | 区切りの境目の幅（絶対値） | 小節の境目の中央値（絶対値） |")
    print("| --- | --- | --- | --- | --- |")
    for key in KEYS:
        values = np.array([abs(r[key]) for (_, _, r) in rows])
        rank = 100.0 * np.mean(values[1:] < values[0])
        sect = [abs(r[key]) for (kind, _, r) in rows if kind == "区切り"]
        plain = [abs(r[key]) for (kind, _, r) in rows if kind == "小節"]
        print(f"| {key} | {seam[key]:+.2f} | {rank:.0f} | {min(sect):.2f}〜{max(sect):.2f} | {np.median(plain):.2f} |")
    if clip:
        n = int(CLIP * rate)
        soundfile.write(clip, np.vstack([audio[-n:], audio[:n]]), rate, subtype="PCM_16")
        env = [20 * np.log10(np.sqrt(np.mean(np.vstack([audio[-n:], audio[:n]])[s:s + rate // 4] ** 2)) + 1e-12)
               for s in range(0, 2 * n, rate // 4)]
        print("前後 4 秒の大きさ（0.25 秒ごと、dBFS RMS。| がつなぎ目）: "
              + " ".join(f"{v:.0f}" for v in env[:len(env) // 2]) + " | " + " ".join(f"{v:.0f}" for v in env[len(env) // 2:]))


if __name__ == "__main__":
    main()
