% ヴィヴァルディ「秋」第 3 楽章（Allegro。狩り）を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（autumn3*.ly。CC BY-SA 3.0）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
% articulate.ly は、トリルとスタッカートを MIDI の音に書き下す（LilyPond の同梱物）。
\version "2.24.0"
\include "articulate.ly"
\include "autumn3.ly"
\include "autumn3a.ly"
\include "autumn3b.ly"
\include "autumn3c.ly"
\include "autumn3d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleAutumnThree
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoAutumnThree
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoAutumnThree
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaAutumnThree
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloAutumnThree
  >>
  \midi { \tempo 4 = 120 }
}
