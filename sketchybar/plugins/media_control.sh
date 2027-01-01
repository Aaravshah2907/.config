#!/bin/bash
# ~/.config/sketchybar/plugins/media_control.sh
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

ACTION="$1" # toggle, next, prev, switch
TARGET="$2" # spotify, vlc, mpd (when ACTION=switch)
ACTIVE_FILE="/tmp/sketchybar_active_player"

pause_player() {
  case "$1" in
    mpd) rmpc pause >/dev/null 2>&1 ;;
    spotify) osascript -e 'tell application "Spotify" to pause' >/dev/null 2>&1 ;;
    vlc)
      V_PLAYING=$(osascript -e 'tell application "System Events" to tell process "VLC" to return (exists menu item "Pause" of menu "Playback" of menu bar 1)' 2>/dev/null)
      [ "$V_PLAYING" = "true" ] && osascript -e 'tell application "VLC" to play' >/dev/null 2>&1
      ;;
    nowplaying) nowplaying-cli pause >/dev/null 2>&1 ;;
  esac
}

play_player() {
  case "$1" in
    mpd) rmpc play >/dev/null 2>&1 ;;
    spotify) osascript -e 'tell application "Spotify" to play' >/dev/null 2>&1 ;;
    vlc)
      V_PLAYING=$(osascript -e 'tell application "System Events" to tell process "VLC" to return (exists menu item "Pause" of menu "Playback" of menu bar 1)' 2>/dev/null)
      [ "$V_PLAYING" != "true" ] && osascript -e 'tell application "VLC" to play' >/dev/null 2>&1
      ;;
    nowplaying) nowplaying-cli play >/dev/null 2>&1 ;;
  esac
}

control_player() {
  local player="$1" act="$2" arg="$3"
  case "$player" in
    mpd)
      case "$act" in
        toggle) rmpc togglepause >/dev/null 2>&1 ;;
        next) rmpc next >/dev/null 2>&1 ;;
        prev) rmpc prev >/dev/null 2>&1 ;;
        seek) rmpc seek "$arg" >/dev/null 2>&1 ;;
      esac
      ;;
    spotify)
      case "$act" in
        toggle) osascript -e 'tell application "Spotify" to playpause' >/dev/null 2>&1 ;;
        next) osascript -e 'tell application "Spotify" to next track' >/dev/null 2>&1 ;;
        prev) osascript -e 'tell application "Spotify" to previous track' >/dev/null 2>&1 ;;
        seek) osascript -e "tell application \"Spotify\" to set player position to ((player position) + ($arg))" >/dev/null 2>&1 ;;
      esac
      ;;
    vlc)
      case "$act" in
        toggle) osascript -e 'tell application "VLC" to play' >/dev/null 2>&1 ;;
        next) osascript -e 'tell application "VLC" to next' >/dev/null 2>&1 ;;
        prev) osascript -e 'tell application "VLC" to previous' >/dev/null 2>&1 ;;
        seek) osascript -e "tell application \"VLC\" to set current time to ((current time) + ($arg))" >/dev/null 2>&1 ;;
      esac
      ;;
    nowplaying)
      case "$act" in
        toggle) nowplaying-cli togglePlayPause >/dev/null 2>&1 ;;
        next) nowplaying-cli next >/dev/null 2>&1 ;;
        prev) nowplaying-cli previous >/dev/null 2>&1 ;;
        seek)
          NP_CUR=$(nowplaying-cli get elapsedTime 2>/dev/null)
          NP_CUR_INT="${NP_CUR%%.*}"
          [[ "$NP_CUR_INT" =~ ^[0-9]+$ ]] && nowplaying-cli seek "$((NP_CUR_INT + arg))" >/dev/null 2>&1
          ;;
      esac
      ;;
  esac
}

if [ "$ACTION" = "random" ]; then
  rmpc random >/dev/null 2>&1
elif [ "$ACTION" = "switch" ] && [ -n "$TARGET" ]; then
  CURRENT=$(cat "$ACTIVE_FILE" 2>/dev/null)
  [ -n "$CURRENT" ] && [ "$CURRENT" != "$TARGET" ] && pause_player "$CURRENT"
  echo "$TARGET" > "$ACTIVE_FILE"
  play_player "$TARGET"
  sketchybar --set music popup.drawing=off
else
  ACTIVE=$(cat "$ACTIVE_FILE" 2>/dev/null)
  if [ -z "$ACTIVE" ] && command -v rmpc >/dev/null 2>&1; then
    MPD_ST=$(rmpc status 2>/dev/null | jq -r '.state // "Stop"')
    if [ "$MPD_ST" = "Play" ] || [ "$MPD_ST" = "Pause" ]; then
      ACTIVE="mpd"
    fi
  fi
  if [ -n "$ACTIVE" ]; then
    control_player "$ACTIVE" "$ACTION" "$TARGET"
  else
    case "$ACTION" in
      toggle) nowplaying-cli togglePlayPause ;;
      next) nowplaying-cli next ;;
      prev) nowplaying-cli previous ;;
    esac
  fi
fi

sketchybar --trigger media_change
