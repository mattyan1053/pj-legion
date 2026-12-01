% モーツァルト「アイネ・クライネ・ナハトムジーク」第 1 楽章の 4 パートを、パートごとの MIDI に書き出すための原稿（build.sh が使う）。独奏の層には第 1 ヴァイオリンを当てる。
% 楽譜は同じディレクトリの Mutopia の原稿（Mutopia-2007/01/01-900。浄書者がパブリックドメインにした）。
\version "2.24.0"
\include "articulate.ly"
\include "violin1.ly"
\include "violin2.ly"
\include "viola.ly"
\include "cello.ly"
\score {
  \articulate \withmidi <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \violinOne
    \new Staff = "violinone" \with { midiInstrument = "violin" } \violinOne
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \violinTwo
    \new Staff = "viola" \with { midiInstrument = "viola" } \viola
    \new Staff = "cello" \with { midiInstrument = "cello" } \cello
  >>
  \midi { \tempo 4 = 120 }
}
