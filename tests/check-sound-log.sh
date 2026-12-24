#!/usr/bin/env bash
# check-sound-log.sh LOG... -- did the sound card's interrupt run, by SDL's log
# (SDLDBG.LOG or <TAG>SDL.LOG)? Exit 1 if it stopped or never ran, 2 if a log
# can't tell.
#
# WHY: on 2026-12-24 it turned out that two days of replays had run without a
# sound card (DOSBox-X -silent takes the Sound Blaster away). The logs had said
# so all along: DSP version 255, no interrupts, "ring-drain timeout". Nothing
# looked at them. Text only: no build, no emulator.
set -u
[[ $# -gt 0 ]] || { sed -n '2,4p' "$0"; exit 2; }
rc=0
for f in "$@"; do
  if [[ ! -s "$f" ]]; then echo "[sound-log] UNKNOWN $f: missing or empty"; [[ $rc == 1 ]] || rc=2; continue; fi
  n() { grep -acE "$1" "$f" || true; }
  wedged=$(n 'WaitDevice ring-drain timeout \([0-9]+ ms\)')
  none=$(n 'rate-meas: irqs=0 '); some=$(n 'rate-meas: irqs=[1-9]')
  nodsp=$(n 'dsp_ver=255|DSP 255\.255'); opened=$(n 'OpenDevice SUCCESS')
  if (( wedged || none || nodsp )); then
    echo "[sound-log] FAIL $f: $wedged timeouts, $none windows without interrupts ($some with), $nodsp lines of a missing card"; rc=1
  elif (( ! opened )); then
    echo "[sound-log] UNKNOWN $f: no Sound Blaster was opened (Gravis, AdLib or no sound?)"; [[ $rc == 1 ]] || rc=2
  else
    echo "[sound-log] PASS $f: card opened, 0 timeouts, $some windows with interrupts"
  fi
done
exit $rc
