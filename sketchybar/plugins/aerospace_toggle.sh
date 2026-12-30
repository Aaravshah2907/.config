#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"

STATE_FILE="/tmp/aerospace_disabled"

# On click: toggle aerospace and update visuals
if [ "$SENDER" = "mouse.clicked" ]; then
  if [ -f "$STATE_FILE" ]; then
    # Currently disabled → re-enable
    rm -f "$STATE_FILE"
    aerospace enable on 2>/dev/null
    sketchybar --animate tanh 15 \
      --set aero_toggle icon=󱂬 \
                        icon.color=$SYL_CYAN \
                        label.drawing=off \
      --set aero.pill background.border_color=$SYL_CYAN_T
    # Restore spaces + app switcher
    sketchybar --set spaces.pill drawing=on \
               --set app_switcher_sep drawing=on \
               --set '/space\..*/' drawing=on
    # Trigger updates to redraw spaces + apps
    sketchybar --trigger aerospace_workspace_change
    sketchybar --trigger app_switcher_update
    sketchybar --trigger space_windows_change
    # Restore layout indicators
    sketchybar --set aero_root_layout drawing=on
  else
    # Currently enabled → disable
    touch "$STATE_FILE"
    aerospace enable off 2>/dev/null
    sketchybar --animate tanh 15 \
      --set aero_toggle icon=󱂬 \
                        icon.color=$KHOLIN_NAVANI \
                        label="EXAM" \
                        label.color=$KHOLIN_NAVANI \
                        label.drawing=on \
      --set aero.pill background.border_color=$KHOLIN_NAVANI
    # Hide spaces + app switcher
    sketchybar --set '/space\..*/' drawing=off 2>/dev/null
    sketchybar --set spaces.pill drawing=off
    sketchybar --set app_switcher_sep drawing=off
    # Remove app switcher icons (only if present to avoid daemon log noise)
    sketchybar --query bar | jq -r '.items[]' 2>/dev/null | grep -q '^app\.switcher\.' && sketchybar --remove '/app\.switcher\..*/' 2>/dev/null
    # Hide layout indicators
    sketchybar --set aero_root_layout drawing=off
  fi
  exit 0
fi

# On load / refresh: sync icon to current state
if [ -f "$STATE_FILE" ]; then
  sketchybar --set aero_toggle icon=󱂬 \
                      icon.color=$KHOLIN_NAVANI \
                      label="EXAM" \
                      label.color=$KHOLIN_NAVANI \
                      label.drawing=on \
             --set aero.pill background.border_color=$KHOLIN_NAVANI \
             --set aero_root_layout drawing=off
else
  sketchybar --set aero_toggle icon=󱂬 \
                      icon.color=$SYL_CYAN \
                      label.drawing=off \
             --set aero.pill background.border_color=$SYL_CYAN_T \
             --set aero_root_layout drawing=on
fi
