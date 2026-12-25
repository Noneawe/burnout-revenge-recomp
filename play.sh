#!/usr/bin/env bash
# play.sh [seconds=600] [KEY=VALUE...]: the game plays itself: menus, then the title's own AI drives, then the next event.
# Plays on the test copy of saves/ (see run-test.sh). Log and pictures in build/run/play/. Ctrl+C or closing the window ends it.
cd "$(dirname "$0")"; S=${1:-600}; shift; R=build/run/play; L=$R/log.txt; P=$R/pad.txt
pgrep -f '^build/bin/burnout_revenge' >/dev/null && { echo "a game is already running"; exit 1; }
mkdir -p $R; : > $L
setsid ./run-test.sh play "$S" RECOMP_DEBUG=autopilot=1 "$@" > /dev/null 2>&1 &
RUN=$!; trap 'pkill -INT -f "^build/bin/burnout_revenge"; exit' INT TERM
sleep 6; SEEN=0
until grep -aq 'ovid.BG._P' $L || ! kill -0 $RUN 2>/dev/null; do echo start:150 >> $P; sleep 2; done
sleep 3; echo start:150 >> $P; sleep 2.2
while kill -0 $RUN 2>/dev/null; do
  F=$(grep -ac 'ovid.TR' $L)                          # a tutorial film: skip it
  [ "$F" -gt $SEEN ] && { SEEN=$F; echo start:150 >> $P; } || echo a:150 >> $P
  tail -n +$((${N:-0} + 1)) $L | grep -a '^\[AUTOPILOT\]\|\[FAULT\]'; N=$(wc -l < $L)
  sleep 2.2
done
