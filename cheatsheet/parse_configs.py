import json
import re
import tomllib
from pathlib import Path

AEROSPACE_PATH = Path("/Users/aaravshah2975/.config/aerospace/aerospace.toml")
KARABINER_PATH = Path("/Users/aaravshah2975/.config/karabiner/karabiner.json")

def format_aero_key(k):
    # Convert 'alt-enter' -> '⌥ ↵', 'ctrl-alt-b' -> '⌃ ⌥ B'
    parts = k.split("-")
    out = []
    for p in parts:
        p_lower = p.lower()
        if p_lower == "alt": out.append("⌥")
        elif p_lower == "ctrl": out.append("⌃")
        elif p_lower == "shift": out.append("⇧")
        elif p_lower == "cmd": out.append("⌘")
        elif p_lower == "enter": out.append("↵")
        elif p_lower == "tab": out.append("⇥")
        elif p_lower == "backtick": out.append("`")
        elif p_lower == "slash": out.append("/")
        elif p_lower == "comma": out.append(",")
        elif p_lower == "period": out.append(".")
        elif p_lower == "minus": out.append("-")
        elif p_lower == "equal": out.append("=")
        elif p_lower == "semicolon": out.append(";")
        elif p_lower == "esc": out.append("⎋")
        elif p_lower == "backspace": out.append("⌫")
        elif p_lower == "space": out.append("Space")
        else: out.append(p.upper() if len(p) == 1 else p.capitalize())
    return " ".join(out)

def get_aero_shortcuts():
    items = []
    if not AEROSPACE_PATH.exists():
        return items

    try:
        data = tomllib.loads(AEROSPACE_PATH.read_text())
    except Exception as e:
        print(f"Error parsing AeroSpace config: {e}")
        return items

    modes = data.get("mode", {})
    for mode_name in ("main", "resize", "service"):
        mode_data = modes.get(mode_name, {})
        bindings = mode_data.get("binding", {})
        for raw_key, raw_action in bindings.items():
            if isinstance(raw_action, list):
                actions = raw_action
            else:
                actions = [raw_action]

            first_act = actions[0] if actions else ""
            if not first_act:
                continue

            # Categorize and humanize
            desc = first_act
            cat = "AeroSpace: Windows"
            cmd = ""

            # Check for shell exec
            if "open -na Ghostty" in first_act and "title" not in first_act:
                desc = "Launch Ghostty (New Window)"
                cat = "Apps & Launchers"
                cmd = "open -na Ghostty"
            elif "Quick Terminal" in first_act:
                desc = "Floating Scratchpad Terminal"
                cat = "Apps & Launchers"
                cmd = "open -na Ghostty --args --title='Quick Terminal'"
            elif first_act.startswith("workspace "):
                ws = first_act.split()[1]
                desc = f"Switch to Workspace {ws}"
                cat = "AeroSpace: Workspaces"
                cmd = f"/opt/homebrew/bin/aerospace workspace {ws}"
            elif first_act.startswith("move-node-to-workspace"):
                ws = first_act.split()[1]
                desc = f"Move Window to Workspace {ws}"
                cat = "AeroSpace: Workspaces"
                cmd = f"/opt/homebrew/bin/aerospace move-node-to-workspace {ws}"
            elif "focus left" in first_act: desc, cmd = "Focus Window Left", "/opt/homebrew/bin/aerospace focus left"
            elif "focus down" in first_act: desc, cmd = "Focus Window Down", "/opt/homebrew/bin/aerospace focus down"
            elif "focus up" in first_act: desc, cmd = "Focus Window Up", "/opt/homebrew/bin/aerospace focus up"
            elif "focus right" in first_act: desc, cmd = "Focus Window Right", "/opt/homebrew/bin/aerospace focus right"
            elif "move left" in first_act: desc, cmd = "Move Window Left", "/opt/homebrew/bin/aerospace move left"
            elif "move down" in first_act: desc, cmd = "Move Window Down", "/opt/homebrew/bin/aerospace move down"
            elif "move up" in first_act: desc, cmd = "Move Window Up", "/opt/homebrew/bin/aerospace move up"
            elif "move right" in first_act: desc, cmd = "Move Window Right", "/opt/homebrew/bin/aerospace move right"
            elif "join-with left" in first_act: desc, cmd = "Join Window Left (Warp)", "/opt/homebrew/bin/aerospace join-with left"
            elif "join-with down" in first_act: desc, cmd = "Join Window Down (Warp)", "/opt/homebrew/bin/aerospace join-with down"
            elif "join-with up" in first_act: desc, cmd = "Join Window Up (Warp)", "/opt/homebrew/bin/aerospace join-with up"
            elif "join-with right" in first_act: desc, cmd = "Join Window Right (Warp)", "/opt/homebrew/bin/aerospace join-with right"
            elif "layout tiles horizontal vertical" in first_act: desc, cmd = "Toggle Split (Horizontal / Vertical)", "/opt/homebrew/bin/aerospace layout tiles horizontal vertical"
            elif "layout accordion" in first_act: desc, cmd = "Toggle Accordion Layout", "/opt/homebrew/bin/aerospace layout accordion horizontal vertical"
            elif "layout tiles accordion" in first_act: desc, cmd = "Toggle Tiles / Accordion", "/opt/homebrew/bin/aerospace layout tiles accordion"
            elif "layout horizontal" in first_act: desc, cmd = "Explicit Horizontal Split", "/opt/homebrew/bin/aerospace layout horizontal"
            elif "layout vertical" in first_act: desc, cmd = "Explicit Vertical Split", "/opt/homebrew/bin/aerospace layout vertical"
            elif "fullscreen" in first_act: desc, cmd = "Toggle Fullscreen", "/opt/homebrew/bin/aerospace fullscreen"
            elif "layout floating tiling" in first_act: desc, cmd = "Toggle Floating / Tiling", "/opt/homebrew/bin/aerospace layout floating tiling"
            elif "balance-sizes" in first_act: desc, cmd = "Balance Window Sizes", "/opt/homebrew/bin/aerospace balance-sizes"
            elif "workspace-back-and-forth" in first_act: desc, cmd = "Workspace Back and Forth", "/opt/homebrew/bin/aerospace workspace-back-and-forth"
            elif "move-workspace-to-monitor" in first_act: desc, cmd = "Move Workspace to Next Monitor", "/opt/homebrew/bin/aerospace move-workspace-to-monitor --wrap-around next"
            elif "mode resize" in first_act: desc, cat, cmd = "Enter Resize Mode", "AeroSpace: Modes", "/opt/homebrew/bin/aerospace mode resize"
            elif "mode service" in first_act: desc, cat, cmd = "Enter Service Mode", "AeroSpace: Modes", "/opt/homebrew/bin/aerospace mode service"
            elif "mode main" in first_act: desc, cat, cmd = "Exit to Main Mode", "AeroSpace: Modes", "/opt/homebrew/bin/aerospace mode main"
            elif "reload-config" in first_act: desc, cat, cmd = "Reload AeroSpace Config", "AeroSpace: Modes", "/opt/homebrew/bin/aerospace reload-config"
            elif "flatten-workspace-tree" in first_act: desc, cat, cmd = "Flatten Workspace Tree", "AeroSpace: Modes", "/opt/homebrew/bin/aerospace flatten-workspace-tree"
            elif "close-all-windows-but-current" in first_act: desc, cat, cmd = "Close All Other Windows", "AeroSpace: Modes", "/opt/homebrew/bin/aerospace close-all-windows-but-current"
            elif first_act.startswith("close"): desc, cmd = "Close Window", "/opt/homebrew/bin/aerospace " + first_act

            prefix = ""
            if mode_name == "resize":
                prefix = "[Resize] "
                cat = "AeroSpace: Modes"
            elif mode_name == "service":
                prefix = "[Service] "
                cat = "AeroSpace: Modes"

            items.append({
                "keys": format_aero_key(raw_key),
                "action": prefix + desc,
                "category": cat,
                "app": "AeroSpace",
                "command": cmd or f"/opt/homebrew/bin/aerospace {first_act}",
                "source": "shell"
            })
    return items

def get_karabiner_shortcuts():
    items = []
    if not KARABINER_PATH.exists():
        return items

    with open(KARABINER_PATH) as f:
        data = json.load(f)

    rules = data.get("profiles", [{}])[0].get("complex_modifications", {}).get("rules", [])
    
    # 1. Dual Role Keys
    items.append({
        "keys": "Caps Lock (All Keyboards)",
        "action": "Tap (<150ms): Caps Lock | Hold (≥150ms) or Chord: Latched Hyper Mode | Exit: Esc or Caps Lock",
        "category": "Hyper: Dual-Role",
        "app": "Karabiner",
        "command": "",
        "source": "shell"
    })

    # Sublayer descriptions are still curated, but the trigger keys and outputs
    # are read from Karabiner itself. Capture has been intentionally left out of
    # the static table because its mappings change more often.
    def describe_output(manip):
        mods = []
        mod_labels = {
            "control": "⌃", "left_control": "⌃", "right_control": "⌃",
            "option": "⌥", "left_option": "⌥", "right_option": "⌥",
            "shift": "⇧", "left_shift": "⇧", "right_shift": "⇧",
            "command": "⌘", "left_command": "⌘", "right_command": "⌘",
        }
        for item in manip.get("to", []):
            if "key_code" in item:
                mods = [mod_labels[x] for x in item.get("modifiers", []) if x in mod_labels]
                key = item["key_code"]
                key = {"spacebar": "Space", "period": ".", "comma": ","}.get(key, key.upper() if len(key) == 1 else key.upper())
                return "".join(mods) + key
            if "shell_command" in item:
                return "Runs a shell command"
        return "No key output"

    # Sublayers definitions with descriptions
    sublayer_defs = {
        "Hyper Sublayer V (Sticky Vim Motions)": {
            "h": ("Move Left (Shift+H: Select Left)", ""),
            "j": ("Move Down (Shift+J: Select Down)", ""),
            "k": ("Move Up (Shift+K: Select Up)", ""),
            "l": ("Move Right (Shift+L: Select Right)", ""),
            "w": ("Word Forward (Shift+W: Select Word)", ""),
            "b": ("Word Backward (Shift+B: Select Word)", ""),
            "e": ("End of Word", ""),
            "0": ("Line Start", ""),
            "4": ("Line End ($)", ""),
            "g": ("Top of Document (Shift+G: Bottom)", ""),
            "x": ("Delete Forward", ""),
            "d": ("Delete Word (Shift+D: Kill to EOL)", ""),
            "y": ("Copy (Cmd+C)", ""),
            "p": ("Paste (Cmd+V)", ""),
            "u": ("Undo (Cmd+Z)", ""),
            "r": ("Redo (Ctrl+R -> Cmd+Shift+Z)", ""),
            "i": ("Exit Vim Sublayer", ""),
        },
        "Hyper Sublayer T (Tabs Navigation)": {
            "h": ("Previous Tab", ""),
            "l": ("Next Tab", ""),
            "w": ("Close Tab", ""),
            "t": ("New Tab", ""),
            "r": ("Hard Reload Tab", ""),
            "u": ("Reopen Closed Tab", ""),
            "d": ("Toggle Developer Tools", ""),
        },
        "Hyper Sublayer W (Window & Layout)": {
            "h": ("Join Window Left", "/opt/homebrew/bin/aerospace join-with left"),
            "j": ("Join Window Down", "/opt/homebrew/bin/aerospace join-with down"),
            "k": ("Join Window Up", "/opt/homebrew/bin/aerospace join-with up"),
            "l": ("Join Window Right", "/opt/homebrew/bin/aerospace join-with right"),
            "f": ("Toggle Fullscreen", "/opt/homebrew/bin/aerospace fullscreen"),
            "t": ("Toggle Float / Tile", "/opt/homebrew/bin/aerospace layout floating tiling"),
            "b": ("Balance Sizes", "/opt/homebrew/bin/aerospace balance-sizes"),
            "s": ("Horizontal Split", "/opt/homebrew/bin/aerospace layout horizontal"),
            "v": ("Vertical Split", "/opt/homebrew/bin/aerospace layout vertical"),
            "q": ("Close Window", "/opt/homebrew/bin/aerospace close"),
            "hyphen": ("Resize Smart -50", "/opt/homebrew/bin/aerospace resize smart -50"),
            "equal_sign": ("Resize Smart +50", "/opt/homebrew/bin/aerospace resize smart +50"),
        },
        "Hyper Sublayer M (Media & Audio)": {
            "spacebar": ("Play / Pause (mpd/Spotify/VLC)", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh toggle"),
            "p": ("Play / Pause (mpd/Spotify/VLC)", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh toggle"),
            "n": ("Next Track", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh next"),
            "l": ("Next Track", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh next"),
            "b": ("Previous Track", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh prev"),
            "h": ("Previous Track", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh prev"),
            "k": ("Volume Up", ""),
            "j": ("Volume Down", ""),
            "m": ("Mute Toggle", ""),
            "r": ("MPD Random Toggle", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh random"),
            "1": ("Switch Active Player: MPD", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh switch mpd"),
            "2": ("Switch Active Player: Spotify", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh switch spotify"),
            "3": ("Switch Active Player: VLC", "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh switch vlc"),
        },
    }

    for rule in rules:
        desc = rule.get("description", "")
        for sname, mappings in sublayer_defs.items():
            if sname in desc:
                letter = desc.split()[2]
                cat = f"Hyper Sublayer {letter}"
                seen_keys = set()
                for manip in rule.get("manipulators", []):
                    k = manip.get("from", {}).get("key_code", "")
                    if k in mappings and k not in seen_keys:
                        seen_keys.add(k)
                        action_name, cmd = mappings[k]
                        disp_k = {"spacebar": "Space", "hyphen": "-", "equal_sign": "="}.get(k, k.upper())
                        items.append({
                            "keys": f"Hyper + {letter} > {disp_k}",
                            "action": action_name,
                            "category": cat,
                            "app": "Karabiner",
                            "command": cmd,
                            "source": "shell"
                        })

        # Capture mappings are dynamic: show the actual output configured in
        # karabiner.json, rather than stale F-key labels copied into Python.
        if "Hyper Sublayer C (Capture)" in desc:
            for manip in rule.get("manipulators", []):
                conditions = manip.get("conditions", [])
                if not any(c.get("type") == "variable_if" and c.get("name") == "hyper_sublayer_c" and c.get("value") == 1 for c in conditions):
                    continue  # excludes the C leader, which enters this sublayer
                key = manip.get("from", {}).get("key_code")
                if not key:
                    continue
                display_key = {"spacebar": "Space", "hyphen": "-", "equal_sign": "="}.get(key, key.upper())
                items.append({
                    "keys": f"Hyper + C > {display_key}",
                    "action": f"Send {describe_output(manip)}",
                    "category": "Hyper Sublayer C",
                    "app": "Karabiner",
                    "command": "",
                    "source": "shell",
                })

    # App-Aware Sublayer (Hyper + Space)
    items.extend([
        {"keys": "Hyper + Space > S / V / N / K", "action": "Terminal: Split Right / Down / New Tab / Clear", "category": "Hyper Sublayer Space (App)", "app": "Ghostty", "command": "", "source": "shell"},
        {"keys": "Hyper + Space > U / R / P / D / 0", "action": "Browser: Reopen / Hard Reload / Private / DevTools / Reset Zoom", "category": "Hyper Sublayer Space (App)", "app": "Helium", "command": "", "source": "shell"},
        {"keys": "Hyper + Space > F / P / O / G / T / B", "action": "Code: Format / Palette / Quick Open / Find / Terminal / Sidebar", "category": "Hyper Sublayer Space (App)", "app": "VS Code", "command": "", "source": "shell"},
        {"keys": "Hyper + Space > F / H / L / [ / ] / S", "action": "VLC: Fullscreen / Jump ±10s / Speed ± / Subtitles", "category": "Hyper Sublayer Space (App)", "app": "VLC", "command": "", "source": "shell"},
        {"keys": "Hyper + Space > B / H / F / T", "action": "Reader: Bookmark / Highlight / Fit / TOC", "category": "Hyper Sublayer Space (App)", "app": "Books", "command": "", "source": "shell"},
        {"keys": "Hyper + Space > Space", "action": "Open Vorssaint Cockpit (F16)", "category": "Hyper Sublayer Space (App)", "app": "Karabiner", "command": "", "source": "shell"},
    ])

    # Direct Hyper Nav
    items.extend([
        {"keys": "Hyper + H / J / K / L", "action": "Cursor Navigation (← ↓ ↑ →, keeps Hyper latched)", "category": "Hyper: Direct", "app": "Karabiner", "command": "", "source": "shell"},
        {"keys": "Hyper + Y / P", "action": "Word Jump Left / Right", "category": "Hyper: Direct", "app": "Karabiner", "command": "", "source": "shell"},
        {"keys": "Hyper + 0 / $", "action": "Line Start / End", "category": "Hyper: Direct", "app": "Karabiner", "command": "", "source": "shell"},
        {"keys": "Hyper + I / .", "action": "Delete Word Backward / Forward", "category": "Hyper: Direct", "app": "Karabiner", "command": "", "source": "shell"},
        {"keys": "Hyper + ← / →", "action": "AeroSpace Workspace Prev / Next", "category": "Hyper: Direct", "app": "Karabiner", "command": "/opt/homebrew/bin/aerospace workspace prev", "source": "shell"},
        {"keys": "Hyper + Q", "action": "AeroSpace Close Window", "category": "Hyper: Direct", "app": "Karabiner", "command": "/opt/homebrew/bin/aerospace close", "source": "shell"},
        {"keys": "Hyper + R", "action": "Open Vorssaint System & Media Wheel (F17)", "category": "Hyper: Direct", "app": "Karabiner", "command": "", "source": "shell"},
        {"keys": "Hyper + ? (or /)", "action": "Open Shortcut Hub (This Dashboard)", "category": "Hyper: Direct", "app": "Karabiner", "command": "/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh", "source": "shell"},
        {"keys": "Hyper + NumLock", "action": "Keybee Cockpit", "category": "Hyper: Direct", "app": "Karabiner", "command": "~/.local/bin/keybee-status", "source": "shell"},
        {"keys": "Hyper + Insert", "action": "Open Shortcut Hub", "category": "Hyper: Direct", "app": "Karabiner", "command": "/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh", "source": "shell"},
    ])

    # Keybee Hardware Keys & Mouse Buttons
    items.extend([
        {"keys": "Keybee F11", "action": "Lock Screen (Ctrl+Cmd+Q)", "category": "Keybee Keys", "app": "Karabiner", "command": "~/.local/bin/lock-screen.sh", "source": "shell"},
        {"keys": "Keybee PrintScreen", "action": "Screenshot (Cmd+Shift+5)", "category": "Keybee Keys", "app": "Karabiner", "command": "screencapture -i", "source": "shell"},
        {"keys": "Keybee ScrollLock", "action": "Toggle Do Not Disturb", "category": "Keybee Keys", "app": "Karabiner", "command": "~/.local/bin/toggle_dnd.sh", "source": "shell"},
        {"keys": "Keybee Pause", "action": "Panic Mode", "category": "Keybee Keys", "app": "Karabiner", "command": "~/.local/bin/panic-mode", "source": "shell"},
        {"keys": "Keybee App + A", "action": "Toggle AirDrop", "category": "Keybee Keys", "app": "Karabiner", "command": "~/.local/bin/toggle-airdrop", "source": "shell"},
        {"keys": "Keybee App + L", "action": "Toggle LocalSend", "category": "Keybee Keys", "app": "Karabiner", "command": "~/.local/bin/toggle-localsend", "source": "shell"},
        {"keys": "Keybee App + N", "action": "Toggle NearDrop", "category": "Keybee Keys", "app": "Karabiner", "command": "~/.local/bin/toggle-neardrop", "source": "shell"},
        {"keys": "Mouse Middle Click", "action": "Tap: Escape (New Tab in Helium/Phi) | Hold: Vorssaint Cockpit (F16)", "category": "Mouse Buttons", "app": "Karabiner", "command": "", "source": "shell"},
        {"keys": "Mouse Button 4", "action": "Tap: Back (Ctrl+- in Code) | Hold: AeroSpace Prev Space", "category": "Mouse Buttons", "app": "Karabiner", "command": "/opt/homebrew/bin/aerospace workspace prev", "source": "shell"},
        {"keys": "Mouse Button 5", "action": "Tap: Forward (Ctrl+Shift+- in Code) | Hold: AeroSpace Next Space", "category": "Mouse Buttons", "app": "Karabiner", "command": "/opt/homebrew/bin/aerospace workspace next", "source": "shell"},
        {"keys": "Mouse Button 4 + 5", "action": "Media Play / Pause (mpd/Spotify/VLC)", "category": "Mouse Buttons", "app": "Karabiner", "command": "/Users/aaravshah2975/.config/sketchybar/plugins/media_control.sh toggle", "source": "shell"},
        {"keys": "Hyper + Mouse Middle", "action": "AeroSpace Toggle Fullscreen", "category": "Mouse Buttons", "app": "Karabiner", "command": "/opt/homebrew/bin/aerospace fullscreen", "source": "shell"},
        {"keys": "Hyper + Mouse Button 4 / 5", "action": "Move Window to Prev / Next Space", "category": "Mouse Buttons", "app": "Karabiner", "command": "", "source": "shell"},
    ])

    return items

KANDO_PATH = Path("/Users/aaravshah2975/.config/kando/menus.json")

def get_kando_shortcuts():
    items = []
    if not KANDO_PATH.exists():
        return items

    with open(KANDO_PATH) as f:
        data = json.load(f)

    def walk(node, prefix, menu_name):
        for child in node.get("children", []):
            name = child.get("name", "")
            ctype = child.get("type", "")
            if ctype == "submenu":
                qk = child.get("openWorkflow", {}).get("quickSelectKey", "")
                next_prefix = f"{prefix} > {qk}" if qk else prefix
                walk(child, next_prefix, menu_name)
            elif ctype == "button":
                wf = child.get("selectWorkflow", {})
                qk = wf.get("quickSelectKey", "")
                keys = f"{prefix} > {qk}" if qk else prefix
                cmd = ""
                for act in wf.get("actions", []):
                    if act.get("type") == "execute-command":
                        cmd = act.get("command", "")
                        break
                items.append({
                    "keys": keys,
                    "action": name,
                    "category": f"Kando: {menu_name}",
                    "app": "Kando",
                    "command": cmd,
                    "source": "shell"
                })

    for menu in data.get("menus", []):
        shortcut = menu.get("shortcut", "")
        if not shortcut:
            continue
        root = menu.get("root", {})
        menu_name = root.get("name", menu.get("shortcutID", "Menu"))
        shortcut = shortcut.replace("Control+", "Ctrl+")
        walk(root, shortcut, menu_name)

    return items

VORSSAINT_PLIST = Path("/Users/aaravshah2975/Library/Preferences/com.vorssaint.utils.plist")

def get_vorssaint_shortcuts():
    items = []
    if not VORSSAINT_PLIST.exists():
        return items

    import plistlib
    with open(VORSSAINT_PLIST, "rb") as f:
        data = plistlib.load(f)
    raw = data.get("radialMenuProfiles")
    if not raw:
        return items
    profiles = json.loads(raw.decode("utf-8")) if isinstance(raw, bytes) else json.loads(raw)

    shortcut_labels = {
        "control+option+shift+command:106": "Mouse3 Hold / Hyper+Space > Space (Cockpit)",
        "control+option+shift+command:64": "Hyper+R (System & Media)",
    }

    items.extend([
        {"keys": "Opt + Space", "action": "Vorssaint Command Bar", "category": "Vorssaint: Global", "app": "Vorssaint", "command": "", "source": "shell"},
        {"keys": "Cmd + Tab", "action": "Vorssaint App Switcher", "category": "Vorssaint: Global", "app": "Vorssaint", "command": "", "source": "shell"},
    ])

    def walk(children, prefix, profile_name):
        for child in children:
            name = child.get("name") or child.get("payload") or ""
            kind = child.get("kind", "")
            if kind == "submenu":
                walk(child.get("children", []), f"{prefix} > {name}", profile_name)
            else:
                cmd = f'open "{child.get("payload", "")}"' if kind == "file" and child.get("payload") else ""
                items.append({
                    "keys": prefix,
                    "action": name,
                    "category": f"Vorssaint: {profile_name}",
                    "app": "Vorssaint",
                    "command": cmd,
                    "source": "shell"
                })

    for prof in profiles:
        pname = prof.get("name") or "Radial"
        sc = shortcut_labels.get(prof.get("shortcut", ""), prof.get("shortcut", ""))
        walk(prof.get("items", []), sc, pname)

    return items

TMUX_MD_PATH = Path("/Users/aaravshah2975/.config/tmux/cheatsheet.md")
YAZI_PATH = Path("/Users/aaravshah2975/.config/yazi/keymap.toml")

def get_tmux_shortcuts():
    items = []
    if not TMUX_MD_PATH.exists():
        return items
    try:
        text = TMUX_MD_PATH.read_text(encoding="utf-8")
        current_cat = "Tmux"
        for line in text.splitlines():
            line = line.strip()
            if line.startswith("## "):
                header = line[3:].strip()
                clean_name = re.sub(r"^[^\w]+", "", header).strip()
                current_cat = f"Tmux: {clean_name}" if clean_name else "Tmux"
            elif line.startswith("|") and not line.startswith("| ---"):
                parts = [p.strip() for p in line.split("|")[1:-1]]
                if len(parts) >= 2:
                    key_raw, act_raw = parts[0], parts[1]
                    if key_raw.lower() in ("command", "keybinding", "key", "command / key") or not key_raw:
                        continue
                    clean_keys = key_raw.replace("`", "")
                    clean_act = re.sub(r"\*\*(.*?)\*\*", r"\1", act_raw)
                    items.append({
                        "keys": clean_keys,
                        "action": clean_act,
                        "category": current_cat,
                        "app": "tmux",
                        "command": clean_keys if clean_keys.startswith("t ") or clean_keys in ("todo", "tux") else "",
                        "source": "shell" if clean_keys.startswith("t ") or clean_keys.startswith("tmux ") else "tmux"
                    })
    except Exception as e:
        print(f"Error parsing tmux cheatsheet.md: {e}")
    return items

def get_yazi_shortcuts():
    items = []
    if not YAZI_PATH.exists():
        return items
    try:
        import tomllib
        with open(YAZI_PATH, "rb") as f:
            data = tomllib.load(f)
        for m in data.get("mgr", {}).get("keymap", []):
            on = m.get("on", "")
            if isinstance(on, list):
                keys = " ".join(on)
            else:
                keys = str(on)
            keys = keys.replace("<Space>", "Space").replace("<Esc>", "Esc").replace("<Enter>", "↵").replace("<C-", "⌃ ").replace("<S-", "⇧ ").replace("<A-", "⌥ ").replace(">", "")
            desc = m.get("desc", m.get("run", ""))
            run_cmd = m.get("run", "")
            if isinstance(run_cmd, list):
                run_cmd = "; ".join(run_cmd)
            items.append({
                "keys": keys,
                "action": desc,
                "category": "Yazi File Manager",
                "app": "yazi",
                "command": run_cmd,
                "source": "app"
            })
    except Exception as e:
        print(f"Error parsing yazi shortcuts: {e}")
    return items

def get_ghostty_shortcuts():
    return [
        {"keys": "⌘ T", "action": "New Tab", "category": "Ghostty: Tabs & Windows", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ W", "action": "Close Surface / Tab", "category": "Ghostty: Tabs & Windows", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ D", "action": "Split Right", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ D", "action": "Split Down", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ [ / ⌘ ]", "action": "Previous / Next Split", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ ↵", "action": "Toggle Split Zoom", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ + / ⌘ -", "action": "Increase / Decrease Font Size", "category": "Ghostty: View", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ 0", "action": "Reset Font Size", "category": "Ghostty: View", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ I", "action": "Toggle Terminal Inspector", "category": "Ghostty: Tools", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ ,", "action": "Reload Configuration", "category": "Ghostty: Tools", "app": "Ghostty", "command": "", "source": "app"},
    ]

def get_neovim_shortcuts():
    return [
        {"keys": "Space f f", "action": "Find Files (Telescope)", "category": "Neovim: Navigation", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space f g", "action": "Live Grep Workspace", "category": "Neovim: Navigation", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space e", "action": "Toggle File Tree (Neotree/NvimTree)", "category": "Neovim: Files", "app": "nvim", "command": "", "source": "app"},
        {"keys": "⌃ W h / j / k / l", "action": "Navigate Window Splits", "category": "Neovim: Windows", "app": "nvim", "command": "", "source": "app"},
        {"keys": "⌃ W s / v", "action": "Split Horizontal / Vertical", "category": "Neovim: Windows", "app": "nvim", "command": "", "source": "app"},
        {"keys": "[ b / ] b", "action": "Previous / Next Buffer", "category": "Neovim: Buffers", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space b d", "action": "Delete / Close Buffer", "category": "Neovim: Buffers", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space w", "action": "Save Current Buffer", "category": "Neovim: Operations", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space c t", "action": "Rust / Starter Template Picker", "category": "Neovim: Templates", "app": "nvim", "command": ":RustTemplate", "source": "app"},
        {"keys": "Space r c", "action": "Run Current File (C++, Rust, Python, etc.)", "category": "Neovim: Code Runner", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space r i", "action": "Run with input.txt (CP Mode)", "category": "Neovim: Code Runner", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space r j", "action": "Run CPOS Samples JSON Tests", "category": "Neovim: Code Runner", "app": "nvim", "command": "", "source": "app"},
        {"keys": "Space r t", "action": "Toggle Test Cases (cin >> T / let t = 1)", "category": "Neovim: Code Runner", "app": "nvim", "command": "", "source": "app"},
        {"keys": ":RustTemplate", "action": "Insert Rust Starter Template (cp/project/learning)", "category": "Neovim: Templates", "app": "nvim", "command": ":RustTemplate", "source": "app"},
    ]

def get_helium_shortcuts():
    return [
        {"keys": "⌘ T", "action": "New Tab", "category": "Helium: Tabs", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ W", "action": "Close Tab", "category": "Helium: Tabs", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ T", "action": "Reopen Last Closed Tab", "category": "Helium: Tabs", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ L", "action": "Focus Address Bar / URL Search", "category": "Helium: Navigation", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ R", "action": "Reload Current Page", "category": "Helium: Navigation", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ R", "action": "Hard Reload (Ignore Cache)", "category": "Helium: Navigation", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ [ / ⌘ ]", "action": "Navigate Back / Forward in History", "category": "Helium: Navigation", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ ← / →", "action": "Switch to Previous / Next Tab", "category": "Helium: Tabs", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ 1 .. 9", "action": "Jump Directly to Tab 1 through 9", "category": "Helium: Tabs", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ + / ⌘ -", "action": "Zoom In / Out", "category": "Helium: View", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ 0", "action": "Reset Zoom to 100%", "category": "Helium: View", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ F", "action": "Find in Page", "category": "Helium: Navigation", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ I", "action": "Toggle Web Developer Tools / Inspector", "category": "Helium: Tools", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ B", "action": "Toggle Bookmarks Bar", "category": "Helium: View", "app": "helium", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ N", "action": "New Private / Incognito Window", "category": "Helium: Tabs", "app": "helium", "command": "", "source": "app"},
    ]

def get_spotify_shortcuts():
    return [
        {"keys": "Space", "action": "Play / Pause Toggle", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ →", "action": "Next Track", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ←", "action": "Previous Track", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ↑ / ⌘ ↓", "action": "Volume Up / Volume Down", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ ↓", "action": "Mute Volume", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ ↑", "action": "Set Maximum Volume", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ L", "action": "Focus Search Field", "category": "Spotify: Navigation", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ S", "action": "Toggle Shuffle On / Off", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ R", "action": "Toggle Repeat Mode", "category": "Spotify: Playback", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ N", "action": "Create New Playlist", "category": "Spotify: Library", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ 1", "action": "Go to Your Library", "category": "Spotify: Navigation", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ 2", "action": "Go to Home View", "category": "Spotify: Navigation", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ 3", "action": "Go to Search View", "category": "Spotify: Navigation", "app": "spotify", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ F", "action": "Toggle Full Screen Now Playing", "category": "Spotify: View", "app": "spotify", "command": "", "source": "app"},
    ]

def get_vlc_shortcuts():
    return [
        {"keys": "Space", "action": "Play / Pause Toggle", "category": "VLC: Playback", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ → / ⌘ ←", "action": "Short Jump Forward / Backward (10s)", "category": "VLC: Navigation", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ → / ⌘ ⌥ ←", "action": "Medium Jump Forward / Backward (1m)", "category": "VLC: Navigation", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ⌃ → / ⌘ ⌃ ←", "action": "Long Jump Forward / Backward (5m)", "category": "VLC: Navigation", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ↑ / ⌘ ↓", "action": "Volume Up / Volume Down", "category": "VLC: Audio", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ M", "action": "Mute Audio", "category": "VLC: Audio", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ F", "action": "Toggle Fullscreen", "category": "VLC: View", "app": "vlc", "command": "", "source": "app"},
        {"keys": "E", "action": "Step Frame by Frame (Next Frame)", "category": "VLC: Playback", "app": "vlc", "command": "", "source": "app"},
        {"keys": "[ / ]", "action": "Decrease / Increase Playback Speed", "category": "VLC: Playback", "app": "vlc", "command": "", "source": "app"},
        {"keys": "=", "action": "Reset Playback Speed to Normal (1.0x)", "category": "VLC: Playback", "app": "vlc", "command": "", "source": "app"},
        {"keys": "S", "action": "Stop Playback", "category": "VLC: Playback", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ O", "action": "Open Media File Dialog", "category": "VLC: Media", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ D", "action": "Open Disc Source", "category": "VLC: Media", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ N", "action": "Open Network Stream", "category": "VLC: Media", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ V", "action": "Cycle Subtitle Tracks", "category": "VLC: Subtitles", "app": "vlc", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ A", "action": "Cycle Audio Tracks", "category": "VLC: Audio", "app": "vlc", "command": "", "source": "app"},
        {"keys": "J / K", "action": "Adjust Audio Delay (Sync Offset)", "category": "VLC: Audio", "app": "vlc", "command": "", "source": "app"},
    ]

def get_mpv_shortcuts():
    return [
        {"keys": "Space", "action": "Play / Pause Toggle", "category": "MPV: Playback", "app": "mpv", "command": "", "source": "app"},
        {"keys": "→ / ←", "action": "Seek 5 Seconds Forward / Backward", "category": "MPV: Navigation", "app": "mpv", "command": "", "source": "app"},
        {"keys": "↑ / ↓", "action": "Seek 60 Seconds Forward / Backward", "category": "MPV: Navigation", "app": "mpv", "command": "", "source": "app"},
        {"keys": "⌃ → / ⌃ ←", "action": "Seek Exact 1 Second Forward / Backward", "category": "MPV: Navigation", "app": "mpv", "command": "", "source": "app"},
        {"keys": "[ / ]", "action": "Decrease / Increase Playback Speed by 10%", "category": "MPV: Playback", "app": "mpv", "command": "", "source": "app"},
        {"keys": "{ / }", "action": "Halve / Double Playback Speed", "category": "MPV: Playback", "app": "mpv", "command": "", "source": "app"},
        {"keys": "Backspace", "action": "Reset Playback Speed to 1.0x", "category": "MPV: Playback", "app": "mpv", "command": "", "source": "app"},
        {"keys": "9 / 0", "action": "Volume Down / Up", "category": "MPV: Audio", "app": "mpv", "command": "", "source": "app"},
        {"keys": "m", "action": "Mute / Unmute Audio", "category": "MPV: Audio", "app": "mpv", "command": "", "source": "app"},
        {"keys": "f", "action": "Toggle Fullscreen Mode", "category": "MPV: View", "app": "mpv", "command": "", "source": "app"},
        {"keys": "s", "action": "Take Video Screenshot", "category": "MPV: Media", "app": "mpv", "command": "", "source": "app"},
        {"keys": "⇧ S", "action": "Take Screenshot Without Subtitles", "category": "MPV: Media", "app": "mpv", "command": "", "source": "app"},
        {"keys": "v", "action": "Toggle Subtitle Visibility", "category": "MPV: Subtitles", "app": "mpv", "command": "", "source": "app"},
        {"keys": "j / ⇧ J", "action": "Cycle Subtitle Tracks Forward / Backward", "category": "MPV: Subtitles", "app": "mpv", "command": "", "source": "app"},
        {"keys": "#", "action": "Cycle Audio Tracks", "category": "MPV: Audio", "app": "mpv", "command": "", "source": "app"},
        {"keys": ". / ,", "action": "Step Frame Forward / Backward", "category": "MPV: Playback", "app": "mpv", "command": "", "source": "app"},
        {"keys": "q", "action": "Quit and Save Resume Position", "category": "MPV: General", "app": "mpv", "command": "", "source": "app"},
        {"keys": "⇧ Q", "action": "Quit Immediately Without Saving Position", "category": "MPV: General", "app": "mpv", "command": "", "source": "app"},
    ]

def get_books_shortcuts():
    return [
        {"keys": "→ / ←", "action": "Next / Previous Page", "category": "Books: Reading", "app": "books", "command": "", "source": "app"},
        {"keys": "Space / ⇧ Space", "action": "Scroll Down / Scroll Up", "category": "Books: Reading", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ + / ⌘ -", "action": "Increase / Decrease Text Size", "category": "Books: Appearance", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ 0", "action": "Reset to Default Font Size", "category": "Books: Appearance", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ F", "action": "Search within Book", "category": "Books: Navigation", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ D", "action": "Add / Remove Bookmark on Page", "category": "Books: Navigation", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ B", "action": "Show / Hide Bookmarks Panel", "category": "Books: Navigation", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ T", "action": "Show Table of Contents", "category": "Books: Navigation", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ N", "action": "Show Notes & Highlights Panel", "category": "Books: Navigation", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ T", "action": "Change Theme (Light, Sepia, Gray, Night)", "category": "Books: Appearance", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ 1", "action": "Switch to Single Page View", "category": "Books: Layout", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ 2", "action": "Switch to Two-Page Spread View", "category": "Books: Layout", "app": "books", "command": "", "source": "app"},
        {"keys": "⌃ ⌘ F", "action": "Enter / Exit Full Screen Mode", "category": "Books: Layout", "app": "books", "command": "", "source": "app"},
        {"keys": "⌘ W", "action": "Close Current Book", "category": "Books: General", "app": "books", "command": "", "source": "app"},
    ]

def get_yazi_shortcuts():
    items = []
    if not YAZI_PATH.exists():
        return items
    try:
        import tomllib
        with open(YAZI_PATH, "rb") as f:
            data = tomllib.load(f)
        for m in data.get("mgr", {}).get("keymap", []):
            on = m.get("on", "")
            if isinstance(on, list):
                keys = " ".join(on)
            else:
                keys = str(on)
            keys = keys.replace("<Space>", "Space").replace("<Esc>", "Esc").replace("<Enter>", "↵").replace("<C-", "⌃ ").replace("<S-", "⇧ ").replace("<A-", "⌥ ").replace(">", "")
            desc = m.get("desc", m.get("run", ""))
            run_cmd = m.get("run", "")
            if isinstance(run_cmd, list):
                run_cmd = "; ".join(run_cmd)
            items.append({
                "keys": keys,
                "action": desc,
                "category": "Yazi File Manager",
                "app": "yazi",
                "command": run_cmd,
                "source": "app"
            })
    except Exception as e:
        print(f"Error parsing yazi shortcuts: {e}")
    return items

def get_ghostty_shortcuts():
    return [
        {"keys": "⌘ T", "action": "New Tab", "category": "Ghostty: Tabs & Windows", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ W", "action": "Close Surface / Tab", "category": "Ghostty: Tabs & Windows", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ D", "action": "Split Right", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ D", "action": "Split Down", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ [ / ⌘ ]", "action": "Previous / Next Split", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ ↵", "action": "Toggle Split Zoom", "category": "Ghostty: Splits", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ + / ⌘ -", "action": "Increase / Decrease Font Size", "category": "Ghostty: View", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ 0", "action": "Reset Font Size", "category": "Ghostty: View", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⌥ I", "action": "Toggle Terminal Inspector", "category": "Ghostty: Tools", "app": "Ghostty", "command": "", "source": "app"},
        {"keys": "⌘ ⇧ ,", "action": "Reload Configuration", "category": "Ghostty: Tools", "app": "Ghostty", "command": "", "source": "app"},
    ]

CACHE_PATH = Path("/Users/aaravshah2975/.config/cheatsheet/shortcuts_cache.json")

def get_cached_shortcuts(force=False):
    # Fast path: load pre-parsed JSON instantly without filesystem checks
    if not force and CACHE_PATH.exists():
        try:
            with open(CACHE_PATH, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception:
            pass

    # Rebuild only when requested or missing
    return build_all()

def build_all(force=True):
    aero = get_aero_shortcuts()
    karabiner = get_karabiner_shortcuts()
    vorssaint = get_vorssaint_shortcuts()
    kando = get_kando_shortcuts()
    tmux = get_tmux_shortcuts()
    yazi = get_yazi_shortcuts()
    ghostty = get_ghostty_shortcuts()
    nvim = get_neovim_shortcuts()
    helium = get_helium_shortcuts()
    spotify = get_spotify_shortcuts()
    vlc = get_vlc_shortcuts()
    mpv = get_mpv_shortcuts()
    books = get_books_shortcuts()

    all_shortcuts = aero + karabiner + vorssaint + tmux + yazi + ghostty + nvim + helium + spotify + vlc + mpv + books
    print(f"Loaded {len(aero)} AeroSpace, {len(karabiner)} Karabiner, {len(vorssaint)} Vorssaint, {len(tmux)} Tmux, {len(yazi)} Yazi, {len(ghostty)} Ghostty, {len(nvim)} Neovim, {len(helium)} Helium, {len(spotify)} Spotify, {len(vlc)} VLC, {len(mpv)} MPV, {len(books)} Books ({len(all_shortcuts)} total).")
    try:
        with open(CACHE_PATH, "w", encoding="utf-8") as f:
            json.dump(all_shortcuts, f, indent=2)
    except Exception as e:
        print(f"Error writing cache: {e}")
    return all_shortcuts

if __name__ == "__main__":
    shortcuts = build_all()
    with open("/tmp/shortcut_db.json", "w") as f:
        json.dump({"global": shortcuts, "apps": {}}, f, indent=2)
    print("Saved to /tmp/shortcut_db.json successfully!")
