% シューベルト「魔王」D.328（歌とピアノ）。歌を独奏、右手（3 連の連打）を第 1・第 2 ヴァイオリン、左手をヴィオラとチェロの層に当てる を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。原稿の \score も MIDI を書くので、build.sh は
% トラックの名前に solo のある MIDI（こちらの \score）を選ぶ。
\version "2.24.0"
\include "articulate.ly"

\include "Erlkoenig.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \meloNoteMidi
    \new Staff = "violinone" \with { midiInstrument = "violin" } \pianoHautNoteMidi
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \pianoHautNoteMidi
    \new Staff = "viola" \with { midiInstrument = "viola" } \pianoBasNoteMidi
    \new Staff = "cello" \with { midiInstrument = "cello" } \pianoBasNoteMidi
  >>
  \midi { \tempo 4 = 120 }
}
