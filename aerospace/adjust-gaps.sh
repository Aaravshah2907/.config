#!/usr/bin/env bash
# Adjust AeroSpace tiling gaps based on main display logical resolution.

set -euo pipefail

CONFIG="$HOME/.config/aerospace/aerospace.toml"

read -r WIDTH HEIGHT < <(
    /usr/bin/python3 -c 'import ctypes; cg = ctypes.CDLL("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics"); d = cg.CGMainDisplayID(); print(cg.CGDisplayPixelsWide(d), cg.CGDisplayPixelsHigh(d))'
)

if (( WIDTH >= 1920 )); then
    # 1920x1200 (and larger): spacious gaps, 42px sketchybar + 14px breathing room
    INNER_H=10
    INNER_V=10
    OUTER_L=10
    OUTER_R=10
    OUTER_B=12
    OUTER_T=56
else
    # 1710x1112 (and smaller): tighter gaps, 42px sketchybar + 8px breathing room
    INNER_H=6
    INNER_V=6
    OUTER_L=6
    OUTER_R=6
    OUTER_B=8
    OUTER_T=50
fi

# Update gaps in aerospace.toml only if any value changed
CHANGED=$(/usr/bin/python3 - "$CONFIG" "$INNER_H" "$INNER_V" "$OUTER_L" "$OUTER_B" "$OUTER_T" "$OUTER_R" <<'PY'
import re, sys

path, ih, iv, ol, ob, ot, or_ = sys.argv[1:]
with open(path, "r") as f:
    src = f.read()

replacements = {
    "gaps.inner.horizontal": ih,
    "gaps.inner.vertical": iv,
    "gaps.outer.left": ol,
    "gaps.outer.bottom": ob,
    "gaps.outer.top": ot,
    "gaps.outer.right": or_,
}

out = src
for key, val in replacements.items():
    out = re.sub(rf"^({re.escape(key)}\s*=\s*)\d+", rf"\g<1>{val}", out, flags=re.M)

if out != src:
    with open(path, "w") as f:
        f.write(out)
    print("1")
else:
    print("0")
PY
)

if [[ "$CHANGED" == "1" ]]; then
    aerospace reload-config >/dev/null 2>&1 || true
fi
