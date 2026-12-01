% ヴィヴァルディ「調和の霊感」作品 3 第 6 番 第 2 楽章（Largo、ニ短調）を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% チェロとバスの段は休みだけなので、第 1 ヴィオラを低い層（チェロ）に、第 4 ヴァイオリンをヴィオラの層に当てる。pMarkings は拍子と調（休みだけ）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
\version "2.24.0"
\include "articulate.ly"

\include "notes2.ily"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } << \pMarkings \violinI >>
    \new Staff = "violinone" \with { midiInstrument = "violin" } \violinII
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \violinIII
    \new Staff = "viola" \with { midiInstrument = "viola" } \violinIV
    \new Staff = "cello" \with { midiInstrument = "cello" } \violaI
  >>
  \midi { \tempo 4 = 60 }
}
