% ベートーヴェン 弦楽四重奏曲 第 4 番 ハ短調 作品 18-4 第 1 楽章の 4 パートを、パートごとの MIDI に書き出すための原稿（build.sh が使う）。独奏の層には第 1 ヴァイオリンを当てる。
% 楽譜は同じディレクトリの Mutopia の原稿（Mutopia-2006/07/30-790。浄書者がパブリックドメインにした）。
\version "2.24.0"
\include "articulate.ly"
\include "violinoone.ly"
\include "violinotwo.ly"
\include "viola.ly"
\include "cello.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \violinoone
    \new Staff = "violinone" \with { midiInstrument = "violin" } \violinoone
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \violinotwo
    \new Staff = "viola" \with { midiInstrument = "viola" } \viola
    \new Staff = "cello" \with { midiInstrument = "cello" } \cello
  >>
  \midi { \tempo 4 = 120 }
}
