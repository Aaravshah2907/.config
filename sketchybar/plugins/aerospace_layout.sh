#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"

if [ "$SENDER" = "mouse.exited.global" ]; then
  sketchybar --set aero_root_layout popup.drawing=off
  exit 0
fi

if [ "$SENDER" = "mouse.clicked" ]; then
  sketchybar --set aero_root_layout popup.drawing=toggle
  exit 0
fi

ROOT_LAYOUT=$(aerospace list-workspaces --focused --format '%{workspace-root-container-layout}' 2>/dev/null)
WIN_LAYOUT=$(aerospace list-windows --focused --format '%{window-layout}' 2>/dev/null)
FOCUSED_WS=$(aerospace list-workspaces --focused 2>/dev/null)

ROOT_ICON="󰒡"
ROOT_COLOR="$KAL_SURGE"
LAYOUT_NAME="Horizontal"

if [ "$WIN_LAYOUT" = "floating" ]; then
  ROOT_ICON="󰖲"
  ROOT_COLOR="$SYL_ORCHID"
  LAYOUT_NAME="Floating"
elif [[ "$ROOT_LAYOUT" == *"accordion"* ]]; then
  ROOT_ICON="󰓩"
  ROOT_COLOR="$SYL_ORCHID"
  LAYOUT_NAME="Accordion"
elif [[ "$ROOT_LAYOUT" == *"vertical"* ]]; then
  ROOT_ICON="󰕰"
  ROOT_COLOR="$SYL_MINT"
  LAYOUT_NAME="Vertical"
fi

HEADER_LABEL="LAYOUT"
[ -n "$FOCUSED_WS" ] && HEADER_LABEL="LAYOUT • $FOCUSED_WS ($LAYOUT_NAME)"

sketchybar --set aero_root_layout icon="$ROOT_ICON" icon.color="$ROOT_COLOR" popup.background.border_color="$ROOT_COLOR" \
           --set aero_layout.header label="$HEADER_LABEL" icon.color="$ROOT_COLOR" label.color="$ROOT_COLOR"
