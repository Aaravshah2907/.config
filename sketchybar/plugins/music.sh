#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
source "$HOME/.local/bin/cosmere_colors.sh"

ACTIVE_FILE="/tmp/sketchybar_active_player"
COVER_FILE="/tmp/mpd_cover.jpg"
COVER_KEY_FILE="/tmp/mpd_cover_key"

if [ "$SENDER" = "mouse.exited.global" ]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

if [ "${SKETCHYBAR_MUSIC_DEBUG:-0}" = "1" ]; then
  LOG_FILE="/tmp/sketchybar_music.log"
  echo "$(date) NAME=$NAME SENDER=$SENDER" >> "$LOG_FILE"
  find "$LOG_FILE" -type f -Bmin +43200 -delete 2>/dev/null
fi

safe_set() {
  local item="$1"
  shift
  sketchybar --query "$item" >/dev/null 2>&1 && sketchybar --set "$item" "$@"
}

notify_syl() {
  local label="$1"
  if [ "$label" != "$(cat /tmp/syl_last_track 2>/dev/null)" ] && [ "$label" != "Resting" ] && [ "$label" != "Playing in mpv" ]; then
    echo "$label" > /tmp/syl_last_track
    if [ $((RANDOM % 10)) -eq 0 ]; then
      local quotes=(
        "This rhythm... '$label' feels ancient."
        "Such strange human music... '$label'."
        "I can almost see the musicspren for '$label'!"
      )
      local rand_quote="${quotes[$((RANDOM % ${#quotes[@]}))]}"
      ya pub plugin --str "syl-notify custom '󰎆 Radiant Rhythms' \"$rand_quote\"" >/dev/null 2>&1
    fi
  fi
}

hide_secondary_ui() {
  for p in spotify vlc mpd; do
    safe_set "music.badge.$p" drawing=off
    safe_set "media.slot.$p" drawing=off
  done
  safe_set media.cover drawing=off
  safe_set media.title drawing=off
  safe_set media.info drawing=off
  safe_set media.modes drawing=off
}

hide_bar() {
  rm -f /tmp/syl_paused_time "$ACTIVE_FILE"
  hide_secondary_ui
  sketchybar --set "$NAME" drawing=off
  exit 0
}

format_secs() {
  local s="${1:-0}"
  printf "%d:%02d" $((s / 60)) $((s % 60))
}

render_progress_bar() {
  local cur="${1:-0}" dur="${2:-0}" width=10
  if [ "$dur" -le 0 ] 2>/dev/null; then
    return
  fi
  [ "$cur" -gt "$dur" ] && cur="$dur"
  [ "$cur" -lt 0 ] && cur=0
  local pos=$((cur * width / dur))
  [ "$pos" -ge "$width" ] && pos=$((width - 1))
  local left="" right="" i=0
  while [ "$i" -lt "$pos" ]; do left="${left}━"; i=$((i + 1)); done
  i=$((pos + 1))
  while [ "$i" -lt "$width" ]; do right="${right}─"; i=$((i + 1)); done
  printf "%s✦%s %s/%s" "$left" "$right" "$(format_secs "$cur")" "$(format_secs "$dur")"
}

# --- Multi-source probing: MPD (rmpc), Spotify, VLC ---
MPD_STATE="" ; MPD_LABEL="" ; MPD_INFO="" ; MPD_FILE="" ; MPD_LICON=""
SPOT_STATE="" ; SPOT_LABEL=""
VLC_STATE="" ; VLC_LABEL="" ; VLC_INFO=""
NP_STATE="" ; NP_LABEL="" ; NP_INFO=""

# 1. MPD via rmpc
if command -v rmpc >/dev/null 2>&1; then
  MPD_STATUS=$(rmpc status 2>/dev/null)
  if [ -n "$MPD_STATUS" ]; then
    RAW_STATE=$(echo "$MPD_STATUS" | jq -r '.state // "Stop"')
    if [ "$RAW_STATE" = "Play" ] || [ "$RAW_STATE" = "Pause" ]; then
      [ "$RAW_STATE" = "Play" ] && MPD_STATE="playing" || MPD_STATE="paused"
      MPD_SONG=$(rmpc song 2>/dev/null)
      MPD_FILE=$(echo "$MPD_SONG" | jq -r '.file // empty')
      MPD_TITLE=$(echo "$MPD_SONG" | jq -r '.metadata.title // empty')
      MPD_ARTIST=$(echo "$MPD_SONG" | jq -r '.metadata.artist // empty')
      MPD_ALBUM=$(echo "$MPD_SONG" | jq -r '.metadata.album // empty')
      if [ -z "$MPD_TITLE" ] && [ -n "$MPD_FILE" ]; then
        case "$MPD_FILE" in
          http://*|https://*)
            if [ -f /tmp/rmpc_yt_meta.json ]; then
              MPD_TITLE=$(jq -r --arg u "$MPD_FILE" '.[$u].title // empty' /tmp/rmpc_yt_meta.json 2>/dev/null)
              [ -z "$MPD_ARTIST" ] && MPD_ARTIST=$(jq -r --arg u "$MPD_FILE" '.[$u].artist // empty' /tmp/rmpc_yt_meta.json 2>/dev/null)
            fi
            [ -z "$MPD_TITLE" ] && MPD_TITLE="YouTube Stream"
            ;;
          *)
            MPD_TITLE=$(basename "$MPD_FILE" | sed 's/\.[^.]*$//')
            ;;
        esac
      fi
      MPD_LABEL="${MPD_TITLE:-MPD}"
      [ -n "$MPD_ARTIST" ] && MPD_LABEL="$MPD_LABEL — $MPD_ARTIST"

      ELAPSED=$(echo "$MPD_STATUS" | jq -r '.elapsed.secs // 0')
      DURATION=$(echo "$MPD_STATUS" | jq -r '.duration.secs // 0')
      MPD_BAR=$(render_progress_bar "$ELAPSED" "$DURATION")
      MPD_INFO="${MPD_BAR:-$(format_secs "$ELAPSED") / $(format_secs "$DURATION")}"
      [ -n "$MPD_ALBUM" ] && [ -z "$MPD_BAR" ] && MPD_INFO="$MPD_ALBUM • $MPD_INFO"

      [ "$(echo "$MPD_STATUS" | jq -r '.repeat // false')" = "true" ] && MPD_LICON="󰑖 "
      [ "$(echo "$MPD_STATUS" | jq -r '.random // false')" = "true" ] && MPD_LICON="${MPD_LICON}󰒟 "
    fi
  fi
fi

# 2. Spotify app (single osascript call instead of 5 forks)
if pgrep -x "Spotify" >/dev/null 2>&1; then
  S_RAW=$(osascript -e 'tell application "Spotify"
    set pstate to player state as string
    if pstate is "playing" or pstate is "paused" then
      return pstate & "||" & (name of current track) & "||" & (artist of current track) & "||" & (player position as integer) & "||" & (duration of current track)
    end if
    return pstate
  end tell' 2>/dev/null)
  S_STATE="${S_RAW%%||*}"
  if [ "$S_STATE" = "playing" ] || [ "$S_STATE" = "paused" ]; then
    SPOT_STATE="$S_STATE"
    S_REST="${S_RAW#*||}"
    S_TRACK="${S_REST%%||*}"; S_REST="${S_REST#*||}"
    S_ARTIST="${S_REST%%||*}"; S_REST="${S_REST#*||}"
    S_POS="${S_REST%%||*}"
    S_DUR_MS="${S_REST#*||}"
    SPOT_INFO="Spotify"
    if [[ "$S_POS" =~ ^[0-9]+$ ]] && [[ "$S_DUR_MS" =~ ^[0-9]+$ ]] && [ "$S_DUR_MS" -gt 0 ]; then
      SPOT_INFO=$(render_progress_bar "$S_POS" "$((S_DUR_MS / 1000))")
    fi
    SPOT_LABEL="${S_TRACK:-Spotify}"
    [ -n "$S_ARTIST" ] && SPOT_LABEL="$SPOT_LABEL — $S_ARTIST"
  fi
fi

# 3. VLC (audiobooks / media)
if pgrep -x "VLC" >/dev/null 2>&1; then
  V_RAW=$(osascript -e 'tell application "VLC"
    set t to name of current item
    if t is missing value then return ""
    return (t as string) & "||" & (current time as integer) & "||" & (duration of current item as integer)
  end tell' 2>/dev/null)
  V_TITLE="${V_RAW%%||*}"
  if [ -n "$V_TITLE" ] && [ "$V_TITLE" != "missing value" ]; then
    V_PAUSED=$(osascript -e 'tell application "System Events" to tell process "VLC" to return (exists menu item "Pause" of menu "Playback" of menu bar 1)' 2>/dev/null)
    [ "$V_PAUSED" = "true" ] && VLC_STATE="playing" || VLC_STATE="paused"
    VLC_LABEL=$(echo "$V_TITLE" | sed 's/\.[^.]*$//')
    V_REST="${V_RAW#*||}"
    V_ELAPSED="${V_REST%%||*}"
    V_DUR="${V_REST#*||}"
    if [[ "$V_ELAPSED" =~ ^[0-9]+$ ]] && [[ "$V_DUR" =~ ^[0-9]+$ ]] && [ "$V_DUR" -gt 0 ]; then
      VLC_INFO=$(render_progress_bar "$V_ELAPSED" "$V_DUR")
    else
      VLC_INFO="VLC Audiobook"
    fi
  fi
fi

# 4. Browser / macOS NowPlaying via nowplaying-cli (e.g. YouTube in browser)
if command -v nowplaying-cli >/dev/null 2>&1; then
  NP_RAW=$(nowplaying-cli get title artist playbackRate duration elapsedTime 2>/dev/null)
  if [ -n "$NP_RAW" ]; then
    NP_TITLE=$(echo "$NP_RAW" | sed -n '1p')
    NP_ARTIST=$(echo "$NP_RAW" | sed -n '2p')
    NP_RATE=$(echo "$NP_RAW" | sed -n '3p')
    NP_DUR=$(echo "$NP_RAW" | sed -n '4p')
    NP_ELAPSED=$(echo "$NP_RAW" | sed -n '5p')
    if [ -n "$NP_TITLE" ] && [ "$NP_TITLE" != "null" ]; then
      # Skip if Spotify or VLC is already reporting the same track
      if [ -z "$SPOT_STATE$VLC_STATE" ] || { [ "$NP_TITLE" != "${S_TRACK:-}" ] && [ "$NP_TITLE" != "${V_TITLE:-}" ]; }; then
        if [ -n "$NP_RATE" ] && [ "$NP_RATE" != "null" ] && [ "$NP_RATE" != "0" ] && [ "$NP_RATE" != "0.0" ]; then
          NP_STATE="playing"
        elif [ "$NP_RATE" = "0" ] || [ "$NP_RATE" = "0.0" ]; then
          NP_STATE="paused"
        fi
        if [ -n "$NP_STATE" ]; then
          NP_LABEL="$NP_TITLE"
          [ -n "$NP_ARTIST" ] && [ "$NP_ARTIST" != "null" ] && NP_LABEL="$NP_LABEL — $NP_ARTIST"
          NP_ELAPSED_INT="${NP_ELAPSED%%.*}"
          NP_DUR_INT="${NP_DUR%%.*}"
          if [[ "$NP_ELAPSED_INT" =~ ^[0-9]+$ ]] && [[ "$NP_DUR_INT" =~ ^[0-9]+$ ]] && [ "$NP_DUR_INT" -gt 0 ]; then
            NP_INFO=$(render_progress_bar "$NP_ELAPSED_INT" "$NP_DUR_INT")
          else
            NP_INFO="Browser Media"
          fi
        fi
      fi
    fi
  fi
fi

state_of() {
  case "$1" in
    mpd) echo "$MPD_STATE" ;;
    spotify) echo "$SPOT_STATE" ;;
    vlc) echo "$VLC_STATE" ;;
    nowplaying) echo "$NP_STATE" ;;
  esac
}

# Pick primary player: prefer currently playing (sticky if already active), else last active paused
PREV_ACTIVE=$(cat "$ACTIVE_FILE" 2>/dev/null)
ACTIVE=""
if [ -n "$PREV_ACTIVE" ] && [ "$(state_of "$PREV_ACTIVE")" = "playing" ]; then
  ACTIVE="$PREV_ACTIVE"
else
  for p in mpd spotify vlc nowplaying; do
    if [ "$(state_of "$p")" = "playing" ]; then
      ACTIVE="$p"
      break
    fi
  done
fi

if [ -z "$ACTIVE" ]; then
  if [ -n "$PREV_ACTIVE" ] && [ -n "$(state_of "$PREV_ACTIVE")" ]; then
    ACTIVE="$PREV_ACTIVE"
  else
    for p in mpd spotify vlc nowplaying; do
      if [ -n "$(state_of "$p")" ]; then
        ACTIVE="$p"
        break
      fi
    done
  fi
fi

if [ -z "$ACTIVE" ]; then
  hide_bar
fi

echo "$ACTIVE" > "$ACTIVE_FILE"
ACTIVE_STATE=$(state_of "$ACTIVE")

case "$ACTIVE" in
  mpd)
    case "$MPD_FILE" in
      http://*|https://*)
        ICON="󰗃"; HEADER_ICON="󰗃"; HEADER_LABEL="YOUTUBE • RMPC"
        ;;
      *)
        ICON="󰎈"; HEADER_ICON="󰎈"; HEADER_LABEL="RMPC • MPD"
        ;;
    esac
    ICON_COLOR="$RADIANT_GOLD"; BORDER_COLOR="$HONOR_GOLD_TRANSLUCENT"
    LABEL="$MPD_LICON$MPD_LABEL"; INFO_TEXT="$MPD_INFO"
    HEADER_COLOR="$RADIANT_GOLD"
    ;;
  spotify)
    ICON=""; ICON_COLOR="$SPREN_CULTIVATION"; BORDER_COLOR="$SPREN_CULTIVATION_T"
    LABEL="$SPOT_LABEL"; INFO_TEXT="${SPOT_INFO:-Spotify}"
    HEADER_ICON=""; HEADER_LABEL="SPOTIFY"; HEADER_COLOR="$SPREN_CULTIVATION"
    ;;
  vlc)
    ICON="󰋋"; ICON_COLOR="$AMBER"; BORDER_COLOR="$AMBER_TRANSLUCENT"
    LABEL="$VLC_LABEL"; INFO_TEXT="$VLC_INFO"
    HEADER_ICON="󰋋"; HEADER_LABEL="VLC AUDIOBOOK"; HEADER_COLOR="$AMBER"
    ;;
  nowplaying)
    ICON="󰗃"; ICON_COLOR="$RADIANT_GOLD"; BORDER_COLOR="$HONOR_GOLD_TRANSLUCENT"
    LABEL="$NP_LABEL"; INFO_TEXT="$NP_INFO"
    HEADER_ICON="󰗃"; HEADER_LABEL="BROWSER • YOUTUBE"; HEADER_COLOR="$RADIANT_GOLD"
    ;;
esac

if [ "$ACTIVE_STATE" = "paused" ]; then
  ICON="󰏤"
  BORDER_COLOR="$PRES_GLACIAL_TRANSLUCENT"
  safe_set media.play icon="󰐊" label="Lash"
  [ ! -f /tmp/syl_paused_time ] && date +%s > /tmp/syl_paused_time
else
  rm -f /tmp/syl_paused_time
  safe_set media.play icon="󰏤" label="Rest"
fi

MUSIC_LABEL_DRAW="on"
[ -f /tmp/sketchybar_drawer_open ] && MUSIC_LABEL_DRAW="off"

safe_set "$NAME" drawing=on icon.drawing=on label.drawing="$MUSIC_LABEL_DRAW" \
         icon="$ICON" icon.color="$ICON_COLOR" \
         label="$LABEL" label.color="$WHITE" \
         background.border_color="$BORDER_COLOR" \
         popup.background.border_color="$BORDER_COLOR"

safe_set media.header icon="$HEADER_ICON" label="$HEADER_LABEL" icon.color="$HEADER_COLOR" label.color="$HEADER_COLOR"
safe_set media.title drawing=on label="$LABEL"

if [ -n "$INFO_TEXT" ]; then
  safe_set media.info drawing=on label="$INFO_TEXT"
else
  safe_set media.info drawing=off
fi

if [ "$ACTIVE" = "mpd" ]; then
  MPD_RAND=$(echo "$MPD_STATUS" | jq -r '.random // false')
  MPD_REP=$(echo "$MPD_STATUS" | jq -r '.repeat // false')
  [ "$MPD_RAND" = "true" ] && RAND_TXT="Shuffle: On" || RAND_TXT="Shuffle: Off"
  [ "$MPD_REP" = "true" ] && REP_TXT="Repeat: On" || REP_TXT="Repeat: Off"
  if [ "$MPD_RAND" = "true" ] || [ "$MPD_REP" = "true" ]; then
    safe_set media.modes drawing=on icon.color="$RADIANT_GOLD" label="$RAND_TXT • $REP_TXT" label.color="$RADIANT_GOLD"
  else
    safe_set media.modes drawing=on icon.color="$SLATE" label="$RAND_TXT • $REP_TXT" label.color="$SLATE"
  fi
else
  safe_set media.modes drawing=off
fi

# Album art preview in popup for MPD
if [ "$ACTIVE" = "mpd" ] && [ -n "$MPD_FILE" ]; then
  if [ "$MPD_FILE" != "$(cat "$COVER_KEY_FILE" 2>/dev/null)" ]; then
    rm -f "$COVER_FILE"
    if rmpc albumart --output "$COVER_FILE" >/dev/null 2>&1 && [ -s "$COVER_FILE" ]; then
      echo "$MPD_FILE" > "$COVER_KEY_FILE"
    else
      rm -f "$COVER_FILE" "$COVER_KEY_FILE"
    fi
  fi
  if [ -s "$COVER_FILE" ]; then
    safe_set media.cover drawing=on background.image="$COVER_FILE"
  else
    safe_set media.cover drawing=off
  fi
else
  safe_set media.cover drawing=off
fi

# Secondary badges + popup switcher slots for other running players
for p in spotify vlc mpd; do
  P_STATE=$(state_of "$p")
  if [ "$p" != "$ACTIVE" ] && [ -n "$P_STATE" ]; then
    case "$p" in
      spotify) P_LABEL="$SPOT_LABEL" ;;
      vlc) P_LABEL="$VLC_LABEL" ;;
      mpd) P_LABEL="$MPD_LABEL" ;;
    esac
    [ "$P_STATE" = "playing" ] && P_TAG="Playing" || P_TAG="Paused"
    [ -f /tmp/sketchybar_drawer_open ] && safe_set "music.badge.$p" drawing=off || safe_set "music.badge.$p" drawing=on
    safe_set "media.slot.$p" drawing=on label="$P_TAG • $P_LABEL"
  else
    safe_set "music.badge.$p" drawing=off
    safe_set "media.slot.$p" drawing=off
  fi
done

notify_syl "$LABEL"
