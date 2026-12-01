% ヴィヴァルディ「夏」第 2 楽章（Adagio – Presto） を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
\version "2.24.0"
\include "articulate.ly"
\include "summer2.ly"
\include "summer2a.ly"
\include "summer2b.ly"
\include "summer2c.ly"
\include "summer2d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleSummerTwo
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoSummerTwo
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoSummerTwo
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaSummerTwo
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloSummerTwo
  >>
  \midi { \tempo 4 = 60 }
}
