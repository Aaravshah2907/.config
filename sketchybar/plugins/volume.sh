#!/bin/sh
source "$HOME/.local/bin/cosmere_colors.sh"

if [ "$SENDER" = "mouse.clicked" ]; then
  osascript -e "set volume output volume $PERCENTAGE"
  VOLUME=$PERCENTAGE
else
  VOLUME="$INFO"
  if [ -z "$VOLUME" ]; then
    VOLUME=$(osascript -e "output volume of (get volume settings)")
  fi
fi

# Volume levels: Cultivationspren (alive) → Preservation glacial → Ruin spike → Ruin maroon (muted)
case "$VOLUME" in
  [6-9][0-9]|100) ICON="󰕾"; COLOR="$SPREN_CULTIVATION" ;;   # Full — Cultivationspren vibrance
  [3-5][0-9])     ICON="󰖀"; COLOR="$PRES_GLACIAL" ;;          # Mid — Preservation calm
  [1-9]|[1-2][0-9]) ICON="󰕿"; COLOR="$RUIN_SPIKE" ;;         # Low — Hemalurgic amber
  *)              ICON="󰖁"; COLOR="$RUIN_MAROON" ;;           # Muted — Ruin silence
esac

# Update icon and slider separately
sketchybar --set volume_icon icon="$ICON" icon.color="$COLOR"
sketchybar --animate sin 10 --set volume slider.percentage="$VOLUME"

# Briefly open chevron drawer (collapsing music/spaces) + show volume slider on volume_change, debouncing rapid key presses
if [ "$SENDER" = "volume_change" ]; then
  STAMP_FILE="/tmp/sketchybar_volume_hud_stamp"
  AUTO_DRAWER_FLAG="/tmp/sketchybar_volume_drawer_auto"
  DRAWER_SCRIPT="/Users/aaravshah2975/.config/sketchybar/plugins/drawer.sh"
  STAMP="$$.$(date +%s)"
  echo "$STAMP" > "$STAMP_FILE"

  if [ ! -f /tmp/sketchybar_drawer_open ]; then
    touch "$AUTO_DRAWER_FLAG"
    "$DRAWER_SCRIPT"
  fi

  sketchybar --set volume_icon drawing=on \
             --animate tanh 10 --set volume slider.width=100
  (
    sleep 1.5
    if [ "$(cat "$STAMP_FILE" 2>/dev/null)" = "$STAMP" ]; then
      sketchybar --animate tanh 15 --set volume slider.width=0
      if [ -f "$AUTO_DRAWER_FLAG" ]; then
        rm -f "$AUTO_DRAWER_FLAG"
        if [ -f /tmp/sketchybar_drawer_open ]; then
          "$DRAWER_SCRIPT"
        fi
      fi
    fi
  ) >/dev/null 2>&1 &
fi
