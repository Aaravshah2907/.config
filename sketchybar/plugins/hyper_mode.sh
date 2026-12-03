#!/bin/bash
source "$CONFIG_DIR/colors.sh"

# SketchyBar passes custom trigger env vars ($HYPER, $SUBLAYER) directly to the subscribed script.
case "$SENDER" in
  "hyper_sublayer_change")
    case "$SUBLAYER" in
      "VIM")
        sketchybar --set "$NAME" drawing=on icon="" label="VIM" \
          icon.color="$SYL_MINT" label.color="$SYL_MINT" background.border_color="$SYL_MINT"
        ;;
      "TABS")
        sketchybar --set "$NAME" drawing=on icon="󰓩" label="TABS" \
          icon.color="$SYL_CYAN" label.color="$SYL_CYAN" background.border_color="$SYL_CYAN"
        ;;
      "APP")
        FRONT_APP=$(/opt/homebrew/bin/aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)
        LABEL="APP${FRONT_APP:+: $FRONT_APP}"
        sketchybar --set "$NAME" drawing=on icon="󰀻" label="$LABEL" \
          icon.color="$SYL_GLORY" label.color="$SYL_GLORY" background.border_color="$SYL_GLORY"
        ;;
      "WIN")
        sketchybar --set "$NAME" drawing=on icon="󰖲" label="WIN" \
          icon.color="$SYL_ORCHID" label.color="$SYL_ORCHID" background.border_color="$SYL_ORCHID"
        ;;
      "MEDIA")
        sketchybar --set "$NAME" drawing=on icon="󰎈" label="MEDIA" \
          icon.color="$KAL_SURGE" label.color="$KAL_SURGE" background.border_color="$KAL_SURGE"
        ;;
      "CAP")
        sketchybar --set "$NAME" drawing=on icon="󰄀" label="CAP" \
          icon.color="$SPREN_HONOR" label.color="$SPREN_HONOR" background.border_color="$SPREN_HONOR"
        ;;
      "OFF"|"")
        sketchybar --set "$NAME" drawing=off
        ;;
    esac
    ;;
  "hyper_mode_change")
    if [ "$HYPER" = "ON" ]; then
      sketchybar --set "$NAME" drawing=on icon="󰌌" label="HYPER" \
        icon.color="$SYL_CYAN" label.color="$SYL_CYAN" background.border_color="$SYL_CYAN_T"
    else
      sketchybar --set "$NAME" drawing=off
    fi
    ;;
esac
