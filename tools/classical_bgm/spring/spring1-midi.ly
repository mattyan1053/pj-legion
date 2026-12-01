% ヴィヴァルディ「春」第 1 楽章（Allegro）を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（spring1*.ly。CC BY-SA 3.0）。build.sh が convert-ly で 2.24 の書き方に直してから読む。
% articulate.ly は、トリルとスタッカートを MIDI の音に書き下す（LilyPond の同梱物）。
\version "2.24.0"
\include "articulate.ly"
\include "spring1.ly"
\include "spring1a.ly"
\include "spring1b.ly"
\include "spring1c.ly"
\include "spring1d.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \ViolinoPrincipaleSpringOne
    \new Staff = "violinone" \with { midiInstrument = "violin" } \ViolinoPrimoSpringOne
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \ViolinoSecondoSpringOne
    \new Staff = "viola" \with { midiInstrument = "viola" } \AltoViolaSpringOne
    \new Staff = "cello" \with { midiInstrument = "cello" } \VioloncelloSpringOne
  >>
  \midi { \tempo 4 = 120 }
}
