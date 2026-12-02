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


def find_app_icns(app_bundle: str) -> Path | None:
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
        if icns.exists():
            return icns
        icns_files = list((bundle / "Contents/Resources").glob("*.icns"))
        return icns_files[0] if icns_files else None
    except Exception:
        return None


def make_app(name: str, shell_cmd: str, icns_bundle: str | None = None, svg_src: str | None = None) -> str:
    """Compile a silent macOS .app wrapper and embed its real .icns icon."""
    app_path = APPS_DIR / f"{name}.app"
    escaped = shell_cmd.replace("\\", "\\\\").replace('"', '\\"')
    script = f'do shell script "{escaped}"'
    if app_path.exists():
        subprocess.run(["rm", "-rf", str(app_path)], check=True)
    subprocess.run(["osacompile", "-o", str(app_path), "-e", script], check=True)

    target_icns = app_path / "Contents/Resources/applet.icns"
    updated_icon = False
    if icns_bundle:
        src_icns = find_app_icns(icns_bundle)
        if src_icns:
            target_icns.write_bytes(src_icns.read_bytes())
            updated_icon = True
    elif svg_src:
        with tempfile.NamedTemporaryFile(suffix=".png") as tmp_png:
            subprocess.run(
                ["/opt/homebrew/bin/rsvg-convert", "-w", "256", "-h", "256", "-o", tmp_png.name],
                input=svg_src.encode("utf-8"),
                check=True,
            )
            subprocess.run(
                ["sips", "-s", "format", "icns", tmp_png.name, "--out", str(target_icns)],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            updated_icon = True

    if updated_icon:
        assets_car = app_path / "Contents/Resources/Assets.car"
        if assets_car.exists():
            assets_car.unlink()
        subprocess.run(["codesign", "--force", "--sign", "-", str(app_path)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(["touch", str(app_path)], check=False)

    return str(app_path)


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


def svg_to_b64(svg: str) -> str | None:
    """Render an SVG string to a 64x64 PNG base64 string using rsvg-convert."""
    try:
        res = subprocess.run(
            ["/opt/homebrew/bin/rsvg-convert", "-w", "64", "-h", "64"],
            input=svg.encode("utf-8"),
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            check=True,
        )
        return base64.b64encode(res.stdout).decode("ascii")
    except Exception:
        return None


GIT_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#F05032" d="M23.546 10.93L13.067.452a1.55 1.55 0 0 0-2.188 0L8.708 2.627l2.76 2.76a1.838 1.838 0 0 1 2.327 2.341l2.66 2.66a1.838 1.838 0 0 1 1.9 3.039 1.837 1.837 0 0 1-2.6-2.597l-2.48-2.48v6.53a1.838 1.838 0 1 1-1.51-.03V8.27a1.838 1.838 0 0 1-.998-2.41L7.04 3.133.452 9.72a1.55 1.55 0 0 0 0 2.189l10.48 10.478a1.55 1.55 0 0 0 2.188 0l10.426-10.426a1.55 1.55 0 0 0 0-2.189"/></svg>'''
GITHUB_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#FFFFFF" d="M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"/></svg>'''
RUST_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9.5" fill="none" stroke="#DEA584" stroke-width="2.5" stroke-dasharray="2.5 1.5"/><circle cx="12" cy="12" r="6.5" fill="#F74C00"/><text x="12" y="15.5" font-family="sans-serif" font-weight="bold" font-size="10" fill="#FFF" text-anchor="middle">R</text></svg>'''
PYTHON_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#3776AB" d="M11.9 2C7.8 2 8.1 3.8 8.1 3.8v1.9h4v.6H6.5S4 6 4 9.7s2.2 3.6 2.2 3.6h1.3v-1.7s-.1-2.2 2.1-2.2h3.7s2.1 0 2.1-2V4.1S15.7 2 11.9 2zm-2.1 1.2a.7.7 0 1 1 0 1.4.7.7 0 0 1 0-1.4z"/><path fill="#FFD43B" d="M12.1 22c4.1 0 3.8-1.8 3.8-1.8v-1.9h-4v-.6h5.6s2.5.3 2.5-3.4-2.2-3.6-2.2-3.6h-1.3v1.7s.1 2.2-2.1 2.2h-3.7s-2.1 0-2.1 2v3.3S8.3 22 12.1 22zm2.1-1.2a.7.7 0 1 1 0-1.4.7.7 0 0 1 0 1.4z"/></svg>'''
CPP_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><polygon points="12,1.5 21,6.7 21,17.3 12,22.5 3,17.3 3,6.7" fill="#00599C"/><text x="12" y="15" font-family="sans-serif" font-weight="bold" font-size="8.5" fill="#FFF" text-anchor="middle">C++</text></svg>'''
NEOVIM_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><polygon points="4,4 9,2 9,22 4,20" fill="#57A143"/><polygon points="20,4 15,2 15,22 20,20" fill="#16B0ED"/><polygon points="4,4 9,2 20,20 15,22" fill="#88C649"/></svg>'''
GHOSTTY_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="4" fill="#1E2336" stroke="#00E5FF" stroke-width="1.5"/><path d="M7 9l4 3-4 3" fill="none" stroke="#00E5FF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/><line x1="13" y1="15" x2="17" y2="15" stroke="#00E5FF" stroke-width="2" stroke-linecap="round"/></svg>'''
DEVDOCS_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="3" fill="#2A75BB"/><text x="12" y="15.5" font-family="monospace" font-weight="bold" font-size="10" fill="#FFF" text-anchor="middle">&lt;/&gt;</text></svg>'''
CODEFORCES_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect x="3" y="9" width="4.5" height="11" rx="1" fill="#FBC02D"/><rect x="9.75" y="4" width="4.5" height="16" rx="1" fill="#1E88E5"/><rect x="16.5" y="12" width="4.5" height="8" rx="1" fill="#E53935"/></svg>'''
GMAIL_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#EA4335" d="M20 4H4c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4l-8 5-8-5V6l8 5 8-5v2z"/></svg>'''
YOUTUBE_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect x="2" y="5" width="20" height="14" rx="4" fill="#FF0000"/><polygon points="10,9 16,12 10,15" fill="#FFF"/></svg>'''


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
        "Open VS Code": ('open -a "Visual Studio Code" && /opt/homebrew/bin/aerospace workspace C', "chevron.left.forwardslash.chevron.right", "/Applications/Visual Studio Code.app"),
        "Open Cursor": ('open -a "Cursor" && /opt/homebrew/bin/aerospace workspace C', "curlybraces", "/Applications/Cursor.app"),
        "Open Obsidian": ('open -a "Obsidian" && /opt/homebrew/bin/aerospace workspace O', "book.closed", "/Applications/Obsidian.app"),
        "Open Spotify": ('open -a "Spotify" && /opt/homebrew/bin/aerospace workspace S', "music.note", "/Applications/Spotify.app"),
        "Open VLC": ('open -a "VLC" && /opt/homebrew/bin/aerospace workspace V', "play.tv", "/Applications/VLC.app"),
        "Open Books": ('open -a "Books" && /opt/homebrew/bin/aerospace workspace E', "books.vertical", "/System/Applications/Books.app"),
        "Open Phi": ('open -a "Phi" && /opt/homebrew/bin/aerospace workspace A', "safari", "/Applications/Helium.app"),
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

    # 3. Tiling & Spaces (AeroSpace) — split into Layouts (5) and Spaces (6)
    layouts = {
        "Toggle Fullscreen": ("/opt/homebrew/bin/aerospace fullscreen", "arrow.up.left.and.arrow.down.right"),
        "Tiles Layout": ("/opt/homebrew/bin/aerospace layout tiles", "square.grid.2x2"),
        "Float Tile": ("/opt/homebrew/bin/aerospace layout floating tiling", "macwindow.on.rectangle"),
        "Accordion Layout": ("/opt/homebrew/bin/aerospace layout accordion", "rectangle.stack"),
        "Balance Sizes": ("/opt/homebrew/bin/aerospace balance-sizes", "equal.square"),
    }
    spaces = {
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
        "Audio Wired": ("/Users/aaravshah2975/.local/bin/kando-switch-audio.sh wired", "cable.connector"),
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
    svg_map = {
        "Lazygit": GIT_SVG,
        "Neovim": NEOVIM_SVG,
    }
    for label, (cmd, _sym, bundle) in apps.items():
        all_apps[label] = make_app(label, cmd, icns_bundle=bundle, svg_src=GHOSTTY_SVG if label == "Open Ghostty" and not find_app_icns(bundle) else None)
        app_icons[label] = extract_app_icon_b64(bundle)
    for group in (terminal_tuis, layouts, spaces, audio_apps, sys_dev):
        for label, (cmd, _sym) in group.items():
            all_apps[label] = make_app(label, cmd, svg_src=svg_map.get(label))

    if not app_icons.get("Open Ghostty"):
        app_icons["Open Ghostty"] = svg_to_b64(GHOSTTY_SVG)

    # 6. Weblinks as .app launchers so Vorssaint renders embedded .icns + customIconData reliably
    browse_links = {
        "GitHub": ("https://github.com", "chevron.left.forwardslash.chevron.right", GITHUB_SVG),
        "Codeforces": ("https://codeforces.com", "chart.bar.fill", CODEFORCES_SVG),
        "Gmail": ("https://mail.google.com", "envelope", GMAIL_SVG),
        "YouTube": ("https://youtube.com", "play.rectangle", YOUTUBE_SVG),
    }
    doc_links = {
        "Rust Std": ("https://doc.rust-lang.org/std/", "gear", RUST_SVG),
        "Python 3": ("https://docs.python.org/3/", "terminal.fill", PYTHON_SVG),
        "Cpp Ref": ("https://en.cppreference.com/w/", "cpu", CPP_SVG),
        "DevDocs": ("https://devdocs.io", "book", DEVDOCS_SVG),
    }
    all_links = {}
    custom_icons = {
        "Lazygit": svg_to_b64(GIT_SVG),
        "Neovim": svg_to_b64(NEOVIM_SVG),
    }
    for label, (url, _sym, svg) in {**browse_links, **doc_links}.items():
        all_links[label] = make_app(label, f'open "{url}"', svg_src=svg)
        custom_icons[label] = svg_to_b64(svg)

    calc_icon = extract_app_icon_b64("/System/Applications/Calculator.app")
    vorssaint_icon = extract_app_icon_b64("/Applications/Vorssaint.app")

    with open(PLIST_PATH, "rb") as f:
        d = plistlib.load(f)

    profiles = [
        {
            "id": "2A09BC64-7239-4167-8CD2-E8A94B557DFA",
            "name": "Cockpit",
            "preset": "general",
            "color": "cyan",
            "shortcut": "control+shift:49",
            "trackpadTap": False,
            "mouseButton": "off",
            "items": [
                item("submenu", name="Apps", symbol="square.grid.2x2", children=[
                    item("file", all_apps[k], k, sym, custom_icon=app_icons.get(k))
                    for k, (_cmd, sym, _bundle) in apps.items()
                ]),
                item("submenu", name="Terminal", symbol="terminal", children=[
                    item("file", all_apps[k], k, sym, custom_icon=custom_icons.get(k)) for k, (_cmd, sym) in terminal_tuis.items()
                ] + [item("file", "/System/Applications/Calculator.app", "Calculator", "plus.forwardslash.minus", custom_icon=calc_icon)]),
                item("submenu", name="Layouts", symbol="rectangle.split.2x2", children=[
                    item("file", all_apps[k], k, sym) for k, (_cmd, sym) in layouts.items()
                ]),
                item("submenu", name="Spaces", symbol="squares.below.rectangle", children=[
                    item("file", all_apps[k], k, sym) for k, (_cmd, sym) in spaces.items()
                ]),
                item("submenu", name="Browse & Docs", symbol="globe", children=[
                    item("file", all_links[k], k, sym, custom_icon=custom_icons.get(k)) for k, (_url, sym, _svg) in {**browse_links, **doc_links}.items()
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
                    item("file", "/Applications/Vorssaint.app", "Vorssaint Settings", "gearshape", custom_icon=vorssaint_icon),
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
            "color": "cyan",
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
                    item("file", all_apps["Audio Wired"], "Wired", "cable.connector"),
                    item("file", all_apps["Audio Speakers"], "Speakers", "hifispeaker"),
                ]),
                item("submenu", name="System", symbol="power", children=[
                    item("quickToggle", "darkMode", "Dark Mode", "circle.lefthalf.filled"),
                    item("quickToggle", "lockScreen", "Lock Screen", "lock"),
                    item("quickToggle", "displayOff", "Display Off", "display"),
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
