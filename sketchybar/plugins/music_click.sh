#!/bin/bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

LOG_FILE="/tmp/sketchybar_music.log"
[ -f "$LOG_FILE" ] && find "$LOG_FILE" -type f -Bmin +43200 -delete 2>/dev/null

ACTIVE_FILE="/tmp/sketchybar_active_player"

open_rmpc_in_ghostty() {
  if pgrep -fl "rmpc" >/dev/null 2>&1; then
    open -a Ghostty
  else
    open -na Ghostty --args -e /opt/homebrew/bin/rmpc
  fi
}

# 1. Multi-source active player
ACTIVE=$(cat "$ACTIVE_FILE" 2>/dev/null)
case "$ACTIVE" in
  mpd)
    open_rmpc_in_ghostty
    exit 0
    ;;
  spotify)
    open -a Spotify
    exit 0
    ;;
  vlc)
    open -a VLC
    exit 0
    ;;
esac

# 2. Fallbacks
if pgrep -x "Spotify" >/dev/null 2>&1; then
  open -a Spotify
elif pgrep -x "VLC" >/dev/null 2>&1; then
  open -a VLC
else
  open -a Spotify
fi
