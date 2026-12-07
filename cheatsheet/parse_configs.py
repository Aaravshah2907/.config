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

MAC_KEYCODES = {
    0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X", 8: "C", 9: "V",
    11: "B", 12: "Q", 13: "W", 14: "E", 15: "R", 16: "Y", 17: "T", 18: "1", 19: "2",
    20: "3", 21: "4", 22: "6", 23: "5", 24: "=", 25: "9", 26: "7", 27: "-", 28: "8",
    29: "0", 30: "]", 31: "O", 32: "U", 33: "[", 34: "I", 35: "P", 37: "L", 38: "J",
    39: "'", 40: "K", 41: ";", 42: "\\", 43: ",", 44: "/", 45: "N", 46: "M", 47: ".",
    49: "Space", 50: "`", 51: "⌫", 53: "Esc", 64: "F17", 105: "F13", 106: "F16",
    107: "F14", 113: "F15",
}

MOD_SYMBOLS = {
    "control": "⌃", "left_control": "⌃", "right_control": "⌃",
    "option": "⌥", "left_option": "⌥", "right_option": "⌥",
    "shift": "⇧", "left_shift": "⇧", "right_shift": "⇧",
    "command": "⌘", "left_command": "⌘", "right_command": "⌘",
}

KEY_LABELS = {
    "spacebar": "Space", "hyphen": "-", "equal_sign": "=", "slash": "/",
    "quote": "'", "period": ".", "comma": ",", "open_bracket": "[",
    "close_bracket": "]", "grave_accent_and_tilde": "`",
    "left_arrow": "←", "right_arrow": "→", "up_arrow": "↑", "down_arrow": "↓",
    "delete_or_backspace": "⌫", "delete_forward": "⌦",
    "keypad_num_lock": "NumLock", "print_screen": "PrintScreen",
    "scroll_lock": "ScrollLock", "pause": "Pause", "insert": "Insert",
    "application": "App", "button3": "Mouse Middle", "button4": "Mouse Button 4",
    "button5": "Mouse Button 5",
}


def _format_mods(mods):
    order = ["⌃", "⌥", "⇧", "⌘"]
    seen = {MOD_SYMBOLS[m] for m in (mods or []) if m in MOD_SYMBOLS}
    return "".join(s for s in order if s in seen)


def _format_karabiner_key(key):
    if not key:
        return ""
    return KEY_LABELS.get(key, key.upper() if len(key) == 1 else key.replace("_", " ").title())


def _format_karabiner_combo(entry):
    if "key_code" in entry:
        return f"{_format_mods(entry.get('modifiers'))}{_format_karabiner_key(entry['key_code'])}"
    if "pointing_button" in entry:
        return _format_karabiner_key(entry["pointing_button"])
    return ""


def _format_plist_combo(raw):
    if not raw or ":" not in raw:
        return raw or ""
    mods_str, code_str = raw.split(":", 1)
    mods = _format_mods(mods_str.split("+"))
    try:
        key = MAC_KEYCODES.get(int(code_str), f"Key{code_str}")
    except ValueError:
        key = code_str
    return f"{mods}{key}"


def _read_vorssaint_combos():
    """Return {combo: (action_name, category)} from com.vorssaint.utils.plist."""
    combos = {}
    if not VORSSAINT_PLIST.exists():
        return combos
    import plistlib
    with open(VORSSAINT_PLIST, "rb") as f:
        data = plistlib.load(f)

    # shortcut: plist keys map (key_name, enabled_key, label, category)
    plist_map = [
        ("cameraPreviewShortcut", "featureAvailable.cameraPreview", "Vorssaint Camera Preview", "Vorssaint: Global"),
        ("shelfShortcut", "shelfEnabled", "Vorssaint Shelf", "Vorssaint: Global"),
        ("soundOutputSwitcherShortcut", "featureAvailable.soundOutputSwitcher", "Vorssaint Sound Output Switcher", "Vorssaint: Global"),
        ("screenshotFullScreenShortcut", "screenshotFullScreenShortcutEnabled", "Vorssaint Fullscreen Screenshot", "Vorssaint: Capture"),
        ("screenshotScrollingShortcut", "screenshotScrollingShortcutEnabled", "Vorssaint Scrolling Screenshot", "Vorssaint: Capture"),
        ("screenshotShortcut", "screenshotShortcutEnabled", "Vorssaint Area Screenshot", "Vorssaint: Capture"),
        ("recentCapturesShortcut", "recentCapturesShortcutEnabled", "Vorssaint Recent Captures", "Vorssaint: Capture"),
    ]
    for key, en_key, label, cat in plist_map:
        if data.get(en_key, True) and data.get(key):
            combos[_format_plist_combo(data[key])] = (label, cat)

    raw_profiles = data.get("radialMenuProfiles")
    if data.get("radialMenuEnabled", True) and raw_profiles:
        profs = json.loads(raw_profiles.decode("utf-8") if isinstance(raw_profiles, bytes) else raw_profiles)
        for prof in profs:
            sc = prof.get("shortcut", "")
            pname = prof.get("name") or "Radial"
            if sc:
                combos[_format_plist_combo(sc)] = (f"Open Vorssaint {pname}", "Vorssaint: Global")
    return combos


def _karabiner_trigger_map():
    """Return {output_combo: [human_trigger, ...]} from karabiner.json."""
    triggers = {}
    if not KARABINER_PATH.exists():
        return triggers
    with open(KARABINER_PATH) as f:
        rules = json.load(f).get("profiles", [{}])[0].get("complex_modifications", {}).get("rules", [])

    for rule in rules:
        desc = rule.get("description", "")
        for manip in rule.get("manipulators", []):
            conds = manip.get("conditions", [])
            frm = manip.get("from", {})
            key = _format_karabiner_key(frm.get("key_code") or frm.get("pointing_button"))
            if not key:
                continue

            sub_var = next((c["name"] for c in conds if c.get("type") == "variable_if" and c.get("value") == 1), None)
            if sub_var and sub_var.startswith("hyper_sublayer_"):
                letter = "Space" if sub_var == "hyper_sublayer_app" else sub_var.split("_")[-1].upper()
                trig = f"Hyper + {letter} > {key}"
            elif sub_var == "hyper_mode":
                trig = f"Hyper + {key}"
            else:
                trig = None

            for entry in manip.get("to", []):
                combo = _format_karabiner_combo(entry)
                if combo and trig:
                    triggers.setdefault(combo, []).append(trig)
            for entry in manip.get("to_if_held_down", []):
                combo = _format_karabiner_combo(entry)
                if combo:
                    triggers.setdefault(combo, []).append(f"{key} Hold")
    return triggers


def get_karabiner_shortcuts():
    items = []
    if not KARABINER_PATH.exists():
        return items

    with open(KARABINER_PATH) as f:
        data = json.load(f)

    rules = data.get("profiles", [{}])[0].get("complex_modifications", {}).get("rules", [])
    vorssaint_combos = _read_vorssaint_combos()

    # Optional friendly descriptions for keys/commands; anything unlisted still renders dynamically
    sublayer_descriptions = {
        "V": {
            "h": "Move Left (Shift+H: Select Left)", "j": "Move Down (Shift+J: Select Down)",
            "k": "Move Up (Shift+K: Select Up)", "l": "Move Right (Shift+L: Select Right)",
            "w": "Word Forward (Shift+W: Select Word)", "b": "Word Backward (Shift+B: Select Word)",
            "e": "End of Word", "0": "Line Start", "4": "Line End ($)",
            "g": "Top of Document (Shift+G: Bottom)", "x": "Delete Forward",
            "d": "Delete Word (Shift+D: Kill to EOL)", "y": "Copy (Cmd+C)",
            "p": "Paste (Cmd+V)", "u": "Undo (Cmd+Z)", "r": "Redo (Cmd+Shift+Z)",
            "i": "Exit Vim Sublayer",
        },
        "T": {
            "h": "Previous Tab", "l": "Next Tab", "w": "Close Tab", "t": "New Tab",
            "r": "Hard Reload Tab", "u": "Reopen Closed Tab", "d": "Toggle Developer Tools",
        },
        "W": {
            "h": "Join Window Left", "j": "Join Window Down", "k": "Join Window Up",
            "l": "Join Window Right", "f": "Toggle Fullscreen", "t": "Toggle Float / Tile",
            "b": "Balance Sizes", "s": "Horizontal Split", "v": "Vertical Split",
            "q": "Close Window", "hyphen": "Resize Smart -50", "equal_sign": "Resize Smart +50",
        },
        "M": {
            "spacebar": "Play / Pause (mpd/Spotify/VLC)", "p": "Play / Pause (mpd/Spotify/VLC)",
            "n": "Next Track", "l": "Next Track", "b": "Previous Track", "h": "Previous Track",
            "k": "Volume Up", "j": "Volume Down", "m": "Mute Toggle", "r": "MPD Random Toggle",
            "1": "Switch Active Player: MPD", "2": "Switch Active Player: Spotify",
            "3": "Switch Active Player: VLC",
        },
    }

    app_bundle_names = [
        ("ghostty", "Ghostty"), ("helium", "Helium"), ("VSCode", "VS Code"),
        ("vlc", "VLC"), ("iBooksX", "Books"),
    ]

    def _extract_cmd(entries):
        for entry in entries or []:
            cmd = entry.get("shell_command", "")
            if cmd and "sketchybar --trigger hyper_" not in cmd:
                return cmd
        return ""

    def _describe_entries(entries):
        cmd = _extract_cmd(entries)
        if cmd:
            if "aerospace_toggle.sh" in cmd:
                return "Toggle AeroSpace (Exam Mode)", cmd
            if "aerospace " in cmd:
                sub = cmd.split("aerospace ", 1)[1].strip()
                return f"AeroSpace: {sub}", cmd
            if "media_control.sh " in cmd:
                return f"Media: {cmd.split('media_control.sh ', 1)[1].strip()}", cmd
            if "show-cheatsheet.sh" in cmd:
                return "Open Shortcut Hub", cmd
            if "osascript" in cmd and "output volume" in cmd:
                return ("Volume Up" if "+ 6" in cmd or "+6" in cmd else "Volume Down"), cmd
            return Path(cmd.split()[0]).stem.replace("-", " ").replace("_", " ").title(), cmd

        for entry in entries or []:
            combo = _format_karabiner_combo(entry)
            if combo:
                if combo in vorssaint_combos:
                    return f"{vorssaint_combos[combo][0]} ({combo})", ""
                return f"Send {combo}", ""
        return "", ""

    for rule in rules:
        desc = rule.get("description", "")
        manips = rule.get("manipulators", [])

        if "Exit Hyper" in desc or "Volume Up/Down" in desc:
            continue

        if "Hyper Key: Caps Lock" in desc:
            items.append({
                "keys": "Caps Lock (All Keyboards)",
                "action": "Tap: Caps Lock | Hold or Chord: Latched Hyper Mode | Exit: Esc or Caps Lock",
                "category": "Hyper: Dual-Role",
                "app": "Karabiner",
                "command": "",
                "source": "shell",
            })
            continue

        if desc.startswith("Hyper Sublayer ") and "Space" not in desc:
            letter = desc.split()[2]
            var_name = f"hyper_sublayer_{letter.lower()}"
            seen = set()
            for manip in manips:
                conds = manip.get("conditions", [])
                if not any(c.get("type") == "variable_if" and c.get("name") == var_name and c.get("value") == 1 for c in conds):
                    continue
                frm = manip.get("from", {})
                k = frm.get("key_code", "")
                if not k or k in seen:
                    continue
                if letter == "V" and k in "12356789":
                    continue
                seen.add(k)
                action, cmd = _describe_entries(manip.get("to"))
                friendly = sublayer_descriptions.get(letter, {}).get(k)
                if friendly:
                    action = friendly
                items.append({
                    "keys": f"Hyper + {letter} > {_format_karabiner_key(k)}",
                    "action": action,
                    "category": f"Hyper Sublayer {letter}",
                    "app": "Karabiner",
                    "command": cmd,
                    "source": "shell",
                })
            continue

        if "Hyper Sublayer Space" in desc:
            for manip in manips:
                conds = manip.get("conditions", [])
                if not any(c.get("type") == "variable_if" and c.get("name") == "hyper_sublayer_app" and c.get("value") == 1 for c in conds):
                    continue
                k = manip.get("from", {}).get("key_code", "")
                if not k:
                    continue
                app_name = "Karabiner"
                for c in conds:
                    if c.get("type") == "frontmost_application_if":
                        bundles = " ".join(c.get("bundle_identifiers", []))
                        app_name = next((name for pat, name in app_bundle_names if pat in bundles), "App")
                        break
                action, cmd = _describe_entries(manip.get("to"))
                items.append({
                    "keys": f"Hyper + Space > {_format_karabiner_key(k)}",
                    "action": action,
                    "category": "Hyper Sublayer Space (App)",
                    "app": app_name,
                    "command": cmd,
                    "source": "shell",
                })
            continue

        if "Hyper Direct" in desc:
            for manip in manips:
                k = manip.get("from", {}).get("key_code", "")
                if not k:
                    continue
                action, cmd = _describe_entries(manip.get("to"))
                items.append({
                    "keys": f"Hyper + {_format_karabiner_key(k)}",
                    "action": action,
                    "category": "Hyper: Direct",
                    "app": "Karabiner",
                    "command": cmd,
                    "source": "shell",
                })
            continue

        if "Keybee" in desc or "Application key shortcuts" in desc:
            for manip in manips:
                k = manip.get("from", {}).get("key_code", "")
                if not k or k == "application":
                    continue
                conds = manip.get("conditions", [])
                is_app = any(c.get("type") == "variable_if" and c.get("name") == "application_mode" for c in conds)
                prefix = "Keybee App + " if is_app else "Keybee "
                action, cmd = _describe_entries(manip.get("to"))
                items.append({
                    "keys": f"{prefix}{_format_karabiner_key(k)}",
                    "action": action,
                    "category": "Keybee Keys",
                    "app": "Karabiner",
                    "command": cmd,
                    "source": "shell",
                })
            continue

        if "Mouse:" in desc:
            seen_mouse = set()
            for manip in manips:
                frm = manip.get("from", {})
                conds = manip.get("conditions", [])
                is_hyper = any(c.get("type") == "variable_if" and c.get("name") == "hyper_mode" for c in conds)
                if "simultaneous" in frm:
                    key_label = " + ".join(_format_karabiner_key(x.get("pointing_button")) for x in frm["simultaneous"])
                else:
                    btn = _format_karabiner_key(frm.get("pointing_button"))
                    if not btn:
                        continue
                    key_label = f"Hyper + {btn}" if is_hyper else btn

                if manip.get("to"):
                    action, cmd = _describe_entries(manip.get("to"))
                else:
                    tap_act, tap_cmd = _describe_entries(manip.get("to_if_alone"))
                    hold_act, hold_cmd = _describe_entries(manip.get("to_if_held_down"))
                    action = f"Tap: {tap_act} | Hold: {hold_act}"
                    cmd = hold_cmd or tap_cmd

                sig = (key_label, action)
                if sig in seen_mouse:
                    continue
                seen_mouse.add(sig)
                items.append({
                    "keys": key_label,
                    "action": action,
                    "category": "Mouse Buttons",
                    "app": "Karabiner",
                    "command": cmd,
                    "source": "shell",
                })
            continue

        if "Toggle AeroSpace" in desc:
            for manip in manips:
                frm = manip.get("from", {})
                mods = _format_mods(frm.get("modifiers", {}).get("mandatory", []))
                k = _format_karabiner_key(frm.get("key_code", ""))
                action, cmd = _describe_entries(manip.get("to"))
                items.append({
                    "keys": f"{mods} {k}".strip(),
                    "action": action,
                    "category": "Hyper: Direct",
                    "app": "Karabiner",
                    "command": cmd,
                    "source": "shell",
                })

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

    triggers = _karabiner_trigger_map()
    for combo, (label, cat) in _read_vorssaint_combos().items():
        if cat == "Vorssaint: Global" and label.startswith("Open Vorssaint "):
            continue  # Radial menu items below already expand this profile
        trigs = triggers.get(combo)
        if trigs:
            keys = f"{' / '.join(dict.fromkeys(trigs))} ({combo})"
        elif combo.startswith("⌃⌥⇧⌘"):
            keys = f"Hyper + {combo[4:]} ({combo})"
        else:
            keys = combo
        items.append({
            "keys": keys,
            "action": label,
            "category": cat,
            "app": "Vorssaint",
            "command": "",
            "source": "shell",
        })

    if data.get("commandBarShortcutEnabled", True):
        items.append({"keys": "Opt + Space", "action": "Vorssaint Command Bar", "category": "Vorssaint: Global", "app": "Vorssaint", "command": "", "source": "shell"})
    if data.get("featureAvailable.switcher", True):
        items.append({"keys": "Cmd + Tab", "action": "Vorssaint App Switcher", "category": "Vorssaint: Global", "app": "Vorssaint", "command": "", "source": "shell"})

    raw = data.get("radialMenuProfiles")
    if not raw or not data.get("radialMenuEnabled", True):
        return items
    profiles = json.loads(raw.decode("utf-8")) if isinstance(raw, bytes) else json.loads(raw)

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
                    "source": "shell",
                })

    for prof in profiles:
        pname = prof.get("name") or "Radial"
        combo = _format_plist_combo(prof.get("shortcut", ""))
        trigs = triggers.get(combo)
        sc = f"{' / '.join(dict.fromkeys(trigs))} ({pname})" if trigs else f"{combo} ({pname})"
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

GHOSTTY_CONFIG = Path("/Users/aaravshah2975/.config/ghostty/config")
HYPER_HINTS_PATH = Path("/Users/aaravshah2975/.config/sketchybar/hyper_hints.sh")

def _format_ghostty_keys(raw):
    mod_map = {"cmd": "⌘", "super": "⌘", "ctrl": "⌃", "control": "⌃", "opt": "⌥", "alt": "⌥", "shift": "⇧"}
    key_map = {"enter": "↵", "return": "↵", "space": "Space", "comma": ",", "period": ".", "plus": "+", "minus": "-"}
    parts = [p.strip().lower() for p in raw.split("+") if p.strip()]
    out = [mod_map.get(p, key_map.get(p, p.upper() if len(p) == 1 else p)) for p in parts]
    return " ".join(out)

def get_ghostty_shortcuts():
    items = [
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
    if not GHOSTTY_CONFIG.exists():
        return items
    by_keys = {it["keys"]: i for i, it in enumerate(items)}
    for line in GHOSTTY_CONFIG.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or not line.startswith("keybind"):
            continue
        _, _, rhs = line.partition("=")
        if "=" not in rhs:
            continue
        raw_keys, _, action = rhs.strip().partition("=")
        keys = _format_ghostty_keys(raw_keys)
        entry = {"keys": keys, "action": action.strip().replace("_", " "), "category": "Ghostty: Custom", "app": "Ghostty", "command": "", "source": "app"}
        if keys in by_keys:
            items[by_keys[keys]] = entry
        else:
            items.append(entry)
    return items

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

def _write_sketchybar_hyper_hints(karabiner_items):
    """Sync sketchybar/hyper_hints.sh from parsed Karabiner items."""
    sub_names = {"V": "vim", "T": "tabs", "W": "win", "M": "media", "C": "cap", "Space": "app"}
    seen_subs = []
    cap_parts = []
    direct_parts = []
    for it in karabiner_items:
        cat = it.get("category", "")
        keys = it.get("keys", "")
        act = it.get("action", "")
        if cat.startswith("Hyper Sublayer "):
            sub = cat.replace("Hyper Sublayer ", "").replace(" (App)", "")
            if sub in sub_names and sub not in seen_subs:
                seen_subs.append(sub)
        if cat == "Hyper Sublayer C" and " > " in keys:
            k = keys.split(" > ", 1)[1].lower()
            short = act.replace("Vorssaint ", "").replace(" Screenshot", "").replace(" Captures", "").split(" (")[0].lower()
            cap_parts.append(f"{k}: {short}")
        elif cat == "Hyper: Direct" and keys.startswith("Hyper + "):
            k = keys.replace("Hyper + ", "")
            short = act.replace("AeroSpace: ", "").replace("Open ", "").replace("Send ", "").split(" (")[0]
            direct_parts.append(f"{k}: {short}")

    sub_hint = "Sublayers: " + " · ".join(f"{'Space' if s == 'Space' else s.lower()}: {sub_names[s]}" for s in seen_subs)
    cap_hint = " · ".join(cap_parts) + " · Esc: exit" if cap_parts else ""
    direct_hint = "Direct: " + " · ".join(direct_parts) if direct_parts else ""

    def _sh_escape(s):
        return s.replace("'", "'\"'\"'")

    lines = [
        "# Auto-generated from karabiner.json by cheatsheet/parse_configs.py",
        f"HYPER_SUBLAYERS_HINT='{_sh_escape(sub_hint)}'",
        f"HYPER_DIRECT_HINT='{_sh_escape(direct_hint)}'",
        f"HYPER_CAP_HINT='{_sh_escape(cap_hint)}'",
        "",
    ]
    try:
        HYPER_HINTS_PATH.write_text("\n".join(lines), encoding="utf-8")
    except Exception as e:
        print(f"Error writing hyper hints: {e}")


def build_all(force=True):
    aero = get_aero_shortcuts()
    karabiner = get_karabiner_shortcuts()
    _write_sketchybar_hyper_hints(karabiner)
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
            json.dump(all_shortcuts, f, indent=2, ensure_ascii=False)
    except Exception as e:
        print(f"Error writing cache: {e}")
    return all_shortcuts

if __name__ == "__main__":
    shortcuts = build_all()
    with open("/tmp/shortcut_db.json", "w") as f:
        json.dump({"global": shortcuts, "apps": {}}, f, indent=2)
    print("Saved to /tmp/shortcut_db.json successfully!")
