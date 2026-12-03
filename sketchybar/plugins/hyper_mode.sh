#!/bin/bash
source "$CONFIG_DIR/colors.sh"

NOTCH_FLAG="/tmp/sketchybar_hyper_notch"

show_pill_and_hint() {
  local icon="$1"
  local label="$2"
  local color="$3"
  local hint="$4"

  sketchybar --animate tanh 8 \
             --set "$NAME" drawing=on icon="$icon" label="$label" \
               icon.color="$color" label.color="$color" background.border_color="$color"

  if [ -n "$hint" ]; then
    touch "$NOTCH_FLAG"
    sketchybar --animate tanh 8 \
               --set notch1 drawing=on icon="$icon" label="$hint" \
                 icon.color="$color" label.color="$WHITE" background.border_color="$color"
  fi
}

hide_all() {
  sketchybar --animate tanh 8 --set "$NAME" drawing=off
  if [ -f "$NOTCH_FLAG" ]; then
    rm -f "$NOTCH_FLAG"
    sketchybar --animate tanh 8 --set notch1 drawing=off
  fi
}

case "$SENDER" in
  "hyper_sublayer_change")
    case "$SUBLAYER" in
      "VIM")
        show_pill_and_hint "" "VIM" "$SYL_MINT" \
          "h/j/k/l: move · Shift: select · w/b: word · 0/$: line · g/G: top/end · x/d/y/p/u: edit · i/Esc: exit"
        ;;
      "TABS")
        show_pill_and_hint "󰓩" "TABS" "$SYL_CYAN" \
          "h/l: prev/next · t: new · w: close · u: reopen · r: reload · d: devtools · Esc: exit"
        ;;
      "APP")
        FRONT_APP=$(/opt/homebrew/bin/aerospace list-windows --focused --format '%{app-name}' </dev/null 2>/dev/null)
        LABEL="APP${FRONT_APP:+: $FRONT_APP}"
        case "$FRONT_APP" in
          *Ghostty*|*iTerm*|*Terminal*|*Alacritty*|*kitty*)
            HINT="s: split right · v: split down · n: new tab · k: clear · Space: Cockpit" ;;
          *Helium*|*Phi*|*Zen*)
            HINT="u: reopen · r: reload · p: private · d: devtools · 0: zoom · Space: Cockpit" ;;
          *Code*|*Cursor*)
            HINT="f: format · p: palette · o: open · g: find · t: terminal · b: sidebar" ;;
          *VLC*)
            HINT="f: fullscreen · h/l: ±10s · [/]: speed · s: subs · Space: Cockpit" ;;
          *Books*|*Preview*)
            HINT="b: bookmark · h: highlight · f: fit · t: toc · Space: Cockpit" ;;
          *)
            HINT="Space: Vorssaint Cockpit · Esc: exit" ;;
        esac
        show_pill_and_hint "󰀻" "$LABEL" "$SYL_GLORY" "$HINT"
        ;;
      "WIN")
        show_pill_and_hint "󰖲" "WIN" "$SYL_ORCHID" \
          "h/j/k/l: join · f: fullscreen · t: float · b: balance · s/v: split · -/=: resize · q: close"
        ;;
      "MEDIA")
        PLAYER=$(cat /tmp/sketchybar_active_player 2>/dev/null | tr '[:lower:]' '[:upper:]')
        LABEL="MEDIA${PLAYER:+: $PLAYER}"
        show_pill_and_hint "󰎈" "$LABEL" "$KAL_SURGE" \
          "Space/p: play · b/n: prev/next · j/k: vol · m: mute · 1: mpd · 2: spotify · 3: vlc · r: random"
        ;;
      "CAP")
        show_pill_and_hint "󰄀" "CAP" "$SPREN_HONOR" \
          "3: fullscreen · 4: area · h: recent · r: record"
        ;;
      "OFF"|"")
        hide_all
        ;;
    esac
    ;;
  "hyper_mode_change")
    if [ "$HYPER" = "ON" ]; then
      sketchybar --animate tanh 8 \
                 --set "$NAME" drawing=on icon="󰌌" label="HYPER" \
                   icon.color="$SYL_CYAN" label.color="$SYL_CYAN" background.border_color="$SYL_CYAN_T"
    else
      hide_all
    fi
    ;;
esac
