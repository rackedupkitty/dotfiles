#!/usr/bin/env bash
# Start Fortnite via the Epic launcher, then close the launcher once the game is up.

LAUNCHER_CMD="epic-games-launcher"
GAME_URL='com.epicgames.launcher://apps/Fortnite?action=launch&silent=true'
GAME_PATTERN="FortniteClient-Win64-Shipping"   # matches the _EAC_EOS exe too
LAUNCHER_NAME=""        # optional fallback: exact process name, 15 chars max
SETTLE_DELAY=20         # seconds to wait after the game appears before closing the launcher
START_TIMEOUT=300       # seconds to wait for the game to appear
LOG="$HOME/.cache/launchfortnite.log"

# Steam injects these; keep them out of the launcher, Proton and EAC
unset LD_PRELOAD LD_LIBRARY_PATH

mkdir -p "$(dirname "$LOG")"
echo "[$(date +%T)] starting" > "$LOG"

"$LAUNCHER_CMD" "$GAME_URL" >>"$LOG" 2>&1 &
LAUNCHER_PID=$!

# Wait for the game process
waited=0
until pgrep -f "$GAME_PATTERN" >/dev/null; do
  sleep 2
  waited=$((waited + 2))
  if [ "$waited" -ge "$START_TIMEOUT" ]; then
    echo "[$(date +%T)] game never appeared, leaving launcher open" >>"$LOG"
    exit 1
  fi
done
echo "[$(date +%T)] game is up after ${waited}s" >>"$LOG"

sleep "$SETTLE_DELAY"

# Close the launcher (SIGTERM = same as asking it to quit)
if kill -0 "$LAUNCHER_PID" 2>/dev/null; then
  kill -TERM "$LAUNCHER_PID" 2>/dev/null
  echo "[$(date +%T)] sent SIGTERM to launcher pid $LAUNCHER_PID" >>"$LOG"
fi
if [ -n "$LAUNCHER_NAME" ]; then
  pkill -TERM -x "$LAUNCHER_NAME" 2>/dev/null
fi

# Stay alive while the game runs so Steam shows "playing"
while pgrep -f "$GAME_PATTERN" >/dev/null; do
  sleep 5
done
echo "[$(date +%T)] game exited" >>"$LOG"
