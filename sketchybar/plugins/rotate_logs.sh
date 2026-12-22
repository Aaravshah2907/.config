#!/bin/bash
# Rotate SketchyBar logs > 5 MB (copy+truncate preserves open launchd FDs) and delete logs > 30 days old.
LOG_DIR="/opt/homebrew/var/log/sketchybar"
MAX_BYTES=$((5 * 1024 * 1024))
STAMP=$(date "+%Y-%m-%d_%H%M%S")

[ -d "$LOG_DIR" ] || exit 0

for f in "$LOG_DIR/sketchybar.out.log" "$LOG_DIR/sketchybar.err.log" "/tmp/sketchybar_music.log"; do
  [ -f "$f" ] || continue
  size=$(stat -f %z "$f" 2>/dev/null || echo 0)
  if [ "$size" -gt "$MAX_BYTES" ]; then
    cp "$f" "${f}.${STAMP}" && : > "$f"
  fi
done

find "$LOG_DIR" -maxdepth 1 -type f -name "sketchybar.*.log.*" -mtime +30 -delete 2>/dev/null || true
