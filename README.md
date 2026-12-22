# 🌌 Dotfiles

A collection of configuration files and scripts for my macOS setup, featuring Cosmere-themed styling, tiling window management, status bar, editor, and shell configs.

## 🌟 Highlights

*   **[AeroSpace](./aerospace/aerospace.toml):** Tiling window management for macOS with workspace routing and auto-spiral layouts.
*   **[Sketchybar](./sketchybar/README.md):** Minimalist, hover-enabled status bar with combined RAM & Disk monitor, Bluetooth peek-and-pin, system stats, and icons.
*   **[Starship](./starship.toml):** Modern Cosmere capsule prompt using a named `[palettes.cosmere]` theme, native toolchain modules, Git metrics, and cached weather.
*   **[Stow](./stow/README.md):** GNU Stow packages for home-directory dotfiles (`zsh`, `bash`, `git`, `tmux`, `nano`, `stow`).
*   **[Neovim](./nvim/):** Custom Neovim setup with Cosmere theming, Themery picker, `nvim-tree`, Yazi, `render-markdown.nvim`, `obsidian.nvim`, and native `vim.lsp.config`.
*   **[Yazi](./yazi/README.md):** Terminal file manager integrated with `rmpc`/MPD playback and a Cosmere flavor.
*   **[Radiant Player](./radiant-player/README.md):** Terminal hybrid music player and dashboard integrating Spotify and local MPV playback.

## 🛠️ Components

| Component | Description |
| :--- | :--- |
| [`aerospace/`](./aerospace/) | Tiling window manager configuration and layout scripts. |
| [`sketchybar/`](./sketchybar/) | Custom macOS menu bar replacement. |
| [`starship.toml`](./starship.toml) | Cosmere capsule shell prompt. |
| [`stow/`](./stow/) | GNU Stow packages for home-directory dotfiles (`~`). |
| [`nvim/`](./nvim/) | Neovim configuration (`vim.lsp.config`, plugins, themes, code runner). |
| [`shell/`](./shell/) | Shared shell paths, aliases, functions, and completions. |
| [`tmux/`](./tmux/) | Tmux configuration and cheatsheet. |
| [`yazi/`](./yazi/) | Terminal file manager with custom music integrations and Cosmere icons. |
| [`walnut/`](./walnut/) | Personal finance CLI/TUI configuration. |
| [`ghostty/`](./ghostty/) | Ghostty terminal configuration. |
| [`iterm2/`](./iterm2/) | iTerm2 terminal configuration. |
| [`radiant-player/`](./radiant-player/) | Terminal music dashboard, Spotify/MPV integration. |
| [`spicetify/`](./spicetify/) | Spotify client customization. |

## 🚀 Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/Aaravshah2907/.config.git ~/.config
    ```

2.  **Link home-directory dotfiles with Stow:**
    See [stow/README.md](./stow/README.md) for details:
    ```bash
    brew install stow
    stow -d ~/.config/stow -t ~ stow zsh bash git tmux nano
    ```

3.  **Explore component configs:**
    Check each directory's `README.md` (e.g., Radiant Player, Sketchybar, Yazi, Stow) for specific setup notes.
