#!/bin/bash
source "$CONFIG_DIR/colors.sh"

show_pill() {
  local icon="$1"
  local label="$2"
  local color="$3"

  sketchybar --animate tanh 8 \
             --set "$NAME" drawing=on icon="$icon" label="$label" \
               icon.color="$color" label.color="$color" background.border_color="$color"
}

case "$SENDER" in
  "hyper_sublayer_change")
    case "$SUBLAYER" in
      "VIM")
        show_pill "" "VIM" "$SYL_MINT"
        ;;
      "TABS")
        show_pill "󰓩" "TABS" "$SYL_CYAN"
        ;;
      "APP")
        FRONT_APP=$(/opt/homebrew/bin/aerospace list-windows --focused --format '%{app-name}' </dev/null 2>/dev/null)
        show_pill "󰀻" "APP${FRONT_APP:+: $FRONT_APP}" "$SYL_GLORY"
        ;;
      "WIN")
        show_pill "󰖲" "WIN" "$SYL_ORCHID"
        ;;
      "MEDIA")
        PLAYER=$(cat /tmp/sketchybar_active_player 2>/dev/null | tr '[:lower:]' '[:upper:]')
        show_pill "󰎈" "MEDIA${PLAYER:+: $PLAYER}" "$KAL_SURGE"
        ;;
      "CAP")
        show_pill "󰄀" "CAP" "$SPREN_HONOR"
        ;;
      "OFF"|"")
        sketchybar --animate tanh 8 --set "$NAME" drawing=off
        ;;
    esac
    ;;
  "hyper_mode_change")
    if [ "$HYPER" = "ON" ]; then
      show_pill "󰌌" "HYPER" "$SYL_CYAN"
    else
      sketchybar --animate tanh 8 --set "$NAME" drawing=off
    fi
    ;;
esac
