#!/usr/bin/env bash
# クラシックの編曲の BGM を、楽譜のデータから ogg まで作る（README.md）。
#   tools/classical_bgm/build.sh [書き出す先（既定: assets/audio/classical）]
# WORK=<場所> を付けると、途中の MIDI と WAV をそこに残す（付けなければ消す）。
# VERSIONS="<版>:<楽譜> ..." を付けると、その版だけ作る（例: VERSIONS="winter_dark_grave2:winter1"）。
# 要るもの: lilypond（2.24）、fluidsynth、ffmpeg（libvorbis）、Python の mido・numpy・scipy・soundfile・pyloudnorm、
# サウンドフォント FluidR3_GM（MIT。apt の fluid-soundfont-gm）。別のものを使うなら SF2 にパスを入れる。
# 音色の組で鳴らす版（新重・山1〜4・夏。tones.py）は、楽器ごとに別の音源を使う。場所は環境変数で渡す（無ければ既定の場所）:
#   SF2_MUSESCORE  MuseScore_General_Full.sf2（MIT。apt の musescore-general-soundfont-lossless）
#   SF2_DRUMS      Red_Zeppelin_4_LV2.sf2（AVL Drumkits、CC BY-SA 3.0。apt の avldrums.lv2-soundfont）
#   VSCO           VSCO 2 CE（CC0）を置いた場所（README.md の「要るもの」）
# 楽器ごとの音源の表は tones.py の TONES。音源そのものはリポジトリに入れない。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
out="${1:-$root/assets/audio/classical}"
sf2="${SF2:-/usr/share/sounds/sf2/FluidR3_GM.sf2}"
[ -f "$sf2" ] || { echo "サウンドフォントが無い: $sf2（apt install fluid-soundfont-gm）" >&2; exit 1; }
work="${WORK:-$(mktemp -d)}"
[ -n "${WORK:-}" ] || trap 'rm -rf "$work"' EXIT
mkdir -p "$work" "$out"

# 1. 楽譜（Mutopia の LilyPond 2.12 の原稿）を 2.24 の書き方に直し、パートごとの MIDI にする。
#    winter: 「冬」第 1 楽章、summer: 「夏」第 3 楽章 Presto、spring: 「春」第 1 楽章、autumn: 「秋」第 1 楽章。
#    会話の静かな編曲（quiet.py）の楽譜: winter2・autumn2・summer2（各第 2 楽章）、spring3（「春」第 3 楽章）。
for piece in winter:winter1 summer:summer3 spring:spring1 autumn:autumn1 autumn:autumn3 \
		winter:winter2 summer:summer2 autumn:autumn2 spring:spring3; do
	dir="${piece%%:*}"; name="${piece##*:}"
	cp "$here/$dir"/*.ly "$work"/
	# 「夏」の原稿の頭の old-relative（2.24 に無い）は消す。和音は \relative の外にだけあるので、音の高さは変わらない。
	sed -i "/ly:set-option 'old-relative/d" "$work/$name"*.ly
	# 「春」第 3 楽章の原稿の古い書き方 -|（2.24 で読めない）を、同じ意味の -! に直す（音の高さと長さは変わらない）。
	[ "$name" = spring3 ] && sed -i 's/-|/-!/g' "$work/$name"*.ly
	convert-ly -e -f 2.12.3 "$work/$name"*.ly "$work/$dir-header.ly" >/dev/null 2>&1
	sed -i 's/^\\version "2.12.3"/\\version "2.24.0"/' "$work/$name"*.ly
	(cd "$work" && lilypond -s -dmidi-extension=mid -o "$name" "$name-midi.ly")
done

# 1b. ほかの楽譜（Mutopia の、パートのファイルの名前が曲ごとに違う原稿）。曲ごとの場所で 2.24 の書き方に直し、
#    こちらで書いた <曲>-midi.ly（どのパートをどの層に当てるか）で MIDI にする。
#    fate: ベートーヴェン「運命」第 1 楽章、kleine: モーツァルト「アイネ・クライネ・ナハトムジーク」第 1 楽章、nobm: ムソルグスキー「禿山の一夜」（ピアノ編）。
#    会話の静かな編曲の楽譜: op3（ヴィヴァルディ 作品 3 第 6 番 第 2 楽章）、k421（モーツァルト K.421 第 1 楽章）、k525-2・k525-3（K.525 第 2・第 3 楽章）、
#    moonlight（「月光」第 1 楽章）、pathetique（「悲愴」第 2 楽章）。
for piece in fate:fate1 kleine:kleine1 nobm:nobm1 quartet18:q18 \
		op3:op3 k421:k421 k525:k525-2 k525:k525-3 moonlight:moonlight pathetique:pathetique \
		mountainking:mountainking erlkonig:erlkonig woodensoldiers:woodensoldiers coriolan:coriolan \
		pictures:gate pictures:promenade pictures:catacombae newworld:nw_largo newworld:nw_adagio newworld:nw_finale; do
	dir="${piece%%:*}"; name="${piece##*:}"
	mkdir -p "$work/$dir"
	cp -r "$here/$dir"/. "$work/$dir"/
	find "$work/$dir" -name '*.ly' -o -name '*.ily' | while read -r f; do convert-ly -e "$f" >/dev/null 2>&1 || true; done
	# 「展覧会の絵」の原稿は、楽譜の見た目の印に古い名前の MarkEvent を使う（2.24 では AdHocMarkEvent。音は変わらない）。
	[ "$dir" = pictures ] && sed -i "s/'MarkEvent/'AdHocMarkEvent/g" "$work/$dir"/*.ily
	(cd "$work/$dir" && lilypond -s -dmidi-extension=mid -o "$name" "$name-midi.ly")
	# 原稿の中に別の \score（\book）があると、MIDI が何本か出来る。こちらの \score は、トラックの名前に solo がある 1 本。
	python3 -c 'import sys, mido; print(next(p for p in sys.argv[1:] if any(t.name.rstrip(":") == "solo" for t in mido.MidiFile(p).tracks)))' \
		"$work/$dir/$name"*.mid | xargs -I{} cp {} "$work/$name.mid"
done

# 2. 版ごとに編曲し、音にして、ループする ogg にする（版 -> 楽譜）。
#    緩急のある版（winter_wave_*）と暗く重い版（winter_dark_*）と山と谷のある版（winter_peak_*）は、強い所の山がつかえたら抑えて大きさをそろえ（finish.py の limit）、
#    旋律だけ・伴奏だけの音も書き出して、区切りごとの緩急と主旋律を測る（sections.py）。MEASURE=1 なら、ほかの版も測る。
#    音色の組で鳴らす版（arrange.py が .tone を書く）は、もとの版があれば MIDI がそれと同じ（音符を変えていない）ことを確かめてから、
#    tones.py で楽器ごとに音源を選んで鳴らす。楽器ごとの音は $work/<版>.stems/ に残す（measure.py --wobble の STEMS 用）。
render() {
	if [ -f "$work/$version.mid.tone" ]; then
		read -r tone same < "$work/$version.mid.tone"
		if [ "$same" != "-" ]; then
			python3 "$here/arrange.py" "$work/$score.mid" "$same" "$work/$version.same.mid" >/dev/null
			cmp "$work/$version.mid" "$work/$version.same.mid" || { echo "$version: 編曲が $same と違う" >&2; exit 1; }
		fi
		stems=(); [ "$1" = "$work/$version.mid" ] && stems=(--stems "$work/$version.stems")
		python3 "$here/tones.py" "$1" "$tone" "$2" "${stems[@]}"
	else
		fluidsynth -ni -q -g 0.6 -r 44100 -R 1 -C 0 -T wav -F "$2" "$sf2" "$1" >/dev/null
	fi
}
#    会話の静かな編曲（talk_*。quiet.py）は、ogg の品質を下げる（.quality。曲が静かで、低い品質でも崩れにくい。exe を軽くする）。
TALK_VERSIONS="talk_winter2:winter2 talk_autumn2:autumn2 talk_summer2:summer2 talk_spring3:spring3 talk_op3:op3 \
	talk_romanze:k525-2 talk_menuetto:k525-3 talk_k421:k421 talk_moonlight:moonlight talk_pathetique:pathetique talk_dawn:nobm1"
for pair in ${VERSIONS:-winter_peak4:winter1 summer_peak:summer3 summer_storm:summer3 spring_peak:spring1 autumn_peak:autumn1 fate_peak:fate1 kleine_peak:kleine1 nobm_peak:nobm1 hunt_peak:autumn3 quartet_peak:q18 mountain_peak:mountainking erlking_peak:erlkonig soldiers_peak:woodensoldiers coriolan_peak:coriolan gate_peak:gate victory_gate:gate menu_promenade:promenade defeat_catacombae:catacombae $TALK_VERSIONS}; do
	version="${pair%%:*}"; score="${pair##*:}"
	python3 "$here/arrange.py" "$work/$score.mid" "$version" "$work/$version.mid"
	render "$work/$version.mid" "$work/$version.wav"
	mode=""; case "$version" in winter_wave_*|winter_dark_*|winter_peak*|spring_peak|autumn_peak|fate_peak|kleine_peak|nobm_peak|hunt_peak|quartet_peak|mountain_peak|erlking_peak|soldiers_peak|coriolan_peak|gate_peak|victory_gate|menu_promenade|defeat_catacombae|title_*|talk_*) mode="limit";; esac
	[ -f "$work/$version.mid.once" ] && mode="$mode once"
	quality=4; [ -f "$work/$version.mid.quality" ] && quality="$(cat "$work/$version.mid.quality")"
	OGG_QUALITY="$quality" python3 "$here/finish.py" "$work/$version.wav" "$(cat "$work/$version.mid.loop")" "$out/$version.ogg" $mode
	rm -f "$out/$version.loop.wav"
	if [ -n "$mode" ] || [ -n "${MEASURE:-}" ]; then
		render "$work/$version.melody.mid" "$work/$version.melody.wav"
		render "$work/$version.backing.mid" "$work/$version.backing.wav"
		python3 "$here/sections.py" "$work/$version.wav" "$work/$version.melody.wav" "$work/$version.backing.wav" "$work/$version.mid.sections"
	fi
done
