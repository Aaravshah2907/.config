#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"

if pgrep -x caffeinate >/dev/null 2>&1; then
  sketchybar --set caffeine_badge drawing=on icon.color="$HONOR_GOLD"
else
  sketchybar --set caffeine_badge drawing=off
fi

if [ -f /tmp/sketchybar_focus.state ]; then
  sketchybar --set focus_badge drawing=on icon.color="$RUIN_MAROON"
else
  sketchybar --set focus_badge drawing=off
fi
