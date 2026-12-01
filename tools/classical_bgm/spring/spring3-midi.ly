% ヴィヴァルディ「春」第 3 楽章（Danza pastorale） を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
\version "2.24.0"
\include "articulate.ly"
\include "spring3.ly"
\include "spring3a.ly"
\include "spring3b.ly"
\include "spring3c.ly"
\include "spring3d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleSpringThree
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoSpringThree
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoSpringThree
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaSpringThree
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloSpringThree
  >>
  \midi { \tempo 4 = 60 }
}
