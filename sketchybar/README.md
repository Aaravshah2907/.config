# Sketchybar Configuration

My custom **Radiant Floating Bar** configuration for [Sketchybar](https://github.com/FelixKratz/SketchyBar) on macOS. It provides a floating, translucent bar themed with the central Cosmere palette (`~/.local/bin/cosmere_colors.sh`).

## Features

- **Cosmere Theme**: Styled with the active palette via `colors.sh` (shim to `~/.local/bin/cosmere_colors.sh`) and an in-bar `theme_picker` popup.
- **Dynamic Workspaces & App Switcher**: Integrates with `AeroSpace` (`T C B M S V E A P`) and `borders` for workspace pills, layout controls, exam-mode toggle, and per-space app icons.
- **Multi-Source Music**: Displays currently playing media from `rmpc` (MPD), `Spotify`, and `VLC`, with secondary player badges and playback controls.
- **System Monitor (`sysmon`)**: CPU/RAM live graphs and free disk space in a drawer popup, plus dynamic bar border alerts.
- **Interactive Bluetooth & Network**: Click-to-pin Bluetooth device list with battery levels (`blueutil`), Wi-Fi/IP/speed (`control_center` + `net_speed`), Cloudflare WARP toggle, and university portal login (`bwifi`).
- **Productivity & Utilities**: Weather (`Open-Meteo` + `wttr.in` fallback), Calendar Chronicles (`icalBuddy`), Pomodoro (`swiftDialog`), CPKB snippets, Tuxedo tasks, Mic activity (`check_mic_active`), Caffeine/Focus badges, Dev Ports watcher, `ntfy.sh` notifications, and Eco/Battery Saver mode.

## Requirements

- `sketchybar`, `aerospace`, `borders`
- **Fonts**: `Hack Nerd Font`, `JetBrainsMono Nerd Font`, `sketchybar-app-font`
- **CLI Tools**: `jq`, `blueutil`, `SwitchAudioSource`, `icalBuddy`, `rmpc`, `nowplaying-cli`, `cpkb`, `dialog` (swiftDialog), `warp-cli`

## Usage

Reload after edits:

```bash
sketchybar --reload
```

## Structure

- `sketchybarrc`: Main bar layout, global defaults, items, popups, and brackets.
- `colors.sh`: Shim sourcing `~/.local/bin/cosmere_colors.sh`.
- `hyper_hints.sh`: Auto-generated Karabiner hyper/sublayer hints.
- `plugins/`: Event-driven and polled scripts powering each bar item.
