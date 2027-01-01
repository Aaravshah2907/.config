#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"

STATE_FILE="/tmp/battery_saver_active"
GHOSTTY_SHADER_CONF="$HOME/.local/share/theme-format/ghostty-shaders.conf"

sync_ghostty_shaders() {
  mkdir -p "$(dirname "$GHOSTTY_SHADER_CONF")"
  if [ -f "$STATE_FILE" ]; then
    cat > "$GHOSTTY_SHADER_CONF" <<'EOF'
# Managed by sketchybar battery_saver.sh (Eco Mode: shaders disabled)
custom-shader =
custom-shader-animation = false
EOF
  else
    cat > "$GHOSTTY_SHADER_CONF" <<'EOF'
# Managed by sketchybar battery_saver.sh (Performance Mode: shaders enabled)
custom-shader = /Users/aaravshah2975/.config/ghostty/shaders/cursor_smear.glsl
custom-shader-animation = true
EOF
  fi
  pkill -USR2 -x ghostty 2>/dev/null || true
}

if [ "$SENDER" = "mouse.clicked" ]; then
  if [ -f "$STATE_FILE" ]; then
    # Turn OFF Battery Saver → Restore Radiant Performance Mode
    rm -f "$STATE_FILE"
    nohup /Users/aaravshah2975/.config/borders/bordersrc >/dev/null 2>&1 &
    sketchybar --bar blur_radius=12 \
      --animate tanh 15 \
      --set battery_saver icon="󱐋" \
                          icon.color=$RADIANT_GOLD \
                          label.drawing=off \
                          background.color=$PRES_DEEP_TRANSLUCENT
  else
    # Turn ON Battery Saver → Ultra Eco Mode
    touch "$STATE_FILE"
    pkill -x borders 2>/dev/null
    sketchybar --bar blur_radius=0 \
      --animate tanh 15 \
      --set battery_saver icon="󰌪" \
                          icon.color=$SYL_MINT \
                          label.drawing=off \
                          background.color=$PRES_DEEP_TRANSLUCENT
  fi
  sync_ghostty_shaders
  exit 0
fi

# Sync on load
sync_ghostty_shaders
if [ -f "$STATE_FILE" ]; then
  sketchybar --bar blur_radius=0 \
             --set battery_saver icon="󰌪" \
                                 icon.color=$SYL_MINT \
                                 label.drawing=off
else
  sketchybar --bar blur_radius=12 \
             --set battery_saver icon="󱐋" \
                                 icon.color=$RADIANT_GOLD \
                                 label.drawing=off
fi
