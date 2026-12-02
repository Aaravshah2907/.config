#!/usr/bin/env python3
"""Generate silent .app launchers and .webloc bookmarks for Vorssaint's radial menus."""

import json
import os
import plistlib
import subprocess
import uuid
from pathlib import Path

BASE_DIR = Path("/Users/aaravshah2975/.config/vorssaint")
APPS_DIR = BASE_DIR / "apps"
LINKS_DIR = BASE_DIR / "links"
PLIST_PATH = Path("/Users/aaravshah2975/Library/Preferences/com.vorssaint.utils.plist")


def make_app(name: str, shell_cmd: str) -> str:
    """Compile a silent macOS .app wrapper that runs shell_cmd via osacompile."""
    app_path = APPS_DIR / f"{name}.app"
    escaped = shell_cmd.replace("\\", "\\\\").replace('"', '\\"')
    script = f'do shell script "{escaped}"'
    if app_path.exists():
        subprocess.run(["rm", "-rf", str(app_path)], check=True)
    subprocess.run(["osacompile", "-o", str(app_path), "-e", script], check=True)
    return str(app_path)


def make_webloc(name: str, url: str) -> str:
    """Create a macOS .webloc bookmark file."""
    link_path = LINKS_DIR / f"{name}.webloc"
    with open(link_path, "wb") as f:
        plistlib.dump({"URL": url}, f, fmt=plistlib.FMT_XML)
    return str(link_path)


def item(kind: str, payload: str = "", name: str = "", symbol: str = "", children=None):
    return {
        "id": str(uuid.uuid4()).upper(),
        "kind": kind,
        "name": name,
        "symbolName": symbol,
        "payload": payload,
        "children": children or [],
    }


def main():
    APPS_DIR.mkdir(parents=True, exist_ok=True)
    LINKS_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Apps (with AeroSpace workspace routing)
    apps = {
        "Open Helium": 'open -a "/Applications/Helium.app" && /opt/homebrew/bin/aerospace workspace B',
        "Open Ghostty": "/opt/homebrew/bin/aerospace workspace T && open -na Ghostty",
        "Open Cursor": 'open -a "Cursor" && /opt/homebrew/bin/aerospace workspace C',
        "Open VS Code": 'open -a "Visual Studio Code" && /opt/homebrew/bin/aerospace workspace C',
        "Open Obsidian": 'open -a "Obsidian" && /opt/homebrew/bin/aerospace workspace O',
        "Open Spotify": 'open -a "Spotify" && /opt/homebrew/bin/aerospace workspace S',
        "Open VLC": 'open -a "VLC" && /opt/homebrew/bin/aerospace workspace V',
        "Open Books": 'open -a "Books" && /opt/homebrew/bin/aerospace workspace E',
        "Open Phi": 'open -a "Phi" && /opt/homebrew/bin/aerospace workspace A',
        "Activity Monitor": 'open -a "Activity Monitor"',
    }

    # 2. Terminal & TUIs
    terminal_tuis = {
        "Neovim": 'open -na Ghostty --args -e zsh -lic "nvim"',
        "Todo Tuxedo": 'open -na Ghostty --args -e zsh -lic "todo"',
        "ConfigUpdate": 'open -na Ghostty --args -e zsh -lic "tmux attach -t ConfigUpdate || tmux new -s ConfigUpdate"',
        "Yazi": 'open -na Ghostty --args -e zsh -lic "fv; exec zsh"',
        "Lazygit": 'open -na Ghostty --args -e zsh -lic "lazygit"',
        "Spotify TUI": 'open -na Ghostty --args -e zsh -lic "spotify_player || exec zsh"',
        "CPKB TUI": 'open -na Ghostty --args -e zsh -lic "cpkb tui"',
        "Control Center": "bash /Users/aaravshah2975/.config/skhd/control_center.sh",
    }

    # 3. Tiling & Spaces (AeroSpace)
    tiling = {
        "Toggle Fullscreen": "/opt/homebrew/bin/aerospace fullscreen",
        "Tiles Layout": "/opt/homebrew/bin/aerospace layout tiles",
        "Float Tile": "/opt/homebrew/bin/aerospace layout floating tiling",
        "Accordion Layout": "/opt/homebrew/bin/aerospace layout accordion",
        "Balance Sizes": "/opt/homebrew/bin/aerospace balance-sizes",
        "Prev Space": "/opt/homebrew/bin/aerospace workspace prev",
        "Next Space": "/opt/homebrew/bin/aerospace workspace next",
        "Move Prev Space": "/opt/homebrew/bin/aerospace move-node-to-workspace prev",
        "Move Next Space": "/opt/homebrew/bin/aerospace move-node-to-workspace next",
        "Reload AeroSpace": "/opt/homebrew/bin/aerospace reload-config",
        "Flatten Tree": "/opt/homebrew/bin/aerospace flatten-workspace-tree",
    }

    # 4. Audio Output Profiles
    audio_apps = {
        "Audio Rockerz": "/Users/aaravshah2975/.local/bin/kando-switch-audio.sh rockerz",
        "Audio Wired": "/Users/aaravshah2975/.local/bin/kando-switch-audio.sh wired",
        "Audio Speakers": "/Users/aaravshah2975/.local/bin/kando-switch-audio.sh speakers",
    }

    # 5. System & Dev Scripts
    sys_dev = {
        "Toggle DND": "/Users/aaravshah2975/.local/bin/toggle_dnd.sh",
        "Study Mode": "/Users/aaravshah2975/.local/bin/study-mode",
        "Panic Mode": "/Users/aaravshah2975/.local/bin/panic-mode",
        "Sleep Displays": "sleep 0.4 && pmset displaysleepnow",
        "Sleep Mac": "sleep 0.4 && pmset sleepnow",
        "Restart SketchyBar": "/opt/homebrew/bin/brew services restart sketchybar",
        "Cheatsheet": "/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh",
    }

    all_apps = {}
    for group in (apps, terminal_tuis, tiling, audio_apps, sys_dev):
        for label, cmd in group.items():
            all_apps[label] = make_app(label, cmd)

    # 6. Weblinks (.webloc)
    browse_links = {
        "GitHub": "https://github.com",
        "Codeforces": "https://codeforces.com",
        "Gmail": "https://mail.google.com",
        "YouTube": "https://youtube.com",
    }
    doc_links = {
        "Rust Std": "https://doc.rust-lang.org/std/",
        "Python 3": "https://docs.python.org/3/",
        "Cpp Ref": "https://en.cppreference.com/w/",
        "DevDocs": "https://devdocs.io",
    }
    all_links = {}
    for label, url in {**browse_links, **doc_links}.items():
        all_links[label] = make_webloc(label, url)

    # Update Vorssaint radialMenuProfiles
    with open(PLIST_PATH, "rb") as f:
        d = plistlib.load(f)

    profiles = [
        {
            "id": "2A09BC64-7239-4167-8CD2-E8A94B557DFA",
            "name": "Cockpit",
            "preset": "general",
            "color": "blue",
            "shortcut": "control+shift:49",
            "trackpadTap": False,
            "mouseButton": "off",
            "items": [
                item("submenu", name="Apps", symbol="square.grid.2x2", children=[
                    item("file", all_apps[k], k) for k in apps
                ]),
                item("submenu", name="Terminal", symbol="terminal", children=[
                    item("file", all_apps[k], k) for k in terminal_tuis
                ] + [item("file", "/System/Applications/Calculator.app", "Calculator")]),
                item("submenu", name="Tiling", symbol="rectangle.split.2x2", children=[
                    item("file", all_apps[k], k) for k in tiling
                ]),
                item("submenu", name="Browse & Docs", symbol="globe", children=[
                    item("file", all_links[k], k) for k in {**browse_links, **doc_links}
                ]),
                item("submenu", name="Tools", symbol="wrench.and.screwdriver", children=[
                    item("tool", "clipboardHistory", "Clipboard"),
                    item("tool", "scratchpad", "Scratchpad"),
                    item("tool", "colorPicker", "Color Picker"),
                    item("tool", "quickLauncher", "Launcher"),
                    item("tool", "cameraPreview", "Camera"),
                    item("tool", "shelf", "Shelf"),
                    item("tool", "cleaner", "Cleaner"),
                    item("file", all_apps["Cheatsheet"], "Cheatsheet"),
                ]),
                item("submenu", name="Capture", symbol="camera.viewfinder", children=[
                    item("tool", "screenshot", "Screenshot"),
                    item("tool", "screenRecorder", "Record Screen"),
                    item("tool", "screenOCR", "Screen OCR"),
                ]),
                item("submenu", name="Folders", symbol="folder", children=[
                    item("file", "~", "Home"),
                    item("file", "~/Downloads", "Downloads"),
                    item("file", "~/.config", ".config"),
                ]),
                item("tool", "clipboardHistory", "Clipboard"),
            ],
        },
        {
            "id": "9C6F539A-4B6D-4D0C-A43E-1C1D42E6D701",
            "name": "System & Media",
            "preset": "media",
            "color": "purple",
            "shortcut": "control+option+shift:15",
            "trackpadTap": False,
            "mouseButton": "off",
            "items": [
                item("submenu", name="Audio", symbol="headphones", children=[
                    item("media", "playPause", "Play / Pause"),
                    item("media", "nextTrack", "Next Track"),
                    item("media", "previousTrack", "Prev Track"),
                    item("media", "nowPlaying", "Now Playing"),
                    item("media", "volumeUp", "Volume Up"),
                    item("media", "volumeDown", "Volume Down"),
                    item("media", "mute", "Mute"),
                    item("tool", "micMute", "Mic Mute"),
                    item("file", all_apps["Audio Rockerz"], "Rockerz"),
                    item("file", all_apps["Audio Wired"], "Wired"),
                    item("file", all_apps["Audio Speakers"], "Speakers"),
                ]),
                item("submenu", name="System", symbol="power", children=[
                    item("quickToggle", "darkMode", "Dark Mode"),
                    item("quickToggle", "lockScreen", "Lock Screen"),
                    item("quickToggle", "displayOff", "Display Off"),
                    item("quickToggle", "screenSaver", "Screen Saver"),
                    item("quickToggle", "hiddenFiles", "Hidden Files"),
                    item("quickToggle", "emptyTrash", "Empty Trash"),
                    item("file", all_apps["Toggle DND"], "Toggle DND"),
                    item("file", all_apps["Study Mode"], "Study Mode"),
                    item("file", all_apps["Panic Mode"], "Panic Mode"),
                    item("file", all_apps["Sleep Displays"], "Sleep Displays"),
                    item("file", all_apps["Sleep Mac"], "Sleep Mac"),
                    item("file", all_apps["Restart SketchyBar"], "Restart SketchyBar"),
                ]),
                item("media", "playPause", "Play / Pause"),
                item("tool", "micMute", "Mic Mute"),
                item("quickToggle", "darkMode", "Dark Mode"),
                item("quickToggle", "lockScreen", "Lock Screen"),
            ],
        },
    ]

    d["radialMenuProfiles"] = json.dumps(profiles, separators=(",", ":")).encode("utf-8")
    with open(PLIST_PATH, "wb") as f:
        plistlib.dump(d, f, fmt=plistlib.FMT_BINARY)

    print(f"Generated {len(all_apps)} .app wrappers and {len(all_links)} .webloc links.")


if __name__ == "__main__":
    main()
