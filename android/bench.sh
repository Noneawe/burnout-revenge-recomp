#!/usr/bin/env bash
# bench.sh <name> [KEY=VALUE...]: on the phone, menus -> first World Tour event, the title's own AI drives; prints fps per 10 s
# and the busiest threads with their cores. SECS=<seconds of race> (default 45). Needs the profile in saves/ (slot 1).
# Plays on test-saves/ in the app's folder, made anew from the PC's saves/ each time; the player's own are never touched.
cd "$(dirname "$0")/.."; N=$1; shift; R=build/run/android-$N; L=$R/log.txt; mkdir -p $R
export PATH=${ANDROID_HOME:-$HOME/Android/sdk}/platform-tools:$PATH
A=local.burnoutrevenge; F=/sdcard/Android/data/$A/files; P=$F/test-pad.txt
adb shell pidof $A >/dev/null && { echo "the game is already running on the phone"; exit 1; }
adb shell "rm -rf $F/test-saves; mkdir $F/test-saves; : > $P; rm -f $F/game.log"
for d in saves/*/; do adb push "$d" $F/test-saves/ >/dev/null 2>&1; done
printf '%s\n' RECOMP_SAVE_DIR=$F/test-saves RECOMP_PAD_LIVE=$P RECOMP_DEBUG=autopilot=1 "$@" > $R/env.txt; adb push $R/env.txt $F/test-env.txt >/dev/null
adb shell am start -n $A/.GameActivity >/dev/null; : > $L
log() { adb exec-out cat $F/game.log > $L 2>/dev/null; adb shell pidof $A >/dev/null; }
press() { adb shell "echo $1 >> $P"; }
sleep 6; log
until grep -aq 'ovid.BG._P' $L; do press start:150; sleep 2; log || { echo "the game ended"; tail -5 $L; exit 1; }; done
sleep 3; press start:150; sleep 2.2; SEEN=0
for i in $(seq 60); do
  log || { echo "the game ended"; tail -5 $L; exit 1; }
  grep -aq 'AUTOPILOT\] engaged' $L && break
  T=$(grep -ac 'ovid.TR' $L); [ "$T" -gt $SEEN ] && { SEEN=$T; press start:150; } || press a:150     # a tutorial film: skip it
  sleep 2.2
done
B=$(grep -ac . $L)
sleep "${SECS:-45}"
adb shell 'p=$(pidof '$A'); for t in /proc/$p/task/*; do echo "$(sed "s/.*) //" $t/stat | cut -d" " -f12,13,37) $(cat $t/comm)"; done' 2>/dev/null \
  | awk '{print $1+$2, "cpu"$3, $4}' | sort -rn | head -7 | tee $R/threads.txt
adb exec-out screencap -p > $R/shot.png; log
grep -a . $L | tail -n +$B | grep -aoE 'counters 10 s[^:]*: flips [0-9]+ \([0-9.]+/s\)|executor [0-9.]+ ms busy \+ [0-9.]+ ms waiting'
grep -aE 'FAULT|\[ICALL\] (Failed|target)|async kick|big cores:|VK_ERROR|DEVICE_LOST' $L | sort | uniq -c | cut -c1-200 | head
adb shell am force-stop $A
