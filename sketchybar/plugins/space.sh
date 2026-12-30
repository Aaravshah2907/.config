#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"

SPACE="${NAME#space.}"

# Bail out if AeroSpace is disabled (exam mode) or right-side drawer is open
if [ -f /tmp/aerospace_disabled ] || [ -f /tmp/sketchybar_drawer_open ]; then
  sketchybar --set "space.$SPACE" drawing=off
  exit 0
fi

# Handle clicking on any workspace item
if [ "$SENDER" = "mouse.clicked" ]; then
  aerospace workspace "$SPACE" 2>/dev/null
  exit 0
fi

# Handle mouse scrolling across spaces
if [ "$SENDER" = "mouse.scrolled" ]; then
  if [ "$SCROLL_DELTA" -gt 0 ]; then
    aerospace workspace next 2>/dev/null
  else
    aerospace workspace prev 2>/dev/null
  fi
  exit 0
fi

# Identify Focused Workspace
if [ "$SENDER" = "aerospace_workspace_change" ]; then
  if [ -n "$FOCUSED_WORKSPACE" ] && [ -n "$PREV_WORKSPACE" ]; then
    if [ "$SPACE" != "$FOCUSED_WORKSPACE" ] && [ "$SPACE" != "$PREV_WORKSPACE" ]; then
      exit 0
    fi
  fi
  SELECTED="$([ "$SPACE" = "$FOCUSED_WORKSPACE" ] && echo "true" || echo "false")"
else
  CURRENT_WORKSPACE=$(aerospace list-workspaces --focused 2>/dev/null)
  SELECTED="$([ "$SPACE" = "$CURRENT_WORKSPACE" ] && echo "true" || echo "false")"
fi

# Distinct Cosmere Colors & Standard Functional Icons
case "$SPACE" in
  T) SPACE_COLOR=$SYL_CYAN; GLYPH="" ;;
  C) SPACE_COLOR=$KHOLIN_JASNAH; GLYPH="" ;;
  B) SPACE_COLOR=$SYL_MINT; GLYPH="󰖟" ;;
  M) SPACE_COLOR=$SYL_GLORY; GLYPH="󰭻" ;;
  S) SPACE_COLOR=$SPREN_CULTIVATION; GLYPH="󰓇" ;;
  V) SPACE_COLOR=$SYL_LEAF; GLYPH="" ;;
  E) SPACE_COLOR=$SYL_ORCHID; GLYPH="󰈦" ;;
  A) SPACE_COLOR=$KAL_SURGE; GLYPH="󱚣" ;;
  P) SPACE_COLOR=$KHOLIN_DALINAR; GLYPH="󰈙" ;;
  *) SPACE_COLOR=$SPACE_ACCENT; GLYPH="󰒡" ;;
esac

# Sync Active Border & spaces.pill Border with Active Space Spren Color
if [ "$SELECTED" = "true" ]; then
  sketchybar --set spaces.pill background.border_color="$SPACE_COLOR"
  if [ ! -f /tmp/battery_saver_active ]; then
    /opt/homebrew/bin/borders active_color="$SPACE_COLOR" 2>/dev/null &
  fi
fi

# Query Window Count (filtering out menu bar helpers)
# Removed/uninstalled helpers kept for reference: Raycast|Dropover|Ice|Bartender|Hidden Bar|Tuna|Leader-Key|CleanShot X|Stats|Shortcut Hub
RAW_APPS=$(aerospace list-windows --workspace "$SPACE" --format '%{app-name}' 2>/dev/null | grep -v -E "Google Drive|LocalSend|ControlCenter|Control Center")

WINDOW_COUNT=$(echo "$RAW_APPS" | grep -v '^$' | wc -l | tr -d ' ')
[ -z "$WINDOW_COUNT" ] && WINDOW_COUNT=0

# Render based on Selection and Window Count
if [ "$SELECTED" = "true" ]; then
  # Active (focused) space: Solid Spren-colored pill with high-contrast text/icon
  DISPLAY_COUNT=""
  if [ "$WINDOW_COUNT" -gt 0 ]; then
    DISPLAY_COUNT="($WINDOW_COUNT)"
  fi
  sketchybar --animate tanh 15 --set "space.$SPACE" drawing=on \
    icon="$SPACE $GLYPH" icon.drawing=on icon.font="Hack Nerd Font:Bold:12.0" icon.color=$BAR_COLOR \
    label="$DISPLAY_COUNT" label.drawing="$([ -n "$DISPLAY_COUNT" ] && echo "on" || echo "off")" \
    label.font="JetBrainsMono Nerd Font:Bold:11.0" label.color=$BAR_COLOR \
    background.drawing=on background.color=$SPACE_COLOR background.corner_radius=7 \
    padding_left=3 padding_right=3 icon.padding_left=5 icon.padding_right=2 label.padding_right=5
elif [ "$WINDOW_COUNT" -gt 0 ]; then
  # Occupied space (has windows): Colored according to space with translucent background
  sketchybar --animate tanh 15 --set "space.$SPACE" drawing=on \
    icon="$SPACE $GLYPH" icon.drawing=on icon.font="Hack Nerd Font:Bold:12.0" icon.color=$SPACE_COLOR \
    label="($WINDOW_COUNT)" label.drawing=on label.font="JetBrainsMono Nerd Font:Regular:11.0" label.color=$SPACE_COLOR \
    background.drawing=on background.color=$PRES_DEEP_TRANSLUCENT background.corner_radius=6 \
    padding_left=3 padding_right=3 icon.padding_left=4 icon.padding_right=2 label.padding_right=4
else
  # Empty space: Soft Preservation Mist, no background, clickable to switch
  sketchybar --animate tanh 15 --set "space.$SPACE" drawing=on \
    icon="$SPACE $GLYPH" icon.drawing=on icon.font="Hack Nerd Font:Regular:12.0" icon.color=$PRES_MIST_DIM \
    label.drawing=off \
    background.drawing=off \
    padding_left=3 padding_right=3 icon.padding_left=4 icon.padding_right=4
fi
