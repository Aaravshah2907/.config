#!/usr/bin/env bash
# Play or enqueue local audio files from Yazi directly into MPD / rmpc
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

ACTION="${1:-play}"
shift || true

YT_MUSIC_DIR="$HOME/Documents/Personal/Yt-Music"
MPD_MUSIC_DIR="$HOME/Documents/Personal/mpd/music"

to_mpd_uri() {
  local abs
  abs="$(realpath "$1" 2>/dev/null || echo "$1")"
  case "$abs" in
    "$MPD_MUSIC_DIR"/*)
      echo "${abs#"$MPD_MUSIC_DIR"/}"
      ;;
    "$YT_MUSIC_DIR"/*)
      echo "Yt-Music/${abs#"$YT_MUSIC_DIR"/}"
      ;;
    *)
      echo "file://$abs"
      ;;
  esac
}

case "$ACTION" in
  replace)
    rmpc clear >/dev/null 2>&1 || true
    for f in "$@"; do
      [ -f "$f" ] && rmpc add "$(to_mpd_uri "$f")" >/dev/null 2>&1 || true
    done
    rmpc play >/dev/null 2>&1 || true
    ;;
  play)
    for f in "$@"; do
      [ -f "$f" ] && rmpc add "$(to_mpd_uri "$f")" >/dev/null 2>&1 || true
    done
    ST=$(rmpc status 2>/dev/null | jq -r '.state // "Stop"' || echo "Stop")
    [ "$ST" = "Stop" ] && rmpc play >/dev/null 2>&1 || true
    ;;
  load)
    for f in "$@"; do
      name="$(basename "$f" .m3u)"
      rmpc load "$name" >/dev/null 2>&1 || true
    done
    rmpc play >/dev/null 2>&1 || true
    ;;
  toggle) rmpc togglepause >/dev/null 2>&1 || true ;;
  next) rmpc next >/dev/null 2>&1 || true ;;
  prev) rmpc prev >/dev/null 2>&1 || true ;;
  loop) rmpc repeat >/dev/null 2>&1 || true ;;
esac

sketchybar --trigger media_change >/dev/null 2>&1 || true
