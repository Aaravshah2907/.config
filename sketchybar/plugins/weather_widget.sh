#!/bin/bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
source "$HOME/.local/bin/cosmere_colors.sh"
source "$HOME/.config/shell/functions.sh"

# Handle hover for Weather popup
# Popup close on global exit (toggle handled by click_script in sketchybarrc)
if [ "$SENDER" = "mouse.exited.global" ]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi



# Location: read from config file, fall back to IP geolocation
WEATHER_LOCATION_FILE="$HOME/.config/sketchybar/weather_location"
if [ -f "$WEATHER_LOCATION_FILE" ]; then
  WEATHER_LOCATION=$(cat "$WEATHER_LOCATION_FILE" | xargs)
else
  WEATHER_LOCATION=""
fi

CACHE_FILE="/tmp/sketchybar_weather_cache"
GEO_CACHE_FILE="/tmp/sketchybar_weather_geo"

# Compute approximate moon phase name from current date
moon_phase_name() {
  python3 -c '
import time
# Known new moon: 2000-01-06 18:14 UTC (947182440), synodic month: 29.53058867 days
phase = ((time.time() - 947182440) / 86400.0) % 29.53058867
names = [
    (1.85, "New Moon"), (5.54, "Waxing Crescent"), (9.23, "First Quarter"),
    (12.92, "Waxing Gibbous"), (16.61, "Full Moon"), (20.30, "Waning Gibbous"),
    (23.99, "Last Quarter"), (27.68, "Waning Crescent"), (30.0, "New Moon")
]
for limit, name in names:
    if phase < limit:
        print(name)
        break
' 2>/dev/null || echo "Moon"
}

# Map WMO weather code to human-readable condition
wmo_to_condition() {
  case "$1" in
    0) echo "Clear" ;;
    1|2) echo "Partly cloudy" ;;
    3) echo "Overcast" ;;
    45|48) echo "Fog" ;;
    51|53|55|56|57) echo "Drizzle" ;;
    61|63|65|66|67|80|81|82) echo "Rain" ;;
    71|73|75|77|85|86) echo "Snow" ;;
    95|96|99) echo "Thunderstorm" ;;
    *) echo "Cloudy" ;;
  esac
}

# Fetch via Open-Meteo (primary) with wttr.in fallback
fetch_weather() {
  local loc="$WEATHER_LOCATION"
  local lat="" lon="" resolved_name="$loc"

  if [ -z "$loc" ]; then
    local ip_geo
    ip_geo=$(curl -s -m 4 "https://ipapi.co/json" 2>/dev/null)
    lat=$(printf '%s' "$ip_geo" | jq -r '.latitude // empty' 2>/dev/null)
    lon=$(printf '%s' "$ip_geo" | jq -r '.longitude // empty' 2>/dev/null)
    resolved_name=$(printf '%s' "$ip_geo" | jq -r '.city // "Local"' 2>/dev/null)
  elif [ -f "$GEO_CACHE_FILE" ] && [ "$(head -n 1 "$GEO_CACHE_FILE")" = "$loc" ]; then
    lat=$(sed -n '2p' "$GEO_CACHE_FILE")
    lon=$(sed -n '3p' "$GEO_CACHE_FILE")
    resolved_name=$(sed -n '4p' "$GEO_CACHE_FILE")
  else
    local encoded_loc
    encoded_loc=$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$loc" 2>/dev/null || printf '%s' "$loc")
    local geo_json
    geo_json=$(curl -s -m 4 "https://geocoding-api.open-meteo.com/v1/search?name=${encoded_loc}&count=1" 2>/dev/null)
    lat=$(printf '%s' "$geo_json" | jq -r '.results[0].latitude // empty' 2>/dev/null)
    lon=$(printf '%s' "$geo_json" | jq -r '.results[0].longitude // empty' 2>/dev/null)
    resolved_name=$(printf '%s' "$geo_json" | jq -r '.results[0].name // empty' 2>/dev/null)
    if [ -n "$lat" ] && [ -n "$lon" ]; then
      printf '%s\n%s\n%s\n%s\n' "$loc" "$lat" "$lon" "${resolved_name:-$loc}" > "$GEO_CACHE_FILE"
    fi
  fi

  if [ -n "$lat" ] && [ -n "$lon" ]; then
    local forecast
    forecast=$(curl -s -m 4 "https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m" 2>/dev/null)
    local temp feels hum wind code
    temp=$(printf '%s' "$forecast" | jq -r '.current.temperature_2m // empty' 2>/dev/null)
    feels=$(printf '%s' "$forecast" | jq -r '.current.apparent_temperature // empty' 2>/dev/null)
    hum=$(printf '%s' "$forecast" | jq -r '.current.relative_humidity_2m // empty' 2>/dev/null)
    wind=$(printf '%s' "$forecast" | jq -r '.current.wind_speed_10m // empty' 2>/dev/null)
    code=$(printf '%s' "$forecast" | jq -r '.current.weather_code // empty' 2>/dev/null)
    if [ -n "$temp" ] && [ -n "$code" ]; then
      local cond moon
      cond=$(wmo_to_condition "$code")
      moon=$(moon_phase_name)
      printf '%s|%.0f°C|%s%%|%.0f km/h|%.0f°C|%s|%s\n' \
        "$cond" "$temp" "$hum" "$wind" "$feels" "${resolved_name:-$loc}" "$moon" > "$CACHE_FILE"
      return 0
    fi
  fi

  # Fallback to wttr.in
  NEW_DATA=$(curl -s -m 4 "https://wttr.in/${WEATHER_LOCATION}?format=%C|%t|%h|%w|%f|%l|%m" 2>/dev/null)
  if [ -n "$NEW_DATA" ] && [[ "$NEW_DATA" == *"|"* ]] && ! echo "$NEW_DATA" | grep -iqE "error|unknown|not found"; then
    echo "$NEW_DATA" > "$CACHE_FILE"
  fi
}

# Fetch synchronously if cache doesn't exist yet or is corrupt/invalid
if [ ! -f "$CACHE_FILE" ] || ! grep -q "|" "$CACHE_FILE" || grep -iqE "error|unknown|not found" "$CACHE_FILE"; then
  rm -f "$CACHE_FILE"
  fetch_weather
elif [ $(($(date +%s) - $(stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0))) -gt 900 ]; then
  fetch_weather &
fi

# Read data from cache or fallback to current payload
if [ -f "$CACHE_FILE" ]; then
  WEATHER_DATA=$(cat "$CACHE_FILE")
else
  WEATHER_DATA=""
fi

if [ -z "$WEATHER_DATA" ]; then
  sketchybar --set weather label="--" icon="?"
  exit 0
fi

# Split by pipe
IFS='|' read -r CONDITION TEMP HUMIDITY WIND FEELS_LIKE LOCATION MOON <<< "$WEATHER_DATA"

LOWER=$(echo "$CONDITION" | tr '[:upper:]' '[:lower:]')

if [[ "$LOWER" == *"thunder"* ]] || [[ "$LOWER" == *"storm"* ]]; then
  COLOR="$VIOLET"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"snow"* ]] || [[ "$LOWER" == *"blizzard"* ]] || [[ "$LOWER" == *"ice"* ]] || [[ "$LOWER" == *"hail"* ]]; then
  COLOR="$PRES_MIST"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"rain"* ]] || [[ "$LOWER" == *"drizzle"* ]] || [[ "$LOWER" == *"shower"* ]]; then
  COLOR="$PRES_GLACIAL"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"fog"* ]] || [[ "$LOWER" == *"mist"* ]] || [[ "$LOWER" == *"haze"* ]]; then
  COLOR="$SPREN_LOGIC"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"clear"* ]] || [[ "$LOWER" == *"sunny"* ]]; then
  COLOR="$SPREN_GLORY"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"partly cloudy"* ]]; then
  COLOR="$PRES_SILVER"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"cloud"* ]] || [[ "$LOWER" == *"overcast"* ]]; then
  COLOR="$SLATE"
  CONDITION_ICON=""
elif [[ "$LOWER" == *"dust"* ]] || [[ "$LOWER" == *"sand"* ]] || [[ "$LOWER" == *"smoke"* ]]; then
  COLOR="$SPREN_PEAK"
  CONDITION_ICON=""
else
  COLOR="$SYL_CYAN"
  CONDITION_ICON="󰖕"
fi

# Strip the plus sign from temps for cleaner display
TEMP=$(echo "$TEMP" | sed 's/+//')
FEELS_LIKE=$(echo "$FEELS_LIKE" | sed 's/+//')

# Main Bar
sketchybar --set weather \
           icon="$CONDITION_ICON" \
           icon.color="$COLOR" \
           label="$TEMP" \
           label.color="$COLOR" \
           --set weather.pill background.border_color="$COLOR"

# Popup Details
# Parse short location (just the first part before comma)
SHORT_LOC=$(echo "$LOCATION" | awk -F, '{print $1}')

sketchybar --set weather.location label="$SHORT_LOC" \
           --set weather.condition label="$CONDITION" icon="$CONDITION_ICON" icon.color="$COLOR" label.color="$COLOR" \
           --set weather.feels label="Feels like $FEELS_LIKE" \
           --set weather.humidity label="$HUMIDITY Humidity" \
           --set weather.wind label="$WIND Wind" \
           --set weather.moon label="Phase: $MOON"

# Notify Yazi and WhatsApp on extreme weather (Storm, Rain, Snow, Blizzard)
if echo "$LOWER" | grep -iqE "storm|rain|snow|blizzard"; then
  if [ ! -f "/tmp/syl_weather_warn" ]; then
    ya pub plugin --str "syl-notify custom '󰀡 Highstorm' 'Aarav, expect $CONDITION! ($HUMIDITY Humidity, $WIND Wind)'" >/dev/null 2>&1
    alert "🌧️ Weather Alert: Expect $CONDITION today! ($HUMIDITY humidity, $WIND wind)" &
    touch /tmp/syl_weather_warn
  fi
else
  rm -f /tmp/syl_weather_warn
fi
