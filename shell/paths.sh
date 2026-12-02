# =============================================================================
# ~/.config/shell/paths.sh
# Shared PATH exports — sourced by both .zshrc and .bashrc
# Compatible with: bash & zsh
# =============================================================================

# Homebrew
if [ -d "/opt/homebrew/bin" ]; then
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
fi

# Prefer Homebrew Python 3.15 for unversioned Python commands.
if [ -x "/opt/homebrew/bin/python3.15" ]; then
  export PATH="/opt/homebrew/opt/python@3.15/libexec/bin:/opt/homebrew/bin:$PATH"
fi

# Cargo / Rust
if [ -d "$HOME/.cargo/bin" ]; then
  export PATH="$HOME/.cargo/bin:$PATH"
fi

# Standard local bins
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/bin:/usr/local/bin:$PATH"

# Spicetify
export PATH="$PATH:$HOME/.spicetify"

# Antigravity CLI
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# Antigravity IDE
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"

# Knowledge Base scripts
export PATH="$HOME/.local/bin/cpkb:$PATH"

# Physics KB scripts
export PATH="$PATH:$HOME/Documents/Physics-KB/scripts"

# Tuxedo Todo
export TODO_DIR="$HOME/.tuxedo-todo"
export TODO_FILE="$HOME/.tuxedo-todo/todo.txt"
export DONE_FILE="$HOME/.tuxedo-todo/done.txt"

