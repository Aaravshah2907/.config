# GNU Stow Dotfiles

Home-directory dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) (`>= 2.4`, installed via `brew install stow`).

## Layout

| Package | Symlinked to `~` |
| :--- | :--- |
| `stow` | `.stowrc` (`--dir=~/.config/stow`, `--target=~`) |
| `zsh` | `.zshrc`, `.zprofile`, `.zshenv`, `.p10k.zsh` |
| `bash` | `.bashrc`, `.bash_profile`, `.profile` |
| `git` | `.gitconfig`, `.gitignore_global` |
| `tmux` | `.tmux.conf` |
| `nano` | `.nanorc` |

Everything else under `~/.config/` stays directly tracked in the parent repo (`~/.config`) without extra symlinks.

## Common Commands

Because `~/.stowrc` sets `--dir` and `--target`, these work from any directory:

```bash
# Restow after adding or removing files in a package
stow -R zsh

# Dry-run before making changes
stow -n -v <pkg>

# Unstow a package
stow -D <pkg>

# Add a new package
mkdir -p ~/.config/stow/<pkg>
mv ~/.<file> ~/.config/stow/<pkg>/
stow <pkg>
```

> Override defaults for any unrelated Stow directory with `-d DIR -t TARGET`.

## Fresh Mac Setup

```bash
brew install stow
git clone https://github.com/Aaravshah2907/.config.git ~/.config

# Back up or remove any conflicting default dotfiles in ~ first
stow -d ~/.config/stow -t ~ stow zsh bash git tmux nano
```

## Notes

- Some tools rewrite dotfiles atomically (e.g. `sed -i` or installers), which can replace a symlink with a regular file. Check `ls -la ~/<file>` and `git diff`, reconcile changes, then run `stow -R <pkg>`.
- Never commit tokens or secrets into stowed files; keep credentials in separate untracked files.
