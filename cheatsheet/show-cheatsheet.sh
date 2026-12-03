#!/bin/bash

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

export CHEATSHEET_FRONT_APP="$(
  /opt/homebrew/bin/aerospace list-windows --focused --format '%{app-name}' </dev/null 2>/dev/null
)"

# Find python binary with webview module available
if python3 -c "import webview" >/dev/null 2>&1; then
    PYTHON_BIN="python3"
elif /opt/homebrew/bin/python3.14 -c "import webview" >/dev/null 2>&1; then
    PYTHON_BIN="/opt/homebrew/bin/python3.14"
else
    PYTHON_BIN="python3"
fi

nohup "$PYTHON_BIN" /Users/aaravshah2975/.config/cheatsheet/show_window.py </dev/null >/tmp/cheatsheet.log 2>&1 &

# PyWebView may set the window title after creation; ensure Shortcut Hub floats
(
  for _ in 1 2 3 4 5; do
    sleep 0.2
    WID=$(/opt/homebrew/bin/aerospace list-windows --all --format '%{window-id}|%{window-title}' </dev/null 2>/dev/null | awk -F'|' '/Shortcut Hub/ {print $1; exit}')
    if [ -n "$WID" ]; then
      /opt/homebrew/bin/aerospace layout --window-id "$WID" floating </dev/null >/dev/null 2>&1
      break
    fi
  done
) </dev/null >/dev/null 2>&1 &
