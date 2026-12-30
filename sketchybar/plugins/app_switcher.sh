#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"
source "$HOME/.config/sketchybar/plugins/icon_map.sh"

# Coalesce overlapping window/app switch events so --remove/--add never race
LOCK_DIR="/tmp/sketchybar_app_switcher.lock"
if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  # Clear stale lock older than 5s
  if [ -n "$(find "$LOCK_DIR" -maxdepth 0 -mmin +0.08 2>/dev/null)" ]; then
    rmdir "$LOCK_DIR" 2>/dev/null
    mkdir "$LOCK_DIR" 2>/dev/null || exit 0
  else
    exit 0
  fi
fi
trap 'rmdir "$LOCK_DIR" 2>/dev/null' EXIT

# Bail out if AeroSpace is disabled (exam mode) or right-side drawer is open
if [ -f /tmp/aerospace_disabled ] || [ -f /tmp/sketchybar_drawer_open ]; then
  sketchybar --query bar | jq -r '.items[]' 2>/dev/null | grep -q '^app\.switcher\.' && sketchybar --remove '/app\.switcher\..*/' 2>/dev/null
  exit 0
fi

# Query running apps on the focused space, filtering menu bar daemons
# Removed/uninstalled helpers kept for reference: Raycast|Dropover|Ice|Bartender|Hidden Bar|Tuna|Leader-Key|CleanShot X|Stats|Shortcut Hub
RAW_DATA=$(aerospace list-windows --workspace focused --format '%{app-name}' 2>/dev/null | grep -v -E "Google Drive|LocalSend|ControlCenter|Control Center")

FOCUSED_APP=$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)

# Clean up all existing app switcher items (only if present to avoid daemon log noise)
sketchybar --query bar | jq -r '.items[]' 2>/dev/null | grep -q '^app\.switcher\.' && sketchybar --remove '/app\.switcher\..*/' 2>/dev/null

if [ -z "$RAW_DATA" ]; then
  exit 0
fi

# Parse unique apps preserving order
UNIQUE_APPS=$(echo "$RAW_DATA" | grep -v '^$' | awk '!seen[$0]++')

ADD_CMD=()

while read -r APP; do
  [ -z "$APP" ] && continue
  
  if [ "$APP" = "$FOCUSED_APP" ]; then
    FOCUSED="true"
  else
    FOCUSED="false"
  fi
  
  # Clean name for sketchybar item
  CLEAN_NAME=$(echo "$APP" | sed 's/[^a-zA-Z0-9]//g')
  ITEM_NAME="app.switcher.$CLEAN_NAME"
  
  # Fetch icon using sketchybar-app-font
  __icon_map_custom "$APP" || __icon_map "$APP"
  ICON="$icon_result"
  [ -z "$ICON" ] && ICON=":default:"

  if [ "$icon_font_override" = "nerd" ]; then
    ICON_FONT="Hack Nerd Font:Bold:14.0"
  else
    ICON_FONT="sketchybar-app-font:Regular:14.0"
  fi
  
  if [ "$FOCUSED" = "true" ]; then
    ICON_COLOR="$WHITE"
    BG_DRAW="on"
    BG_COLOR="$SPREN_HONOR"
  else
    ICON_COLOR="$PRES_GLACIAL_TRANSLUCENT"
    BG_DRAW="on"
    BG_COLOR="$PRES_DEEP_TRANSLUCENT"
  fi
  
  ADD_CMD+=(--add item "$ITEM_NAME" left)
  ADD_CMD+=(--set "$ITEM_NAME" \
              icon="$ICON" \
              icon.font="$ICON_FONT" \
              icon.color="$ICON_COLOR" \
              label.drawing=off \
              background.color="$BG_COLOR" \
              background.drawing="$BG_DRAW" \
              background.corner_radius=6 \
              background.height=24 \
              padding_left=2 \
              padding_right=2 \
              icon.padding_left=6 \
              icon.padding_right=6 \
              click_script="open -a \"$APP\"")
done <<< "$UNIQUE_APPS"

if [ ${#ADD_CMD[@]} -gt 0 ]; then
  sketchybar "${ADD_CMD[@]}"
fi
