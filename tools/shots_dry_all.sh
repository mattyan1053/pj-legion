#!/usr/bin/env bash
# スクリーンショットの全部の場面（tools/screenshots.gd の SCENES）を、撮らずに作れるかだけ確かめる。手で回す道具。
# ルールや数値・話が変わると、CPU どうしの対戦で待つ局面が来なくなったり、待つ合図が来ずに止まったりして、場面が作れなくなる
# （長い検査が回すのは一部だけ）。全部で長い（手元の 4 コアで 10 分ほど）ので、PR ごとの検査にも長い検査にも入れない。使い方は docs/screenshots.md。
#
#   tools/shots_dry_all.sh <godot> [--jobs=<並べる数>] [場面,場面,…]
#       --jobs は並べて回す Godot の数（既定は CPU の数）。場面を渡すと、その場面だけ（名前で作る場面 talk.・card. なども書ける）。
#       1 つの場面が STALL 秒（既定 300）より長く進まなければ、止まった場面として打ち切り、そのまとまりの残りの場面から続ける。
#
# 作れなかった場面と止まった場面を最後にまとめて出し、1 つでもあれば失敗で終わる。
set -euo pipefail

GODOT="${1:?godot のパスを指定する}"
JOBS="$(nproc 2>/dev/null || echo 4)"
ONLY=""
STALL="${STALL:-300}"
for arg in "${@:2}"; do
  case "$arg" in
    --jobs=*) JOBS="${arg#--jobs=}" ;;
    --*)
      echo "shots_dry_all: 知らない引数 $arg（使えるのは --jobs=<数> と、場面の名前の列）" >&2
      exit 1
      ;;
    *) ONLY="$arg" ;;
  esac
done
if ! [[ "$JOBS" =~ ^[1-9][0-9]*$ ]]; then
  echo "shots_dry_all: --jobs は 1 以上の数" >&2
  exit 1
fi
cd "$(dirname "$0")/.."

if [ -n "$ONLY" ]; then
  IFS=',' read -r -a scenes <<<"$ONLY"
else
  mapfile -t scenes < <(tools/screenshots.sh "$GODOT" --list | cut -f1)
fi
if [ "${#scenes[@]}" = 0 ]; then
  echo "shots_dry_all: 場面が無い" >&2
  exit 1
fi
if [ "$JOBS" -gt "${#scenes[@]}" ]; then
  JOBS="${#scenes[@]}"
fi

timeout 300 "$GODOT" --headless --path . --import >/dev/null 2>&1 || true

logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT

# 場面を JOBS 個のまとまりに、順に配る（並びの近い場面は似た重さなので、固まらないように）。
# まとまり g の場面の列は $logs/g.todo に 1 行ずつ。止まった場面があれば、その次から回し直す。
for i in "${!scenes[@]}"; do
  echo "${scenes[i]}" >>"$logs/$((i % JOBS)).todo"
done

# まとまり g を回す: 残りの場面を 1 つの Godot で回し、ログが STALL 秒伸びなければ、いま作っている場面を止まった場面として打ち切る。
run_group() {
  local g="$1"
  local todo="$logs/$g.todo"
  while [ -s "$todo" ]; do
    local log="$logs/$g.$(date +%s%N).log"
    "$GODOT" --headless --path . -- --shots "$(paste -sd, "$todo")" --dry-run >"$log" 2>&1 &
    local pid=$!
    local last_size=-1 still=0
    while kill -0 "$pid" 2>/dev/null; do
      sleep 5
      local size
      size=$(stat -c %s "$log")
      if [ "$size" = "$last_size" ]; then
        still=$((still + 5))
      else
        still=0
        last_size=$size
      fi
      if [ "$still" -ge "$STALL" ]; then
        kill "$pid" 2>/dev/null || true
        break
      fi
    done
    wait "$pid" 2>/dev/null || true
    cat "$log" >>"$logs/$g.all"
    # 作り終えた場面（作れた・作れなかった）を、残りから外す。
    local done_names
    done_names=$(grep -oE '^screenshots: 場面 [^ ]+ (を作れた|を作れなかった)' "$log" | awk '{print $3}' || true)
    grep -vxF -f <(echo "$done_names") "$todo" >"$todo.next" || true
    mv "$todo.next" "$todo"
    if grep -qE '^screenshots: (OK|作れなかった場面: )' "$log"; then
      break  # 最後まで回った（終わりのまとめが出た）
    fi
    # 終わりのまとめが出ずに終わった。場面は「作れた」を、演出の待ちが済んでから出すので、止まったのは残りの先頭の場面。
    if [ ! -s "$todo" ]; then
      # 残りが無いのにまとめが出ていない: 全部の場面のあとの終わりの処理で止まったか、落ちた。
      echo "$g" >>"$logs/broken"
      tail -20 "$log" >&2
      break
    fi
    if [ "$still" -ge "$STALL" ]; then
      local stuck
      stuck=$(head -1 "$todo")
      echo "$stuck" >>"$logs/stalled"
      sed -i '1d' "$todo"
    else
      echo "$g" >>"$logs/broken"  # 読み込みの誤りなど、場面まで行かずに終わった
      tail -20 "$log" >&2
      break
    fi
  done
}

started=$SECONDS
echo "shots_dry_all: ${#scenes[@]} 場面を $JOBS 本に分けて回す"
pids=()
for ((g = 0; g < JOBS; g++)); do
  run_group "$g" &
  pids+=($!)
done
for pid in "${pids[@]}"; do
  wait "$pid" || true
done

failed=$(cat "$logs"/*.all 2>/dev/null | grep -oE '^screenshots: 場面 [^ ]+ を作れなかった' | awk '{print $3}' | sort -u | paste -sd' ' || true)
stalled=$(sort -u "$logs/stalled" 2>/dev/null | paste -sd' ' || true)
echo "shots_dry_all: 掛かった時間 $((SECONDS - started)) 秒"
code=0
if [ -n "$failed" ]; then
  echo "shots_dry_all: 作れなかった場面: $failed" >&2
  code=1
fi
if [ -n "$stalled" ]; then
  echo "shots_dry_all: 止まった場面（${STALL} 秒進まなかった）: $stalled" >&2
  code=1
fi
if [ -s "$logs/broken" ]; then
  echo "shots_dry_all: 途中で終わったまとまりがある（上のログ）" >&2
  code=1
fi
if [ "$code" = 0 ]; then
  echo "shots_dry_all: OK（${#scenes[@]} 場面）"
fi
exit "$code"
