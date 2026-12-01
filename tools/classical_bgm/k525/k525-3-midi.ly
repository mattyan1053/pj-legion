% モーツァルト「アイネ・クライネ・ナハトムジーク」K.525 第 3 楽章（Menuetto） を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（common/ と 03_allegretto/。手を入れずに置いてある）。独奏の層は第 1 ヴァイオリン。
#(ly:set-option 'relative-includes #t)
\include "common/version.ily"
\include "common/variables.ily"
\include "common/definitions.ily"
\include "03_allegretto/music.ily"
\include "articulate.ly"
\score {
  \keepWithTag #'played \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } { \global \violinI }
    \new Staff = "violinone" \with { midiInstrument = "violin" } { \global \violinI }
    \new Staff = "violintwo" \with { midiInstrument = "violin" } { \global \violinII }
    \new Staff = "viola" \with { midiInstrument = "viola" } { \global \viola }
    \new Staff = "cello" \with { midiInstrument = "cello" } { \global \cello }
  >>
  \midi { \tempo 4 = 60 }
}
