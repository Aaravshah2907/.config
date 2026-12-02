#!/bin/bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

LOG_FILE="/tmp/sketchybar_music.log"
[ -f "$LOG_FILE" ] && find "$LOG_FILE" -type f -Bmin +43200 -delete 2>/dev/null

ACTIVE_FILE="/tmp/sketchybar_active_player"
YAZI_SCRIPT="/Users/aaravshah2975/.config/radiant-player/queue.py"

open_rmpc_in_ghostty() {
  if pgrep -fl "rmpc" >/dev/null 2>&1; then
    open -a Ghostty
  else
    open -na Ghostty --args -e /opt/homebrew/bin/rmpc
  fi
}

# 1. Radiant-player if running a non-Spotify local stream
MPV_STATUS=$(python3 "$YAZI_SCRIPT" status_json 2>/dev/null)
MPV_SOURCE=$(echo "$MPV_STATUS" | jq -r '.source // "local"' 2>/dev/null)
if [[ -n "$MPV_STATUS" && $(echo "$MPV_STATUS" | jq -r '.running') == "true" && "$MPV_SOURCE" != "spotify" ]]; then
  open -na Ghostty --args -e "$HOME/.config/radiant-player/dashboard.sh"
  exit 0
fi

# 2. Multi-source active player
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

# 3. Fallbacks
if pgrep -x "Spotify" >/dev/null 2>&1; then
  open -a Spotify
elif pgrep -x "VLC" >/dev/null 2>&1; then
  open -a VLC
else
  open -a Spotify
fi
