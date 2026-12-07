#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
source "$HOME/.local/bin/cosmere_colors.sh"

# Handle arguments / click
if [ "$1" = "click" ]; then
  if [ -f /tmp/bluetooth_pinned ]; then
    rm /tmp/bluetooth_pinned
    sketchybar --set bluetooth popup.drawing=off
  else
    touch /tmp/bluetooth_pinned
    sketchybar --set bluetooth popup.drawing=on
  fi
  exit 0
fi

# Popup close on global exit
if [ "$SENDER" = "mouse.exited.global" ]; then
  if [ ! -f /tmp/bluetooth_pinned ]; then
    sketchybar --set "$NAME" popup.drawing=off
  fi
  exit 0
fi



# Blueutil check
CONNECTED_DEVICES=$(blueutil --connected)
COUNT=$(echo "$CONNECTED_DEVICES" | grep -c "name" | xargs)

ICON="󰂯"
if [ "$COUNT" -gt 0 ]; then
    ICON="󰂱"
    COLOR=$BT_CONNECTED                  # Preservation silver — bonded & ordered
    LABEL="$COUNT"
    DRAWING="on"
else
    COLOR=$BT_IDLE                       # White — idle, visible on dark bar
    LABEL=""
    DRAWING="off"
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$LABEL" label.color="$COLOR" drawing="$DRAWING"

# Clear popup
sketchybar --remove '/bluetooth\.device\..*/' 2>/dev/null

# Add devices to popup
if [ "$COUNT" -gt 0 ]; then
    COUNTER=0
    PROFILER_JSON=$(system_profiler SPBluetoothDataType -json 2>/dev/null)
    IOREG_BAT=$(ioreg -r -k BatteryPercent -d 1 2>/dev/null)
    while read -r line; do
        DEV_NAME=$(echo "$line" | grep -o 'name: "[^"]*"' | cut -d'"' -f2)
        DEV_ADDR=$(echo "$line" | grep -o 'address: [^,]*' | awk '{print $2}')
        [ -z "$DEV_NAME" ] && continue

        # Query battery from SPBluetoothDataType JSON first, then IORegistry HID fallback
        BATTERY=$(printf '%s' "$PROFILER_JSON" | jq -r --arg n "$DEV_NAME" '
          .. | objects | select(has($n)) | .[$n]
          | .device_batteryLevelMain // .device_batteryLevel // .device_batteryLevelLeft // empty
        ' 2>/dev/null | head -n 1)
        if [ -z "$BATTERY" ]; then
          BATTERY=$(echo "$IOREG_BAT" | awk -v n="$DEV_NAME" '
            index($0, n) {found=1}
            found && /"BatteryPercent" = / {print $NF "%"; exit}
            found && /^$/ {found=0}
          ')
        fi

        if [ -n "$BATTERY" ]; then
           LABEL_STR="$DEV_NAME ($BATTERY)"
        else
           LABEL_STR="$DEV_NAME"
        fi

        CLICK_CMD=""
        [ -n "$DEV_ADDR" ] && CLICK_CMD="blueutil --disconnect $DEV_ADDR >/dev/null 2>&1; sketchybar --set bluetooth popup.drawing=off --trigger bluetooth_update"

        sketchybar --add item bluetooth.device.$COUNTER popup.bluetooth \
                   --set bluetooth.device.$COUNTER label="$LABEL_STR" icon=󰂱 icon.color="$SYL_CYAN" \
                         width=240 padding_left=10 padding_right=10 \
                         label.color="$PRES_MIST" label.max_chars=26 \
                         background.color="$PRES_DEEP_TRANSLUCENT" background.corner_radius=8 background.height=26 background.drawing=on \
                         click_script="$CLICK_CMD"
        COUNTER=$((COUNTER + 1))
    done <<< "$CONNECTED_DEVICES"
else
    PAIRED=$(blueutil --paired 2>/dev/null | head -n 3)
    if [ -n "$PAIRED" ]; then
      COUNTER=0
      while read -r line; do
        DEV_NAME=$(echo "$line" | grep -o 'name: "[^"]*"' | cut -d'"' -f2)
        DEV_ADDR=$(echo "$line" | grep -o 'address: [^,]*' | awk '{print $2}')
        [ -z "$DEV_NAME" ] && continue
        sketchybar --add item bluetooth.device.$COUNTER popup.bluetooth \
                   --set bluetooth.device.$COUNTER label="Connect: $DEV_NAME" icon=󰂯 icon.color="$SLATE" \
                         width=240 padding_left=10 padding_right=10 \
                         label.color="$PRES_SILVER" label.max_chars=26 \
                         background.color="$PRES_DEEP_TRANSLUCENT" background.corner_radius=8 background.height=26 background.drawing=on \
                         click_script="blueutil --connect $DEV_ADDR >/dev/null 2>&1; sketchybar --set bluetooth popup.drawing=off --trigger bluetooth_update"
        COUNTER=$((COUNTER + 1))
      done <<< "$PAIRED"
    else
      sketchybar --add item bluetooth.none popup.bluetooth \
                 --set bluetooth.none label="No devices Bonded" icon=󰂯 icon.color="$SLATE" \
                       width=220 padding_left=10 padding_right=10
    fi
fi
