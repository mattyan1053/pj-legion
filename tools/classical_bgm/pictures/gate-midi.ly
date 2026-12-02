% ムソルグスキー「展覧会の絵」第 10 曲「キエフの大門」（ピアノ）の Allegro の所 を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。原稿の \score も MIDI を書くので、build.sh は
% トラックの名前に solo のある MIDI（こちらの \score）を選ぶ。右手を独奏と第 1・第 2 ヴァイオリン、左手をヴィオラとチェロの層に当てる。
\version "2.24.0"
\include "articulate.ly"
\include "great-gate.ly"
\score {
  \keepWithTag #'midi \unfoldRepeats \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } { \allegroGlobal \allegroUpper }
    \new Staff = "violinone" \with { midiInstrument = "violin" } { \allegroGlobal \allegroUpper }
    \new Staff = "violintwo" \with { midiInstrument = "violin" } { \allegroGlobal \allegroUpper }
    \new Staff = "viola" \with { midiInstrument = "viola" } { \allegroGlobal \allegroLower }
    \new Staff = "cello" \with { midiInstrument = "cello" } { \allegroGlobal \allegroLower }
  >>
  \midi { \tempo 4 = 120 }
}
