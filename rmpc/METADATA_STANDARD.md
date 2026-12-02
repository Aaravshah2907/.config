# MPD / `rmpc` Audio Metadata Standard

This document defines the canonical ID3v2 / tag format used across `/Users/aaravshah2975/Documents/Personal/Yt-Music` and enforced by `~/yt_downloader`.

## Core Tag Fields

| Tag | Rule | Example |
| :--- | :--- | :--- |
| **`title`** | Clean track name only — no artist prefix or `(Official Video)` / `(Lyrics)` / `\| Series (OST)` suffixes; for covers, include original artist (`Song (Original Artist)`) | `Lasso The Moon`, `A Thousand Years (Christina Perri)` |
| **`artist`** | Primary / original performer (strip ` - Topic`, never use YouTube re-uploader channels); `"Cover Song"` for cover tracks so `Artists` stays uncluttered | `Ashe`, `Boney M`, `Cover Song` |
| **`album`** | Real release album (strip `(Full Album)`, `(Deluxe Edition)`, etc. and matching leading `Artist - `); series name for OSTs; `"Cover Song"` for covers; `"Singles"` otherwise | `Midnight Memories`, `Cover Song`, `Singles` |
| **`album_artist`** | Matches `artist` for single-artist albums; `"Cover Song"` for covers; `"Various Artists"` for compilations (`Singles`, anime OP/ED collections) | `Ashe`, `Cover Song`, `Various Artists` |
| **`track`** | Zero-padded 2-digit track number (`01`, `02`, ...) for ordered albums/playlists | `01` |
| **`composer`** | Cover artist (for `"Cover Song"` tracks) or composer when distinct | `Jada Facer ft. Kyson Facer` |
| **`genre`** | Category / mood (`Acoustic Cover`, `Soundtrack`, `Anime`, `Pop`, etc.) | `Soundtrack`, `Acoustic Cover` |
| **`comment`** | Personal reference note or YouTube source URL (`webpage_url`) | `https://www.youtube.com/watch?v=...` |
| **`date`** | 4-digit year (`YYYY`) or `YYYYMMDD` | `2026` |

## Filename Convention
- **Playlist / Album:** `%(playlist_title)s/%(playlist_index)03d - %(title)s.%(ext)s`
- **Single Track:** `%(title)s.%(ext)s`
- **Channel:** `%(channel)s/%(title)s.%(ext)s`

## Editing Rule
Always update tags losslessly with `ffmpeg -c copy -map_metadata 0` (preserving embedded square cover art and audio stream) and run `rmpc update` afterward so `mpd.db` refreshes.

## Lyrics (`.lrc`) Standard
Lyrics are stored in `/Users/aaravshah2975/Documents/Personal/mpd/lyrics/Yt-Music/...` (mirrored relative path) using a 4-tier pipeline:
1. **`lrclib.net` synced lyrics** — accepted only when `abs(lrclib_duration - video_duration) <= 2s`.
2. **YouTube official subtitles** (`.vtt`/`.srt` converted to `.lrc`, then cleaned up).
3. **YouTube auto-generated captions** (converted & deduplicated to `.lrc`, then cleaned up).
4. **`lrclib.net` plain lyrics** fallback.

Use `~/yt_downloader/sync_lyrics.py` (`--dry-run`, `--limit`) to backfill missing `.lrc` files for existing tracks in `Yt-Music`.
