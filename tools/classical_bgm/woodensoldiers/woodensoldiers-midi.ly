% チャイコフスキー「子供のアルバム」作品 39 第 5 曲「木の兵隊の行進」（ピアノ）。右手を独奏と第 1・第 2 ヴァイオリン、左手をヴィオラとチェロの層に当てる を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。原稿の \score も MIDI を書くので、build.sh は
% トラックの名前に solo のある MIDI（こちらの \score）を選ぶ。
\version "2.24.0"
\include "articulate.ly"

\include "05MarchOfTheWoodenSoldiers.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } << \global \upper >>
    \new Staff = "violinone" \with { midiInstrument = "violin" } << \global \upper >>
    \new Staff = "violintwo" \with { midiInstrument = "violin" } << \global \upper >>
    \new Staff = "viola" \with { midiInstrument = "viola" } << \global \lower >>
    \new Staff = "cello" \with { midiInstrument = "cello" } << \global \lower >>
  >>
  \midi { \tempo 4 = 120 }
}
