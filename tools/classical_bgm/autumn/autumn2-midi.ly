% ヴィヴァルディ「秋」第 2 楽章（Adagio molto） を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
\version "2.24.0"
\include "articulate.ly"
\include "autumn2.ly"
\include "autumn2a.ly"
\include "autumn2b.ly"
\include "autumn2c.ly"
\include "autumn2d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleAutumnTwo
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoAutumnTwo
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoAutumnTwo
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaAutumnTwo
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloAutumnTwo
  >>
  \midi { \tempo 4 = 60 }
}
