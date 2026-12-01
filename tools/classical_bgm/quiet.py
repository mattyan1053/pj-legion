"""会話の場面の静かな編曲（arrange.py の VERSIONS で "quiet_arrangement" を持つ版。docs/sound.md の「会話の曲」）。

戦いの曲（peak.py）と同じ楽譜の読み方・同じ音色の組（tones.py の blend）で、会話の後ろで鳴らす曲を作る。
人間の方針（Issue #46 の 12/1）「アレンジはゲーム全体を通して似たような楽器を使う」に合わせ、楽器は戦いの曲の組から選ぶ
（独奏ヴァイオリン・弦の合奏・チェロ・コントラバス・ホルン・合唱・暖かいパッド。弦のピッツィカートだけ足した。同じ MuseScore_General の音）。
違いは、層を少なく・テンポを遅く・打楽器を使わない（緊迫の曲だけ、ティンパニを小節の頭にごく弱く）・刻み直さない（楽譜の長さのまま）こと。

区切りの役（form の 3 つ目）:
- thin: 薄い所。旋律（独奏）+ 低い弦（チェロ）+ 内声を弱く + パッド。
- full: 厚い所。thin に、コントラバス（チェロの 1 オクターブ下）と、旋律の 1 オクターブ下のホルン（または合唱）を足す。
- どの役も、音は楽譜の長さのまま（タイで小節をまたぐ音も。区切りの終わりで切る。held_notes）。
- turn: 戻り。楽譜の和音（その小節の頭の和音）を伸ばすだけ（パッドと低い弦）。ループの頭へ静かにつなぐ。

spec の鍵:
- tempo: ♩ の速さ。会話の曲は戦いの曲（♩=88〜144）よりずっと遅く（♩=44〜72）。
- inner: 内声（第 1・第 2 ヴァイオリン・ヴィオラ）を鳴らす楽器。"strings"（既定。弦の合奏）、"pizz"（ピッツィカート。「冬」第 2 楽章の伴奏）。
- piano: ピアノの楽譜（左右の手を層に当てた。*-midi.ly）。第 2 ヴァイオリンとヴィオラの層は、第 1 ヴァイオリンとチェロの層の写しなので鳴らさない。
- quartet: 四重奏の楽譜（独奏の層に第 1 ヴァイオリンを当てた。*-midi.ly）。第 1 ヴァイオリンの層は鳴らさない。
- double: 厚い所で旋律に重ねる楽器（"horns" か "choir_lead"。None で重ねない）。
- pad: 小節ごとの和音を伸ばす楽器（"warm_pad" か "choir"）。
- pulse: 真なら、小節の頭にティンパニの弱い一打（緊迫の曲）。
- arp: 真なら、和音を 8 分の分散和音でピッツィカートに弾かせる（伸ばす和音だけの楽譜。「秋」第 2 楽章。原曲はチェンバロが分散和音を即興する）。
- level: 層ごとの強さ（velocity）の上書き。
"""
from arrange import Score, Source, into_range

LEVEL = {"solo": 80, "inner": 60, "cello": 68, "contrabass": 64, "double": 54, "pad": 46, "arp": 58, "timpani": 50}
INNER = (("violinone", "violin1"), ("violintwo", "violin2"), ("viola", "viola"))


def held_notes(src, part, bar, until):
    """小節 bar に頭のある音: [(小節の中の拍, 長さ, 高さ)]。長さは楽譜のまま（小節をまたいで伸ばす音も）で、区切りの終わり（小節 until の頭）で切る。
    Source.bar_notes は小節の終わりで切るので、タイで次の小節へ伸ばす音が、次の小節では休みになってしまう。"""
    lo, hi = bar * src.beats, until * src.beats
    return [(s - lo, min(e, hi) - s, n) for (s, e, n) in src.parts[part] if lo <= s < lo + src.beats]


def arrange_quiet(parts, spec, beats):
    src = Source(parts, beats)
    level = dict(LEVEL, **spec.get("level", {}))
    piano = spec.get("piano", False)
    inner_kind = spec.get("inner", "strings")
    double = spec.get("double", "horns")
    pad = spec.get("pad", "warm_pad")
    solo_from = "solo"
    score = Score()

    sections = []
    at = 0
    for (start, end, mode) in spec["form"]:
        n = end - start
        for i, bar in enumerate(range(start, end)):
            out = (at + i) * beats
            full = mode == "full"
            if mode == "turn":
                root, upper = src.harmony(bar * beats)
                if root is not None:
                    score.add("cello", out, beats - 0.1, into_range(root, 36, 50), level["cello"])
                    for q in sorted({into_range(p, 55, 70) for p in upper})[:4]:
                        score.add(pad, out, beats - 0.1, q, level["pad"] + 6)
                continue
            # 旋律
            for (off, length, pitch) in held_notes(src, solo_from, bar, end):
                score.add("solo", out + off, length, pitch, level["solo"] if full else level["solo"] - 6)
                if full and double:
                    score.add(double, out + off, length, into_range(pitch - 12, 48, 72), level["double"])
            # 内声
            for (part, layer) in INNER:
                if piano and part != "violinone":
                    continue
                if spec.get("quartet") and part == "violinone":
                    continue  # 四重奏は独奏の層が第 1 ヴァイオリン（*-midi.ly）。同じ線を弦の合奏で重ねない
                name = "pizz" if inner_kind == "pizz" and part != "viola" else layer
                for (off, length, pitch) in held_notes(src, part, bar, end):
                    v = level["inner"] if full else level["inner"] - 8
                    score.add(name, out + off, min(length, 0.45) if name == "pizz" else length, pitch, v)
            # 低い弦
            for (off, length, pitch) in held_notes(src, "cello", bar, end):
                score.add("cello", out + off, length, pitch, level["cello"] if full else level["cello"] - 6)
                if full:
                    score.add("contrabass", out + off, length, pitch - 12, level["contrabass"])
            # パッド（小節の頭の和音を、2 拍ごと（3 拍子は 1 小節）に伸ばす）
            step = 2 if beats % 2 == 0 else beats
            for half in range(0, beats, step):
                root, upper = src.harmony(bar * beats + half)
                if root is None:
                    continue
                for q in sorted({into_range(p, 52, 67) for p in upper + [root]})[:4]:
                    score.add(pad, out + half, step - 0.05, q, level["pad"])
                if spec.get("arp"):
                    tones = sorted({into_range(p, 55, 74) for p in upper + [root]})
                    for k in range(step * 2):
                        score.add("pizz", out + half + k * 0.5, 0.4, tones[k % len(tones)], level["arp"] - (6 if k % 2 else 0))
            if spec.get("pulse"):
                root, _ = src.harmony(bar * beats)
                if root is not None:
                    score.add("timpani", out, 0.5, into_range(root, 38, 50), level["timpani"] + (6 if full else 0))
        sections.append((at, at + n, mode, (start, end)))
        at += n

    tempo = spec["tempo"]
    score.shape("solo", tempo, vibrato=12, swell=(0.8, 1.0, 0.86), rate=5.4)
    score.shape("horns", tempo, vibrato=7, swell=(0.6, 1.0, 0.8), rate=5.0, phase=0.7)
    score.shape("choir_lead", tempo, vibrato=6, swell=(0.6, 1.0, 0.8), rate=4.6, phase=1.1)
    score.shape("choir", tempo, vibrato=5, swell=(0.6, 1.0, 0.7), rate=4.6, min_seconds=0.5, delay=0.0)
    score.shape("warm_pad", tempo, vibrato=8, swell=(0.6, 1.0, 0.7), rate=4.3, phase=2.0, min_seconds=0.5, delay=0.0)
    score.shape("violin1", tempo, vibrato=6, swell=(0.75, 1.0, 0.85), rate=5.2, phase=0.4)
    return score, at * beats, sections
