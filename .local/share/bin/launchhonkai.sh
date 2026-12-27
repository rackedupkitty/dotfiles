#!/usr/bin/env bash
BASE="$HOME/.local/share/honkers-railway-launcher"
RUNNER="$BASE/runners/wine-dwproton-wow64-11.0-17"
GAME="$HOME/Games/HonkaiStarRail"
UNLOCKER_EXE="$BASE/fps-unlocker/Unlocker_295.exe"
STAMP="$BASE/script-game-version"
LOG="$HOME/.cache/launchhsr.log"

unset LD_PRELOAD
export LD_LIBRARY_PATH="$RUNNER/lib:$RUNNER/lib64:$RUNNER/lib/wine/x86_64-unix"
export WINEPREFIX="$BASE/prefix" WINEARCH=win64
export WINE_FULLSCREEN_FSR=1 WINE_FULLSCREEN_FSR_MODE=balanced WINE_FULLSCREEN_FSR_STRENGTH=2

exec >"$LOG" 2>&1
for f in "$RUNNER/bin/wine" "$BASE/patch/jadeite.exe" "$GAME/StarRail.exe" "$UNLOCKER_EXE"; do
  [ -e "$f" ] || { echo "missing: $f"; exit 1; }
done

# Stop if the game has been updated since this was last checked
now=$(stat -c '%s-%Y' "$GAME/StarRail_Data/data.unity3d")
[ -e "$STAMP" ] || echo "$now" > "$STAMP"
[ "$(cat "$STAMP")" = "$now" ] || { echo "game changed: check the patch in the launcher"; exit 1; }

cd "$GAME" || exit 1

# Start the unlocker first in the background so it is waiting when the game boots
"$RUNNER/bin/wine" "$UNLOCKER_EXE" -HKSR &
sleep 3

# Launch the game via jadeite.exe
"$RUNNER/bin/wine" "$BASE/patch/jadeite.exe" 'Z:\home\kitty\Games\HonkaiStarRail\StarRail.exe' -- -window-mode exclusive
"$RUNNER/bin/wineserver" -w
