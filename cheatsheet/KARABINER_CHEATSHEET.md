# Karabiner shortcuts in the cheatsheet

## Source of truth

`karabiner/karabiner.json` is the source of truth for Karabiner bindings.
`parse_configs.py` reads the active rule list and produces cheatsheet entries.
`shortcuts_cache.json` is a generated snapshot consumed by the shortcut window.

Capture sublayer entries are read from their actual `from` keys and `to` outputs.
This avoids stale labels such as “F13” when Karabiner now emits an ordinary
modified letter. The parser skips the `C` leader mapping itself; it lists only
actions whose condition is `hyper_sublayer_c = 1`. Old hard-coded Vorssaint
Capture rows were removed because they described former bindings, not the
current sequence that Karabiner sends.

## Refresh process

1. Edit and save `karabiner/karabiner.json` (or regenerate it with
   `node karabiner/generate_config.js`).
2. Refresh the Shortcut Hub using its **Refresh** action. This calls
   `parse_configs.build_all(force=True)` and rewrites `shortcuts_cache.json`.
3. Reopen the Shortcut Hub if it was already open.

For a terminal rebuild, run:

```sh
~/.config/cheatsheet/build-cheatsheet.sh
```

If the Karabiner JSON itself must first be regenerated from
`karabiner/generate_config.js`, use:

```sh
~/.config/cheatsheet/build-cheatsheet.sh --generate-karabiner
```

The script order is Karabiner generation (optional), shortcut cache parsing,
then HTML rendering. It does not open the Shortcut Hub.

## Why it drifted

- `karabiner/generate_config.js` generates Karabiner JSON; it does not generate
  cheatsheet descriptions.
- The parser previously maintained a second, hand-written list of Capture keys
  and labels, so edits to Karabiner did not update those descriptions.
- The normal cache read path returns `shortcuts_cache.json` without checking
  whether Karabiner changed. A forced refresh is required after editing rules.
- A full rebuild replaces the whole cache. Review any local cache edits before
  rebuilding if you keep manual changes in that generated file.
