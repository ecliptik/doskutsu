#!/usr/bin/env bash
#
# tests/run-save-test.sh -- host test of the engine's save code (patch 0340).
#
# Builds the vendored profile.cpp, settings.cpp and misc.cpp for this machine and
# checks that no failure costs the player a save or the settings: the machine stops before each file call
# in turn, each call fails in turn, the save is read-only, cut short, or found
# only as a .BAK. It also checks that a rename never lands on an existing file,
# because DOS refuses that.
#
# Usage: tests/run-save-test.sh [ENGINE-SOURCE-TREE]
#        (default vendor/nxengine-evo, with the patches applied)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NX="$(cd "${1:-$ROOT/vendor/nxengine-evo}" && pwd)"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

INC=(-I"$NX" -I"$NX/src" -I"$NX/deps" -I"$ROOT/include"
     -I"$ROOT/vendor/SDL/include" -I"$ROOT/vendor/SDL_mixer/include")
for h in SDL/include/SDL3/SDL.h SDL_mixer/include/SDL3_mixer/SDL_mixer.h; do
  [[ -e "$ROOT/vendor/$h" ]] && continue
  echo "save-test: vendor/$h is missing; run scripts/fetch-sources.sh first"
  exit 1
done
pids=() names=()
for f in "$NX"/src/{profile,settings,common/misc}.cpp "$ROOT"/tests/save-test/*.cpp; do
  n=$(basename "$f" .cpp)
  g++ -std=gnu++11 -w -O1 -DNXE_DOS "${INC[@]}" -c "$f" -o "$OUT/$n.o" 2> "$OUT/$n.err" &
  pids+=($!) names+=("$n")
done
# wait for all of them before the trap may delete $OUT, then show the first error
bad=
for i in "${!pids[@]}"; do wait "${pids[$i]}" || bad="${bad:-${names[$i]}}"; done
if [[ -n "$bad" ]]; then
  echo "save-test: $bad did not compile:"
  head -20 "$OUT/$bad.err"
  exit 1
fi

WRAP=()
for s in fopen fopen64 fflush fsync fclose rename remove; do WRAP+=("-Wl,--wrap=$s"); done
g++ -o "$OUT/savetest" "$OUT"/*.o "${WRAP[@]}" -lpthread

mkdir "$OUT/run"
rc=0
(cd "$OUT/run" && timeout 100 ../savetest > ../log 2>&1) || rc=$?
grep -E '^FAIL|DOS would refuse|stopped at|checks,' "$OUT/log" || true
if [[ $rc -ne 0 ]]; then
  echo "save-test: FAIL (exit $rc)"
  tail -5 "$OUT/log"
  exit 1
fi
echo "save-test: PASS"
