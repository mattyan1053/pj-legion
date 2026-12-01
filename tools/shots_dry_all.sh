#!/usr/bin/env bash
# スクリーンショットの全部の場面（tools/screenshots.gd の SCENES）を、撮らずに作れるかだけ確かめる。手で回す道具。
# ルールや数値が変わると、CPU どうしの対戦で待つ局面が来なくなり、場面が作れなくなる（長い検査が回すのは一部だけ）。
# 全部で長い（手元の 4 コアで 20 分ほど）ので、PR ごとの検査にも長い検査にも入れない。使い方は docs/screenshots.md。
#
#   tools/shots_dry_all.sh <godot> [--jobs=<並べる数>] [場面,場面,…]
#       --jobs は並べて回す Godot の数（既定は CPU の数）。場面を渡すと、その場面だけ（名前で作る場面 talk.・card. なども書ける）。
#       1 つのまとまりの打ち切りは SHOTS_TIMEOUT 秒（既定 3600）。
#
# 作れなかった場面を最後にまとめて出し、1 つでもあれば失敗で終わる。
set -euo pipefail

GODOT="${1:?godot のパスを指定する}"
JOBS="$(nproc 2>/dev/null || echo 4)"
ONLY=""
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

# 場面を JOBS 個のまとまりに、順に配る（並びの近い場面は似た重さなので、固まらないように）。
groups=()
for i in "${!scenes[@]}"; do
  g=$((i % JOBS))
  groups[g]="${groups[g]:+${groups[g]},}${scenes[i]}"
done

logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT
started=$SECONDS
pids=()
for g in "${!groups[@]}"; do
  timeout "${SHOTS_TIMEOUT:-3600}" "$GODOT" --headless --path . -- --shots "${groups[g]}" --dry-run >"$logs/$g.log" 2>&1 &
  pids+=($!)
done
echo "shots_dry_all: ${#scenes[@]} 場面を $JOBS 本に分けて回す"

failed=()
broken=0
for g in "${!pids[@]}"; do
  code=0
  wait "${pids[g]}" || code=$?
  # 作れなかった場面（screenshots.gd が最後に出す行）。
  line="$(grep -E '^screenshots: 作れなかった場面: ' "$logs/$g.log" | tail -1 || true)"
  if [ -n "$line" ]; then
    IFS=',' read -r -a names <<<"${line#screenshots: 作れなかった場面: }"
    for name in "${names[@]}"; do
      failed+=("$(echo "$name" | xargs)")
    done
  elif [ "$code" != 0 ] || ! grep -q '^screenshots: OK' "$logs/$g.log"; then
    # 打ち切り・読み込みの誤りなど、場面の成否まで行かずに終わった。
    broken=1
    echo "shots_dry_all: まとまり $g が終わらなかった（終了コード $code）: ${groups[g]}" >&2
    tail -20 "$logs/$g.log" >&2
  fi
done

echo "shots_dry_all: 掛かった時間 $((SECONDS - started)) 秒"
if [ "${#failed[@]}" != 0 ]; then
  echo "shots_dry_all: 作れなかった場面（${#failed[@]}）: ${failed[*]}" >&2
  exit 1
fi
if [ "$broken" != 0 ]; then
  exit 1
fi
echo "shots_dry_all: OK（${#scenes[@]} 場面）"
