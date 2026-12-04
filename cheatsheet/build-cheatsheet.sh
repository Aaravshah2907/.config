#!/usr/bin/env bash
set -euo pipefail

CHEATSHEET_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$(cd -- "$CHEATSHEET_DIR/.." && pwd)"

# Order matters: generate Karabiner first if its JSON is generated from JS,
# then parse all current configs into the shortcut cache, then render the UI.
if [[ "${1:-}" == "--generate-karabiner" ]]; then
  node "$CONFIG_DIR/karabiner/generate_config.js"
fi

python3 "$CHEATSHEET_DIR/parse_configs.py"
python3 "$CHEATSHEET_DIR/generate_cheatsheet.py"

echo "Cheatsheet cache and HTML build complete."
