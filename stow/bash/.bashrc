# =============================================================================
# ~/.bashrc
# Aarav's Bash config — refactored 2026-07-09
# Shared config lives in ~/.config/shell/
# =============================================================================

# Suppress macOS "bash is deprecated" warning
export BASH_SILENCE_DEPRECATION_WARNING=1

# --- Greeting (Radiant profile) ---
if [[ "$ITERM_PROFILE" == "Radiant" ]]; then
    clear
    printf "\n \033[96m▬▬ι═══════>  ✨  \033[1mLife before Death, Radiant!!\033[0m \n\n"
fi

# =============================================================================
# SHARED CONFIG
# =============================================================================
source ~/.config/shell/paths.sh
source ~/.config/shell/aliases.sh
source ~/.config/shell/tools.sh
source ~/.config/shell/functions.sh

# =============================================================================
# BASH-ONLY: Terminal title via PROMPT_COMMAND
# =============================================================================
set_terminal_title() {
    echo -ne "\033]2;💠 Radiant: Bash [${PWD/#$HOME/~}]\007"
}

if [[ -z "$PROMPT_COMMAND" ]]; then
    PROMPT_COMMAND="set_terminal_title"
else
    PROMPT_COMMAND="set_terminal_title; ${PROMPT_COMMAND%;}"
fi

# =============================================================================
# BASH-ONLY: Starship prompt & Multiline Continuation
# =============================================================================
eval "$(starship init bash)"
PS2='$(starship prompt --continuation)'

# =============================================================================
# BASH-ONLY: Zoxide
# =============================================================================
eval "$(zoxide init bash)"

# =============================================================================
# BASH-ONLY: FZF
# =============================================================================
[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# =============================================================================
# BASH-ONLY: Knowledge base — history capture uses bash's history
# =============================================================================
kb() {
    local core="$HOME/.local/bin/kb-core"
    if [[ "$1" == "add" ]]; then
        local header="$2"
        local n="${3:-1}"
        history "$n" | sed 's/^[ ]*[0-9]*[ ]*//' | "$core" __add_stdin "$header"
        return $?
    fi
    "$core" "$@"
}

# =============================================================================
# BASH-ONLY: Atuin (history) — must be near end
# =============================================================================
eval "$(atuin init bash --disable-up-arrow)"
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

# =============================================================================
# BASH-ONLY: iTerm2 shell integration
# =============================================================================
test -e "${HOME}/.iterm2_shell_integration.bash" && source "${HOME}/.iterm2_shell_integration.bash"
. "$HOME/.cargo/env"

# =====
# AutoComp
# =====
[ -f ~/.config/shell/completions/walnut.bash ] && source ~/.config/shell/completions/walnut.bash
