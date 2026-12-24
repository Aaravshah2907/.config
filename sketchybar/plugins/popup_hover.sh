#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"

if [ "$SENDER" = "mouse.entered" ]; then
  sketchybar --set "$NAME" background.color="$DEEP_SAPPHIRE"
elif [ "$SENDER" = "mouse.exited" ]; then
  sketchybar --set "$NAME" background.color="$PRES_DEEP_TRANSLUCENT"
fi
