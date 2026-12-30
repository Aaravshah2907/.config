#!/bin/bash
source "$CONFIG_DIR/colors.sh"
[ -f "$CONFIG_DIR/hyper_hints.sh" ] && source "$CONFIG_DIR/hyper_hints.sh"

show_pill() {
    local icon="$1"
    local label="$2"
    local color="$3"
    local hint="$4"
    local hint2="$5"

    if [ -n "$hint" ]; then
        if [ -n "$hint2" ]; then
            sketchybar --set hyper_mode.hint label="$hint" \
                --set hyper_mode.hint2 drawing=on label="$hint2"
        else
            sketchybar --set hyper_mode.hint label="$hint" \
                --set hyper_mode.hint2 drawing=off label=""
        fi
        sketchybar --animate tanh 8 \
            --set "$NAME" drawing=on popup.drawing=on icon="$icon" label="$label" \
            icon.color="$color" label.color="$color" background.border_color="$color" \
            popup.background.border_color="$color"
    else
        sketchybar --set hyper_mode.hint2 drawing=off label="" \
            --animate tanh 8 \
            --set "$NAME" drawing=on popup.drawing=off icon="$icon" label="$label" \
            icon.color="$color" label.color="$color" background.border_color="$color"
    fi
}

hide_pill() {
    sketchybar --animate tanh 8 --set "$NAME" drawing=off popup.drawing=off
}

case "$SENDER" in
"mouse.exited.global")
    hide_pill
    ;;
"hyper_sublayer_change")
    case "$SUBLAYER" in
    "VIM")
        show_pill "" "VIM" "$SYL_MINT" \
            "h/j/k/l: move · Shift: select · w/b: word · 0/$: line · g/G: top/end · x/d/y/p/u: edit · i/Esc: exit"
        ;;
    "TABS")
        show_pill "󰓩" "TABS" "$SYL_CYAN" \
            "h/l: prev/next · t: new · w: close · u: reopen · r: reload · d: devtools · Esc: exit"
        ;;
    "APP")
        FRONT_APP=$(/opt/homebrew/bin/aerospace list-windows --focused --format '%{app-name}' </dev/null 2>/dev/null)
        case "$FRONT_APP" in
        # Uninstalled apps kept for reference: *Alacritty* | *kitty* | *Zen* | *Cursor*
        *Ghostty* | *iTerm* | *Terminal*)
            HINT="s: split right · v: split down · n: new tab · k: clear · Space: Cockpit"
            ;;
        *Helium* | *Phi*)
            HINT="u: reopen · r: reload · p: private · d: devtools · 0: zoom · Space: Cockpit"
            ;;
        *Code*)
            HINT="f: format · p: palette · o: open · g: find · t: terminal · b: sidebar"
            ;;
        *VLC*)
            HINT="f: fullscreen · h/l: ±10s · [/]: speed · s: subs · Space: Cockpit"
            ;;
        *Books* | *Preview*)
            HINT="b: bookmark · h: highlight · f: fit · t: toc · Space: Cockpit"
            ;;
        *)
            HINT="Space: Vorssaint Cockpit · Esc: exit"
            ;;
        esac
        show_pill "󰀻" "APP${FRONT_APP:+: $FRONT_APP}" "$SYL_GLORY" "$HINT"
        ;;
    "WIN")
        show_pill "󰖲" "WIN" "$SYL_ORCHID" \
            "h/j/k/l: join · f: fullscreen · t: float · b: balance · s/v: split · -/=: resize · q: close"
        ;;
    "MEDIA")
        PLAYER=$(cat /tmp/sketchybar_active_player 2>/dev/null | tr '[:lower:]' '[:upper:]')
        show_pill "󰎈" "MEDIA${PLAYER:+: $PLAYER}" "$KAL_SURGE" \
            "Space/p: play · b/n: prev/next · j/k: vol · m: mute · 1: mpd · 2: spotify · 3: vlc · r: random"
        ;;
    "CAP")
        show_pill "󰄀" "CAP" "$SPREN_HONOR" \
            "${HYPER_CAP_HINT:-3: fullscreen · 4: scrolling · w: area · h: recent · 5/c: ⌃⌥⌘5/C · Esc: exit}"
        ;;
    "OFF" | "")
        hide_pill
        ;;
    esac
    ;;
"hyper_mode_change")
    if [ "$HYPER" = "ON" ]; then
        show_pill "󰌌" "HYPER" "$SYL_CYAN" \
            "${HYPER_SUBLAYERS_HINT:-Sublayers: v: vim · t: tabs · w: win · m: media · c: cap · Space: app}" \
            "${HYPER_DIRECT_HINT:-Direct: hjkl: arrows · y/p: word · 0: home · i/.: del · ←/→: space · q: close · r: wheel · /: hub}"
    else
        hide_pill
    fi
    ;;
"aerospace_mode_changed")
    case "$MODE" in
    "resize")
        show_pill "󰩨" "RESIZE" "${VIOLET:-$SYL_ORCHID}" \
            "h/l: width ±50 · j/k: height ±50 · -/=: smart · e: balance · Esc/Enter: exit"
        ;;
    "service")
        show_pill "󰒓" "SERVICE" "${HONOR_GOLD:-$SYL_GLORY}" \
            "Esc: reload · r: flatten · f: float · Bksp: close others · Alt+Shift+h/j/k/l: join"
        ;;
    *)
        hide_pill
        ;;
    esac
    ;;
esac
