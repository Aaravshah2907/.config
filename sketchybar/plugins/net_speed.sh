#!/bin/bash
source "$HOME/.local/bin/cosmere_colors.sh"
# Battery power helper (caches pmset result for 10s)
source "$(dirname "$0")/battery_power.sh"

if [ "$SENDER" = "routine" ] || [ "$SENDER" = "forced" ]; then
  PID_FILE="/tmp/sketchybar_net_speed.pid"
  if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE" 2>/dev/null)" 2>/dev/null; then
    exit 0
  fi
  echo $$ > "$PID_FILE"
  trap 'rm -f "$PID_FILE"' EXIT
  # On battery throttle net speed polling — values are in popup which is hidden by default
  if on_battery; then
    sketchybar --set net_speed update_freq=15
  else
    sketchybar --set net_speed update_freq=5
  fi

  WIFI_INTERFACE=$(networksetup -listallhardwareports | awk '/Hardware Port: Wi-Fi/{getline; print $2}')
  [ -z "$WIFI_INTERFACE" ] && WIFI_INTERFACE="en0"

  # Ignore macOS IFDATA_SUPPLEMENTAL stderr noise from netstat
  read -r IN OUT <<< $(netstat -ib 2>/dev/null | awk "/$WIFI_INTERFACE.*<Link/ {print \$7, \$10}")

  STATE_FILE="/tmp/sketchybar_net_speed.state"
  
  if [ -f "$STATE_FILE" ]; then
    read -r OLD_IN OLD_OUT OLD_TIME <<< $(cat "$STATE_FILE")
    NOW=$(date +%s)
    TIME_DIFF=$((NOW - OLD_TIME))
    
    if [ "$TIME_DIFF" -gt 0 ]; then
      DOWN=$(((IN - OLD_IN) / TIME_DIFF))
      UP=$(((OUT - OLD_OUT) / TIME_DIFF))
      
      DOWN_FORMAT=$(awk -v d="$DOWN" 'BEGIN{if(d>1048576) printf("%.1f MB/s", d/1048576); else if(d>1024) printf("%.0f KB/s", d/1024); else print d " B/s"}')
      UP_FORMAT=$(awk -v u="$UP" 'BEGIN{if(u>1048576) printf("%.1f MB/s", u/1048576); else if(u>1024) printf("%.0f KB/s", u/1024); else print u " B/s"}')
      
      sketchybar --set control_center.down label="Download: $DOWN_FORMAT" \
                 --set control_center.up label="Upload: $UP_FORMAT"
    fi
  fi
  
  echo "$IN $OUT $(date +%s)" > "$STATE_FILE"
fi
