# Yazi Configuration

## Overview
Yazi is a blazing fast terminal file manager written in Rust. This configuration customizes its appearance, plugins, and keybindings to provide a seamless productivity experience.

## Usage
Run `yazi` from the terminal to launch the file manager. Use the defined keybindings in `keymap.toml` to navigate, preview, and open files. Install plugins via `ya pack -i` as described in the plugins section.


My custom configuration for [Yazi](https://github.com/sxyazi/yazi), a blazing fast terminal file manager written in Rust.

## Features

- **Cosmere Theme**: Immersive styling using a custom `cosmere` flavor — drawn from Brandon Sanderson's Roshar (Stormlight), Scadrial (Mistborn), and Spren color palettes.
- **`rmpc` / MPD Integration**: Custom opener rules (`scripts/rmpc_play.sh`) and `m *` keybindings to play, queue, control, or load local audio files (`.mp3`, `.opus`, `.m4a`, `.flac`, etc.) and `.m3u` playlists directly in `rmpc`, plus `m c` to re-download cover art via `pyytdl --redownload-cover`.
- **Enhanced Previews**: Rich file previews for images, videos, audio, and git repositories directly in the terminal.
- **Custom Keybindings**: Highly customized `keymap.toml` for efficient navigation and file manipulation.

## Plugins Used

- `chmod`
- `simple-tag`
- `preview-git`
- `spot` / `spot-audio` / `spot-video`

## Requirements

- `yazi` (The file manager itself)
- `ya` (Yazi's command-line tool for package management)
- `ffmpegthumbnailer` / `ffmpeg` (For video previews)
- `imagemagick` / `chafa` (For image previews, depending on terminal support)
- `poppler` (For PDF previews)
- `exiftool` (For media info)

You can install the core tools via Homebrew:
```bash
brew install yazi ffmpegthumbnailer imagemagick poppler exiftool
```

## Installation

1. Copy this directory to `~/.config/yazi/`.
2. Install the defined plugins and flavors using the `ya` package manager:
   ```bash
   ya pack -i
   ```

## Integrations

- **VLC**: Video files (`.mp4`, `.mkv`) are configured to open in VLC via macOS `open -a "VLC"`.
- **`rmpc` / MPD**: Pressing enter on an audio file or `.m3u` playlist hands off playback to `rmpc` via `scripts/rmpc_play.sh` (and triggers Sketchybar `media_change`). Use `m q` to open `rmpc`, `m a a` / `m +` to queue, `m R` to replace queue, `m p`/`n`/`b`/`r` for playback/loop controls, and `m c` to re-download cover art with `pyytdl`.
