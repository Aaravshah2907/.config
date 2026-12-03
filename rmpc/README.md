# rmpc configuration

`config.ron` configures rmpc's MPD connection, Cosmere theme, lyrics folder, keybindings, and list navigation. It enables hot reload so most configuration edits take effect without restarting rmpc.

## List navigation

Use `j` / `↓` to move down and `k` / `↑` to move up. With `wrap_navigation: true`, moving past the final row selects the first row, and moving above the first row selects the final row. `scrolloff` controls how many nearby rows stay visible around the selection; wrapping is handled by rmpc, not by MPD.

## Keybinding groups

- `global`: tabs, playback, volume, refresh, lyrics, and external commands.
- `navigation`: movement, selection, search, and list operations.
- `queue`: queue-specific playback, shuffle, jump, and deletion actions.

The `m` global binding loads a playlist matching the current song's genre. `L` runs the lyric synchronizer for the selected song. Local-file playback and Yazi shortcuts are documented in [the Yazi guide](../yazi/README.md).

## Related files

- `config.ron`: rmpc settings and keybindings.
- `themes/cosmere.ron`: color and layout theme.
- `METADATA_STANDARD.md`: metadata fields used by rmpc library views and playlist tooling.

To inspect the installed rmpc defaults, run `rmpc config`.
