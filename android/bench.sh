#!/usr/bin/env bash
# bench.sh <name> [KEY=VALUE...]: on the phone, menus -> first Paris mission (or CITY=paris|washington: Single Race, Cruise), then drives;
# prints fps per 5 s, the busiest threads with their cores, and errors. Plays with its own saves (test-saves/), never the player's.
# PGO=1, with an MM3_PGO=gen build: the profile of the driving goes to build/run/android-<name>/mm3.profraw.
cd "$(dirname "$0")/.."; N=$1; shift; R=build/run/android-$N; L=$R/log.txt; mkdir -p $R
export PATH=${ANDROID_HOME:-$HOME/Android/sdk}/platform-tools:$PATH
A=local.mm3; F=/sdcard/Android/data/$A/files; P=$F/test-pad.txt
adb shell pidof $A >/dev/null && { echo "the game is already running on the phone"; exit 1; }
trap 'adb shell am force-stop $A' EXIT
adb shell "[ -d $F/test-saves ]" || adb push build/test/saves/UDATA $F/test-saves/UDATA 2>&1 | tail -1    # a made profile
adb shell ": > $P; rm -f $F/game.log"
printf '%s\n' RECOMP_SAVE_DIR=$F/test-saves RECOMP_PAD_LIVE=$P RECOMP_PB_REPORT_MS=5000 "$@" > $R/env.txt; adb push $R/env.txt $F/test-env.txt >/dev/null 2>&1
adb shell am start -n $A/.GameActivity >/dev/null; : > $L
log() { adb exec-out cat $F/game.log > $L 2>/dev/null; adb shell pidof $A >/dev/null || { echo "the game ended"; tail -5 $L; exit 1; }; }
press() { for b; do case $b in [0-9]*) sleep $b;; *) adb shell "echo $b >> $P"; sleep .3;; esac; done; }
shot() { adb exec-out screencap -p > $R/$1.png; }
sleep "${BOOT:-8}"; press start 3 start 3 start 3 start 3; log; shot title; press 3
if [ -n "${CITY:-}" ]; then press down 1.5 a 4 a 4; [ $CITY = washington ] && press right 1; fi
shot menu; for i in $(seq "${PRESSES:-7}"); do press a 3; done; press "${LOAD:-6}"; shot load; press a 2 a 2; log
B=$(grep -ac . $L); [ -z "${PGO:-}" ] || adb shell "rm -f $F/mm3.profraw; touch $F/pgo-reset"
press rt:9000 6; shot drive1; press 3 lt:2500 2.5 rt:9000 3
adb shell 'p=$(pidof '$A'); for t in /proc/$p/task/*; do echo "$(sed "s/.*) //" $t/stat | cut -d" " -f12,13,37) $(cat $t/comm)"; done' 2>/dev/null \
  | awk '{print $1+$2, "cpu"$3, $4}' | sort -rn | head -7
press 6 rt:9000 6; log; shot drive2
[ -z "${PGO:-}" ] || { adb shell "touch $F/pgo-write"; sleep 5; adb pull $F/mm3.profraw $R/ 2>&1 | tail -1; adb shell rm $F/mm3.profraw; }
tail -n +$B $L | grep -aoE 'counters [0-9]+ s[^:]*: flips [0-9]+ \([0-9.]+/s\)|executor [0-9.]+ ms busy \+ [0-9.]+ ms waiting'
grep -aE 'FAULT|\[FPU\]|\[ICALL\] (Failed|target)|\[UNIMPL|big cores:|VK_ERROR|DEVICE_LOST|HANG' $L | sort | uniq -c | cut -c1-200 | head
