% ドヴォルザーク 交響曲第 9 番「新世界より」第 4 楽章 Allegro con fuoco の頭を、パートごとの MIDI に書き出す原稿。独奏の層は第 1 トランペット。
% 楽譜そのものは同じディレクトリの Mutopia の原稿（手を入れずに置いてある）。build.sh が MIDI にし、overture.py が編曲する。
% 原稿の \cueWhile・\trCueWhile（パート譜に刷る、ほかの楽器の手がかりの音）は、MIDI では鳴らさないので、音をそのまま返すものに置き換える
% （原稿のままだと、手がかりの間の休みが抜けて、弦が数小節早く出る）。調号は MIDI に書かない（移調楽器の調号が、読む側 mido の知らない値になる）。
\version "2.24.0"
\include "articulate.ly"
\include "header.ily"
cueWhile = #(define-music-function (i n d m) (string? string? ly:dir? ly:music?) m)
trCueWhile = #(define-music-function (i n d mc m) (string? string? ly:dir? scheme? ly:music?) m)
\include "woods.notesF.ily"
\include "brass.notesF.ily"
\include "strings.notesF.ily"
\include "percussion.notesF.ily"
\score {
  \keepWithTag #'score \killCues \unfoldRepeats \articulate <<
    \new Devnull \conductormF
    \new Staff = "solo" \trumpetImF
    \new Staff = "violinone" \violinImF
    \new Staff = "violintwo" \violinIImF
    \new Staff = "viola" \violamF
    \new Staff = "cello" \cellomF
    \new Staff = "bass" \bassmF
    \new Staff = "winds" << \fluteImF \fluteIImF \oboeImF \oboeIImF \clarinetImF \clarinetIImF \bassoonImF \bassoonIImF \hornImF \hornIImF \hornIIImF \hornIVmF \trumpetImF \trumpetIImF \tromboneImF \tromboneIImF \bassTrombonemF >>
  >>
  \midi { \context { \Staff \remove "Key_performer" } }
}
