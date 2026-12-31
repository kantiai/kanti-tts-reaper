#!/bin/sh
# run_linux.sh WORK_FOLDER INDEX_URL : starts REAPER on a screen nobody sees and waits for the result.
set -eu
W="$1"; mkdir -p "$W"
cp -R $RUNNER_TEMP/reaper_linux_x86_64/REAPER "$W/app"
touch "$W/app/reaper.ini"            # a reaper.ini here makes it portable
mkdir -p "$W/app/Scripts" "$W/app/UserPlugins"
cp test/in_reaper.lua "$W/app/Scripts/__startup.lua"
[ -z "$2" ] || cp $RUNNER_TEMP/reapack.so "$W/app/UserPlugins/reaper_reapack-x86_64.so"
export KANTI_REPO="$PWD" KANTI_RESULT="$W/result.txt" KANTI_INDEX="$2" KANTI_PROJECT="$W/Jürgen/test.rpp"
export DISPLAY=":$((90 + $$ % 9))"
Xvfb "$DISPLAY" -screen 0 1440x900x24 >/dev/null 2>&1 & X=$!
sleep 1; openbox >/dev/null 2>&1 & sleep 1
"$W/app/reaper" -new -nosplash >"$W/log.txt" 2>&1 & R=$!
i=0; while [ ! -f "$W/result.txt" ] && [ $i -lt 60 ]; do sleep 2; i=$((i+1)); import -window root "$W-$i.png"; [ $i -gt 12 ] || xdotool key Return; done; rm -f "$W"-[3-9].png "$W"-[1-5]?.png
sleep 2; import -window root "$W.png" || true
kill $R $X 2>/dev/null || true
cat "$W/result.txt" || { cat "$W/log.txt"; exit 1; }
grep -qx PASS "$W/result.txt"
