% ベートーヴェン「コリオラン」序曲 作品 62 を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（弦のパートだけ。手を入れずに置いてある）。第 1 ヴァイオリンを独奏と第 1 ヴァイオリン、
% 第 2 ヴァイオリン・ヴィオラ・チェロを同じ名前の層に当てる。
\version "2.24.0"
\include "articulate.ly"
\include "global.ly"
\include "violino-1.ly"
\include "violino-2.ly"
\include "viola-1.ly"
\include "violoncello.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } << \global \violinoI >>
    \new Staff = "violinone" \with { midiInstrument = "violin" } << \global \violinoI >>
    \new Staff = "violintwo" \with { midiInstrument = "violin" } << \global \violinoII >>
    \new Staff = "viola" \with { midiInstrument = "viola" } << \global \violaI >>
    \new Staff = "cello" \with { midiInstrument = "cello" } << \global \violoncello >>
  >>
  \midi { \tempo 4 = 120 }
}
