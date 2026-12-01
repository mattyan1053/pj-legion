% ベートーヴェン ピアノソナタ第 14 番「月光」第 1 楽章 を、パートごとの MIDI に書き出すための原稿（build.sh が使う。会話の静かな編曲 quiet.py の素材）。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（moonlight1-let.ly。手を入れずに置いてある）。原稿の \score も MIDI を書くので、build.sh は
% トラックの名前に solo のある MIDI（こちらの \score）を選ぶ。旋律（topmain）を独奏、内声（topsecondary）を第 1・第 2 ヴァイオリン、左手（bottom）をヴィオラとチェロの層に当てる。
\version "2.24.0"
\include "articulate.ly"
% 原稿が使う override-auto-beam-setting（連桁の向きを決める古い関数。2.24 に無い）を、何もしない関数として置く（楽譜の見た目だけの指定で、音は変わらない）。
#(define (override-auto-beam-setting . args) (make-music 'SequentialMusic))
\include "moonlight1-let.ly"
\score {
  \articulate <<
    \new Staff = "solo" \with { midiInstrument = "violin" } \topmain
    \new Staff = "violinone" \with { midiInstrument = "violin" } \topsecondary
    \new Staff = "violintwo" \with { midiInstrument = "violin" } \topsecondary
    \new Staff = "viola" \with { midiInstrument = "viola" } \bottom
    \new Staff = "cello" \with { midiInstrument = "cello" } \bottom
  >>
  \midi { \tempo 4 = 60 }
}
