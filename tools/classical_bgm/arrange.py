#!/usr/bin/env python3
"""楽譜の MIDI（パートごと。LilyPond の書き出し）を、戦闘曲の型に組み直した MIDI にする。

使い方: arrange.py <楽譜の MIDI> <版の名前> <書き出す MIDI>
版は VERSIONS。手順の全体は build.sh と README.md。緩急つきの版（"wave"）の中身は swell.py。ここは前の版（電2・重・夏）の作り。

原曲の流れを頭から追わない。楽譜から強い所（同音の刻みの合奏、独奏の速い走句、終わりの総奏）を小節の単位で切り出し、
並べ直して（繰り返しも可）、その上に戦闘曲の型の層を足す。

- 楽譜の MIDI は、トラックの名前でパートを見分ける（solo / violinone / violintwo / viola / cello）。
- 和声は拍ごとに楽譜から取る: 根音 = チェロ（休みならほかの下の声）のいちばん低い音、和音 = 独奏を除く声の音。
- 足す層（どれも楽譜の和声と音から機械的に作る）:
  - bass: 根音のオスティナート（4 分・8 分・16 分・オクターブの跳ね）。シンセベース／エレキベース／コントラバス／チューバ。
  - timpani: 根音を拍で。区切りの前に連打。
  - drums: 打楽器（チャンネル 10）。orchestra（大太鼓・スネア・シンバル）か kit（ドラムキット）。
  - stabs: 金管の和音の短い打ち込み（決まった拍の型で）。
  - pad: 和音の持続（シンセのパッド・合唱）。小節の頭で鳴らし直す。
  - lead: 独奏の走句を別の楽器で重ねる（トリルの続く小節は第 1 ヴァイオリンの線を重ねる）。
  - power: 根音と 5 度の刻み（歪んだギター）。
- 弦は短く切る（伸ばす音は、刻みの細かさ grid で刻み直す）。弱い所を作らない（どの小節も f）。
- 区切り（section）ごとに level（1〜3）を持ち、上がるほど打楽器と打ち込みが細かくなる（積み上げ）。
- dark（濁り）: 区切りの頭の小節で、低音の 8 分の裏を根音の半音上にし（短 2 度のぶつかり）、1 拍目の打ち込みに
  金管の短 2 度のクラスターと増 4 度、弦の高い短 2 度を足す。原曲の和声はそのまま残す。
- hits（ダダダンッ。前の版の電2 だけ。緩急つきの版の強打は swell.py）: 区切りの終わりの小節の後ろ 2 拍を、総奏の短く切った 16 分 3 つ + 強打 1 つにし、強打のあとは無音（溜め）。
  和音は、次の区切りの頭の根音の半音下に立てた減七（次の頭へ解決する）。ループの継ぎ目（最後の区切りの終わり）も同じ。
"""
import math
import sys

import mido

PARTS = ["solo", "violinone", "violintwo", "viola", "cello"]
# 管弦楽の総譜から作る版（overture.py）だけが読む層。無くてもよい（旋律の楽器・管の合奏・コントラバス）。
EXTRA_PARTS = ["bass", "winds", "flute", "horn", "trumpet"]
OUT_TPB = 480
DRUM_CH = 9

# GM の音色の番号（0 始まり）。
VIOLIN, VIOLA, CELLO, CONTRABASS, TIMPANI, STRINGS = 40, 41, 42, 43, 47, 48
SYNTH_STRINGS, CHOIR, TRUMPET, TROMBONE, TUBA, HORN, BRASS = 50, 52, 56, 57, 58, 60, 61
FINGER_BASS, SYNTH_BASS, SYNTH_BASS_2, DIST_GUITAR = 33, 38, 39, 30
FLUTE, PICCOLO, SAW_LEAD, POLY_PAD, WARM_PAD, SYNTH_BRASS = 73, 72, 81, 90, 89, 62
PIZZ = 45

# 打楽器（GM のキーの番号）。
KICK, BASS_DRUM, SNARE, SNARE2, HAT, HAT_OPEN, CRASH, CRASH2, RIDE = 36, 35, 38, 40, 42, 46, 49, 57, 51
TOMS = [50, 48, 47, 45, 43, 41]

PIECES = {
    # ヴィヴァルディ「冬」第 1 楽章（ヘ短調、4/4）。
    "winter1": {"beats": 4},
    # ヴィヴァルディ「夏」第 3 楽章 Presto（ト短調、3/4）。
    "summer3": {"beats": 3},
    # ヴィヴァルディ「春」第 1 楽章（ホ長調、4/4）。頭に 8 分の弱起がある（pickup: 弱起の拍の数）。
    "spring1": {"beats": 4, "pickup": 0.5},
    # ヴィヴァルディ「秋」第 1 楽章（ヘ長調、4/4。村人の踊りと歌）。
    "autumn1": {"beats": 4},
    # ベートーヴェン「運命」第 1 楽章（ハ短調、2/4）。2/4 の 2 小節を 1 つの小節（4 拍）として扱う。
    # 頭の「タタタター」が 2 小節目から始まる句にそろうよう、1 小節（2 拍）ずらす（pickup 2: 小節 k = 楽譜の 2k・2k+1 小節目）。
    "fate1": {"beats": 4, "pickup": 2},
    # モーツァルト「アイネ・クライネ・ナハトムジーク」第 1 楽章（ト長調、4/4。提示部をくり返して書き出した楽譜の小節の番号）。
    "kleine1": {"beats": 4},
    # ムソルグスキー「禿山の一夜」（チェルノフのピアノ編。ニ短調、2/2 を 4 拍で）。右手と左手を弦の層に分けて当てる（nobm1-midi.ly）。
    "nobm1": {"beats": 4},
    # ヴィヴァルディ「秋」第 3 楽章（ヘ長調、3/8。狩り）。3/8 の 2 小節を 1 つの小節（3 拍）として扱う。
    "autumn3": {"beats": 3},
    # ベートーヴェン 弦楽四重奏曲 作品 18-4 第 1 楽章（ハ短調、4/4。頭に 4 分の弱起）。
    "q18": {"beats": 4, "pickup": 1},
    # ---- 会話の静かな編曲（quiet.py）の楽譜 ----
    # ヴィヴァルディ「冬」第 2 楽章 Largo（変ホ長調、4/4。暖炉のそばの静かな日）。
    "winter2": {"beats": 4},
    # ヴィヴァルディ「秋」第 2 楽章 Adagio molto（ニ短調、3/4。眠る酔った人。弦が弱音器で和音を伸ばす）。
    "autumn2": {"beats": 3},
    # ヴィヴァルディ「夏」第 2 楽章 Adagio – Presto（ト短調、4/4。雷と虫に怯えて休めない）。
    "summer2": {"beats": 4},
    # ヴィヴァルディ「春」第 3 楽章 Danza pastorale（ホ長調、12/8。1 小節を 4 分の 6 拍として扱う）。
    "spring3": {"beats": 6},
    # ヴィヴァルディ 作品 3 第 6 番 第 2 楽章 Largo（ニ短調、4/4）。
    "op3": {"beats": 4},
    # モーツァルト 弦楽四重奏曲 K.421 第 1 楽章（ニ短調、4/4）。
    "k421": {"beats": 4},
    # モーツァルト「アイネ・クライネ・ナハトムジーク」第 2 楽章 Romanze（ハ長調、2/2 を 4 拍で。頭に 2 拍の弱起）。
    "k525-2": {"beats": 4, "pickup": 2},
    # 同 第 3 楽章 Menuetto（ト長調、3/4。頭に 1 拍の弱起）。
    "k525-3": {"beats": 3, "pickup": 1},
    # ベートーヴェン「月光」第 1 楽章（嬰ハ短調、2/2 を 4 拍で）。
    "moonlight": {"beats": 4},
    # ベートーヴェン「悲愴」第 2 楽章 Adagio cantabile（変イ長調、2/4。2/4 の 2 小節を 1 つの小節として扱う）。
    "pathetique": {"beats": 4},
    # ---- 段 4 の 2 つ目（相手の主題の残り）の楽譜 ----
    # グリーグ「山の魔王の宮殿にて」（ロ短調、4/4。ピアノ編）。
    "mountainking": {"beats": 4},
    # シューベルト「魔王」D.328（ト短調、4/4。歌とピアノ）。
    "erlkonig": {"beats": 4},
    # チャイコフスキー「木の兵隊の行進」作品 39-5（ニ長調、2/4。2 小節を 1 つの小節として扱う）。
    "woodensoldiers": {"beats": 4},
    # ベートーヴェン「コリオラン」序曲 作品 62（ハ短調、4/4）。
    "coriolan": {"beats": 4},
    # ---- 段 4 の 3 つ目（タイトル・選ぶ画面・決着）の楽譜。ムソルグスキー「展覧会の絵」（ピアノ）----
    # 第 10 曲「キエフの大門」の Allegro の所（変ホ長調、2/2 を 4 拍で）。
    "gate": {"beats": 4},
    # 頭の「プロムナード」（変ロ長調）。5/4 と 6/4 が交互なので、2 小節（11 拍）を 1 つの小節として扱う。
    "promenade": {"beats": 11},
    # 第 8 曲「カタコンベ」（ロ短調、3/4）。
    "catacombae": {"beats": 3},
    # ---- タイトルの序曲の候補（overture.py）。ドヴォルザーク 交響曲第 9 番「新世界より」（管弦楽の総譜。newworld/）----
    # 第 2 楽章 Largo（変ニ長調、4/4）。頭の 4 小節は管のコラール、7 小節目からイングリッシュホルンの主題。
    "nw_largo": {"beats": 4},
    # 第 1 楽章。Adagio の序奏（ホ短調、4/8 を原稿が 4/4 に書き直したもの）23 小節と、Allegro molto（2/4。2 小節を 1 つの小節として扱う）。
    "nw_adagio": {"beats": 4},
    # 第 4 楽章 Allegro con fuoco（ホ短調、4/4）。
    "nw_finale": {"beats": 4},
}


def shift_pickup(parts, piece):
    """弱起のある楽譜は、音を後ろへずらして、小節 0 を弱起だけの小節、小節 1 を最初の小節にする（小節の境目を楽譜とそろえる）。"""
    info = PIECES[piece]
    pickup = info.get("pickup", 0)
    if not pickup:
        return parts
    move = info["beats"] - pickup
    return {name: [(a + move, b + move, pitch) for (a, b, pitch) in notes] for name, notes in parts.items()}

# 版。form は鳴らす区切りの並び: (始めの小節, 終わりの小節（含まない）, level)。小節は 0 始まり。並びの終わりから頭へループする。
# layers は層の名前 -> 楽器（CHANNELS の名前）や型。
VERSIONS = {}
VERSIONS.update({
    # (b2) DTM 調（前の「電2」）: ドラムキット、太いシンセベースの 16 分、歪んだギターの刻み、シンセのパッドとリードを弦に重ねる。
    # 濁り（dark）と「ダダダンッ」（hits）つき。比べ用に残す。
    "winter_drive2": {
        "piece": "winter1", "tempo": 152, "grid": 0.5,
        "form": [(3, 11, 2), (19, 26, 2), (46, 55, 3), (26, 32, 1), (32, 38, 2), (55, 62, 3)],
        "strings": True, "solo": True,
        "bass": {"voice": "synth_bass", "pattern": "16", "low": 28, "high": 40},
        "bass2": {"voice": "finger_bass", "pattern": "8oct", "low": 28, "high": 40},
        "power": {"min_level": 2},
        "drums": "kit",
        "pad": {"voice": "poly_pad"},
        "stabs": {"voices": ["brass"], "rhythm": [0, 1.5, 3], "min_level": 3},
        "lead": {"voice": "saw_lead", "shift": 0},
        "dark": True, "hits": True,
    },
    # (c) 遅く重い版: ♩=96。低音の 8 分とティンパニ、大太鼓の毎拍、低い金管、合唱。弦は 16 分で刻む。
    "winter_grave": {
        "piece": "winter1", "tempo": 96, "grid": 0.25,
        "form": [(3, 11, 2), (19, 26, 3), (46, 55, 2), (55, 62, 3)],
        "strings": True, "solo": True,
        "bass": {"voice": "contrabass", "pattern": "8oct", "low": 28, "high": 40},
        "bass2": {"voice": "synth_bass_2", "pattern": "8", "low": 28, "high": 40},
        "timpani": {"pattern": "8"},
        "drums": "heavy",
        "stabs": {"voices": ["trombone", "tuba", "horns"], "rhythm": [0, 2, 2.5], "min_level": 2},
        "pad": {"voice": "choir"},
        "low_brass": True,
    },
    # (d) 「夏」Presto: バロックの速い走句に、ドラムキットと太いベースと金管を重ねる（オーケストラと DTM の間）。
    "summer_storm": {
        "piece": "summer3", "tempo": 144, "grid": 0.5,
        "form": [(0, 4, 3), (5, 9, 3), (10, 19, 2), (19, 28, 2), (31, 39, 3), (54, 63, 2), (84, 96, 3), (119, 129, 3)],
        "strings": True, "solo": True,
        "bass": {"voice": "synth_bass", "pattern": "8oct", "low": 28, "high": 40},
        "bass2": {"voice": "contrabass", "pattern": "8", "low": 28, "high": 43},
        "timpani": {"pattern": "beat"},
        "drums": "kit",
        "stabs": {"voices": ["trumpet", "trombone", "horns"], "rhythm": [0, 1.5], "min_level": 2},
        "pad": {"voice": "synth_strings"},
        "lead": {"voice": "saw_lead", "shift": 0},
    },
})
# 緩急のある版（swell.py）。楽器は電の系統。原曲の流れに沿って「落ち着き → 溜め → 盛り上がり」を 1 周に 2 回。
# form の 3 つ目は区切りの役（calm / solo / build / mid / peak）。mix は楽器の音量（CC7）の上書き。
WAVE_MIX = {"solo": 127, "saw_lead": 110, "violin1": 96, "violin1b": 84, "violin2": 88, "viola": 86, "cello": 96,
            "synth_bass": 104, "finger_bass": 92, "power": 60, "warm_pad": 64, "brass": 84, "drums": 112}
WAVE_SHORT = [(1, 11, "calm"), (11, 15, "solo"), (17, 18, "solo"), (18, 19, "build"), (19, 26, "peak"),
              (26, 32, "solo"), (46, 55, "build"), (55, 62, "peak")]
VERSIONS.update({
    # 電重: 遅く重い（♩=96）。盛り上がりは 2・4 拍のスネアと 16 分のキック。
    "winter_wave_heavy": {"piece": "winter1", "wave": True, "tempo": 96, "form": WAVE_SHORT, "peak_drums": "full",
                          "dark": True, "mix": WAVE_MIX},
})

# 暗く重い版（dark.py）。重（圧）と電2（戦闘曲らしさ）を土台に、伸ばす音の揺れ・暗さ・動機の打ち方を直したもの。
# form の 3 つ目は区切りの役（low / solo / build / mid / peak）。motif は動機の 32 分の扱い、snare は盛り上がりのスネアの拍。
DARK_MIX = {"solo": 114, "violin1": 92, "violin2": 90, "viola": 98, "cello": 108, "low_strings": 104,
            "lead": 124, "lead2": 96, "synth_bass": 104, "sub_bass": 82, "power": 90, "choir": 106, "warm_pad": 92,
            "trombone": 108, "tuba": 104, "drums": 108}
VERSIONS.update({
    # 暗重: 重の並び（強い所）に独奏の走句を 1 つ挟む。遅い（♩=88）。動機は 32 分のまま、1 音ずつ打つ。
    "winter_dark_grave": {"piece": "winter1", "dark_arrangement": True, "tempo": 88, "motif": "32", "snare": (1, 3),
                          "form": [(3, 11, "low"), (18, 19, "build"), (19, 26, "peak"), (26, 32, "solo"),
                                   (46, 55, "build"), (55, 62, "peak")],
                          "dark": True, "mix": DARK_MIX},
    # 暗中: 電重の並び（原曲の流れ。出だしと独奏あり）。♩=108。動機は、低い層が 32 分、高い層は 16 分 3 つ。
    "winter_dark_mid": {"piece": "winter1", "dark_arrangement": True, "tempo": 108, "motif": "split", "snare": (1, 3),
                        "form": [(1, 11, "low"), (11, 15, "solo"), (17, 18, "solo"), (18, 19, "build"), (19, 26, "peak"),
                                 (26, 32, "solo"), (46, 55, "build"), (55, 62, "peak")],
                        "dark": True, "mix": DARK_MIX},
    # 暗電: 電2 の並び（全部強め）。♩=138。動機は 32 分 6 つを 16 分 3 つに間引く。スネアは 3 拍目（ハーフタイム）。
    # リードは伸ばさず、旋律のリズムで打つ（hold: False）。
    "winter_dark_drive": {"piece": "winter1", "dark_arrangement": True, "tempo": 138, "motif": "16", "snare": (2,), "hold": False,
                          "form": [(3, 11, "mid"), (19, 26, "peak"), (46, 55, "build"), (26, 32, "solo"),
                                   (32, 38, "mid"), (55, 62, "peak")],
                          "dark": True, "mix": DARK_MIX},
})
# 新重・新電: 暗重・暗電と同じ編曲（音符は 1 つも変えない）を、別の音色で鳴らす版。"tone" は tones.py の音色の組。
# build.sh が、MIDI がもとの版と同じことを確かめてから、tones.py で音にする。
VERSIONS.update({
    "winter_dark_grave2": dict(VERSIONS["winter_dark_grave"], tone="blend", same_as="winter_dark_grave"),
    "winter_dark_drive2": dict(VERSIONS["winter_dark_drive"], tone="blend", same_as="winter_dark_drive"),
})

# 山と谷のある版（peak.py）。新重（速さ・音色・暗さ・揺れ・動機の打ち方）を土台に、ゲーム音楽の 1 周の型に並べ直したもの。
# form の 3 つ目は区切りの役（intro / solo / build / pre / peak / break / rise / peak2 / end。peak.py の頭）。
# 音色は新重と同じ組（tones.py の blend）で鳴らす。違うのは「山の作り方」だけ:
#   山1 = 型どおり、山2 = 2 回目のサビ（と締め）で調を半音上げる（lift）、山3 = サビをさらに厚く・谷をさらに薄く（thick）、
#   山4 = 山3 に山2 の半音上げを足したもの。山3・山4 は、ループのつなぎ目を直してある（turn。peak.py の頭）。
PEAK_FORM = [(0, 4, "intro"), (11, 18, "solo"), (46, 55, "build"), (18, 19, "pre"), (19, 26, "peak"),
             (26, 32, "break"), (43, 46, "rise"), (55, 62, "peak2"), (62, 63, "end")]
# つなぎ目を直した版（山3・山4）は、締めのあとに戻りの 1 小節（turn。peak.py の頭）を置く。
PEAK_FORM_TURN = PEAK_FORM + [(62, 63, "turn")]
PEAK_MIX = dict(DARK_MIX, horns=100, choir_lead=96, violin_hi=84, timpani=110, brass=92, contrabass=104)
VERSIONS.update({
    "winter_peak1": {"piece": "winter1", "peak_arrangement": True, "tempo": 88, "form": PEAK_FORM, "mix": PEAK_MIX,
                     "tone": "blend"},
    "winter_peak2": {"piece": "winter1", "peak_arrangement": True, "tempo": 88, "form": PEAK_FORM, "mix": PEAK_MIX,
                     "tone": "blend", "lift": 1},
    "winter_peak3": {"piece": "winter1", "peak_arrangement": True, "tempo": 88, "form": PEAK_FORM_TURN, "mix": PEAK_MIX,
                     "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 5},
    # 山4: 山3 に、山2 の半音上げ（2 回目のサビと締め）を足したもの。つなぎ目は山3 と同じに直す（戻りの小節はもとの調）。
    "winter_peak4": {"piece": "winter1", "peak_arrangement": True, "tempo": 88, "form": PEAK_FORM_TURN, "mix": PEAK_MIX,
                     "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 5, "lift": 1},
})
# 「夏」第 3 楽章（ト短調、3/4）を、山3 と同じ作り（peak.py）で。動機は頭の、全員が同じ音で下りる 16 分の音階（元の 0〜3・5〜8 小節）。
#   入り = 細かい連打と上がっていく分散和音の頭（10〜13）、独奏 = 独奏の 16 分（40〜47）、溜め = 分散和音が上がりきる所（14〜18）、
#   サビの前 = 第 1 ヴァイオリンの上がる分散和音（9）、サビ = 音階（0〜3・5〜8）と、オクターブで刻む所（19〜22）、
#   抜き = 独奏とチェロ（73〜78）、溜め 2 = 独奏が上がっていく連なり（80〜83）、2 回目のサビ = 音階と、半音ずつ下りる合奏（84〜90）、
#   締め = 終わりの主音（129）、戻り（2 小節。1 小節が短いので）。♩=132（原曲の Presto より遅く、重く）。
SUMMER_PEAK_FORM = [(10, 14, "intro"), (40, 48, "solo"), (14, 19, "build"), (9, 10, "pre"), (0, 4, "peak"), (5, 9, "peak"),
                    (19, 23, "peak"), (73, 79, "break"), (80, 84, "rise"), (0, 4, "peak2"), (5, 9, "peak2"), (84, 91, "peak2"),
                    (129, 130, "end"), (129, 131, "turn")]
VERSIONS.update({
    "summer_peak": {"piece": "summer3", "peak_arrangement": True, "tempo": 132, "form": SUMMER_PEAK_FORM, "mix": PEAK_MIX,
                    "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 7,
                    "motif": "scale", "motif_bars": (0, 1, 2, 3, 5, 6, 7, 8)},
})

# 連邦の物語の曲（docs/sound.md の「物語ごとの曲の設計」。Issue #46 の 12/1「同じ作曲家の曲をベースにしたものを同じ物語にまとめる」）。
# どれも「冬」「夏」と同じ作り（peak.py、音色の組 blend、thick・gap・turn）。転調（lift）は最終章の「冬」（山4）だけ。
# 「春」第 1 楽章（ホ長調、4/4。小節は弱起をずらしたあとの番号。小節 1 が最初の小節）。教導隊（演習の相手）の主題。
#   入り = 泉のささやき（16 分の弦。31〜34）、独奏 = 独奏とチェロ（71〜75）、溜め = 鳥の歌が戻る所（59〜62）、サビの前 = 下りる 16 分（43）、
#   サビ = 頭のリトルネロ（1〜3）と続き（7〜12）、抜き = 鳥の歌（独奏と 2 つのヴァイオリン。14〜19）、溜め 2 = 嵐（独奏の音階と弦の連打。47〜51）、
#   2 回目のサビ = 嵐の終わり（52〜54）と終わりのリトルネロ（76〜81）、締め = 終わりの小節（82）。♩=104。
SPRING_PEAK_FORM = [(31, 35, "intro"), (71, 76, "solo"), (59, 63, "build"), (43, 44, "pre"), (1, 4, "peak"), (7, 13, "peak"),
                    (14, 20, "break"), (47, 52, "rise"), (52, 55, "peak2"), (76, 82, "peak2"), (82, 83, "end"), (82, 83, "turn")]
# 「秋」第 1 楽章（ヘ長調、4/4。村人の踊りと歌、酔って眠る人）。連邦のふつうの対戦。
#   入り = 酔った人の独奏とチェロ（13〜15）、独奏 = 同じく（16〜21）、溜め = 下りていく連なり（40〜43）、サビの前 = 44、
#   サビ = 頭の踊り（全員が同じ音を打つ「タタタタン」。0〜12）、抜き = 独奏とチェロ（69〜75）、溜め 2 = 酔った人の速い走り（48〜51）、
#   2 回目のサビ = 終わりの踊り（105〜113）、締め = 終わりの小節（114）。♩=100。
AUTUMN_PEAK_FORM = [(13, 16, "intro"), (16, 22, "solo"), (40, 44, "build"), (44, 45, "pre"), (0, 13, "peak"),
                    (69, 76, "break"), (48, 52, "rise"), (105, 114, "peak2"), (114, 115, "end"), (114, 115, "turn")]
VERSIONS.update({
    "spring_peak": {"piece": "spring1", "peak_arrangement": True, "tempo": 104, "form": SPRING_PEAK_FORM, "mix": PEAK_MIX,
                    "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 4, "major": True,
                    "motif": "scale", "motif_bars": (1, 2, 76, 77, 79, 80, 52, 53, 54)},
    "autumn_peak": {"piece": "autumn1", "peak_arrangement": True, "tempo": 100, "form": AUTUMN_PEAK_FORM, "mix": PEAK_MIX,
                    "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 5, "major": True,
                    "motif": "scale", "motif_bars": (0, 1, 3, 4, 105, 106, 108, 109)},
})

# 騎士領の物語（古典派）と、どの物語でも同じ亡者の主題（docs/sound.md の「物語ごとの曲の設計」。段 2）。作りは「冬」山4 と同じ（転調なし）。
# 「運命」第 1 楽章（ハ短調）。騎士領の最終章だけの曲。小節は 2/4 の 2 小節ずつ（PIECES の fate1）。
#   入り = 頭の動機を弦が受け渡す所（3〜6）、独奏 = 第 2 主題（32〜37）、溜め = 提示部の終わりへのクレッシェンド（48〜54）、サビの前 = 11、
#   サビ = 推移の全員の 8 分（19〜27）、抜き = 展開部の和音の受け渡し（218〜225）、溜め 2 = 展開部の高まり（205〜212）、
#   2 回目のサビ = 再現部の前のフォルティッシモ（238〜245）とコーダ（301〜304）、締め = 終わりの和音（315）。♩=144。
FATE_PEAK_FORM = [(3, 7, "intro"), (32, 38, "solo"), (48, 55, "build"), (11, 12, "pre"), (19, 28, "peak"),
                  (218, 226, "break"), (205, 213, "rise"), (238, 246, "peak2"), (301, 305, "peak2"), (315, 316, "end"), (315, 316, "turn")]
# 「アイネ・クライネ・ナハトムジーク」第 1 楽章（ト長調）。修練の幻の隊の主題。
#   入り = 旋律と刻み（4〜7）、独奏 = 第 2 主題（28〜33）、溜め = 16 分の推移（18〜21）、サビの前 = 13、サビ = 頭の全員のユニゾン（0〜3）と 23〜25、
#   抜き = 10〜15、溜め 2 = 34〜37、2 回目のサビ = 頭のユニゾンと提示部の終わり（50〜53）、締め = 54。♩=132。
KLEINE_PEAK_FORM = [(4, 8, "intro"), (28, 34, "solo"), (18, 22, "build"), (13, 14, "pre"), (0, 4, "peak"), (23, 26, "peak"),
                    (10, 16, "break"), (34, 38, "rise"), (0, 4, "peak2"), (50, 54, "peak2"), (54, 55, "end"), (54, 55, "turn")]
# 「禿山の一夜」（ニ短調）。亡者の主題（どの物語でも）。
#   入り = 右手の 16 分の震えと左手の主題（0〜3）、独奏 = 3 連の主題（13〜18）、溜め = 35〜39、サビの前 = 23、サビ = 25〜28 と 60〜62、
#   抜き = 低い所の静かな 3 小節（77〜79）、溜め 2 = 音域が上がっていく所（184〜190）、2 回目のサビ = 191〜200、締め = 216。♩=132。
NOBM_PEAK_FORM = [(0, 4, "intro"), (13, 19, "solo"), (35, 40, "build"), (23, 24, "pre"), (25, 29, "peak"), (60, 63, "peak"),
                  (77, 80, "break"), (184, 191, "rise"), (191, 201, "peak2"), (216, 217, "end"), (216, 217, "turn")]
VERSIONS.update({
    "fate_peak": {"piece": "fate1", "peak_arrangement": True, "tempo": 144, "form": FATE_PEAK_FORM, "mix": PEAK_MIX,
                  "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 0,
                  "motif": "scale", "motif_bars": (19, 20, 21, 301, 302, 303)},
    "kleine_peak": {"piece": "kleine1", "peak_arrangement": True, "tempo": 132, "form": KLEINE_PEAK_FORM, "mix": PEAK_MIX,
                    "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 7, "major": True,
                    "motif": "scale", "motif_bars": (0, 1, 2, 3)},
    "nobm_peak": {"piece": "nobm1", "peak_arrangement": True, "tempo": 132, "form": NOBM_PEAK_FORM, "mix": PEAK_MIX,
                  "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 2,
                  "motif": "scale", "motif_bars": (25, 26, 60, 61, 62)},
})

# 段 3（相手の主題の残り）。作りは同じ（転調なし）。
# 「秋」第 3 楽章「狩り」（ヘ長調）。セリスの主題（連邦の物語で、セリスの隊と戦う話）。小節は 3/8 の 2 小節ずつ。
#   入り = チェロだけの刻み（15〜18）、独奏 = 独奏の狩りの角笛と走り（20〜32）、溜め = 7〜9、サビの前 = 14、サビ = 頭の角笛の合奏（0〜6）、
#   抜き = 獲物が倒れる静かな所（52〜56）、溜め 2 = 全員の 32 分の震え（41〜46。銃と犬）、2 回目のサビ = 63〜66 と終わりのリトルネロ（70〜77）、締め = 78。♩=132。
HUNT_PEAK_FORM = [(15, 19, "intro"), (20, 33, "solo"), (7, 10, "build"), (14, 15, "pre"), (0, 7, "peak"),
                  (52, 57, "break"), (41, 47, "rise"), (63, 67, "peak2"), (70, 78, "peak2"), (78, 79, "end"), (78, 79, "turn")]
# ベートーヴェン 作品 18-4 第 1 楽章（ハ短調）。ハーデンの偵察隊の主題（騎士領の物語で）。小節 1 が最初の小節（弱起をずらした番号）。
#   入り = 第 1 主題とチェロの 8 分（1〜4）、独奏 = 第 2 主題（26〜32）、溜め = 34〜41、サビの前 = 59、サビ = 全員が同じリズムで打つ所（53〜57・60〜63）、
#   抜き = 13〜18、溜め 2 = 展開部の 16 分から 32 分への高まり（205〜212）、2 回目のサビ = コーダ（283〜292）、締め = 293。♩=132。
QUARTET_PEAK_FORM = [(1, 5, "intro"), (26, 33, "solo"), (34, 42, "build"), (59, 60, "pre"), (53, 58, "peak"), (60, 64, "peak"),
                     (13, 19, "break"), (205, 213, "rise"), (283, 293, "peak2"), (293, 294, "end"), (293, 294, "turn")]
VERSIONS.update({
    "hunt_peak": {"piece": "autumn3", "peak_arrangement": True, "tempo": 132, "form": HUNT_PEAK_FORM, "mix": PEAK_MIX,
                  "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 5, "major": True,
                  "motif": "scale", "motif_bars": (0, 1, 2, 3, 70, 71, 72, 73)},
    "quartet_peak": {"piece": "q18", "peak_arrangement": True, "tempo": 132, "form": QUARTET_PEAK_FORM, "mix": PEAK_MIX,
                     "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 0,
                     "motif": "scale", "motif_bars": (53, 55, 57, 60, 61, 62, 63, 292)},
})

# 段 4 の 2 つ目（相手の主題の残り）。作りは「冬」山4 と同じ（peak.py、転調なし）。
# 番外（連邦の見回り）の魔物は、ロマン派でそろえる（グリーグ・シューベルト・チャイコフスキー。docs/sound.md の「物語ごとの曲の設計」）。
# グリーグ「山の魔王の宮殿にて」（ロ短調。ピアノ編）。縫い代の魔物（蝙蝠・石喰い・蟹と茸）の主題。
#   入り = 低い所で忍び寄る主題（1〜4）、独奏 = 同じ主題を上で（9〜16）、溜め = 音域が上がっていく所（33〜40）、サビの前 = 24、
#   サビ = 主題の総奏（25〜32）、抜き = 低い主題に戻る（17〜20）、溜め 2 = 高い所の速い刻み（65〜68）、2 回目のサビ = 41〜48、締め = 終わりの主音（87）。♩=138。
MOUNTAIN_PEAK_FORM = [(1, 5, "intro"), (9, 17, "solo"), (33, 41, "build"), (24, 25, "pre"), (25, 33, "peak"),
                      (17, 21, "break"), (65, 69, "rise"), (41, 49, "peak2"), (87, 88, "end"), (87, 88, "turn")]
# シューベルト「魔王」D.328（ト短調。歌とピアノ）。黒い外套の一隊（姿を変える者たち）の主題。
#   入り = 頭の 3 連の連打と低い動機（0〜4）、独奏 = 語り手の歌（14〜19）、溜め = 39〜44、サビの前 = 13、サビ = 子の叫び（71〜78）、
#   抜き = 魔王の甘い誘い（49〜54）、溜め 2 = 116〜121、2 回目のサビ = 3 度目の叫び（122〜129）、締め = 130。♩=138。
ERLKING_PEAK_FORM = [(0, 5, "intro"), (14, 20, "solo"), (39, 45, "build"), (13, 14, "pre"), (71, 79, "peak"),
                     (49, 55, "break"), (116, 122, "rise"), (122, 130, "peak2"), (130, 131, "end"), (130, 131, "turn")]
# チャイコフスキー「木の兵隊の行進」作品 39-5（ニ長調、2/4。2 小節を 1 つの小節として扱う）。真鍮の人形（巻かれて動く機械）の主題。
#   入り = 頭の 2 小節、独奏 = 中間部（イ長調。8〜11）、溜め = 12〜15、サビの前 = 7、サビ = 頭の行進（0〜7）、抜き = 8〜9、
#   溜め 2 = 12〜15、2 回目のサビ = 終わりの行進（16〜22）、締め = 23。♩=120。
SOLDIERS_PEAK_FORM = [(0, 2, "intro"), (8, 12, "solo"), (12, 16, "build"), (7, 8, "pre"), (0, 8, "peak"),
                      (8, 10, "break"), (12, 16, "rise"), (16, 23, "peak2"), (23, 24, "end"), (23, 24, "turn")]
# ベートーヴェン「コリオラン」序曲 作品 62（ハ短調）。ヴァルト少佐の主題（騎士領の物語で）。
#   入り = 第 1 主題の弱い刻み（14〜17）、独奏 = 第 2 主題（51〜56）、溜め = 16 分の上がっていく連なり（33〜38）、サビの前 = 13、
#   サビ = 頭のユニゾンの C と、休みをはさむ総奏の和音（0〜11）、抜き = 74〜79、溜め 2 = 16 分の受け渡し（83〜90）、2 回目のサビ = 91〜98、締め = 終わりの C（309）。♩=144。
CORIOLAN_PEAK_FORM = [(14, 18, "intro"), (51, 57, "solo"), (33, 39, "build"), (13, 14, "pre"), (0, 12, "peak"),
                      (74, 80, "break"), (83, 91, "rise"), (91, 99, "peak2"), (309, 310, "end"), (309, 310, "turn")]
VERSIONS.update({
    "mountain_peak": {"piece": "mountainking", "peak_arrangement": True, "tempo": 138, "form": MOUNTAIN_PEAK_FORM, "mix": PEAK_MIX,
                      "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 11, "ogg_quality": 3,
                      "motif": "scale", "motif_bars": (25, 26, 41, 42)},
    "erlking_peak": {"piece": "erlkonig", "peak_arrangement": True, "tempo": 138, "form": ERLKING_PEAK_FORM, "mix": PEAK_MIX,
                     "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 7, "ogg_quality": 3,
                     "motif": "scale", "motif_bars": (71, 72, 122, 123)},
    "soldiers_peak": {"piece": "woodensoldiers", "peak_arrangement": True, "tempo": 120, "form": SOLDIERS_PEAK_FORM, "mix": PEAK_MIX,
                      "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 2, "major": True, "ogg_quality": 3,
                      "motif": "scale", "motif_bars": (0, 1, 16, 17)},
    "coriolan_peak": {"piece": "coriolan", "peak_arrangement": True, "tempo": 144, "form": CORIOLAN_PEAK_FORM, "mix": PEAK_MIX,
                      "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 0, "ogg_quality": 3,
                      "motif": "scale", "motif_bars": (0, 2, 4, 6, 8, 10)},
})

# 段 4 の 3 つ目: タイトル・選ぶ画面・決着の曲。どの物語にも寄らない「額縁」として、ムソルグスキー「展覧会の絵」でそろえる
# （絵から絵へ歩くプロムナードと、終わりの大門。亡者の主題「禿山」と同じ作曲家。docs/sound.md の「物語ごとの曲の設計」）。楽器の組は同じ。
# タイトル: 「キエフの大門」。入り = 静かな賛歌（29〜32）、独奏 = 大門の主題（0〜7）、溜め = 大きな走り（46〜49）、サビの前 = 20、
#   サビ = 変ホの総奏（21〜28）、抜き = 賛歌の続き（37〜40）、溜め 2 = 鐘（84〜87）、2 回目のサビ = 終わりの大きな主題（92〜99）、締め = 終わりの変ホ（109）。♩=104。
GATE_PEAK_FORM = [(29, 33, "intro"), (0, 8, "solo"), (46, 50, "build"), (20, 21, "pre"), (21, 29, "peak"),
                  (37, 41, "break"), (84, 88, "rise"), (92, 100, "peak2"), (109, 110, "end"), (109, 110, "turn")]
VERSIONS.update({
    "gate_peak": {"piece": "gate", "peak_arrangement": True, "tempo": 104, "form": GATE_PEAK_FORM, "mix": PEAK_MIX,
                  "tone": "blend", "thick": True, "gap": True, "turn": True, "tonic": 3, "major": True, "ogg_quality": 3,
                  "motif": "scale", "motif_bars": (21, 22, 92, 93)},
    # 勝ち（1 回だけ鳴らす。"once"）: 「キエフの大門」の終わり（102〜109）を、2 回目のサビと締めで。
    "victory_gate": {"piece": "gate", "peak_arrangement": True, "tempo": 104, "form": [(102, 109, "peak2"), (109, 110, "end")],
                     "mix": PEAK_MIX, "tone": "blend", "thick": True, "tonic": 3, "major": True, "ogg_quality": 3, "once": True,
                     "motif": "scale", "motif_bars": (102, 103)},
})
# タイトルの序曲の候補（Issue #46 の 12/5「もーちょい序曲っぽいのがあればいいなあ」。overture.py）。どれもドヴォルザーク「新世界より」
# （ロマン派。どの物語の作曲家・時代とも違う「額縁」。選ぶ画面と決着のムソルグスキーと同じロマン派）。小節は 0 始まり。
OVERTURE = {"peak_arrangement": False, "overture_arrangement": True, "tone": "blend", "ogg_quality": 3}
VERSIONS.update({
    # A: 第 2 楽章。管のコラール（0〜3。ホ長調から変ニ長調へ、弱く始まって膨らみ、また静まる）で幕を開け、
    #   「家路」の主題（6〜17）を薄く → 厚く → いちばん厚く。終わりの変ニ長調の和音を伸ばして、頭のコラールへ戻る。♩=56。
    "title_largo": dict(OVERTURE, piece="nw_largo", tempo=56,
                        form=[(0, 4, "chorale"), (6, 10, "thin"), (10, 14, "full"), (14, 18, "grand"), (17, 18, "turn")]),
    # B: 第 1 楽章。序奏のチェロの主題（0〜3）とフルートの答え（5〜7）を薄く、Allegro のホルンの主題（23〜26）を厚く、
    #   総奏の主題（30〜33）をいちばん厚く。Allegro も序奏と同じ速さ（♩=66）なので、主題は原曲の倍の長さで、広がって聞こえる。
    "title_adagio": dict(OVERTURE, piece="nw_adagio", tempo=66,
                         form=[(0, 4, "thin", "cello"), (5, 8, "thin", "flute"), (23, 27, "full", "horn"), (30, 34, "grand", "violinone"),
                               (34, 35, "turn")]),
    # C: 第 4 楽章の頭。弦の半音の動機がだんだん速く高くなる序（0〜8）を薄く、トランペットとホルンの主題（9〜16）を厚く、
    #   総奏の主題（17〜24）をいちばん厚く。原曲（♩=152）より遅い ♩=104。
    "title_finale": dict(OVERTURE, piece="nw_finale", tempo=104,
                         form=[(0, 9, "thin", "violinone"), (9, 17, "full", "trumpet"), (17, 25, "grand", "trumpet"), (24, 25, "turn")]),
})
# 選ぶ画面（物語・話の一覧・出撃準備・部隊編成・対戦設定。menu）: 「プロムナード」を、会話の曲と同じ静かな作りで（薄い 1 回目と、厚い 2 回目）。
# 負け（1 回だけ）: 「カタコンベ」の頭の重い和音（0〜3）を、合唱で。
VERSIONS.update({
    "menu_promenade": {"piece": "promenade", "peak_arrangement": False, "quiet_arrangement": True, "tone": "blend", "ogg_quality": 2,
                       "tempo": 80, "form": [(0, 3, "thin"), (0, 3, "full")]},
    "defeat_catacombae": {"piece": "catacombae", "peak_arrangement": False, "quiet_arrangement": True, "tone": "blend", "ogg_quality": 3,
                          "tempo": 50, "pad": "choir", "double": "horns", "once": True, "form": [(0, 4, "full")]},
})

# 会話の静かな編曲（quiet.py。docs/sound.md の「会話の曲」）。戦いの曲と同じ音色の組（blend）で、層を少なく・遅く・打楽器なし。
# form の 3 つ目は区切りの役（thin / full / turn。quiet.py の頭）。小節は楽譜の小節（弱起をずらしたあとの番号）。
# どれも、ループの終わりの小節の和音が、頭の小節の和音へ戻れる所で切る（終わりが主和音か属和音）。
QUIET = {"peak_arrangement": False, "quiet_arrangement": True, "tone": "blend", "ogg_quality": 2}
VERSIONS.update({
    # 連邦（ヴィヴァルディ）の会話。
    # 日常（駐屯地・練兵場・砦の日中）: 「冬」第 2 楽章。伴奏はピッツィカート（原曲どおり）。終わりの変ホの和音から頭へ。
    "talk_winter2": dict(QUIET, piece="winter2", tempo=56, inner="pizz", form=[(0, 8, "thin"), (8, 17, "full")]),
    # 夜: 「秋」第 2 楽章。伸ばす和音を、ピッツィカートの分散和音（原曲のチェンバロの代わり）で動かす。属和音（イ）の小節で頭へ。
    "talk_autumn2": dict(QUIET, piece="autumn2", tempo=46, arp=True, double=None,
                         form=[(0, 8, "thin"), (8, 14, "full")]),
    # 緊迫・番人の気配: 「夏」第 2 楽章（番人の主題「夏」第 3 楽章と同じ協奏曲）。小節の頭にティンパニを弱く。
    "talk_summer2": dict(QUIET, piece="summer2", tempo=54, pulse=True, form=[(0, 9, "thin"), (9, 17, "full")]),
    # 勝ったあと・道を行く: 「春」第 3 楽章（田園の踊り）。
    "talk_spring3": dict(QUIET, piece="spring3", tempo=84, form=[(0, 6, "thin"), (6, 12, "full")]),
    # 悲しみ: 作品 3 第 6 番の Largo。独奏の細かい音が多いので、ホルンは重ねない。
    "talk_op3": dict(QUIET, piece="op3", tempo=50, double=None, form=[(0, 6, "thin"), (6, 14, "full")]),
    # 騎士領（古典派）の会話。
    # 日常（修練場の日中）: 「アイネ・クライネ」第 2 楽章 Romanze。修練の幻の主題（第 1 楽章）と同じ曲。
    "talk_romanze": dict(QUIET, piece="k525-2", tempo=63, quartet=True, form=[(1, 9, "thin"), (9, 17, "full")]),
    # 勝ったあと: 同 第 3 楽章 Menuetto。
    "talk_menuetto": dict(QUIET, piece="k525-3", tempo=96, quartet=True, form=[(1, 17, "thin"), (17, 33, "full")]),
    # 緊迫: K.421 第 1 楽章（ニ短調）の頭の主題と、属音（イ）の保続。
    "talk_k421": dict(QUIET, piece="k421", tempo=60, quartet=True, pulse=True,
                      form=[(0, 4, "thin"), (4, 8, "full"), (8, 12, "thin")]),
    # 夜: 「月光」第 1 楽章。3 連の分散和音はピッツィカートで。
    "talk_moonlight": dict(QUIET, piece="moonlight", tempo=60, piano=True, inner="pizz",
                           form=[(0, 14, "thin"), (14, 22, "full")]),
    # 悲しみ: 「悲愴」第 2 楽章。主題と、主題へ戻る前の属和音（変ホ）まで。
    "talk_pathetique": dict(QUIET, piece="pathetique", tempo=40, piano=True,
                            form=[(0, 4, "thin"), (4, 8, "full"), (8, 14, "thin")]),
    # 亡者（どの物語でも）: 亡者の主題「禿山の一夜」の終わり（夜明け。ニの保続の上の静かな旋律）。合唱で伸ばす。
    "talk_dawn": dict(QUIET, piece="nobm1", tempo=60, piano=True, pad="choir", double="choir_lead",
                      form=[(412, 420, "thin"), (420, 428, "full")]),
})

# 楽器: 名前 -> (音色, 音量 CC7, 左右 CC10, 残響 CC91)。チャンネルは版ごとに、使う楽器にだけ割り当てる。
CHANNELS = {
    "solo": (VIOLIN, 112, 60, 40),
    "violin1": (STRINGS, 104, 40, 45),
    "violin1b": (VIOLIN, 92, 34, 40),
    "violin2": (STRINGS, 100, 52, 45),
    "viola": (STRINGS, 96, 76, 45),
    "cello": (CELLO, 108, 86, 40),
    "contrabass": (CONTRABASS, 112, 70, 35),
    "cello_ost": (CELLO, 100, 92, 35),
    "synth_bass": (SYNTH_BASS, 108, 64, 15),
    "synth_bass_2": (SYNTH_BASS_2, 104, 64, 15),
    "finger_bass": (FINGER_BASS, 104, 64, 15),
    "timpani": (TIMPANI, 116, 64, 50),
    "trumpet": (TRUMPET, 96, 50, 50),
    "trombone": (TROMBONE, 100, 80, 50),
    "tuba": (TUBA, 100, 72, 45),
    "horns": (HORN, 98, 30, 60),
    "brass": (BRASS, 96, 64, 50),
    "piccolo": (PICCOLO, 80, 46, 50),
    "saw_lead": (SAW_LEAD, 74, 58, 35),
    "poly_pad": (POLY_PAD, 70, 64, 60),
    "warm_pad": (WARM_PAD, 70, 64, 60),
    "synth_strings": (SYNTH_STRINGS, 74, 64, 60),
    "choir": (CHOIR, 84, 64, 70),
    "power": (DIST_GUITAR, 74, 96, 25),
    "drums": (0, 118, 64, 30),
    # 暗く重い版（dark.py）の楽器。lead はシンセブラス（暗い音色）、lead2 は少しずらして重ねるノコギリ波。
    "lead": (SYNTH_BRASS, 110, 58, 35),
    "lead2": (SAW_LEAD, 78, 70, 35),
    "low_strings": (STRINGS, 96, 46, 45),
    "sub_bass": (SYNTH_BASS_2, 108, 64, 10),
    # 山と谷のある版（peak.py）の楽器。choir_lead は旋律を歌う合唱、violin_hi は第 1 ヴァイオリンの 1 オクターブ上の重ね。
    "choir_lead": (CHOIR, 96, 64, 70),
    "violin_hi": (STRINGS, 90, 24, 45),
    # 会話の静かな編曲（quiet.py）の楽器。弦のピッツィカート。
    "pizz": (PIZZ, 92, 76, 45),
}


def read_parts(path):
    """パートの名前 -> [(始まり, 終わり, 音の高さ)]（拍の単位、小数）。"""
    mid = mido.MidiFile(path)
    tpb = mid.ticks_per_beat
    parts = {}
    for track in mid.tracks:
        name = track.name.rstrip(":")
        if name not in PARTS + EXTRA_PARTS:
            continue
        now, sounding, notes = 0, {}, []
        for msg in track:
            now += msg.time
            if msg.type == "note_on" and msg.velocity > 0:
                sounding.setdefault(msg.note, []).append(now)
            elif msg.type in ("note_off", "note_on"):
                starts = sounding.get(msg.note)
                if starts:
                    start = starts.pop(0)
                    notes.append((start / tpb, now / tpb, msg.note))
        parts[name] = sorted(notes)
    missing = [p for p in PARTS if p not in parts]
    if missing:
        raise SystemExit(f"楽譜の MIDI にパートが無い: {missing}")
    return parts


def into_range(pitch, low, high):
    while pitch < low:
        pitch += 12
    while pitch > high:
        pitch -= 12
    return pitch


class Score:
    """書き出す音の列。楽器ごとに (始まり（拍）, 長さ（拍）, 高さ, 強さ)。"""

    def __init__(self):
        self.notes = {}
        self.controls = {}  # 楽器 -> [(拍, "bend"（セント）か "cc11"（0〜1）, 値)]。shape() が書く。

    def add(self, layer, start, length, pitch, velocity):
        if length <= 0 or not 0 <= pitch <= 127:
            return
        velocity = max(1, min(127, int(velocity)))
        self.notes.setdefault(layer, []).append((start, length, pitch, velocity))


    def shape(self, layer, tempo, vibrato=0.0, swell=None, detune=0.0, rate=5.5, phase=0.0, min_seconds=0.3, delay=0.15):
        """伸ばす音（min_seconds より長い音）に揺れを付ける。GM の音色は伸ばすと止まって聞こえるので。

        - vibrato: ビブラートの深さ（セント）。音の頭から delay 秒は掛けず、そこから 0.25 秒で深くする（遅れて掛かる）。
          ピッチベンドの細かい揺れで書く（速さ rate Hz。少しゆらぐ）。
        - swell: 強さの動き (始め, 山, 終わり)（0〜1。エクスプレッション CC11）。音の 55% の所を山にして膨らみ、しぼむ。
        - detune: 楽器ごとの高さのずれ（セント。同じ旋律を 2 つの音色で重ねて、うなりを作る）。
        ピッチベンドと CC11 はチャンネルごとなので、同じ楽器の短い音にも掛かる（伸ばす音が終わったら戻す）。
        """
        notes = self.notes.get(layer)
        if not notes:
            return
        per_beat = 60.0 / tempo
        step = 0.012 / per_beat
        long_notes = sorted((s, ln) for (s, ln, _p, _v) in notes if ln * per_beat >= min_seconds)
        starts = sorted({s for (s, _ln) in long_notes})
        events = {}
        for (start, length) in long_notes:
            k = 0
            while k * step < length:
                t = start + k * step
                sec = k * step * per_beat
                depth = vibrato * min(1.0, max(0.0, (sec - delay) / 0.25))
                abs_sec = t * per_beat
                wobble = math.sin(2 * math.pi * rate * abs_sec + phase + 0.6 * math.sin(0.9 * abs_sec))
                x = k * step / length
                level = None
                if swell:
                    a, top, b = swell
                    level = a + (top - a) * x / 0.55 if x < 0.55 else top + (b - top) * (x - 0.55) / 0.45
                events[round(t, 5)] = (detune + depth * wobble, level)
                k += 1
            end = round(start + length, 5)
            if not any(0 <= s2 - end < 0.1 for s2 in starts) and end not in events:
                events[end] = (detune, 1.0 if swell else None)
        out = [(0.0, "bend", detune)]
        if swell:
            out.append((0.0, "cc11", 1.0))
        for t in sorted(events):
            bend, level = events[t]
            out.append((t, "bend", bend))
            if level is not None:
                out.append((t, "cc11", level))
        self.controls[layer] = out


class Source:
    """楽譜を小節で引く。"""

    def __init__(self, parts, beats):
        self.parts, self.beats = parts, beats

    def bar_notes(self, part, bar):
        """小節の中の音: [(小節の中の拍, 長さ（小節の終わりで切る）, 高さ)]。"""
        lo, hi = bar * self.beats, (bar + 1) * self.beats
        return [(s - lo, min(e, hi) - s, n) for (s, e, n) in self.parts[part] if lo <= s < hi]

    def sounding(self, part, beat):
        return [n for (s, e, n) in self.parts[part] if s <= beat + 1e-6 < e]

    def harmony(self, beat):
        """(根音, 和音の音の高さの組)。鳴っていなければ (None, [])。"""
        for part in ["cello", "viola", "violintwo", "violinone"]:
            low = self.sounding(part, beat)
            if low:
                root = min(low)
                break
        else:
            root = None
        upper = set()
        for part in ["violinone", "violintwo", "viola", "cello"]:
            upper.update(self.sounding(part, beat))
        return root, sorted(upper)

    def density(self, part, bar):
        """小節の 1 拍あたりの音の数。"""
        return len(self.bar_notes(part, bar)) / self.beats


def drum_bar(score, kind, at, beats, level, first, last):
    """打楽器の 1 小節。first: 区切りの頭（シンバル）、last: 区切りの終わり（フィル）。"""
    d = lambda off, key, vel: score.add("drums", at + off, 0.2, key, vel)
    fill_from = beats - 1 if last else beats
    if first:
        d(0, CRASH, 122)
        if kind != "orchestra":
            d(0, CRASH2, 110)
    if kind == "kit":
        for k in range(int(fill_from * 2)):
            off = k * 0.5
            if level >= 3:
                d(off, KICK, 120 if off == int(off) else 100)
            elif off in (0, 1.5 if beats == 4 else 1.5, 2) and off < beats:
                d(off, KICK, 122)
            # ハイハット（level 3 は 16 分）。
            if level >= 3:
                d(off, HAT, 96 if off == int(off) else 76)
                d(off + 0.25, HAT, 64)
            else:
                d(off, HAT if off % 1 else HAT_OPEN if off == 0 and not first else HAT, 92 if off == int(off) else 70)
        for b in range(int(fill_from)):
            if (beats == 4 and b in (1, 3)) or (beats == 3 and b in (1, 2)):
                d(b, SNARE, 124)
            if b == 0:
                d(b, KICK, 127)
    elif kind == "orchestra":
        for b in range(int(fill_from)):
            if b == 0 or level >= 2 or (beats == 4 and b == 2):
                d(b, BASS_DRUM, 124 if b == 0 else 108)
            # スネアの刻み: 8 分（level 3 は「タタタ・タ」の 16 分）。拍の頭を強く。
            if level >= 3:
                for off, vel in ((0, 118), (0.25, 72), (0.5, 92), (0.75, 72)):
                    d(b + off, SNARE, vel)
            else:
                d(b, SNARE, 110)
                d(b + 0.5, SNARE, 80)
        if level >= 3 and not first:
            d(0, CRASH, 96)
    elif kind == "heavy":
        for b in range(int(fill_from)):
            d(b, BASS_DRUM, 127 if b in (0, 2) else 112)
            d(b, KICK, 110)
            if b in (1, 3):
                d(b, SNARE, 118)
            if level >= 3:
                d(b + 0.5, SNARE, 70)
                d(b + 0.75, BASS_DRUM, 96)
    if last:
        # フィル: 最後の拍を 16 分で（キットはタム、オーケストラはスネアと大太鼓）。
        base = beats - 1
        for k in range(4):
            if kind == "kit":
                d(base + 0.25 * k, TOMS[k + 1], 104 + 6 * k)
                d(base + 0.25 * k, KICK, 110)
            else:
                d(base + 0.25 * k, SNARE, 96 + 8 * k)
                d(base + 0.25 * k, BASS_DRUM, 100 + 6 * k)


def arrange(parts, version):
    """(音の列, 全体の拍の数, テンポ, 拍子, 区切り [(始めの出す小節, 終わり, 役, 元の小節の範囲)])。"""
    spec = VERSIONS[version]
    beats = PIECES[spec["piece"]]["beats"]
    if spec.get("wave"):
        from swell import arrange_wave
        score, total, sections = arrange_wave(parts, spec, beats)
        return score, total, spec["tempo"], beats, sections
    if spec.get("overture_arrangement"):
        from overture import arrange_overture
        score, total, sections = arrange_overture(parts, spec, beats)
        return score, total, spec["tempo"], beats, sections
    if spec.get("quiet_arrangement"):
        from quiet import arrange_quiet
        score, total, sections = arrange_quiet(parts, spec, beats)
        return score, total, spec["tempo"], beats, sections
    if spec.get("peak_arrangement"):
        from peak import arrange_peak
        score, total, sections = arrange_peak(parts, spec, beats)
        return score, total, spec["tempo"], beats, sections
    if spec.get("dark_arrangement"):
        from dark import arrange_dark
        score, total, sections = arrange_dark(parts, spec, beats)
        return score, total, spec["tempo"], beats, sections
    src = Source(parts, beats)
    grid = spec["grid"]
    score = Score()

    # 区切りを並べ、鳴らす位置（小節）を決める。
    placed = []  # (出す小節, 元の小節, level, 区切りの頭か, 区切りの終わりか)
    at = 0
    for (start, end, level) in spec["form"]:
        for bar in range(start, end):
            placed.append((at, bar, level, bar == start, bar == end - 1))
            at += 1
    total_bars = at

    def strings_copy(part, layer, vel, shift=0):
        """弦: 伸ばす音は grid で刻み直し、短い音は短く切る。拍の頭を強く。"""
        for (out, bar, level, _, _) in placed:
            base = out * beats
            for (off, length, n) in src.bar_notes(part, bar):
                accent = 14 if abs(off - round(off)) < 1e-6 else 0
                if length > grid * 1.5:
                    k = 0
                    while off + k * grid < off + length - 1e-6:
                        o = off + k * grid
                        a = 14 if abs(o - round(o)) < 1e-6 else 0
                        score.add(layer, base + o, grid * 0.7, n + shift, vel + a)
                        k += 1
                else:
                    score.add(layer, base + off, min(length * 0.8, 0.4), n + shift, vel + accent)

    if spec.get("strings"):
        strings_copy("violinone", "violin1", 96)
        strings_copy("violinone", "violin1b", 84)
        strings_copy("violintwo", "violin2", 92)
        strings_copy("viola", "viola", 90)
        strings_copy("cello", "cello", 100)

    if spec.get("solo"):
        for (out, bar, level, _, _) in placed:
            for (off, length, n) in src.bar_notes("solo", bar):
                score.add("solo", out * beats + off, min(length, 0.5) * 0.9, n, 108 + (10 if off == int(off) else 0))

    lead = spec.get("lead")
    if lead:
        for (out, bar, level, _, _) in placed:
            # トリル（1 拍に 8 つより多い）や、独奏の休みの小節は、第 1 ヴァイオリンの線を重ねる。
            part = "solo" if 0 < src.density("solo", bar) <= 8 else "violinone"
            notes = src.bar_notes(part, bar)
            for (off, length, n) in notes:
                score.add(lead["voice"], out * beats + off, min(length * 0.85, 0.45), n + lead["shift"],
                          100 + (12 if off == int(off) else 0))

    # 拍ごとの和声（足す層が使う）。休みの拍は前の和声を引き継ぐ。
    harmony = {}
    last = (None, [])
    for (out, bar, level, first, end) in placed:
        for b in range(beats):
            for half in (0, 0.5):
                root, upper = src.harmony(bar * beats + b + half)
                if root is None:
                    root, upper = last
                else:
                    last = (root, upper)
                harmony[(out, b + half)] = (root, upper)

    def root_at(out, off):
        return harmony[(out, off)][0]

    for key in ("bass", "bass2", "bass3"):
        bass = spec.get(key)
        if not bass:
            continue
        pattern = bass["pattern"]
        step = {"16": 0.25, "4": 1.0}.get(pattern, 0.5)
        for (out, bar, level, first, end) in placed:
            for k in range(int(beats / step)):
                off = k * step
                root = root_at(out, float(int(off)) + (0.5 if off % 1 >= 0.5 else 0))
                if root is None:
                    continue
                p = into_range(root, bass["low"], bass["high"])
                if pattern == "8oct" and k % 2 == 1:
                    p += 12
                if spec.get("dark") and first and k % 2 == 1:
                    p = into_range(root, bass["low"], bass["high"]) + 1  # 濁り: 裏の音を根音の半音上に。
                vel = 124 if off == 0 else 112 if off == int(off) else 96
                score.add(bass["voice"], out * beats + off, min(step * 0.8, 0.5), p, vel)

    timp = spec.get("timpani")
    if timp:
        for (out, bar, level, first, end) in placed:
            for b in range(beats):
                root = root_at(out, float(b))
                if root is None:
                    continue
                p = into_range(root, 41, 53)
                if end and b == beats - 1:
                    for k in range(8):  # 区切りの前の連打（強めていく）。
                        score.add("timpani", out * beats + b + 0.125 * k, 0.12, p, 80 + 6 * k)
                elif timp["pattern"] == "8" or level >= 3:
                    score.add("timpani", out * beats + b, 0.45, p, 122 if b == 0 else 104)
                    score.add("timpani", out * beats + b + 0.5, 0.45, p, 88)
                elif b == 0 or level >= 2:
                    score.add("timpani", out * beats + b, 0.9, p, 124 if b == 0 else 106)

    kind = spec.get("drums")
    if kind:
        for (out, bar, level, first, end) in placed:
            drum_bar(score, kind, out * beats, beats, level, first, end)

    stabs = spec.get("stabs")
    if stabs:
        for (out, bar, level, first, end) in placed:
            if level < stabs["min_level"] and not first:
                continue
            for off in stabs["rhythm"]:
                if off >= beats:
                    continue
                root, upper = harmony[(out, float(int(off)) + (0.5 if off % 1 else 0))]
                if root is None:
                    continue
                pcs = sorted({into_range(p, 55, 70) for p in upper})
                for voice in stabs["voices"]:
                    if voice in ("trombone", "tuba"):
                        lo = into_range(root, 40, 52) - (12 if voice == "tuba" else 0)
                        tones = [lo, lo + 7]
                    elif voice == "trumpet":
                        tones = [into_range(p, 62, 76) for p in upper[-2:]] if upper else []
                    else:
                        tones = pcs
                    for p in tones:
                        score.add(voice, out * beats + off, 0.38, p, 122 if off == 0 else 110)

    if spec.get("low_brass"):
        # 低い金管: 区切りの頭の小節に、根音をオクターブで 1 拍（打ち込みの土台）。
        for (out, bar, level, first, end) in placed:
            if first or level >= 3:
                root = root_at(out, 0.0)
                if root is not None:
                    p = into_range(root, 36, 48)
                    score.add("tuba", out * beats, 0.9, p, 118)
                    score.add("trombone", out * beats, 0.9, p + 12, 112)

    pad = spec.get("pad")
    if pad:
        for (out, bar, level, first, end) in placed:
            for half in range(0, beats, 2 if beats == 4 else 3):
                root, upper = harmony[(out, float(half))]
                low, high = (55, 72) if pad["voice"] == "choir" else (52, 72)
                for p in sorted({into_range(p, low, high) for p in upper}):
                    score.add(pad["voice"], out * beats + half, (2 if beats == 4 else 3) * 0.95, p, 96)

    power = spec.get("power")
    if power:
        for (out, bar, level, first, end) in placed:
            if level < power["min_level"]:
                continue
            for k in range(beats * 2):
                off = k * 0.5
                root = root_at(out, float(int(off)) + (0.5 if off % 1 else 0))
                if root is None:
                    continue
                p = into_range(root, 40, 52)
                for q in (p, p + 7, p + 12):
                    score.add("power", out * beats + off, 0.35, q, 112 if off == int(off) else 96)

    if spec.get("dark"):
        # 濁り: 区切りの頭の 1 拍目に、金管の短 2 度のクラスター（根音と半音上）と増 4 度、弦の高い短 2 度。
        brass = [v for v in ("trombone", "horns", "trumpet", "brass") if v in score.notes]
        for (out, bar, level, first, end) in placed:
            root = root_at(out, 0.0)
            if not first or root is None:
                continue
            at = out * beats
            low = into_range(root, 48, 59)
            for v in brass:
                for p in (low, low + 1, low + 6):
                    score.add(v, at, 0.38, p, 124)
            high = into_range(root, 72, 83)
            for v in ("violin1", "violin2"):
                score.add(v, at, 0.3, high + 1, 118)

    if spec.get("hits"):
        heads = [out for (out, bar, level, first, end) in placed if first]
        for (out, bar, level, first, end) in placed:
            if not end:
                continue
            bar_start = out * beats
            start = bar_start + beats - 2 + 0.25
            bar_end = bar_start + beats
            # その区切りの終わりの後ろを空ける（ほかの層の音を消し、かかる音は切る）。
            for layer, notes in score.notes.items():
                kept = []
                for (st, ln, p, v) in notes:
                    if start - 1e-6 <= st < bar_end:
                        continue
                    if st < start < st + ln:
                        ln = start - st
                    kept.append((st, ln, p, v))
                score.notes[layer] = kept
            # 次の区切りの頭（終わりならループの頭）の根音の半音下に、減七を立てる。
            nxt = next((h for h in heads if h > out), heads[0])
            target = root_at(nxt, 0.0) or root_at(out, 0.0)
            lead = (target - 1) % 12
            dim = [lead, lead + 3, lead + 6, lead + 9]
            times = [(start, 0.14, 112), (start + 0.25, 0.14, 112), (start + 0.5, 0.14, 116), (start + 0.75, 0.3, 127)]
            for (t, ln, vel) in times:
                for v, (lo, hi) in (("violin1", (72, 84)), ("violin1b", (72, 84)), ("violin2", (64, 76)), ("viola", (55, 67))):
                    for pc in dim:
                        score.add(v, t, ln, into_range(pc, lo, hi), vel)
                score.add("cello", t, ln, into_range(lead, 36, 47), vel)
                for v in ("contrabass", "synth_bass", "finger_bass", "synth_bass_2", "tuba"):
                    if v in score.notes:
                        score.add(v, t, ln, into_range(lead, 28, 39), vel)
                for v in ("trombone", "horns", "trumpet", "brass"):
                    if v in score.notes:
                        for pc in dim:
                            score.add(v, t, ln, into_range(pc, 52, 70), vel)
                if "timpani" in score.notes:
                    score.add("timpani", t, ln, into_range(lead, 41, 53), vel)
                if "power" in score.notes:
                    p = into_range(lead, 40, 52)
                    for q in (p, p + 6, p + 12):
                        score.add("power", t, ln, q, vel)
                score.add("drums", t, 0.1, SNARE, vel)
                score.add("drums", t, 0.1, KICK if spec.get("drums") == "kit" else BASS_DRUM, vel)
            score.add("drums", times[-1][0], 0.2, CRASH, 127)

    sections, at = [], 0
    for (start, end, level) in spec["form"]:
        sections.append((at, at + end - start, f"level{level}", (start, end)))
        at += end - start
    return score, total_bars * beats, spec["tempo"], beats, sections


def write_midi(score, total_beats, tempo, beats, path, mix=None, only=None, reuse=False):
    """only: 書き出す楽器の名前の組（測り用。旋律だけ・伴奏だけ）。チャンネルの割り当ては全部のときと同じ。
    reuse: 15 楽器を超えたら、チャンネルを使い回す（tones.py はトラックごとに別々に鳴らすので、音色の組で鳴らす版だけ使える）。"""
    mid = mido.MidiFile(type=1, ticks_per_beat=OUT_TPB)
    meta = mido.MidiTrack()
    meta.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(tempo), time=0))
    meta.append(mido.MetaMessage("time_signature", numerator=beats, denominator=4, time=0))
    # ループの終わりのあとに 2 小節、何も鳴らさない間を置く（書き出しで残響の尾まで録るため。finish.py が頭に重ねる）。
    meta.append(mido.MetaMessage("marker", text="loop_end", time=int(total_beats * OUT_TPB)))
    meta.append(mido.MetaMessage("end_of_track", time=int(2 * beats * OUT_TPB)))
    mid.tracks.append(meta)
    free = [c for c in range(16) if c != DRUM_CH]
    for layer in CHANNELS:
        notes = score.notes.get(layer)
        if not notes:
            continue
        program, volume, pan, reverb = CHANNELS[layer]
        volume = (mix or {}).get(layer, volume)
        if layer == "drums":
            ch = DRUM_CH
        else:
            if not free:
                if not reuse:
                    raise SystemExit("チャンネルが足りない（15 楽器まで）")
                free = [c for c in range(16) if c != DRUM_CH]
            ch = free.pop(0)
        if only is not None and layer not in only:
            continue
        track = mido.MidiTrack()
        track.append(mido.MetaMessage("track_name", name=layer, time=0))
        events = [(0, 0, mido.Message("program_change", channel=ch, program=program)),
                  (0, 0, mido.Message("control_change", channel=ch, control=7, value=volume)),
                  (0, 0, mido.Message("control_change", channel=ch, control=10, value=pan)),
                  (0, 0, mido.Message("control_change", channel=ch, control=91, value=reverb)),
                  (0, 0, mido.Message("control_change", channel=ch, control=93, value=0))]
        for (start, length, pitch, vel) in notes:
            on = int(round(start * OUT_TPB))
            off = max(on + 1, int(round((start + length) * OUT_TPB)) - 4)
            events.append((on, 2, mido.Message("note_on", channel=ch, note=pitch, velocity=vel)))
            events.append((off, 1, mido.Message("note_off", channel=ch, note=pitch, velocity=0)))
        last = {}
        for (beat, kind, value) in score.controls.get(layer, []):
            if kind == "bend":  # ピッチベンドの幅は既定の ±2 半音（200 セント）。
                msg = mido.Message("pitchwheel", channel=ch, pitch=max(-8192, min(8191, int(round(value / 200.0 * 8192)))))
                key = msg.pitch
            else:
                msg = mido.Message("control_change", channel=ch, control=11, value=max(0, min(127, int(round(value * 127)))))
                key = msg.value
            if last.get(kind) != key:
                last[kind] = key
                events.append((int(round(beat * OUT_TPB)), 1.5, msg))
        events.sort(key=lambda e: (e[0], e[1]))
        now = 0
        for (tick, _, msg) in events:
            track.append(msg.copy(time=tick - now))
            now = tick
        mid.tracks.append(track)
    mid.save(path)


MELODY_LAYERS = ("solo", "saw_lead", "lead", "lead2")  # 主旋律を運ぶ楽器（独奏ヴァイオリンとリード）。測りで「旋律」と「伴奏」に分ける。
PEAK_MELODY_LAYERS = MELODY_LAYERS + ("horns", "choir_lead", "violin_hi")  # 山と谷のある版は、サビで旋律を重ねる楽器も。


def main():
    if len(sys.argv) != 4 or sys.argv[2] not in VERSIONS:
        raise SystemExit(f"使い方: arrange.py <楽譜の MIDI> <{'|'.join(VERSIONS)}> <書き出す MIDI>")
    version, out = sys.argv[2], sys.argv[3]
    parts = shift_pickup(read_parts(sys.argv[1]), VERSIONS[version]["piece"])
    score, total_beats, tempo, beats, sections = arrange(parts, version)
    mix = VERSIONS[version].get("mix")
    reuse = bool(VERSIONS[version].get("tone"))
    melody = PEAK_MELODY_LAYERS if VERSIONS[version].get("peak_arrangement") else MELODY_LAYERS
    write_midi(score, total_beats, tempo, beats, out, mix, reuse=reuse)
    # 測り用: 旋律だけ・伴奏だけの MIDI と、区切りの秒数。
    stem = out.rsplit(".", 1)[0]
    write_midi(score, total_beats, tempo, beats, stem + ".melody.mid", mix, only=melody, reuse=reuse)
    write_midi(score, total_beats, tempo, beats, stem + ".backing.mid", mix,
               only=[layer for layer in score.notes if layer not in melody], reuse=reuse)
    bar = beats * 60.0 / tempo
    with open(out + ".sections", "w") as f:
        for (a, b, mode, (start, end)) in sections:
            f.write(f"{a * bar:.4f} {b * bar:.4f} {mode} {start}-{end - 1}\n")
    # 測り用: 動機「タッ タラララララ タンッ×4」の始まる秒と、1 拍の秒数（measure.py の --motif が読む）。
    from swell import motif_halves
    src = Source(parts, beats)
    with open(out + ".motifs", "w") as f:
        for (a, b, mode, (start, end)) in sections:
            for i, src_bar in enumerate(range(start, end)):
                for h in sorted(motif_halves(src.bar_notes("violinone", src_bar))):
                    f.write(f"{((a + i) * beats + h) * 60.0 / tempo:.4f} {60.0 / tempo:.5f}\n")
    seconds = total_beats * 60.0 / tempo
    with open(out + ".loop", "w") as f:
        f.write(f"{seconds:.6f}\n")
    # 音色の組（tones.py）で鳴らす版は、その名前と、同じ編曲のもとの版を書き出す（build.sh が読む）。
    if VERSIONS[version].get("once"):  # 1 回だけ鳴らす曲（決着の曲。finish.py の once）
        open(out + ".once", "w").close()
    if VERSIONS[version].get("ogg_quality"):
        with open(out + ".quality", "w") as f:
            f.write(f"{VERSIONS[version]['ogg_quality']}\n")
    if VERSIONS[version].get("tone"):
        with open(out + ".tone", "w") as f:
            f.write(f"{VERSIONS[version]['tone']} {VERSIONS[version].get('same_as', '-')}\n")
    print(f"{version}: ♩={tempo}, {total_beats // beats} 小節, ループ {seconds:.2f} 秒")


if __name__ == "__main__":
    main()
