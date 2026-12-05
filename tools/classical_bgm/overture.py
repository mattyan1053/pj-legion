"""タイトルの序曲の編曲（arrange.py の VERSIONS で "overture_arrangement" を持つ版。docs/sound.md の「物語ごとの曲の設計」）。

人間の感想（Issue #46 の 12/5）「タイトルの曲はあんまりしっくりきてない……もーちょい序曲っぽいのがあればいいなあ」から。
戦いの曲（peak.py）の型（入り → 独奏 → 溜め → サビ……）とドラムをやめ、幕が上がる前の「静かに始まって、だんだん広がる」形にする。
楽器は戦いの曲・会話の曲と同じ組（tones.py の blend）から選ぶ（独奏ヴァイオリン・弦・チェロ・コントラバス・ホルン・金管・低い金管・
合唱・暖かいパッド・ティンパニ）。ドラムキットとシンセは使わない。

楽譜は管弦楽の総譜（*-midi.ly が、弦の 5 つの層のほかに、旋律の楽器（flute・oboe・horn・trumpet）と管の合奏（winds）・コントラバス（bass）の層も書く）。
form の要素は (始めの小節, 終わりの小節（含まない）, 役, 旋律の層)。旋律の層を省くと solo。

区切りの役（だんだん厚くする。どの役も、音は楽譜の長さのまま。区切りの終わりで切る）:
- chorale: 管のコラール。管の合奏（winds）の音を、高い所はホルン、低い所はトロンボーンとチューバで、そのまま伸ばす。弦は鳴らさない。
- thin: 薄い所。旋律（独奏ヴァイオリン）+ 内声の弦を弱く + チェロ + パッド。旋律が休む小節は、管の合奏の音を弱く伸ばす（ホルンとトロンボーン）。
- full: 厚い所。thin に、旋律の 1 オクターブ下のホルンと、コントラバス（楽譜のコントラバスの層。無ければチェロの 1 オクターブ下）を足す。
- grand: いちばん厚い所。full に、旋律の 1 オクターブ上の弦（violin_hi）と合唱の旋律、金管の和音（2 拍ごと）、チューバの根音、
  小節の頭のティンパニを足す。区切りの頭の 1 打は強く。
- turn: 戻り。楽譜の和音（その小節の頭）を、パッドと合唱とチェロで伸ばすだけ。ループの頭へ静かにつなぐ。
区切りの中で、強さを少しずつ上げる（RAMP。役ごとの始まりと終わり）。

spec の鍵: tempo（♩）、form、level（層ごとの強さの上書き）。
"""
from arrange import Score, Source, into_range
from quiet import held_notes

LEVEL = {"solo": 84, "inner": 62, "cello": 70, "contrabass": 66, "horns": 64, "violin_hi": 58, "choir_lead": 56,
         "brass": 60, "tuba": 62, "pad": 48, "choir": 46, "timpani": 70, "trombone": 64}
# 役 -> 区切りの中の強さの倍率（始まり, 終わり）。
RAMP = {"chorale": (0.62, 0.95), "thin": (0.72, 0.82), "full": (0.84, 0.94), "grand": (0.96, 1.06), "turn": (0.6, 0.55)}
INNER = (("violinone", "violin1"), ("violintwo", "violin2"), ("viola", "viola"))
LOW_PARTS = ("bass", "cello", "viola", "violintwo", "violinone", "winds")


def harmony(src, beat):
    """(根音, 和音の音の高さの組)。弦と管の合奏を合わせて見る（管だけのコラールでも和音が取れるように）。"""
    root = None
    for part in LOW_PARTS:
        if part in src.parts:
            low = src.sounding(part, beat)
            if low:
                root = min(low)
                break
    upper = set()
    for part in ("violinone", "violintwo", "viola", "cello", "winds"):
        if part in src.parts:
            upper.update(src.sounding(part, beat))
    return root, sorted(upper)


def arrange_overture(parts, spec, beats):
    src = Source(parts, beats)
    level = dict(LEVEL, **spec.get("level", {}))
    score = Score()
    sections = []
    at = 0
    for entry in spec["form"]:
        start, end, mode = entry[:3]
        melody = entry[3] if len(entry) > 3 else "solo"
        n = end - start
        r0, r1 = RAMP[mode]
        for i, bar in enumerate(range(start, end)):
            out = (at + i) * beats
            k = r0 + (r1 - r0) * (i / max(1, n - 1))

            def put(layer, start_beat, length, pitch, base):
                score.add(layer, start_beat, length, pitch, base * k)

            if mode == "turn":
                root, upper = harmony(src, bar * beats)
                if root is not None:
                    put("cello", out, beats - 0.1, into_range(root, 36, 50), level["cello"])
                    for q in sorted({into_range(p, 55, 70) for p in upper})[:4]:
                        put("warm_pad", out, beats - 0.1, q, level["pad"] + 6)
                        put("choir", out, beats - 0.1, q, level["choir"])
                continue
            if mode == "chorale":
                for (off, length, pitch) in held_notes(src, "winds", bar, end):
                    if pitch >= 60:
                        put("horns", out + off, length, pitch, level["horns"])
                    elif pitch >= 41:
                        put("trombone", out + off, length, pitch, level["trombone"])
                    else:
                        put("tuba", out + off, length, into_range(pitch, 28, 46), level["tuba"])
            else:
                big = mode in ("full", "grand")
                # 旋律
                for (off, length, pitch) in held_notes(src, melody, bar, end):
                    p = into_range(pitch, 55, 91)
                    put("solo", out + off, length, p, level["solo"] - (0 if big else 6))
                    if big:
                        put("horns", out + off, length, into_range(p - 12, 50, 72), level["horns"])
                    if mode == "grand":
                        put("violin_hi", out + off, length, into_range(p + 12, 72, 96), level["violin_hi"])
                        put("choir_lead", out + off, length, into_range(p, 60, 79), level["choir_lead"])
                # 旋律が休む小節は、管の合奏の音を弱く伸ばす（序奏の間で、曲が途切れて聞こえないように）
                if not held_notes(src, melody, bar, end) and "winds" in src.parts:
                    for (off, length, pitch) in held_notes(src, "winds", bar, end):
                        put("horns" if pitch >= 52 else "trombone", out + off, length, pitch, level["horns"] - 10)
                # 内声
                for (part, layer) in INNER:
                    if part == melody:
                        continue
                    for (off, length, pitch) in held_notes(src, part, bar, end):
                        put(layer, out + off, length, pitch, level["inner"] - (0 if big else 8))
                # 低い弦
                for (off, length, pitch) in held_notes(src, "cello", bar, end):
                    if melody == "cello":
                        break
                    put("cello", out + off, length, pitch, level["cello"] - (0 if big else 6))
                if big:
                    bass_part = "bass" if "bass" in src.parts else "cello"
                    for (off, length, pitch) in held_notes(src, bass_part, bar, end):
                        put("contrabass", out + off, length, into_range(pitch - (12 if bass_part == "cello" else 0), 28, 52),
                            level["contrabass"])
            # パッドと、いちばん厚い所の金管・合唱・ティンパニ（2 拍ごとの和音）
            step = 2 if beats % 2 == 0 else beats
            for half in range(0, beats, step):
                root, upper = harmony(src, bar * beats + half)
                if root is None:
                    continue
                for q in sorted({into_range(p, 52, 67) for p in upper + [root]})[:4]:
                    put("warm_pad", out + half, step - 0.05, q, level["pad"])
                if mode == "grand":
                    for q in sorted({into_range(p, 55, 72) for p in upper})[:3]:
                        put("brass", out + half, step - 0.1, q, level["brass"])
                        put("choir", out + half, step - 0.05, q, level["choir"])
                    put("tuba", out + half, step - 0.1, into_range(root, 28, 43), level["tuba"])
                    if half == 0:
                        first = i == 0
                        put("timpani", out, 0.6, into_range(root, 38, 50), level["timpani"] + (18 if first else 0))
        sections.append((at, at + n, mode, (start, end)))
        at += n

    tempo = spec["tempo"]
    score.shape("solo", tempo, vibrato=12, swell=(0.8, 1.0, 0.86), rate=5.4)
    score.shape("horns", tempo, vibrato=7, swell=(0.6, 1.0, 0.8), rate=5.0, phase=0.7)
    score.shape("choir_lead", tempo, vibrato=6, swell=(0.6, 1.0, 0.8), rate=4.6, phase=1.1)
    score.shape("choir", tempo, vibrato=5, swell=(0.6, 1.0, 0.7), rate=4.6, min_seconds=0.5, delay=0.0)
    score.shape("warm_pad", tempo, vibrato=8, swell=(0.6, 1.0, 0.7), rate=4.3, phase=2.0, min_seconds=0.5, delay=0.0)
    score.shape("violin1", tempo, vibrato=6, swell=(0.75, 1.0, 0.85), rate=5.2, phase=0.4)
    score.shape("violin_hi", tempo, vibrato=8, swell=(0.7, 1.0, 0.85), rate=5.3, phase=0.9)
    return score, at * beats, sections
