% ヴィヴァルディ「冬」第 2 楽章（Largo） を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
\version "2.24.0"
\include "articulate.ly"
\include "winter2.ly"
\include "winter2a.ly"
\include "winter2b.ly"
\include "winter2c.ly"
\include "winter2d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleWinterTwo
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoWinterTwo
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoWinterTwo
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaWinterTwo
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloWinterTwo
  >>
  \midi { \tempo 4 = 60 }
}
