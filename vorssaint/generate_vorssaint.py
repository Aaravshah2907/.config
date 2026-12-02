#!/usr/bin/env python3
"""Generate silent .app launchers, .webloc bookmarks, and icons for Vorssaint's radial menus."""

import base64
import json
import plistlib
import subprocess
import tempfile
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


def extract_app_icon_b64(app_bundle: str) -> str | None:
    """Extract a 64x64 PNG base64 string from a macOS .app's .icns icon."""
    bundle = Path(app_bundle)
    info_plist = bundle / "Contents/Info.plist"
    if not info_plist.exists():
        return None
    try:
        with open(info_plist, "rb") as f:
            info = plistlib.load(f)
        icon_name = info.get("CFBundleIconFile") or info.get("CFBundleIconName") or "AppIcon"
        if not icon_name.endswith(".icns"):
            icon_name += ".icns"
        icns = bundle / "Contents/Resources" / icon_name
        if not icns.exists():
            icns_files = list((bundle / "Contents/Resources").glob("*.icns"))
            if not icns_files:
                return None
            icns = icns_files[0]
        with tempfile.NamedTemporaryFile(suffix=".png") as tmp:
            subprocess.run(
                ["sips", "-s", "format", "png", "-z", "64", "64", str(icns), "--out", tmp.name],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            return base64.b64encode(Path(tmp.name).read_bytes()).decode("ascii")
    except Exception:
        return None


def item(kind: str, payload: str = "", name: str = "", symbol: str = "", children=None, custom_icon: str | None = None):
    obj = {
        "id": str(uuid.uuid4()).upper(),
        "kind": kind,
        "name": name,
        "symbolName": symbol,
        "payload": payload,
        "children": children or [],
    }
    if custom_icon:
        obj["customIconData"] = custom_icon
    return obj


def main():
    APPS_DIR.mkdir(parents=True, exist_ok=True)
    LINKS_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Apps (with AeroSpace workspace routing) + target bundle for actual icon
    apps = {
        "Open Helium": ('open -a "/Applications/Helium.app" && /opt/homebrew/bin/aerospace workspace B', "safari", "/Applications/Helium.app"),
        "Open Ghostty": ("/opt/homebrew/bin/aerospace workspace T && open -na Ghostty", "terminal", "/Applications/Ghostty.app"),
        "Open Cursor": ('open -a "Cursor" && /opt/homebrew/bin/aerospace workspace C', "curlybraces", "/Applications/Cursor.app"),
        "Open VS Code": ('open -a "Visual Studio Code" && /opt/homebrew/bin/aerospace workspace C', "chevron.left.forwardslash.chevron.right", "/Applications/Visual Studio Code.app"),
        "Open Obsidian": ('open -a "Obsidian" && /opt/homebrew/bin/aerospace workspace O', "book.closed", "/Applications/Obsidian.app"),
        "Open Spotify": ('open -a "Spotify" && /opt/homebrew/bin/aerospace workspace S', "music.note", "/Applications/Spotify.app"),
        "Open VLC": ('open -a "VLC" && /opt/homebrew/bin/aerospace workspace V', "play.tv", "/Applications/VLC.app"),
        "Open Books": ('open -a "Books" && /opt/homebrew/bin/aerospace workspace E', "books.vertical", "/System/Applications/Books.app"),
        "Open Phi": ('open -a "Phi" && /opt/homebrew/bin/aerospace workspace A', "sparkles", "/Applications/Phi.app"),
        "Activity Monitor": ('open -a "Activity Monitor"', "waveform.path.ecg", "/System/Applications/Utilities/Activity Monitor.app"),
    }

    # 2. Terminal & TUIs
    terminal_tuis = {
        "Neovim": ('open -na Ghostty --args -e zsh -lic "nvim"', "doc.text"),
        "Todo Tuxedo": ('open -na Ghostty --args -e zsh -lic "todo"', "checklist"),
        "ConfigUpdate": ('open -na Ghostty --args -e zsh -lic "tmux attach -t ConfigUpdate || tmux new -s ConfigUpdate"', "gearshape.2"),
        "Yazi": ('open -na Ghostty --args -e zsh -lic "fv; exec zsh"', "folder.badge.gearshape"),
        "Lazygit": ('open -na Ghostty --args -e zsh -lic "lazygit"', "arrow.triangle.branch"),
        "Spotify TUI": ('open -na Ghostty --args -e zsh -lic "spotify_player || exec zsh"', "music.note.list"),
        "CPKB TUI": ('open -na Ghostty --args -e zsh -lic "cpkb tui"', "trophy"),
        "Control Center": ("bash /Users/aaravshah2975/.config/skhd/control_center.sh", "slider.horizontal.3"),
    }

    # 3. Tiling & Spaces (AeroSpace)
    tiling = {
        "Toggle Fullscreen": ("/opt/homebrew/bin/aerospace fullscreen", "arrow.up.left.and.arrow.down.right"),
        "Tiles Layout": ("/opt/homebrew/bin/aerospace layout tiles", "square.grid.2x2"),
        "Float Tile": ("/opt/homebrew/bin/aerospace layout floating tiling", "macwindow.on.rectangle"),
        "Accordion Layout": ("/opt/homebrew/bin/aerospace layout accordion", "rectangle.stack"),
        "Balance Sizes": ("/opt/homebrew/bin/aerospace balance-sizes", "equal.square"),
        "Prev Space": ("/opt/homebrew/bin/aerospace workspace prev", "chevron.left.circle"),
        "Next Space": ("/opt/homebrew/bin/aerospace workspace next", "chevron.right.circle"),
        "Move Prev Space": ("/opt/homebrew/bin/aerospace move-node-to-workspace prev", "arrow.left.square"),
        "Move Next Space": ("/opt/homebrew/bin/aerospace move-node-to-workspace next", "arrow.right.square"),
        "Reload AeroSpace": ("/opt/homebrew/bin/aerospace reload-config", "arrow.clockwise"),
        "Flatten Tree": ("/opt/homebrew/bin/aerospace flatten-workspace-tree", "rectangle.3.group"),
    }

    # 4. Audio Output Profiles
    audio_apps = {
        "Audio Rockerz": ("/Users/aaravshah2975/.local/bin/kando-switch-audio.sh rockerz", "headphones"),
        "Audio Wired": ("/Users/aaravshah2975/.local/bin/kando-switch-audio.sh wired", "earbuds"),
        "Audio Speakers": ("/Users/aaravshah2975/.local/bin/kando-switch-audio.sh speakers", "hifispeaker"),
    }

    # 5. System & Dev Scripts
    sys_dev = {
        "Toggle DND": ("/Users/aaravshah2975/.local/bin/toggle_dnd.sh", "moon.fill"),
        "Study Mode": ("/Users/aaravshah2975/.local/bin/study-mode", "graduationcap"),
        "Panic Mode": ("/Users/aaravshah2975/.local/bin/panic-mode", "exclamationmark.triangle"),
        "Sleep Displays": ("sleep 0.4 && pmset displaysleepnow", "moon.zzz"),
        "Sleep Mac": ("sleep 0.4 && pmset sleepnow", "bed.double"),
        "Restart SketchyBar": ("/opt/homebrew/bin/brew services restart sketchybar", "arrow.triangle.2.circlepath"),
        "Cheatsheet": ("/Users/aaravshah2975/.config/cheatsheet/show-cheatsheet.sh", "questionmark.circle"),
    }

    all_apps = {}
    app_icons = {}
    for label, (cmd, _sym, bundle) in apps.items():
        all_apps[label] = make_app(label, cmd)
        app_icons[label] = extract_app_icon_b64(bundle)
    for group in (terminal_tuis, tiling, audio_apps, sys_dev):
        for label, (cmd, _sym) in group.items():
            all_apps[label] = make_app(label, cmd)

    # 6. Weblinks (.webloc)
    browse_links = {
        "GitHub": ("https://github.com", "chevron.left.forwardslash.chevron.right"),
        "Codeforces": ("https://codeforces.com", "flag.checkered"),
        "Gmail": ("https://mail.google.com", "envelope"),
        "YouTube": ("https://youtube.com", "play.rectangle"),
    }
    doc_links = {
        "Rust Std": ("https://doc.rust-lang.org/std/", "gear"),
        "Python 3": ("https://docs.python.org/3/", "terminal.fill"),
        "Cpp Ref": ("https://en.cppreference.com/w/", "cpu"),
        "DevDocs": ("https://devdocs.io", "book"),
    }
    all_links = {}
    for label, (url, _sym) in {**browse_links, **doc_links}.items():
        all_links[label] = make_webloc(label, url)

    calc_icon = extract_app_icon_b64("/System/Applications/Calculator.app")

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
                    item("file", all_apps[k], k, sym, custom_icon=app_icons.get(k))
                    for k, (_cmd, sym, _bundle) in apps.items()
                ]),
                item("submenu", name="Terminal", symbol="terminal", children=[
                    item("file", all_apps[k], k, sym) for k, (_cmd, sym) in terminal_tuis.items()
                ] + [item("file", "/System/Applications/Calculator.app", "Calculator", "plus.forwardslash.minus", custom_icon=calc_icon)]),
                item("submenu", name="Tiling", symbol="rectangle.split.2x2", children=[
                    item("file", all_apps[k], k, sym) for k, (_cmd, sym) in tiling.items()
                ]),
                item("submenu", name="Browse & Docs", symbol="globe", children=[
                    item("file", all_links[k], k, sym) for k, (_url, sym) in {**browse_links, **doc_links}.items()
                ]),
                item("submenu", name="Tools", symbol="wrench.and.screwdriver", children=[
                    item("tool", "clipboardHistory", "Clipboard", "doc.on.clipboard"),
                    item("tool", "scratchpad", "Scratchpad", "note.text"),
                    item("tool", "colorPicker", "Color Picker", "eyedropper"),
                    item("tool", "quickLauncher", "Launcher", "magnifyingglass"),
                    item("tool", "cameraPreview", "Camera", "camera"),
                    item("tool", "shelf", "Shelf", "tray"),
                    item("tool", "cleaner", "Cleaner", "trash.slash"),
                    item("file", all_apps["Cheatsheet"], "Cheatsheet", "questionmark.circle"),
                ]),
                item("submenu", name="Capture", symbol="camera.viewfinder", children=[
                    item("tool", "screenshot", "Screenshot", "camera.viewfinder"),
                    item("tool", "screenRecorder", "Record Screen", "record.circle"),
                    item("tool", "screenOCR", "Screen OCR", "text.viewfinder"),
                ]),
                item("submenu", name="Folders", symbol="folder", children=[
                    item("file", "~", "Home", "house"),
                    item("file", "~/Downloads", "Downloads", "arrow.down.circle"),
                    item("file", "~/.config", ".config", "folder.badge.gearshape"),
                ]),
                item("tool", "clipboardHistory", "Clipboard", "doc.on.clipboard"),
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
                    item("media", "playPause", "Play / Pause", "playpause"),
                    item("media", "nextTrack", "Next Track", "forward.end"),
                    item("media", "previousTrack", "Prev Track", "backward.end"),
                    item("media", "nowPlaying", "Now Playing", "music.quarternote.3"),
                    item("media", "volumeUp", "Volume Up", "speaker.wave.3"),
                    item("media", "volumeDown", "Volume Down", "speaker.wave.1"),
                    item("media", "mute", "Mute", "speaker.slash"),
                    item("tool", "micMute", "Mic Mute", "mic.slash"),
                    item("file", all_apps["Audio Rockerz"], "Rockerz", "headphones"),
                    item("file", all_apps["Audio Wired"], "Wired", "earbuds"),
                    item("file", all_apps["Audio Speakers"], "Speakers", "hifispeaker"),
                ]),
                item("submenu", name="System", symbol="power", children=[
                    item("quickToggle", "darkMode", "Dark Mode", "circle.lefthalf.filled"),
                    item("quickToggle", "lockScreen", "Lock Screen", "lock"),
                    item("quickToggle", "displayOff", "Display Off", "display"),
                    item("quickToggle", "screenSaver", "Screen Saver", "sparkles.tv"),
                    item("quickToggle", "hiddenFiles", "Hidden Files", "eye.slash"),
                    item("quickToggle", "emptyTrash", "Empty Trash", "trash"),
                    item("file", all_apps["Toggle DND"], "Toggle DND", "moon.fill"),
                    item("file", all_apps["Study Mode"], "Study Mode", "graduationcap"),
                    item("file", all_apps["Panic Mode"], "Panic Mode", "exclamationmark.triangle"),
                    item("file", all_apps["Sleep Displays"], "Sleep Displays", "moon.zzz"),
                    item("file", all_apps["Sleep Mac"], "Sleep Mac", "bed.double"),
                    item("file", all_apps["Restart SketchyBar"], "Restart SketchyBar", "arrow.triangle.2.circlepath"),
                ]),
                item("media", "playPause", "Play / Pause", "playpause"),
                item("tool", "micMute", "Mic Mute", "mic.slash"),
                item("quickToggle", "darkMode", "Dark Mode", "circle.lefthalf.filled"),
                item("quickToggle", "lockScreen", "Lock Screen", "lock"),
            ],
        },
    ]

    d["radialMenuProfiles"] = json.dumps(profiles, separators=(",", ":")).encode("utf-8")
    with open(PLIST_PATH, "wb") as f:
        plistlib.dump(d, f, fmt=plistlib.FMT_BINARY)

    extracted = sum(1 for v in app_icons.values() if v)
    print(f"Generated {len(all_apps)} .app wrappers, {len(all_links)} .webloc links, {extracted}/{len(apps)} app icons.")


if __name__ == "__main__":
    main()
