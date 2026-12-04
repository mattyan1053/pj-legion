#!/usr/bin/env bash
# リポジトリの置き方を確かめ、プロジェクトを画面なしで取り込み、テスト（tests/）を実行し、
# メインシーンで自動の対戦（game/autoplay.gd）を最後まで進めて、スクリプトのエラーが出ないことを確かめる。
# CI と手元で同じものを使う。テストと自動の対戦は、取り込みのあと並べて回す。
# 終わりに、まとまりごとに掛かった秒数を出す。
#
#   tools/check.sh /path/to/godot          PR ごとの検査（CI の check）
#   tools/check.sh --full /path/to/godot   長い検査（時間の掛かるテストと、自動の対戦のほかのマップ、
#                                          スクリーンショットの場面のいくつかを撮らずに作ること、も回す）
#   tools/check.sh --full --part=sweeps /path/to/godot   長い検査のうち、通しの点検の長い道とスクリーンショットの場面だけ
#   tools/check.sh --full --part=rest /path/to/godot     長い検査のうち、それ以外（テスト・自動の対戦・長いテスト）だけ
#                                          （2 つのジョブに分けて並べるため。docs/README.md の「検査の分け方」）
set -euo pipefail

full=""
part=""
while [ $# -gt 0 ]; do
  case "$1" in
    --full) full="--full" ;;
    --part=sweeps | --part=rest) part="${1#--part=}" ;;
    --part=*)
      echo "check: --part は sweeps か rest（${1#--part=} は知らない）" >&2
      exit 2
      ;;
    -*)
      echo "check: 知らない引数 $1（使えるのは --full と --part=sweeps|rest）" >&2
      exit 2
      ;;
    *) break ;;
  esac
  shift
done
if [ -n "$part" ] && [ -z "$full" ]; then
  echo "check: --part は --full と一緒に使う（PR ごとの検査は分けない）" >&2
  exit 2
fi
[ $# -le 1 ] || { echo "check: 引数が多い（$*）" >&2; exit 2; }
GODOT="${1:-godot}"
# 長い検査の部分。part が空なら全部、sweeps なら通しの点検の長い道とスクリーンショットの場面、rest ならそれ以外を回す。
want() {
  [ -z "$part" ] || [ "$part" = "$1" ]
}
cd "$(dirname "$0")/.."

# --- Godot を使わない検査 ---
problems=0
problem() {
  echo "check: $1" >&2
  problems=1
}

# スクリプトの .uid は Godot が作る。コミットし忘れると、別の環境で参照が切れる。
while IFS= read -r script; do
  git ls-files --error-unmatch "$script.uid" >/dev/null 2>&1 || problem "$script.uid がコミットされていない"
done < <(git ls-files '*.gd')

# 素材は、置いたディレクトリか、その親（assets/ より下）に LICENSE* を持つ。
while IFS= read -r file; do
  dir="$(dirname "$file")"
  found=0
  while [ "$dir" != "assets" ] && [ "$dir" != "." ]; do
    if compgen -G "$dir/LICENSE*" >/dev/null; then
      found=1
      break
    fi
    dir="$(dirname "$dir")"
  done
  [ "$found" = 1 ] || problem "$file にライセンスの表記（LICENSE*）が無い"
done < <(git ls-files 'assets/**' | grep -vE '\.import$|/(LICENSE[^/]*|README\.md)$')

[ "$problems" = 0 ] || exit 1

# --- Godot を使う検査 ---
logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT

# スクリプトが読み込めないと Godot は終わらずに待ち続けることがあるので、時間で打ち切る（秒）。
# 長い検査は、いちばん長いまとまりが CI で 5 分ほど（11/29 に 296〜300 秒。手元の 4 コアでは 3 分半ほど）。
# ジョブの上限（full-check の 10 分）から、取り込みと用意のぶんを引いた中で、余裕を持たせる。
if [ -n "$full" ]; then
  RUN_TIMEOUT="${RUN_TIMEOUT:-480}"
else
  RUN_TIMEOUT="${RUN_TIMEOUT:-120}"
fi
# 取り込みの打ち切り（秒）。新しい作業ツリーでは素材を全部取り込むので、手元の 4 コアで 2 分を越えることがある
# （まとまりの打ち切りと同じ秒数だと、最初の検査が取り込みで落ちる）。控えのある CI と 2 回目からは数秒。
IMPORT_TIMEOUT="${IMPORT_TIMEOUT:-900}"
# 掛かった秒数を $logs/<名前>.time に書く。打ち切られたら、そう書く（終了コード 124）。
run() {
  local name="$1"
  shift
  local started=$SECONDS code=0
  timeout "$RUN_TIMEOUT" "$GODOT" --headless --path . "$@" >"$logs/$name.log" 2>&1 || code=$?
  if [ "$code" = 124 ]; then
    echo "$name: $((SECONDS - started)) 秒（${RUN_TIMEOUT} 秒で打ち切り）" >"$logs/$name.time"
  else
    echo "$name: $((SECONDS - started)) 秒" >"$logs/$name.time"
  fi
  return "$code"
}
# 並べて回すまとまり。名前を names に、プロセスを pids に積む（ログは混ぜずに、終わってから順に出す）。
names=()
pids=()
start() {
  local name="$1"
  run "$@" &
  names+=("$name")
  pids+=($!)
}
# 長い検査で、撮らずに作るスクリーンショットの場面（tools/screenshots.gd）。ルールや数値が変わると作れなくなりやすいもの。
# 全部を作ると 5 分ほど掛かるので、いくつかに絞る（全部は、撮る人が tools/screenshots.sh で確かめる）。
# 2 つのまとまりに分けて並べて回す（どちらも 30 秒ほど）。story_open_all は story_cleared の前に置き、前の場面の状態が残らないことも見る。
SHOTS_IN_FULL_A="mid_boss,forecast_skill,forecast_defeat,phase_camera,story_open_all,story_cleared"
SHOTS_IN_FULL_B="skill_fireball,skill_shadow,ult_eruption,result,trait_focus,after.military.ridge_hold.1.0"

started=$SECONDS
# 取り込み。前半で素材を取り込み直し、クラスの名前の控えなど（.godot/）を書き終えて、印（loading_editor_layout の DONE）を出す。
# 後半はエディタの立ち上げ（メインのシーンを読む、エディタの設定を書く）だけで、.godot/ はもう変わらず、手元で 3〜4 秒、CI で 5 秒ほど掛かる。
# 後半で確かめられること（メインのシーンが読めること）は、下の自動の対戦が確かめるので、印が出たら取り込みを止めて先へ進む
# （止めるのは、後半が何かを書くより前。エディタの設定は、後半の終わりにしか書かない）。印が出ずに終わったら、取り込みの成否で決める。
timeout "$IMPORT_TIMEOUT" "$GODOT" --headless --path . --import >"$logs/import.log" 2>&1 &
import_pid=$!
until grep -q "DONE.*loading_editor_layout" "$logs/import.log" || ! kill -0 "$import_pid" 2>/dev/null; do
  sleep 0.1
done
if grep -q "DONE.*loading_editor_layout" "$logs/import.log" && kill -0 "$import_pid" 2>/dev/null; then
  kill -TERM "$import_pid" 2>/dev/null || true
  wait "$import_pid" || true
  echo "import: $((SECONDS - started)) 秒（前半が済んだので止めた）" >"$logs/import.time"
else
  import_code=0
  wait "$import_pid" || import_code=$?
  echo "import: $((SECONDS - started)) 秒" >"$logs/import.time"
  if [ "$import_code" != 0 ]; then
    cat "$logs/import.log"
    if [ "$import_code" = 124 ]; then
      echo "check: 取り込みが ${IMPORT_TIMEOUT} 秒で終わらなかった（IMPORT_TIMEOUT で延ばせる）" >&2
    else
      echo "check: 取り込みが失敗した（終了コード $import_code）" >&2
    fi
    exit 1
  fi
fi
cat "$logs/import.log"
# テストと自動の対戦は互いに関わらないので、並べて回す。
# `test_long_` でないテストは 3 つのまとまりに分ける（1 つだと、CI でいちばん長いまとまりになる）。
# TESTS_A と TESTS_B に挙げたファイル（時間の掛かるもの）を別に回し、残りを全部 tests で回す（足したテストが漏れない）。
# 控えた CPU どうしの 1 局（tests/support/cpu_game.gd）はプロセスごとに 1 回回すので、それを読むファイルは TESTS_A にまとめる。
# 釣り合いは、終わりに出る「（ファイル）」の秒数を見て直す。
TESTS_A="test_finisher.gd,test_battle_log.gd,test_battle_record.gd,test_replay_board.gd,test_steady_frames.gd,test_cpu_player.gd,test_battle_stats.gd,test_cpu_match.gd,test_hand_map.gd,test_monsters.gd,test_horde.gd,test_seam.gd,test_forecast_matches.gd,test_log_opens_at_latest.gd"
TESTS_B="test_card_flight.gd,test_seam_view.gd,test_unit_looks.gd,test_unit_motion.gd,test_stronghold.gd,test_board_generator.gd,test_episode_data.gd,test_board_ground.gd,test_story.gd,test_wrap_audit.gd,test_sound.gd"
if want rest; then
  start tests -s res://tools/run_tests.gd -- --except="$TESTS_A,$TESTS_B"
  start tests_a -s res://tools/run_tests.gd -- --only="$TESTS_A"
  start tests_b -s res://tools/run_tests.gd -- --only="$TESTS_B"
  # 自動の対戦。画面の描画を待たずに進める（--fixed-fps）。終わらなければ、コマ数で打ち切る。
  # 場面を 2 つのまとまり（イベントを再生する場面と、操作の決まりの場面。game/autoplay.gd の GROUPS）に分けて、並べて回す。
  start autoplay --fixed-fps 60 --quit-after 20000 -- --autoplay --only events $full
  start autoplay_ui --fixed-fps 60 --quit-after 20000 -- --autoplay --only ui $full
  # 操作の決まりの場面は、横長の画面（3440x1440 の窓。docs/screen-size.md）でも回す（部品が重ならない・はみ出さないこと）。
  # PR ごとの検査では、対戦の画面と対戦設定の場面（UI_WIDE）だけ。ほかの場面（CPU の手番、タイトル、部隊編成、ストーリーの 1 話の通し）の横長は、
  # 長い検査で回す（Godot を起動するだけで 4 秒ほど掛かり、場面を足すほど PR ごとの検査が伸びるため）。
  UI_WIDE="inspection,setup,system_menu,minimap"
  start autoplay_ui_wide --fixed-fps 60 --quit-after 20000 -- --autoplay --only "$([ -n "$full" ] && echo ui || echo "$UI_WIDE")" --size 3440x1440
fi
if [ -n "$full" ] && want rest; then
  # 長いテスト（`test_long_`）は、ここで 3 つのまとまりに分ける。全マップで CPU どうしが最後まで進むテストは、
  # 軍の並びごとに 1 つずつ（マップが増えると、この 2 つが伸びる）。残りは、ほかの長いテスト全部
  # （どの話も人の側が勝てるテストは、下の --part=sweeps の側で回す）。
  start tests_long_maps_military -s res://tools/run_tests.gd -- --long-only --only=on_every_map_finish_military_first
  start tests_long_maps_fantasy -s res://tools/run_tests.gd -- --long-only --only=on_every_map_finish_fantasy_first
  start tests_long_rest -s res://tools/run_tests.gd -- --long-only --except=on_every_map_finish_,every_story_battle_
fi
if [ -n "$full" ] && want sweeps; then
  # 通しの点検の長い道（game/autoplay_sweeps.gd。tools/sweep.sh と同じもの）。話を全部と、対戦モードの全部のマップ × 選べる決まりの入・切。
  # 話は物語を 2 つのまとまりに分ける（--story-part。全部の話を勝ち負けと全部の答えで通すと、1 つでは 3 分を超える）。
  start sweep_story_1 --fixed-fps 60 -- --autoplay --story-all --story-part=1/2
  start sweep_story_2 --fixed-fps 60 -- --autoplay --story-all --story-part=2/2
  start sweep_versus --fixed-fps 60 -- --autoplay --versus-all
  # どの話も人の側が勝てる長いテスト（tests/tools/test_story_winnable.gd）。物語ごとに 2 つ（MILITARY の物語と、ほかの物語）。
  # 話を回すものなので、通しの点検と同じ部分に置く（--part=rest がこれで重くなりすぎないように）。
  start tests_long_story_military -s res://tools/run_tests.gd -- --long-only --only=every_story_battle_military
  start tests_long_story_others -s res://tools/run_tests.gd -- --long-only --only=every_story_battle_other_stories
  start shots_a -- --shots "$SHOTS_IN_FULL_A" --dry-run
  start shots_b -- --shots "$SHOTS_IN_FULL_B" --dry-run
fi
status=0
for i in "${!pids[@]}"; do
  wait "${pids[$i]}" || { status=1; echo "check: ${names[$i]} が失敗した" >&2; }
done
for name in "${names[@]}"; do
  cat "$logs/$name.log"
done
# どのまとまりに何秒掛かったか（次に伸びたとき、どこが伸びたか分かるように）。
echo "check: 掛かった時間（全体 $((SECONDS - started)) 秒）"
for name in import "${names[@]}"; do
  echo "  $(cat "$logs/$name.time")"
done
[ "$status" = 0 ] || { echo "check: テストか自動の対戦（か、スクリーンショットの場面）が失敗した" >&2; exit 1; }

if cat "$logs"/*.log | grep -E "SCRIPT ERROR|Parse Error|^ERROR" >/dev/null; then
  echo "check: エラーが出ています" >&2
  exit 1
fi
# 回したまとまりだけを見る（--part で分けたとき）。
ran() {
  [ -f "$logs/$1.log" ]
}
for name in autoplay autoplay_ui autoplay_ui_wide; do
  ran "$name" || continue
  if ! grep -F "autoplay: OK" "$logs/$name.log" >/dev/null; then
    echo "check: 自動の対戦が最後まで進まなかった（$name）" >&2
    exit 1
  fi
done
if [ -n "$full" ]; then
  for name in sweep_story_1 sweep_story_2 sweep_versus; do
    ran "$name" || continue
    if ! grep -Fx "autoplay: OK" "$logs/$name.log" >/dev/null; then
      echo "check: 通しの点検の長い道が最後まで進まなかった（$name）" >&2
      exit 1
    fi
  done
  for name in shots_a shots_b; do
    ran "$name" || continue
    if ! grep -Fx "screenshots: OK" "$logs/$name.log" >/dev/null; then
      echo "check: スクリーンショットの場面が作れなかった（$name）" >&2
      exit 1
    fi
  done
fi
echo "check: OK"
