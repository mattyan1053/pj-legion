"""山と谷のある編曲（arrange.py の VERSIONS で "peak_arrangement" を持つ版。山1・山2・山3）。

新重（dark.py の暗重を tones.py の音色で鳴らした版）を土台にする。速さ（♩=88）・音色・暗さ・揺れ・動機の打ち方は新重と同じ。
人間の感想（Issue #46 の 11/29）は「山と谷がない。サビで盛り上がる感じがなく、ずっと同じテンション」。
新重を窓ごとに測ると、いちばん音が細かく・音域が広く・旋律が高いのは**入り**（独奏のトリルと高い弦）で、サビ（動機）はそれより下だった。
ここでは、ゲーム音楽の 1 周の型に並べ直し、区切りの役ごとに「鳴らす層・音域・刻み・和音の厚さ・左右の広がり」を変えて山を作る。
大きさだけで山を作らない（谷でも低音と拍は残す。大きさだけ下げた 3 回目は「軽く・明るく」なった）。

区切りの役（form の 3 つ目）:
- intro: 入り。チェロ・ヴィオラ・第 2 ヴァイオリンが 1 つずつ入る 8 分の刻み（原曲の頭）+ 低音と拍。独奏とリードは無し。
  山3 でない版は、2 小節目から低い弦の 8 分（根音と 5 度）も足す（谷を浅くする）。
  終わりの小節の後ろ 2 拍で、動機のリズムを低い層だけで打つ（予告）。
- solo: 独奏の主旋律（中くらい）。独奏 + 楽譜の和音 + 低い弦の 8 分 + 低音 + 拍。ギター・合唱・リードは無し。
- build: 溜め（「歯が鳴る」の 16 分の連打）。小節が進むごとに層を足す（ギター → 合唱とハイハット → 低い弦の 16 分とリード）。
  ホルンが小節ごとに 1 段ずつ上がる線を伸ばす。終わりの小節にタムのフィル。
- pre: サビの直前の 1 小節。薄くする（独奏と弦の 8 分、低音、スネアの連打がだんだん細かく）。終わりの半拍は全部止める（間）。
- peak: サビ（動機）。全部の層。旋律をリードとホルンの 2 つで重ねる。頭にシンバルと低音の一撃（ティンパニ・大太鼓・低い金管）。
  第 1 ヴァイオリンの 1 オクターブ上（弱く）とコントラバス（チェロの 1 オクターブ下）で、音域をいちばん広くする。
  合唱とパッドは動機の間も伸ばす（和音をいちばん厚く）。
- break: 抜き。独奏とチェロ（楽譜）と低音と拍だけ（山3 でない版は、低い弦の 8 分とパッドも残して谷を浅くする）。
- rise: 2 回目のサビへの溜め（独奏の上がっていく分散和音）。小節ごとに層を足し、終わりの半拍にフィル（spec["gap"] なら間）。
- peak2: 2 回目のサビ。peak に、合唱が旋律を歌う・第 1 ヴァイオリンの 1 オクターブ上の重ねを強く・小節ごとのシンバル・
  動機の「タンッ」にティンパニを足す。
  spec["lift"] 半音だけ調を上げる（山2）。
- end: 締め。1 拍目に全員で主和音を打ち、そのあとは低音とキックの 8 分だけで、ループの頭（入り）へ戻る。

spec["thick"]（山3）: サビにさらに層を足し（金管の和音の打ち込み、16 分のギター、1 回目のサビから小節ごとのシンバル、
2 回目のサビは 3 拍目にもシンバル）、谷をさらに薄くする（solo から楽譜の和音・パッド・低い弦を、pre から独奏の伴奏と弦を抜く。入りと抜きに低い弦とパッドを足さない）。
spec["gap"]（山3）: 2 回目のサビの前（rise の終わり）も、フィルでなく半拍の間にする。
spec["turn"]（山3・山4・夏）: ループのつなぎ目を直す（Issue #46 の 11/30「リピートのつなぎ目がちょっと不自然」）。
  締め（end）は、主和音の一撃のあとも、主和音を伸ばしたまま低い弦と低音の 8 分でだんだん薄くする（前は一撃のあと低音とキックだけ）。
  そのあとに戻り（turn）の 1 小節（3 拍子は 2 小節）を置く: 楽譜の音は使わず、もとの調の VI（長三和音）→ V（長三和音）を、入りと同じ薄さ（チェロと低い弦の 8 分、低音、パッド）で鳴らし、
  いちばん上の音は頭の主和音に含まれる 5 度の音を合唱で伸ばす（VI では長 7 度、V では根音）。V → 頭の主和音（入りのチェロの主音）で解決する。
  2 回目のサビの調を上げた版（山4）でも、戻りはもとの調のまま。上げた調の V ＝ もとの調の VI なので、上げた調の締めから半音ずつ下りて頭へ戻る。
  ループの終わりの所から、主和音をパッドと合唱で薄く 2 拍伸ばす（尾として頭に重なる。finish.py が尾を頭に重ねる）。
spec["tonic"]: 主音の高さの種類（0〜11。戻りの和音に使う）。
spec["major"]: 長調の曲（「春」「秋」）。足す和音の 3 度を楽譜から決め（短調の決め打ちの短 3 度にしない）、戻りは vi（短三和音）→ V にする。
  無ければ短調（「冬」「夏」）のまま（前と同じ音符）。
spec["motif"]: 動機の見つけ方。"dash"（既定。「冬」の「タッ タラララララ タンッ×4」。swell.motif_halves）か、
  "scale"（「夏」の頭の、全員が同じ音で下りる 16 分の音階。spec["motif_bars"] の元の小節）。
拍子（beats）は 4 か 3。3 拍子（「夏」）は、パッドを 1 小節に 1 つ、盛り上がりのスネアを 2・3 拍目にする（ほかの型は拍の数に合わせて縮める）。
"""
from arrange import CRASH, HAT, KICK, BASS_DRUM, SNARE, Score, Source, into_range
from dark import FLOOR_TOM, HAT_PEDAL, LOW_TOM, lead_line
from swell import motif_halves

TOM_HIGH, TOM_MID = 48, 45

# 役 -> (強さの始まり, 終わり)。強さは音の強さ（velocity）に掛ける（0.75〜1.0。層の数で山を作るので、強さの差は浅く）。
ENERGY = {"intro": (0.86, 0.9), "solo": (0.85, 0.85), "build": (0.82, 0.97), "pre": (0.8, 0.9), "peak": (1.0, 1.0),
          "break": (0.82, 0.82), "rise": (0.85, 0.97), "peak2": (1.0, 1.0), "end": (1.0, 1.0), "turn": (0.85, 0.85)}
PEAKS = ("peak", "peak2")


class LiftScore(Score):
    """区切りごとに、音の高さを半音いくつか上げる（打楽器を除く）。lifts: 出す小節 -> 半音。
    コントラバスは、E1 より下を 1 オクターブ上げる。"""

    def __init__(self, lifts, beats):
        super().__init__()
        self.lifts, self.beats = lifts, beats

    def add(self, layer, start, length, pitch, velocity):
        if layer != "drums":
            pitch += self.lifts.get(int(start // self.beats + 1e-9), 0)
        if layer == "contrabass" and pitch < 28:  # コントラバスのいちばん低い弦（E1）より下は、1 オクターブ上げる。
            pitch += 12
        super().add(layer, start, length, pitch, velocity)


def arrange_peak(parts, spec, beats):
    src = Source(parts, beats)
    thick = spec.get("thick", False)
    turn = spec.get("turn", False)
    pad_step = 2 if beats == 4 else beats  # パッドの長さ（拍）。3 拍子は 1 小節に 1 つ。
    backbeats = (1, 3) if beats == 4 else (1, 2)
    motif_kind = spec.get("motif", "dash")

    placed = []  # (出す小節, 元の小節, 役, 強さ, 区切りの中の進み 0〜1, 区切りの頭か, 区切りの終わりか)
    sections = []
    at = 0
    for (start, end, mode) in spec["form"]:
        lo, hi = ENERGY[mode]
        n = end - start
        for i, bar in enumerate(range(start, end)):
            p = i / (n - 1) if n > 1 else 1.0
            placed.append((at, bar, mode, lo + (hi - lo) * p, p, bar == start, bar == end - 1))
            at += 1
        sections.append((at - n, at, mode, (start, end)))
    total_bars = at
    lifts = {out: spec.get("lift", 0) for (out, bar, mode, *_r) in placed if mode == "peak2" or (mode == "end" and spec.get("lift"))}
    score = LiftScore(lifts, beats)

    # 動機の所: 出す小節 -> {始まりの拍: 長さ（拍）}。
    if motif_kind == "scale":
        motifs = {out: {0: beats} for (out, bar, mode, *_r) in placed if mode in PEAKS and bar in spec["motif_bars"]}
    else:
        motifs = {out: {h: 2 for h in motif_halves(src.bar_notes("violinone", bar))}
                  for (out, bar, mode, *_r) in placed if mode in PEAKS}
        motifs = {out: h for out, h in motifs.items() if h}

    def in_motif(out, off):
        return any(h <= off < h + span for (h, span) in motifs.get(out, {}).items())

    # 区切りの終わりの間（pre と、gap の版の rise）: その小節の 3.5 拍目からは何も鳴らさない。
    gaps = {out for (out, bar, mode, *_r, last) in placed if last and (mode == "pre" or (mode == "rise" and spec.get("gap")))}
    # フィル（build・rise の終わり）: 4 拍目は弦と低音の刻みを止めて、ドラムに任せる。
    fills = {out for (out, bar, mode, *_r, last) in placed if last and mode in ("build", "rise") and out not in gaps}

    def open_at(out, off):
        if out in gaps and off >= beats - 0.5 - 1e-6:
            return False
        if out in fills and off >= beats - 1 - 1e-6:
            return False
        return not in_motif(out, off)

    harmony = {}
    last = (None, [])
    for (out, bar, *_rest) in placed:
        for k in range(beats * 2):
            root, upper = src.harmony(bar * beats + k * 0.5)
            if root is None:
                root, upper = last
            else:
                last = (root, upper)
            harmony[(out, k * 0.5)] = (root, upper)
    first_root = next(r for (r, _) in harmony.values() if r is not None)
    # 戻り（turn。1 小節か、続けて何小節か）: もとの調の VI → V（どちらも長三和音）。前半が VI、後半が V
    # （4 拍子の 1 小節なら 2 拍ずつ。3 拍子は 1 小節が短いので 2 小節にして、1 小節ずつ）。
    tonic = spec.get("tonic", 0)
    major = spec.get("major", False)
    turn_outs = [out for (out, bar, mode, *_rest) in placed if mode == "turn"]
    turn_start = turn_outs[0] * beats if turn_outs else 0
    turn_split = (len(turn_outs) * beats) // 2

    def turn_chord(out, off):
        """戻りの小節の off 拍目の (根音, 和音の音)。"""
        at = out * beats + off - turn_start
        first_half = at < turn_split - 1e-6
        if major:  # 長調: vi（短三和音）→ V（長三和音）。
            root = (tonic + (9 if first_half else 7)) % 12 + 48
            return root, [root, root + (3 if first_half else 4), root + 7]
        root = (tonic + (8 if first_half else 7)) % 12 + 48
        return root, [root, root + 4, root + 7]

    for out in turn_outs:
        for k in range(beats * 2):
            harmony[(out, k * 0.5)] = turn_chord(out, k * 0.5)

    def root_at(out, off):
        root = harmony[(out, int(off * 2) / 2.0)][0]
        return first_root if root is None else root

    def dark_tones(out, off, low, high):
        root = root_at(out, off)
        pcs = {p % 12 for p in harmony[(out, int(off * 2) / 2.0)][1]}
        tones = [root, root + 7] + ([root + 3] if (root + 3) % 12 in pcs else [])
        if major and (root + 4) % 12 in pcs:
            tones.append(root + 4)
        return sorted({into_range(p, low, high) for p in tones})

    def g(level, floor=0.75):
        return floor + (1.0 - floor) * (level - 0.75) / 0.25 if level > 0.75 else floor

    # --- 楽譜の声（弦）---
    def strings(part, layer, vel, shift=0, modes=None, skip=()):
        for (out, bar, mode, level, p, first, end) in placed:
            if (modes and mode not in modes) or mode in skip or mode in ("end", "turn"):
                continue
            base = out * beats
            grid = 0.5 if mode in ("intro", "solo", "break", "pre") else 0.25
            for (off, length, n) in src.bar_notes(part, bar):
                if not open_at(out, off):
                    continue
                accent = 12 if abs(off - round(off)) < 1e-6 else 0
                v = vel * level
                if mode == "intro":
                    score.add(layer, base + off, min(length * 0.7, 0.35), n + shift, (vel - 8 + accent) * level)
                elif length > grid * 1.5:
                    k = 0
                    while k * grid < length - 1e-6:
                        o = off + k * grid
                        if open_at(out, o):
                            a = 12 if abs(o - round(o)) < 1e-6 else 0
                            score.add(layer, base + o, grid * 0.7, n + shift, (vel + a) * level)
                        k += 1
                else:
                    score.add(layer, base + off, min(length * 0.8, 0.4), n + shift, v + accent * level)

    upper_skip = ("break",) + (("solo", "pre") if thick else ())
    strings("violinone", "violin1", 94, skip=upper_skip)
    strings("violintwo", "violin2", 90, skip=upper_skip)
    strings("viola", "viola", 94, skip=upper_skip)
    strings("cello", "cello", 104, skip=("pre",) if thick else ())
    strings("violinone", "low_strings", 92, shift=-12, modes=("build", "peak", "peak2", "rise"))
    # 1 オクターブ上の重ね（サビ。音域をいちばん広くする。2 回目のサビは強く）。
    strings("violinone", "violin_hi", 74, shift=12, modes=("peak",))
    strings("violinone", "violin_hi", 90, shift=12, modes=("peak2",))
    # コントラバス（チェロの 1 オクターブ下。サビだけ。いちばん低い所まで広げる）。
    strings("cello", "contrabass", 104, shift=-12, modes=PEAKS)

    # --- 独奏 ---
    for (out, bar, mode, level, p, first, end) in placed:
        if mode in ("intro", "end", "turn"):
            continue
        notes = src.bar_notes("solo", bar)
        for b in range(beats):
            mine = [(o, l, n) for (o, l, n) in notes if b <= o < b + 1 and open_at(out, o)]
            trill = len(mine) > 8
            for (off, length, n) in mine:
                if trill:
                    vel = 76 * level
                else:
                    vel = (108 + (10 if off == int(off) else 0)) * g(level, 0.9)
                score.add("solo", out * beats + off, min(length, 2.0) * 0.95, n, vel)

    # --- リード（旋律の 1 オクターブ下）とホルン（旋律の高さのまま。サビで重ねる）---
    def lead(start, length, pitch, vel, horns=False, choir=None):
        """choir: None なら合唱は歌わない。数なら、合唱の強さをリードから下げる量（2 回目のサビだけ歌う）。"""
        q = pitch - 12
        while q > 79:
            q -= 12
        score.add("lead", start, length, q, vel)
        score.add("lead2", start, length, q, vel - 14)
        if horns:
            h = pitch
            while h > 77:
                h -= 12
            score.add("horns", start, length, h, vel - 4)
        if choir is not None:
            score.add("choir_lead", start, max(length, 0.24), into_range(pitch, 62, 79), vel - choir)

    held = None

    def flush():
        nonlocal held
        if held:
            lead(held[0], held[1] - held[0], held[2], held[3], horns=held[4])
            held = None

    for (out, bar, mode, level, p, first, end) in placed:
        base = out * beats
        if mode in ("intro", "solo", "break", "end", "turn") or (mode == "pre" and thick):
            flush()
            continue
        if mode == "build" and p < 0.6:
            flush()
            continue
        for (off, length, n) in lead_line(src, bar):
            if not open_at(out, off):
                flush()
                continue
            peak = mode in PEAKS
            if not peak and length <= 0.5:
                if held and held[2] == n and abs(held[1] - (base + off)) < 0.51 and base + off - held[0] < beats:
                    held[1] = base + off + length
                else:
                    flush()
                    held = [base + off, base + off + length, n, 92 + 14 * level, False]
            else:
                flush()
                vel = (102 + (14 if off == int(off) else 0)) * level
                ln = length * 0.9 if length > 0.5 else min(length * 0.85, 0.45)
                lead(base + off, ln, n, vel, horns=peak, choir=0 if mode == "peak2" else None)
    flush()

    # --- 上がっていく線（build: ホルンが小節ごとに、和音の音を 1 段ずつ上がる。C4 から D5 まで）---
    rising = None
    for (out, bar, mode, level, p, first, end) in placed:
        if mode != "build":
            rising = None
            continue
        pcs = sorted({x % 12 for x in harmony[(out, 0.0)][1]} | {root_at(out, 0) % 12})
        start = 60 if rising is None else rising + 1
        cand = [x for x in range(start, start + 12) if x % 12 in pcs]
        rising = min(cand[0] if cand else start, 74)
        length = beats - 1.1 if out in fills else beats - 0.1
        score.add("horns", out * beats, length, rising, 84 + 30 * p)

    # --- 低音: シンセベースの刻み + 太いシンセベース。どの役でも鳴らす（谷でも低音は残す）---
    for (out, bar, mode, level, p, first, end) in placed:
        base = out * beats
        if mode in ("end", "turn"):
            continue
        step = 0.25 if mode in PEAKS else 0.5
        for k in range(int(beats / step)):
            off = k * step
            if not open_at(out, off):
                continue
            q = into_range(root_at(out, off), 28, 39)
            offbeat = abs(off % 1 - 0.5) < 1e-6
            vel = (124 if off == 0 else 114 if off == int(off) else 100) * (0.92 if mode in PEAKS else 1.0)
            vel *= {"intro": 0.86, "break": 0.92, "pre": 0.9}.get(mode, 1.0)
            if mode in PEAKS and offbeat:
                score.add("synth_bass", base + off, step * 0.75, q + 12, vel)
            elif mode != "pre" or off % 1 == 0:
                score.add("synth_bass", base + off, step * 0.75, q, vel)
            if off % 0.5 == 0 and (mode != "pre" or off % 1 == 0):
                score.add("sub_bass", base + off, 0.4, q, vel)

    # --- 歪んだギター（build の途中から、サビ、rise の途中から）---
    for (out, bar, mode, level, p, first, end) in placed:
        base = out * beats
        if mode in PEAKS:
            if thick:
                pattern = [(k * 0.25, 0.16, 110 if k % 4 == 0 else 94) for k in range(beats * 4)]
            else:
                pattern = [(b + o, ln, v) for b in range(beats) for (o, ln, v) in ((0, 0.4, 110), (0.5, 0.18, 94), (0.75, 0.18, 94))]
        elif (mode == "build" and p >= 0.3) or (mode == "rise" and p >= 0.4):
            pattern = [(k * 0.5, 0.3, 108 if k % 2 == 0 else 92) for k in range(beats * 2)]
        else:
            continue
        for (off, ln, vel) in pattern:
            if not open_at(out, off):
                continue
            q = into_range(root_at(out, off), 40, 51)
            for x in ((q, q + 7, q + 12) if mode in PEAKS else (q, q + 7)):
                score.add("power", base + off, ln, x, vel * level)

    # --- 低い弦の刻み（独奏の所は 8 分、build と rise は 16 分。山3 でない版は、入りの 2 小節目からと抜きも 8 分で）---
    for (out, bar, mode, level, p, first, end) in placed:
        valley = not thick and (mode == "break" or (mode == "intro" and p > 0))
        if not valley and (mode not in ("solo", "build", "rise") or (mode == "build" and p < 0.6) or (thick and mode == "solo")):
            continue
        step = 0.5 if mode in ("solo", "intro", "break") else 0.25
        for k in range(int(beats / step)):
            off = k * step
            if not open_at(out, off):
                continue
            q = into_range(root_at(out, off), 41, 52)
            vel = (104 if off == int(off) else 86) * level * (0.9 if valley else 1.0)
            for x in (q, q + 7):
                score.add("low_strings", out * beats + off, step * 0.7, x, vel)

    # --- パッド: 合唱（低い所）と暖かいパッド。2 拍ごと。サビでは動機の間も伸ばす（和音をいちばん厚く）---
    for (out, bar, mode, level, p, first, end) in placed:
        if mode in ("intro", "pre", "end", "turn") or (mode == "break" and thick) or (mode == "solo" and thick):
            continue
        choir_on = mode in PEAKS or (mode == "build" and p >= 0.5) or (mode == "rise" and p >= 0.4)
        if mode in ("build", "rise") and not choir_on:
            continue
        for half in range(0, beats, pad_step):
            if not (open_at(out, half) or (mode in PEAKS and in_motif(out, half))):
                continue
            if choir_on:
                for q in dark_tones(out, half, 48, 60):
                    score.add("choir", out * beats + half, pad_step - 0.05, q, 84 + 16 * level)
            score.add("warm_pad", out * beats + half, pad_step - 0.05, into_range(root_at(out, half), 41, 52), 72 + 18 * level)

    # --- ドラム ---
    def drum(out, off, key, vel, force=False):
        if force or open_at(out, off):
            score.add("drums", out * beats + off, 0.2, key, vel)

    def kick(out, off, vel, force=False):
        drum(out, off, KICK, vel, force)
        drum(out, off, BASS_DRUM, vel - 8, force)

    def boom(out, off, root_out, vel=124):
        """一撃: シンバル・キックと大太鼓・ティンパニ・低い金管・太い低音。"""
        drum(out, off, CRASH, vel - 6, True)
        kick(out, off, vel, True)
        r = root_at(root_out, 0)
        score.add("timpani", out * beats + off, 0.9, into_range(r, 41, 52), vel)
        score.add("trombone", out * beats + off, 0.6, into_range(r, 36, 47), vel - 4)
        score.add("trombone", out * beats + off, 0.6, into_range(r, 36, 47) + 7, vel - 4)
        score.add("tuba", out * beats + off, 0.6, into_range(r, 29, 40), vel - 4)
        score.add("sub_bass", out * beats + off, 0.9, into_range(r, 28, 39), 127)

    for (out, bar, mode, level, p, first, end) in placed:
        if mode == "intro":
            for (off, vel) in (((0, 112), (2, 104), (2.5, 96)) if beats == 4 else ((0, 112), (1.5, 96), (2, 104))):
                kick(out, off, vel)
            for b in range(beats):
                drum(out, b, HAT_PEDAL, 52)
        elif mode in ("solo", "break"):
            if beats == 4:
                pattern = ((0, 120), (0.5, 92), (1.5, 104), (2.5, 108), (3, 100)) if mode == "solo" else ((0, 118), (1.5, 100), (2.5, 104))
            else:
                pattern = ((0, 120), (0.5, 92), (2, 104), (2.5, 100)) if mode == "solo" else ((0, 118), (2, 104))
            for (off, vel) in pattern:
                kick(out, off, vel)
            drum(out, 2 if beats == 4 else 1, SNARE, 112 if mode == "solo" else 104)
            for b in range(beats):
                drum(out, b, HAT_PEDAL, 58)
        elif mode in ("build", "rise"):
            kicks = ((0, 120), (0.75, 96), (1.5, 108), (2.5, 110), (3.25, 96)) if beats == 4 else ((0, 120), (0.75, 96), (1.5, 108), (2.25, 96))
            for (off, vel) in kicks:
                kick(out, off, vel)
            drum(out, 2 if beats == 4 else 1, SNARE, 108 + 16 * p)
            if p >= 0.3:
                for k in range(beats * 2):
                    drum(out, k * 0.5, HAT, (66 if k % 2 == 0 else 46) * g(level))
            if p >= 0.6:
                for (off, vel) in (((1, 96), (3, 102)) if beats == 4 else ((2, 100),)):
                    drum(out, off, SNARE, vel)
                for k in range(4):
                    drum(out, beats - 1 + k * 0.25, FLOOR_TOM, 84 + 8 * k)
        elif mode == "pre":
            # 8 分 → 16 分とだんだん細かく・強くなるスネア（終わりの半拍は間）。
            half = beats // 2
            times = [k * 0.5 for k in range(half * 2)] + [half + k * 0.25 for k in range(int((beats - 0.5 - half) / 0.25))]
            for i, off in enumerate(times):
                drum(out, off, SNARE, 78 + 46 * i / (len(times) - 1))
            kick(out, 0, 118)
        elif mode in PEAKS:
            for k in range(beats * 4):
                drum(out, k * 0.25, KICK, (116, 80, 96, 80)[k % 4])
                if k % 4 == 0:
                    drum(out, k * 0.25, BASS_DRUM, 100)
            for b in backbeats:
                drum(out, b, SNARE, 127)
                drum(out, b, LOW_TOM, 100)
            for k in range(beats * 2):
                drum(out, k * 0.5, HAT, 64 if k % 2 == 0 else 46)
            if mode == "peak2" or thick:
                drum(out, 0, CRASH, 110, True)  # 小節ごとのシンバル。
                if thick and mode == "peak2" and beats == 4:
                    drum(out, 2, CRASH, 100)

    # 区切りの頭の一撃（サビの頭・締めの頭）と、入りの頭（ループの頭）のシンバル。
    for (out, bar, mode, level, p, first, end) in placed:
        if first and mode in PEAKS:
            boom(out, 0, out)
        if first and mode == "end":
            boom(out, 0, out, 127)
            # 締め: 主和音を全員で 1 拍半、そのあとは低音とキックの 8 分で頭へ。
            r = root_at(out, 0)
            base = out * beats
            for q in dark_tones(out, 0, 48, 60):
                score.add("choir", base, beats - 0.1 if turn else 2.5, q, 110)
            for q in (into_range(r, 40, 51), into_range(r, 40, 51) + 7, into_range(r, 40, 51) + 12):
                score.add("power", base, 1.4, q, 112)
            for (layer, low, high) in (("violin1", 65, 77), ("violin2", 60, 72), ("viola", 53, 65), ("cello", 41, 53),
                                       ("low_strings", 36, 48), ("horns", 53, 65), ("lead", 53, 65), ("lead2", 53, 65)):
                for q in dark_tones(out, 0, low, high)[:2]:
                    score.add(layer, base, 1.4, q, 112)
            score.add("solo", base, 1.4, into_range(r, 65, 77), 110)
            if not turn:
                for k in range(4, 8):
                    off = k * 0.5
                    q = into_range(r, 28, 39)
                    score.add("synth_bass", base + off, 0.35, q, 100 + 4 * (k - 4))
                    score.add("sub_bass", base + off, 0.35, q, 100 + 4 * (k - 4))
                    kick(out, off, 96 + 6 * (k - 4), True)
                for (off, key, vel) in ((3, FLOOR_TOM, 96), (3.25, FLOOR_TOM, 100), (3.5, LOW_TOM, 104), (3.75, LOW_TOM, 110)):
                    drum(out, off, key, vel, True)
                continue
            # つなぎ目を直した版: 一撃のあとも主和音を伸ばし（合唱は上、パッド）、低い弦と低音の 8 分でだんだん弱く、戻りの小節へ渡す。
            score.add("warm_pad", base, beats - 0.05, into_range(r, 41, 52), 96)
            for k in range(3, beats * 2):
                off = k * 0.5
                fade = (k - 3) / max(1, beats * 2 - 4)
                q = into_range(r, 28, 39)
                score.add("synth_bass", base + off, 0.35, q, 108 - 12 * fade)
                score.add("sub_bass", base + off, 0.35, q, 104 - 12 * fade)
                for x in (into_range(r, 41, 52), into_range(r, 41, 52) + 7):
                    score.add("low_strings", base + off, 0.35, x, 100 - 16 * fade)
                score.add("cello", base + off, 0.3, into_range(r, 41, 52), 104 - 14 * fade)
            for (off, vel) in (((2, 108), (2.5, 96), (3, 100)) if beats == 4 else ((1.5, 104), (2, 98))):
                kick(out, off, vel, True)
            for b in range(1, beats):
                drum(out, b, HAT_PEDAL, 60, True)

    # 戻り（turn）: もとの調の VI → V を、入りと同じ薄さで。いちばん上は、頭の主和音の 5 度の音を伸ばす。
    for (out, bar, mode, level, p, first, end) in placed:
        if mode != "turn":
            continue
        base = out * beats
        # 頭の主和音の 5 度（VI では長 7 度、V では根音）を合唱で伸ばす。弦で伸ばすと、頭（低い刻み）より明るくなる。
        fifth = into_range(tonic + 7, 55, 66)
        score.add("choir", base, beats - 0.05, fifth, 80)
        cut = turn_start + turn_split - base
        for (o, length) in (((0, cut), (cut, beats - cut)) if 0 < cut < beats else ((0, beats),)):
            r, chord = turn_chord(out, o)
            for q in (into_range(r, 48, 59), into_range(r, 48, 59) + (chord[1] - chord[0]), into_range(r, 48, 59) + 7):
                score.add("warm_pad", base + o, length - 0.05, q, 76)
            for q in (into_range(r, 48, 59), into_range(r, 48, 59) + 7):
                score.add("choir", base + o, length - 0.05, q, 76)
        for k in range(beats * 2):
            off = k * 0.5
            r = root_at(out, off)
            accent = 10 if off == int(off) else 0
            score.add("cello", base + off, 0.3, into_range(r, 41, 52), 88 + accent)
            for x in (into_range(r, 36, 47), into_range(r, 36, 47) + 7):
                score.add("low_strings", base + off, 0.3, x, 76 + accent)
            score.add("synth_bass", base + off, 0.35, into_range(r, 28, 39), 96 + accent)
            if off == int(off):
                score.add("sub_bass", base + off, 0.4, into_range(r, 28, 39), 96)
        for (off, vel) in (((0, 108), (2, 100), (2.5, 92)) if beats == 4 else ((0, 108), (1.5, 92), (2, 100))):
            kick(out, off, vel, True)
        for b in range(beats):
            drum(out, b, HAT_PEDAL, 56, True)
        if out == turn_outs[-1]:
            for k in range(4):  # 頭への小さな呼び込み（弱いタムの 16 分）。
                drum(out, beats - 1 + k * 0.25, FLOOR_TOM, 60 + 5 * k, True)
    if turn:
        # ループの終わりから、頭の主和音を薄く 2 拍伸ばす（尾として頭に重なる）。
        end_at = total_bars * beats
        score.add("warm_pad", end_at, 2, into_range(tonic, 41, 52), 78)
        for q in (into_range(tonic, 48, 59), into_range(tonic, 48, 59) + 7):
            score.add("choir", end_at, 2, q, 70)

    # 入りの終わり: 動機のリズムを低い層だけで（予告）。後ろ 2 拍。
    if motif_kind == "scale":
        preview = [k * 0.25 for k in range(8)]
    else:
        preview = [0.0] + [0.25 + 0.125 * k for k in range(6)] + [1.0, 1.25, 1.5, 1.75]
    for (out, bar, mode, level, p, first, end) in placed:
        if mode != "intro" or not end:
            continue
        r = root_at(out, beats - 2)
        for rel in preview:
            t = beats - 2 + rel
            if motif_kind == "scale":
                strong = rel == int(rel)
                vel = 112 if strong else 84 + 20 * rel / 2
                ln = 0.13 if strong else 0.09
            else:
                vel = 112 if rel >= 1.0 or rel == 0 else 84 + 20 * (rel - 0.25) / 0.75
                ln = 0.13 if rel >= 1.0 or rel == 0 else 0.07
            score.add("synth_bass", out * beats + t, ln, into_range(r, 28, 39), vel)
            score.add("low_strings", out * beats + t, ln, into_range(r, 41, 52), vel - 6)
            drum(out, t, FLOOR_TOM if rel < 1.0 else LOW_TOM, vel - 8, True)
            if rel >= 1.0 or (motif_kind == "scale" and rel == int(rel)):
                kick(out, t, vel, True)

    # build と rise の終わり（フィルの小節）: 4 拍目を 16 分のタム → スネア。gap の小節は間の前まで。
    for out in fills:
        last_beat = beats - 1
        for (k, key) in enumerate((TOM_HIGH, TOM_HIGH, TOM_MID, TOM_MID, LOW_TOM, LOW_TOM, FLOOR_TOM, FLOOR_TOM)):
            drum(out, last_beat + k * 0.125, key, 96 + 4 * k, True)
        drum(out, last_beat, CRASH, 90, True)
        kick(out, last_beat, 118, True)
        r = root_at(out, last_beat)
        score.add("timpani", out * beats + last_beat, 1.0, into_range(r, 41, 52), 110)

    # --- 動機: 全部の層が同じリズムで、1 音ずつ区切って打つ（dark.py の strike_motif と同じ打ち方）---
    def strike_motif(out, bar, h, mode):
        base = out * beats
        root = root_at(out, h + 1)
        low_root = into_range(root, 28, 39)
        gtr = into_range(root, 40, 51)
        rhythm = [0.0] + [0.25 + 0.125 * k for k in range(6)] + [1.0, 1.25, 1.5, 1.75]
        thin_rhythm = [0.0, 0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75]

        def weight(rel):
            if rel >= 1.0:
                return 127, 0.13
            if rel == 0.0:
                return 120, 0.14
            return 92 + 24 * (rel - 0.25) / 0.75, 0.07

        voices = [("solo", "solo", 0), ("violinone", "violin1", 0), ("violinone", "low_strings", -12),
                  ("violintwo", "violin2", 0), ("viola", "viola", 0), ("cello", "cello", 0)]
        voices.append(("violinone", "violin_hi", 12))
        voices.append(("cello", "contrabass", -12))
        for part, layer, shift in voices:
            notes = [(o - h, l, n) for (o, l, n) in src.bar_notes(part, bar) if h <= o < h + 2]
            if not notes:
                continue
            for rel in rhythm:
                starts = sorted({o for (o, l, n) in notes if o <= rel + 1e-6})
                if not starts:
                    continue
                vel, ln = weight(rel)
                for (o, l, n) in notes:
                    if o == starts[-1]:
                        trim = 10 if layer == "solo" else (8 if mode == "peak2" else 24) if layer == "violin_hi" else 0
                        score.add(layer, base + h + rel, ln, n + shift, vel - trim)
        line = [(o - h, n) for (o, l, n) in lead_line(src, bar) if h <= o < h + 2]
        for rel in thin_rhythm:
            cur = [n for (o, n) in line if o <= rel + 1e-6]
            if cur:
                vel, _ = weight(rel)
                lead(base + h + rel, 0.13, cur[-1], vel, horns=True,
                     choir=0 if mode == "peak2" and rel in (0.0, 1.0, 1.25, 1.5, 1.75) else None)
        for rel in rhythm:
            vel, ln = weight(rel)
            t = base + h + rel
            score.add("synth_bass", t, ln, low_root, vel)
            if rel >= 1.0 or rel == 0.0:
                score.add("sub_bass", t, 0.2, low_root, vel)
                for q in (gtr, gtr + 7, gtr + 12):
                    score.add("power", t, 0.14, q, vel)
                kick(out, h + rel, 127, True)
                drum(out, h + rel, SNARE, 127 if rel >= 1.0 else 116, True)
                if rel >= 1.0:
                    drum(out, h + rel, FLOOR_TOM, 118, True)
                    for q in (into_range(root, 36, 47), into_range(root, 36, 47) + 7, into_range(root, 48, 59)):
                        score.add("trombone", t, 0.15, q, 120)
                    score.add("tuba", t, 0.15, into_range(root, 29, 40), 120)
                    if mode == "peak2" or thick:
                        score.add("timpani", t, 0.2, into_range(root, 41, 52), 100)
            else:
                score.add("power", t, ln, gtr, vel)
                score.add("power", t, ln, gtr + 7, vel - 10)
                kick(out, h + rel, vel, True)
                drum(out, h + rel, FLOOR_TOM if rel < 0.6 else LOW_TOM, vel, True)
        drum(out, h, HAT_PEDAL, 80, True)

    # 「夏」の動機（全員が同じ音で下りる 16 分の音階）: 楽譜の 16 分を全部の層で 1 音ずつ区切って打つ。
    # 拍の頭を強く（「タンッ」）、ほかは少し弱く短く。低音・ギター・低い金管は拍の頭、キックは 8 分ごと。
    def strike_scale(out, bar, mode):
        base = out * beats
        voices = [("solo", "solo", 0), ("violinone", "violin1", 0), ("violinone", "low_strings", -12),
                  ("violintwo", "violin2", 0), ("viola", "viola", 0), ("cello", "cello", 0),
                  ("violinone", "violin_hi", 12), ("cello", "contrabass", -12)]
        for part, layer, shift in voices:
            for (o, l, n) in src.bar_notes(part, bar):
                head = abs(o - round(o)) < 1e-6
                vel = 127 if head else 100 + 8 * (o % 1)
                trim = 10 if layer == "solo" else (8 if mode == "peak2" else 24) if layer == "violin_hi" else 0
                score.add(layer, base + o, 0.14 if head else 0.08, n + shift, vel - trim)
        for (o, l, n) in lead_line(src, bar):
            if abs(o * 2 - round(o * 2)) > 1e-6:
                continue
            head = abs(o - round(o)) < 1e-6
            lead(base + o, 0.2 if head else 0.13, n, 127 if head else 108, horns=True,
                 choir=0 if mode == "peak2" and head else None)
        for (o, l, n) in src.bar_notes("cello", bar):
            head = abs(o - round(o)) < 1e-6
            q = into_range(n, 28, 39)
            score.add("synth_bass", base + o, 0.12 if head else 0.08, q, 127 if head else 104)
            if head:
                score.add("sub_bass", base + o, 0.2, q, 127)
                g0 = into_range(n, 40, 51)
                for x in (g0, g0 + 7, g0 + 12):
                    score.add("power", base + o, 0.14, x, 127)
                for x in (into_range(n, 36, 47), into_range(n, 36, 47) + 7):
                    score.add("trombone", base + o, 0.15, x, 120)
                score.add("tuba", base + o, 0.15, into_range(n, 29, 40), 120)
                if mode == "peak2" or thick:
                    score.add("timpani", base + o, 0.2, into_range(n, 41, 52), 100)
        # 和音を伸ばす（同じ音の音階だけだと和音が薄い。冬のサビで合唱とパッドが動機の間も伸ばすのと同じ）。
        # 和音は小節の頭のチェロの音を根音に、主音なら短三和音、ほかは長三和音（短調の V）。
        first = src.bar_notes("cello", bar)
        if first:
            r = first[0][2]
            third = 3 if r % 12 == tonic % 12 else 4
            if major:
                # 長調: その小節の楽譜（全部のパート）に多く出るほうの 3 度。同じなら長 3 度。
                notes = [n for part in ("solo", "violinone", "violintwo", "viola", "cello") for n in src.bar_notes(part, bar)]
                count = {d: sum(1 for (*_x, pitch) in notes if (pitch - r) % 12 == d) for d in (3, 4)}
                third = 3 if count[3] > count[4] else 4
            for lo, hi, layer, vel in ((48, 59, "choir", 104), (60, 71, "choir", 96), (41, 52, "warm_pad", 96)):
                q = into_range(r, lo, hi)
                for x in ((q, q + third, q + 7) if layer == "choir" else (q,)):
                    score.add(layer, base, beats - 0.05, x, vel)
            score.add("horns", base, beats - 0.1, into_range(r + 7, 55, 66), 100)
            for b in range(beats):
                for x in (into_range(r, 48, 59), into_range(r, 48, 59) + third, into_range(r, 48, 59) + 7):
                    score.add("brass", base + b, 0.25, x, 116 if b == 0 else 104)
        for k in range(beats * 2):
            off = k * 0.5
            kick(out, off, 127 if off == int(off) else 108, True)
        for b in backbeats:
            drum(out, b, SNARE, 127, True)
        for k in range(beats * 4):
            if k % 2:
                drum(out, k * 0.25, FLOOR_TOM, 92, True)
        drum(out, 0, HAT_PEDAL, 80, True)

    for out, halves in motifs.items():
        (_, bar, mode, *_r) = placed[out]
        if motif_kind == "scale":
            strike_scale(out, bar, mode)
            continue
        for h in sorted(halves):
            strike_motif(out, bar, h, mode)

    # --- 濁り: サビと溜めの頭の 1 拍目に、低い金管の短 2 度 + 増 4 度（新重と同じ）---
    for (out, bar, mode, level, p, first, end) in placed:
        if not first or mode not in ("build", "rise") + PEAKS:
            continue
        root = root_at(out, 0)
        low = into_range(root, 43, 54)
        for q in (low, low + 1, low + 6):
            score.add("trombone", out * beats, 0.4, q, 122)
        score.add("viola", out * beats, 0.3, into_range(root, 60, 71) + 1, 112)

    # 山3: サビの間、金管の和音を 2 拍ごとに短く打つ（層を 1 つ足す）。
    if thick:
        for (out, bar, mode, level, p, first, end) in placed:
            if mode not in PEAKS:
                continue
            for half in range(0, beats, pad_step):
                if not open_at(out, half) or (first and half == 0):
                    continue
                for q in dark_tones(out, half, 48, 62):
                    score.add("brass", out * beats + half, 0.3, q, 112)

    # --- 揺れ（新重と同じ）---
    tempo = spec["tempo"]
    score.shape("lead", tempo, vibrato=16, swell=(0.78, 1.0, 0.86))
    score.shape("lead2", tempo, vibrato=12, swell=(0.78, 1.0, 0.86), detune=9, rate=5.1, phase=1.3)
    score.shape("solo", tempo, vibrato=10, swell=(0.84, 1.0, 0.9), rate=5.9)
    score.shape("horns", tempo, vibrato=8, swell=(0.7, 1.0, 0.85), rate=5.3, phase=0.7)
    score.shape("choir", tempo, vibrato=5, swell=(0.6, 1.0, 0.7), rate=4.6, min_seconds=0.5, delay=0.0)
    score.shape("warm_pad", tempo, vibrato=9, swell=(0.6, 1.0, 0.7), rate=4.3, phase=2.0, min_seconds=0.5, delay=0.0)

    return score, total_bars * beats, sections
