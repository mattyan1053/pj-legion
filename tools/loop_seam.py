#!/usr/bin/env python3
"""使い方: loop_seam.py <音（ogg・wav）>...（numpy・soundfile が要る）

ループのつなぎ目（終わり -> 頭）が、曲の中のほかの所（0.5 秒ごと）と比べて目立つか。小節の分からない曲用の簡易版。
出すもの: 頭 1 秒・終わり 1 秒の大きさ（中央値との差 dB）、つなぎ目の前後 0.5 秒の大きさの差と音色の差、それぞれの順位（%。100 = 曲の中でいちばん目立つ）、
つなぎ目の前後 0.25 秒の中の 20 ms の大きさの最小（中央値との差 dB。無音の間があると大きく下がる）。"""
import sys, numpy as np, soundfile
W = 0.5
def rms_db(x): return 10*np.log10(np.mean(x**2)+1e-12)
def shape(x, rate):
    s = np.abs(np.fft.rfft(x*np.hanning(len(x))))**2; f = np.fft.rfftfreq(len(x), 1/rate)
    e = 50*2**(np.arange(0, 25)/3)
    b = np.array([10*np.log10(s[(f>=a)&(f<c)].sum()+1e-12) for a, c in zip(e, e[1:])]); return b - b.mean()
def jump(x, i, rate):
    n = int(W*rate); a, b = x[i-n:i], x[i:i+n]
    return abs(rms_db(b)-rms_db(a)), float(np.linalg.norm(shape(b, rate)-shape(a, rate)))
for p in sys.argv[1:]:
    x, rate = soundfile.read(p); x = x.mean(axis=1) if x.ndim > 1 else x
    n = int(W*rate)
    frames = [rms_db(x[i:i+int(0.02*rate)]) for i in range(0, len(x)-int(0.02*rate), int(0.02*rate))]
    med = np.median(frames)
    loop = np.concatenate([x[-3*rate:], x[:3*rate]]); j = 3*rate
    sl, ss = jump(loop, j, rate)
    pts = range(n+rate, len(x)-n-rate, n)
    inner = np.array([jump(x, i, rate) for i in pts])
    rl = 100*np.mean(inner[:, 0] < sl); rs = 100*np.mean(inner[:, 1] < ss)
    q = int(0.25*rate); g = loop[j-q:j+q]
    gap = min(rms_db(g[k:k+int(0.02*rate)]) for k in range(0, len(g)-int(0.02*rate), int(0.01*rate))) - med
    head = rms_db(x[:rate]) - med; tail = rms_db(x[-rate:]) - med
    print(f"{p.split('/')[-1]:30s} 頭 {head:+5.1f} 終わり {tail:+5.1f} | 大きさの差 {sl:4.1f}dB({rl:3.0f}%) 音色の差 {ss:5.1f}({rs:3.0f}%) | 谷 {gap:+5.1f}dB")
