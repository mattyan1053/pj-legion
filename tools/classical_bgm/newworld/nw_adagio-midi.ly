% ドヴォルザーク 交響曲第 9 番「新世界より」第 1 楽章（Adagio の序奏と Allegro molto の頭）を、パートごとの MIDI に書き出す原稿。独奏の層はチェロ。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が MIDI にし、overture.py が編曲する。
% 原稿の \cueWhile・\trCueWhile（パート譜に刷る、ほかの楽器の手がかりの音）は、MIDI では鳴らさないので、音をそのまま返すものに置き換える
% （原稿のままだと、手がかりの間の休みが抜けて、弦が数小節早く出る）。調号は MIDI に書かない（移調楽器の調号が、読む側 mido の知らない値になる）。
\version "2.24.0"
\include "articulate.ly"
\include "header.ily"
cueWhile = #(define-music-function (i n d m) (string? string? ly:dir? ly:music?) m)
trCueWhile = #(define-music-function (i n d mc m) (string? string? ly:dir? scheme? ly:music?) m)
\include "woods.notesA.ily"
\include "brass.notesA.ily"
\include "strings.notesA.ily"
\include "percussion.notesA.ily"
\score {
  \keepWithTag #'score \killCues \unfoldRepeats \articulate <<
    \new Devnull \conductormA
    \new Staff = "solo" \cellomA
    \new Staff = "violinone" \violinImA
    \new Staff = "violintwo" \violinIImA
    \new Staff = "viola" \violamA
    \new Staff = "cello" \cellomA
    \new Staff = "bass" \bassmA
    \new Staff = "winds" << \fluteImA \fluteIImA \oboeImA \oboeIImA \clarinetImA \clarinetIImA \bassoonImA \bassoonIImA \hornImA \hornIImA \hornIIImA \hornIVmA \trumpetImA \trumpetIImA \tromboneImA \tromboneIImA \bassTrombonemA >>
    \new Staff = "flute" \fluteImA
    \new Staff = "horn" \hornIIImA
  >>
  \midi { \context { \Staff \remove "Key_performer" } }
}
