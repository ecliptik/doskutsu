#!/usr/bin/env bash
#
# tests/run-load-fail-test.sh -- a save that can't be loaded leads to the title.
#
# Runs DOSKUTSU.EXE in DOSBox-X, on its own display, and reads the game's log.
#   LDP    die in the game with 1 HP, answer "Want to retry?" with yes; the
#          save file was deleted meanwhile (script command <LDP).
#   START  "skip intro" is on and the last save is damaged; NO key is pressed.
#          The first version of patch 0340 ran into the end credits here, and
#          one key press at the right moment was enough to hide it.
#
# Pass: the failed load is logged, the next room is the intro (stage 72), and
# in START the title menu appears. A case that never got as far as the failed
# load is INVALID, not a pass.
#
# Usage: tests/run-load-fail-test.sh [EXE]     (default build/doskutsu.exe)
# Env:   CACHE=DIR  music cache of this very build; without it the first boot
#        renders all songs, about 3 minutes
# Exit:  0 pass, 1 fail, 6 invalid
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EXE="$(readlink -f "${1:-$ROOT/build/doskutsu.exe}")"
CACHE="${CACHE:-$ROOT/build/stage/CACHE}"
[[ -f "$EXE" && -d "$ROOT/data" ]] || { echo "[load-fail] needs $EXE and data/"; exit 6; }
if [[ -z "${LOADFAIL_X:-}" ]]; then
  LOADFAIL_X=1 exec xvfb-run -a -s "-screen 0 800x600x24" "$0" "$@"
fi

W="$(mktemp -d)"; DBX=
trap '[[ -n "$DBX" ]] && kill "$DBX" 2>/dev/null; wait 2>/dev/null; rm -rf "$W"' EXIT
G="$W/DK"; LOG="$G/LOGS/T.LOG"
mkdir -p "$G/LOGS"
cp "$EXE" "$G/DOSKUTSU.EXE"; cp "$ROOT/vendor/cwsdpmi/cwsdpmi.exe" "$G/CWSDPMI.EXE"
ln -s "$ROOT/data" "$G/DATA"
[[ -d "$CACHE" ]] && cp -r "$CACHE" "$G/CACHE"
printf 'AUDIO_BACKEND=opl3\r\nMIDI_SET=orgmid2\r\nFIXED_TIMESTEP=1\r\n' > "$G/DOSKUTSU.CFG"
printf '@ECHO OFF\r\nSET DOS_PORT_LOG_TAG=T\r\nSET DOS_PORT_LOG_SYNC=1\r\nDOSKUTSU.EXE\r\nECHO x > ENDED.TXT\r\n' > "$G/RUN.BAT"
cat > "$W/dosbox.conf" <<'C'
[sdl]
output=surface
[dosbox]
machine=svga_s3
memsize=48
quit warning=false
[cpu]
cputype=486
core=normal
cycles=fixed 23500
[sblaster]
sbtype=sb2
irq=7
dma=3
oplmode=opl3
[dos]
lfn=false
[autoexec]
SET SDL_DOS_AUDIO_SB_SKIP_DETECTION=1
SET BLASTER=A220 I7 D3 T3
C

start() {
  rm -f "$LOG" "$G/ENDED.TXT"
  dosbox-x -conf "$W/dosbox.conf" -c "MOUNT C \"$W\"" -c "C:" -c "CD \\DK" -c "RUN.BAT" > "$W/out" 2>&1 &
  DBX=$!
}
stop() { kill "$DBX" 2>/dev/null; wait "$DBX" 2>/dev/null; DBX=; }
await() {  # await REGEX SECONDS
  for ((i = 0; i < $2 * 2; i++)); do
    grep -qsE "$1" "$LOG" && return 0
    [[ -e "$G/ENDED.TXT" ]] && return 1
    sleep 0.5
  done
  return 1
}
key() { xdotool keydown "$1"; sleep "${2:-0.15}"; xdotool keyup "$1"; sleep 0.8; }
invalid() { echo "[load-fail] $1: INVALID, never got to: $2"; tail -n 3 "$LOG" 2>/dev/null; exit 6; }
rc=0
verdict() {  # after "could not be loaded": which room comes next?
  local next
  next=$(sed -n '/could not be loaded/,$p' "$LOG" | grep -o 'Entering stage [0-9]*' | head -1)
  if [[ -e "$G/ENDED.TXT" ]]; then echo "[load-fail] $1: FAIL, the program ended"; rc=1
  elif [[ "$next" != "Entering stage 72" ]]; then echo "[load-fail] $1: FAIL, next room is '${next:-none}', not the intro (72)"; rc=1
  elif [[ "$1" == START ]] && ! await 'title: eager-title-IO' 40; then echo "[load-fail] START: FAIL, no title menu"; rc=1
  else echo "[load-fail] $1: PASS"; fi
}

# --- LDP: the QA save, moved to a spot in the Egg Corridor beside an enemy ---
python3 -I - "$ROOT/tests/qa/saves/PROFILE3.DAT" "$G/PROFILE.DAT" <<'P'
import struct, sys
b = bytearray(open(sys.argv[1], 'rb').read())
struct.pack_into('<I', b, 8, 2)                # stage
struct.pack_into('<ii', b, 16, 40960, 49152)   # x, y
struct.pack_into('<h', b, 32, 1)               # hit points
open(sys.argv[2], 'wb').write(b)
P
start
await 'Entering stage 72' 300 || invalid LDP "the intro"
xdotool windowfocus "$(xdotool search --name DOSBox | tail -1)"; sleep 1
for ((n = 0; n < 12; n++)); do grep -q 'Entering stage 2:' "$LOG" && break; key z; sleep 1; done
await 'Entering stage 2:' 10 || invalid LDP "the Egg Corridor"
rm "$G/PROFILE.DAT"
key Right 6
for ((n = 0; n < 20; n++)); do grep -q 'could not be loaded' "$LOG" && break; key z; sleep 1; done
await 'could not be loaded' 2 || invalid LDP "the retry"
await 'could not be loaded' 1; sleep 6; verdict LDP
stop

# --- START: settings.dat is the one the game just wrote, with skip_intro on ---
[[ -f "$G/SETTINGS.DAT" ]] || invalid START "a settings.dat"
printf '\001' | dd of="$G/SETTINGS.DAT" bs=1 seek=21 conv=notrunc status=none
head -c 200 "$ROOT/tests/qa/saves/PROFILE3.DAT" > "$G/PROFILE.DAT"
start
await 'could not be loaded' 300 || invalid START "the failed load"
sleep 3; verdict START
stop
exit $rc
