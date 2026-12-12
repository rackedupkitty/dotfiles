#!/usr/bin/env bash
set -u

SB_DIR="/home/kitty/.local/lib/streamer.bot"
SB_EXE="$SB_DIR/Streamer.bot.exe"
SB_PFX="$SB_DIR/pfx"

if [ -d "$SB_PFX" ]; then
  export WINEPREFIX="$SB_PFX"
fi

if [ -f "$SB_EXE" ]; then
  (cd "$SB_DIR" && wine "$SB_EXE" >/dev/null 2>&1 &)
fi

if [ -x /bin/obs ]; then
  /bin/obs >/dev/null 2>&1 &
fi

if [ -f /bin/Stream.Overlay-6.1.0.AppImage ]; then
  chmod +x /bin/Stream.Overlay-6.1.0.AppImage 2>/dev/null || true
  /bin/Stream.Overlay-6.1.0.AppImage >/dev/null 2>&1 &
fi
