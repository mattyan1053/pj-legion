% ヴィヴァルディ「秋」第 1 楽章（Allegro。村人の踊りと歌）を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（autumn1*.ly。CC BY-SA 3.0）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
% articulate.ly は、トリルとスタッカートを MIDI の音に書き下す（LilyPond の同梱物）。
\version "2.24.0"
\include "articulate.ly"
\include "autumn1.ly"
\include "autumn1a.ly"
\include "autumn1b.ly"
\include "autumn1c.ly"
\include "autumn1d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleAutumnOne
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoAutumnOne
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoAutumnOne
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaAutumnOne
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloAutumnOne
  >>
  \midi { \tempo 4 = 120 }
}
