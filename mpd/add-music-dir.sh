#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || "$1" == "-h" || "$1" == "--help" ]]; then
    echo "Usage: $(basename "$0") <directory-path>" >&2
    exit 1
fi

if [[ ! -d "$1" ]]; then
    echo "Error: '$1' is not an existing directory." >&2
    exit 1
fi

SOURCE_DIR="$(cd "$1" && pwd -P)"
MUSIC_DIR="${MPD_MUSIC_DIR:-$HOME/Documents/Personal/mpd/music}"
LINK_PATH="$MUSIC_DIR/$(basename "$SOURCE_DIR")"

mkdir -p "$MUSIC_DIR"

if [[ -L "$LINK_PATH" && "$(readlink "$LINK_PATH")" == "$SOURCE_DIR" ]]; then
    echo "Already linked: $LINK_PATH -> $SOURCE_DIR"
elif [[ -e "$LINK_PATH" || -L "$LINK_PATH" ]]; then
    echo "Error: '$LINK_PATH' already exists." >&2
    exit 1
else
    ln -s "$SOURCE_DIR" "$LINK_PATH"
    echo "Linked: $LINK_PATH -> $SOURCE_DIR"
fi

if command -v rmpc >/dev/null 2>&1 && pgrep -x mpd >/dev/null 2>&1; then
    rmpc update
fi
