% モーツァルト 弦楽四重奏曲 K.421 第 1 楽章（ニ短調）。独奏の層は第 1 ヴァイオリン を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
\version "2.24.0"
\include "articulate.ly"
\include "defs.ily"
\include "violin1-i.ily"
\include "violin2-i.ily"
\include "viola-i.ily"
\include "cello-i.ily"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \unfoldRepeats \violinIFirstMov
    \new Staff = "violinone" \with { midiInstrument = "violin" } \unfoldRepeats \violinIFirstMov
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \unfoldRepeats \violinIIFirstMov
    \new Staff = "viola" \with { midiInstrument = "viola" } \unfoldRepeats \violaFirstMov
    \new Staff = "cello" \with { midiInstrument = "cello" } \unfoldRepeats \celloFirstMov
  >>
  \midi { \tempo 4 = 60 }
}
