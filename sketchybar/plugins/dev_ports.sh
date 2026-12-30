#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"
source "$(dirname "$0")/battery_power.sh"

if [ "$SENDER" = "mouse.exited.global" ]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

if [ "$SENDER" = "mouse.clicked" ]; then
  sketchybar --set "$NAME" popup.drawing=toggle
  exit 0
fi

if on_battery; then
  sketchybar --set dev_ports update_freq=30
else
  sketchybar --set dev_ports update_freq=10
fi

# Watch common local dev server ports
PORTS="3000,3001,4000,5173,6262,6263,8000,8080,8888"
ENTRIES=$(lsof -nP -iTCP:"$PORTS" -sTCP:LISTEN 2>/dev/null | awk 'NR>1 {
  split($9, a, ":");
  port = a[length(a)];
  if (port ~ /^[0-9]+$/ && !seen[port]++) print $1 "|" port;
}' | head -n 5)

if [ -z "$ENTRIES" ]; then
  sketchybar --set dev_ports drawing=off popup.drawing=off
  exit 0
fi

COUNT=$(printf '%s\n' "$ENTRIES" | wc -l | tr -d ' ')
CMD=(sketchybar --set dev_ports drawing=on label="$COUNT" icon.color="$SYL_MINT")

i=1
while IFS='|' read -r proc port; do
  [ -z "$port" ] && continue
  CMD+=(--set "dev_ports.slot$i" drawing=on label="$proc :$port" click_script="open http://localhost:$port; sketchybar --set dev_ports popup.drawing=off")
  i=$((i + 1))
done <<< "$ENTRIES"

while [ "$i" -le 5 ]; do
  CMD+=(--set "dev_ports.slot$i" drawing=off)
  i=$((i + 1))
done

"${CMD[@]}"
