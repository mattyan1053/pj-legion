% グリーグ「ペール・ギュント」より「山の魔王の宮殿にて」（ピアノ編）。右手の上の声を独奏と第 1 ヴァイオリン、下の声を第 2 ヴァイオリン、左手をヴィオラとチェロの層に当てる を、パートごとの MIDI に書き出すための原稿（build.sh が使う）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。原稿の \score も MIDI を書くので、build.sh は
% トラックの名前に solo のある MIDI（こちらの \score）を選ぶ。
\version "2.24.0"
\include "articulate.ly"

\include "Dans_l_antre_du_roi_de_la_montagne.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } << \global \rightOne >>
    \new Staff = "violinone" \with { midiInstrument = "violin" } << \global \rightOne >>
    \new Staff = "violintwo" \with { midiInstrument = "violin" } << \global \rightTwo >>
    \new Staff = "viola" \with { midiInstrument = "viola" } << \global \left >>
    \new Staff = "cello" \with { midiInstrument = "cello" } << \global \left >>
  >>
  \midi { \tempo 4 = 120 }
}
