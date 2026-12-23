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

DIALOG="/usr/local/bin/dialog"

case "${1:-}" in
  pick|fzf)
    sketchybar --set theme_picker popup.drawing=off
    cur=$(current_theme)
    dlg_app=$(python3 -c '
import pathlib, sys, tomllib
p = pathlib.Path.home() / ".config/themes/palettes" / (sys.argv[1] + ".toml")
print(tomllib.loads(p.read_text(encoding="utf-8")).get("appearance", "dark") if p.is_file() else "dark")
' "$cur")
    select_cfg=$(python3 -c '
import json, pathlib, sys, tomllib
cur = sys.argv[1]
pdir = pathlib.Path.home() / ".config/themes/palettes"
items = []
for p in sorted(pdir.glob("*.toml")):
    d = tomllib.loads(p.read_text(encoding="utf-8"))
    items.append((0 if d.get("category") == "lore" else 1, d.get("appearance") == "light", d["id"]))
items.sort()
vals = [x[2] for x in items]
print(json.dumps({"title": "Theme", "name": "theme", "values": vals, "default": cur if cur in vals else vals[0]}, ensure_ascii=False))
' "$cur")
    input_json=$("$DIALOG" --title "Theme Switcher" --titlefont "size=16,weight=bold" --appearance "$dlg_app" \
      --message "Select a theme to apply across all apps (current: $cur)." \
      --hideicon --selectitem "$select_cfg" --json --button1text "Apply" --button2text "Cancel" \
      --width 460 --height 240 --ontop 2>/dev/null) || exit 0
    picked=$(printf '%s' "$input_json" | jq -r '.SelectedOption // .theme // empty' 2>/dev/null)
    if [ -n "$picked" ]; then
      "$THEME_BIN" set "$picked" >/dev/null 2>&1 &
    fi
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
