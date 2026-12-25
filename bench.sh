#!/usr/bin/env bash
# bench.sh <name> [KEY=VALUE...]: menus -> first World Tour event -> full throttle; prints the race's fps per 10 s.
# Needs the profile in slot 1. Pictures and log in build/run/<name>/.
cd "$(dirname "$0")"; N=$1; shift; R=build/run/$N; P=$R/pad.txt; L=$R/log.txt
pgrep -f '^build/bin/burnout_revenge' >/dev/null && { echo "a game is already running"; exit 1; }
rm -rf build/test/saves                          # every measurement from the same save
setsid ./run-test.sh "$N" 170 "$@" > /dev/null 2>&1 &
sleep 8
raced() { grep -aq 'Passes6a\|GlsImp' $L; }
wait_for() { for _ in $(seq $2); do grep -aq "$1" $L && return; sleep 0.5; done; }
until grep -aq 'ovid.BG._P' $L || ! kill -0 $! 2>/dev/null; do echo start:150 >> $P; sleep 2; done
sleep 3
for i in $(seq 40); do raced && break; [ $i -le 2 ] && echo start:150 >> $P || echo a:150 >> $P; sleep 2.2
  grep -aq 'ovid.TR.._E' $L && echo start:150 >> $P; done
sleep 4; echo a:150 >> $P; sleep 1; A=$(wc -l < $L); echo rt:40000 >> $P; sleep 34
cp /proc/$(pgrep -f "^build/bin/burnout_revenge" | head -1)/maps $R/maps.txt
tail -n +$A $L | grep -aoE 'counters 10 s[^:]*: flips [0-9]+ \([0-9.]+/s\)|executor [0-9.]+ ms busy \+ [0-9.]+ ms waiting' | head -8
grep -aE 'FAULT|\[ICALL\] (Failed|target)|\[PB\] walk|async kick' $L | sort | uniq -c | head
python3 -I look.py "$N" 6
kill $(pgrep -f '^build/bin/burnout_revenge') 2>/dev/null; sleep 1; kill -9 $(pgrep -f '^build/bin/burnout_revenge') 2>/dev/null; true
