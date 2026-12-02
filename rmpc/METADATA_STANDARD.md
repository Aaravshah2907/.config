# MPD / `rmpc` Audio Metadata Standard

This document defines the canonical ID3v2 / tag format used across `/Users/aaravshah2975/Documents/Personal/Yt-Music` and enforced by `~/yt_downloader`.

## Core Tag Fields

| Tag | Rule | Example |
| :--- | :--- | :--- |
| **`title`** | Clean track name only — no artist prefix, no `(Official Video)` / `(Lyrics)` / `(Official Visualizer)` / `\| Series (OST)` suffixes | `Lasso The Moon` |
| **`artist`** | Primary / original performer (strip ` - Topic`, never use YouTube re-uploader channels like `7clouds`, `Crunchyroll`, `Jamong`) | `Ashe`, `Boney M`, `Christina Perri` |
| **`album`** | Real release album (strip `(Full Album)`, `(Deluxe Edition)`, etc. and matching leading `Artist - `); series name for OSTs; `"Cover Song"` for covers; `"Singles"` otherwise | `Midnight Memories`, `Cover Song`, `Singles` |
| **`album_artist`** | Matches `artist` for single-artist albums; `"Various Artists"` for compilations (`Cover Song`, `Singles`, anime OP/ED collections) | `Ashe`, `Various Artists` |
| **`track`** | Zero-padded 2-digit track number (`01`, `02`, ...) for ordered albums/playlists | `01` |
| **`composer`** | Cover artist (for `"Cover Song"` tracks) or composer when distinct | `Jada Facer ft. Kyson Facer` |
| **`date`** | 4-digit year (`YYYY`) or `YYYYMMDD` | `2026` |

## Filename Convention
- **Playlist / Album:** `%(playlist_title)s/%(playlist_index)03d - %(title)s.%(ext)s`
- **Single Track:** `%(title)s.%(ext)s`
- **Channel:** `%(channel)s/%(title)s.%(ext)s`

## Editing Rule
Always update tags losslessly with `ffmpeg -c copy -map_metadata 0` (preserving embedded square cover art and audio stream) and run `rmpc update` afterward so `mpd.db` refreshes.
