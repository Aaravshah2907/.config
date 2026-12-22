#!/bin/bash
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
source "$HOME/.local/bin/cosmere_colors.sh"

THEME_BIN="$HOME/.local/bin/theme-switch"
CUR_FILE="$HOME/.local/share/theme-format/current"

if [ "$SENDER" = "mouse.exited.global" ]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

current_theme() {
  if [ -r "$CUR_FILE" ]; then
    tr -d '[:space:]' < "$CUR_FILE"
  else
    echo "kaladin-sylphrena"
  fi
}

case "${1:-}" in
  fzf)
    sketchybar --set theme_picker popup.drawing=off
    # Launch compact Ghostty fzf picker in background; theme-switch reloads Sketchybar itself
    open -na Ghostty --args --title="Theme Switcher" -e "$THEME_BIN" >/dev/null 2>&1 &
    exit 0
    ;;
  set)
    sketchybar --set theme_picker popup.drawing=off
    if [ -n "${2:-}" ]; then
      "$THEME_BIN" set "$2" >/dev/null 2>&1 &
    fi
    exit 0
    ;;
  toggle_mode)
    sketchybar --set theme_picker popup.drawing=off
    cur=$(current_theme)
    if [[ "$cur" == *-light ]]; then
      target="${cur%-light}"
    elif [ -f "$HOME/.config/themes/palettes/${cur}-light.toml" ]; then
      target="${cur}-light"
    elif [ "$cur" = "catppuccin-latte" ]; then
      target="catppuccin-mocha"
    elif [[ "$cur" == catppuccin-* ]]; then
      target="catppuccin-latte"
    elif [ "$cur" = "tokyo-night-day" ]; then
      target="tokyo-night"
    elif [[ "$cur" == tokyo-night* ]]; then
      target="tokyo-night-day"
    elif [[ "$cur" == *-dark ]]; then
      target="${cur%-dark}-light"
    else
      target="kaladin-sylphrena-light"
    fi
    if [ -f "$HOME/.config/themes/palettes/${target}.toml" ]; then
      "$THEME_BIN" set "$target" >/dev/null 2>&1 &
    fi
    exit 0
    ;;
esac

CUR=$(current_theme)
sketchybar --set theme_picker icon.color="$SYL_ORCHID" \
           --set theme_picker.current label="Active: $CUR"
