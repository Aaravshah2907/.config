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
LOCATIONS_CACHE_DIR="$HOME/.cache/sketchybar"
LOCATIONS_CACHE_FILE="$LOCATIONS_CACHE_DIR/weather_locations.json"
DIALOG="/usr/local/bin/dialog"
JQ="/opt/homebrew/bin/jq"

mkdir -p "$LOCATIONS_CACHE_DIR"
[ -f "$LOCATIONS_CACHE_FILE" ] || echo '{}' > "$LOCATIONS_CACHE_FILE"

# Look up a location key in persistent cache; prints "lat|lon|display_name"
cache_get_location() {
  local key="$1"
  [ -z "$key" ] && return 1
  "$JQ" -r --arg k "$key" '.[$k] // empty | "\(.latitude)|\(.longitude)|\(.display_name)"' "$LOCATIONS_CACHE_FILE" 2>/dev/null
}

# Save a resolved location into persistent cache
cache_save_location() {
  local key="$1" lat="$2" lon="$3" display="$4"
  local tmp
  tmp=$(mktemp)
  if "$JQ" --arg k "$key" --arg lat "$lat" --arg lon "$lon" --arg d "$display" \
    '.[$k] = {latitude: ($lat|tonumber), longitude: ($lon|tonumber), display_name: $d}' \
    "$LOCATIONS_CACHE_FILE" > "$tmp" 2>/dev/null; then
    mv "$tmp" "$LOCATIONS_CACHE_FILE"
  else
    rm -f "$tmp"
  fi
}

# Interactive SwiftDialog location picker (writeup box + cached history)
pick_location() {
  sketchybar --set weather popup.drawing=off

  local saved_list
  saved_list=$("$JQ" -r 'keys[]' "$LOCATIONS_CACHE_FILE" 2>/dev/null | sort)

  local dialog_args=(
    --title "Weather Location"
    --titlefont "size=16,weight=bold"
    --appearance dark
    --message "Type a city/place to search online, or pick a saved location below."
    --hideicon
    --textfield '{"title":"Location","name":"location","prompt":"e.g. Mumbai, London, Pilani"}'
    --json
    --button1text "Set Location"
    --button2text "Cancel"
    --width 500
    --height 300
    --ontop
  )

  if [ -n "$saved_list" ]; then
    local select_cfg
    select_cfg=$(printf '%s\n' "(Search typed location)" "$saved_list" | python3 -c 'import json,sys; vals=[l.rstrip("\n") for l in sys.stdin if l.strip()]; print(json.dumps({"title":"Saved locations","name":"saved","values":vals,"default":"(Search typed location)"}, ensure_ascii=False))')
    dialog_args+=(--selectitem "$select_cfg")
  fi

  local input_json typed picked
  input_json=$("$DIALOG" "${dialog_args[@]}" 2>/dev/null) || exit 0
  typed=$(printf '%s' "$input_json" | "$JQ" -r '.location // empty' 2>/dev/null | xargs)
  picked=$(printf '%s' "$input_json" | "$JQ" -r '.SelectedOption // .saved // empty' 2>/dev/null)

  local target="$typed"
  if [ -z "$target" ] && [ -n "$picked" ] && [ "$picked" != "(Search typed location)" ]; then
    target="$picked"
  fi
  [ -z "$target" ] && exit 0

  # Check persistent cache first
  local cached
  cached=$(cache_get_location "$target")
  if [ -n "$cached" ] && [ "$cached" != "null|null|null" ]; then
    printf '%s\n' "$target" > "$WEATHER_LOCATION_FILE"
    rm -f "$CACHE_FILE"
    WEATHER_LOCATION="$target"
    fetch_weather
    return 0
  fi

  # Query Open-Meteo geocoding database
  local encoded_loc geo_json count
  encoded_loc=$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$target" 2>/dev/null || printf '%s' "$target")
  geo_json=$(curl -s -m 5 "https://geocoding-api.open-meteo.com/v1/search?name=${encoded_loc}&count=5" 2>/dev/null)
  count=$(printf '%s' "$geo_json" | "$JQ" -r '.results | length // 0' 2>/dev/null)

  if [ -z "$count" ] || [ "$count" -eq 0 ]; then
    "$DIALOG" --notification --style pseudo-banner --title "Weather" --message "No location found for '$target'" >/dev/null 2>&1 || true
    exit 1
  fi

  local idx=0
  if [ "$count" -gt 1 ]; then
    local options select_match match_json chosen
    options=$(printf '%s' "$geo_json" | "$JQ" -r '.results | to_entries[] | "\(.key) | \(.value.name)\(if .value.admin1 then ", " + .value.admin1 else "" end)\(if .value.country then ", " + .value.country else "" end)"')
    select_match=$(printf '%s\n' "$options" | python3 -c 'import json,sys; vals=[l.rstrip("\n") for l in sys.stdin if l.strip()]; print(json.dumps({"title":"Select matching location","name":"match","values":vals,"style":"list","required":True}, ensure_ascii=False))')
    match_json=$("$DIALOG" --title "Weather Location" --titlefont "size=16,weight=bold" --appearance dark --message "" --hideicon --selectitem "$select_match" --json --button1text "Select" --button2text "Cancel" --width 560 --height 340 --ontop 2>/dev/null) || exit 0
    chosen=$(printf '%s' "$match_json" | "$JQ" -r '.SelectedOption // .match // empty' 2>/dev/null)
    idx="${chosen%% |*}"
    [[ "$idx" =~ ^[0-9]+$ ]] || idx=0
  fi

  local lat lon name admin country display_name
  lat=$(printf '%s' "$geo_json" | "$JQ" -r ".results[$idx].latitude // empty")
  lon=$(printf '%s' "$geo_json" | "$JQ" -r ".results[$idx].longitude // empty")
  name=$(printf '%s' "$geo_json" | "$JQ" -r ".results[$idx].name // empty")
  admin=$(printf '%s' "$geo_json" | "$JQ" -r ".results[$idx].admin1 // empty")
  country=$(printf '%s' "$geo_json" | "$JQ" -r ".results[$idx].country // empty")
  display_name="$name"
  [ -n "$admin" ] && display_name="$display_name, $admin"
  [ -n "$country" ] && display_name="$display_name, $country"

  if [ -n "$lat" ] && [ -n "$lon" ]; then
    cache_save_location "$name" "$lat" "$lon" "$display_name"
    printf '%s\n' "$name" > "$WEATHER_LOCATION_FILE"
    rm -f "$CACHE_FILE"
    WEATHER_LOCATION="$name"
    fetch_weather
  fi
}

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
    lat=$(printf '%s' "$ip_geo" | "$JQ" -r '.latitude // empty' 2>/dev/null)
    lon=$(printf '%s' "$ip_geo" | "$JQ" -r '.longitude // empty' 2>/dev/null)
    resolved_name=$(printf '%s' "$ip_geo" | "$JQ" -r '.city // "Local"' 2>/dev/null)
  else
    local cached
    cached=$(cache_get_location "$loc")
    if [ -n "$cached" ] && [ "$cached" != "null|null|null" ]; then
      IFS='|' read -r lat lon resolved_name <<< "$cached"
    else
      local encoded_loc geo_json
      encoded_loc=$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$loc" 2>/dev/null || printf '%s' "$loc")
      geo_json=$(curl -s -m 4 "https://geocoding-api.open-meteo.com/v1/search?name=${encoded_loc}&count=1" 2>/dev/null)
      lat=$(printf '%s' "$geo_json" | "$JQ" -r '.results[0].latitude // empty' 2>/dev/null)
      lon=$(printf '%s' "$geo_json" | "$JQ" -r '.results[0].longitude // empty' 2>/dev/null)
      resolved_name=$(printf '%s' "$geo_json" | "$JQ" -r '.results[0].name // empty' 2>/dev/null)
      if [ -n "$lat" ] && [ -n "$lon" ]; then
        cache_save_location "$loc" "$lat" "$lon" "${resolved_name:-$loc}"
      fi
    fi
  fi

  if [ -n "$lat" ] && [ -n "$lon" ]; then
    local forecast
    forecast=$(curl -s -m 4 "https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m" 2>/dev/null)
    local temp feels hum wind code
    temp=$(printf '%s' "$forecast" | "$JQ" -r '.current.temperature_2m // empty' 2>/dev/null)
    feels=$(printf '%s' "$forecast" | "$JQ" -r '.current.apparent_temperature // empty' 2>/dev/null)
    hum=$(printf '%s' "$forecast" | "$JQ" -r '.current.relative_humidity_2m // empty' 2>/dev/null)
    wind=$(printf '%s' "$forecast" | "$JQ" -r '.current.wind_speed_10m // empty' 2>/dev/null)
    code=$(printf '%s' "$forecast" | "$JQ" -r '.current.weather_code // empty' 2>/dev/null)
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

if [ "${1:-}" = "pick_location" ]; then
  pick_location
elif [ "${1:-}" = "refresh" ]; then
  rm -f "$CACHE_FILE"
fi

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

UPDATED_AT=$(date -r "$(stat -f %m "$CACHE_FILE" 2>/dev/null || date +%s)" "+%H:%M" 2>/dev/null || date "+%H:%M")

sketchybar --set weather.location label="$SHORT_LOC" \
           --set weather.condition label="$CONDITION" icon="$CONDITION_ICON" icon.color="$COLOR" label.color="$COLOR" \
           --set weather.feels label="Feels like $FEELS_LIKE" \
           --set weather.humidity label="$HUMIDITY Humidity" \
           --set weather.wind label="$WIND Wind" \
           --set weather.moon label="Phase: $MOON" \
           --set weather.updated label="Updated: $UPDATED_AT (Refresh)"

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
