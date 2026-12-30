# =============================================================================
# ~/.zshrc
# Aarav's Zsh config — refactored 2026-07-09
# Shared config lives in ~/.config/shell/
# =============================================================================

# --- Greeting (Radiant profile: iTerm2 + Ghostty) ---
if [[ "$ITERM_PROFILE" == "Radiant" ]] || [[ "$TERM_PROGRAM" == "ghostty" ]]; then
    clear
    echo -e "\n \e[96m▬▬ι═══════>  ✨  \e[1mLife before Death, Radiant!!\e[0m \n"
fi

# --- SSH Intrusion Alert ---
# Fires only when this shell is an SSH session, not a local one
if [[ -n "$SSH_CLIENT" ]] || [[ -n "$SSH_TTY" ]]; then
    _SSH_IP=$(echo "$SSH_CLIENT" | awk '{print $1}')
    source ~/.config/shell/functions.sh
    alert "🚨 SSH Login Detected on Aarav's Mac from IP: ${_SSH_IP:-unknown}. If this wasn't you, act immediately!" &
fi

# --- Nudge if .zshrc is newer than .bashrc ---
#if [[ ~/.zshrc -nt ~/.bashrc ]]; then
#  echo -e "\e[33m⚠️  Reminder: .zshrc is newer than .bashrc. Sync your backup shell!\e[0m"
#fi

# =============================================================================
# SHARED CONFIG
# =============================================================================
source ~/.config/shell/paths.sh
source ~/.config/shell/aliases.sh
source ~/.config/shell/tools.sh
source ~/.config/shell/functions.sh

# =============================================================================
# ZSH-ONLY: Completion system
# fpath and compinit MUST run before fzf-tab, and fzf-tab MUST load before
# autosuggestions/syntax-highlighting (per fzf-tab README requirements).
# =============================================================================
fpath=(~/.config/shell/completions $fpath)
autoload -Uz compinit

# Only regenerate the completion cache once per day for faster startup
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
    compinit
else
    compinit -C # -C skips the security check for speed
fi

# =============================================================================
# ZSH-ONLY: Fuzzy Tab Completion (fzf-tab)
# Must be loaded AFTER compinit, but BEFORE autosuggestions/syntax-highlighting
# =============================================================================
[[ -f ~/.config/shell/fzf-tab/fzf-tab.plugin.zsh ]] && source ~/.config/shell/fzf-tab/fzf-tab.plugin.zsh

# =============================================================================
# ZSH-ONLY: Plugins (sourced directly — no OMZ required)
# These live in ~/.oh-my-zsh/custom/plugins/ but work standalone
# =============================================================================

# Fish-style autosuggestions (grey ghost text as you type)
[[ -f ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
    source ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Syntax highlighting (must be sourced LAST among plugins)
[[ -f ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
    source ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Autosuggestion style — supplied by theme-format/shell.sh (fallback slate)
: "${ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE:=fg=#7E9BB8}"

# Accept suggestion with → arrow.
# Ghostty's terminfo reports kcuf1=\EOC (^[OC) for the right arrow key.
# We bind both sequences so autosuggestion accept works regardless of
# whether the terminal sends SS3 (^[O…) or CSI (^[[…) arrow codes.
bindkey '^[OC' autosuggest-accept # Ghostty / SS3 right arrow (primary)
bindkey '^[[C' autosuggest-accept # CSI right arrow (fallback)

# =============================================================================
# ZSH-ONLY: Starship prompt
# =============================================================================
[[ -n "$NVIM" ]] && export STARSHIP_CONFIG="$HOME/.config/starship-nvim.toml"
eval "$(starship init zsh)"

# Transient prompt: collapse past prompts to a minimal chevron on Enter
_STARSHIP_FULL_PROMPT="$PROMPT"
_STARSHIP_FULL_RPROMPT="${RPROMPT:-}"
_starship_restore_prompt() {
    PROMPT="$_STARSHIP_FULL_PROMPT"
    RPROMPT="$_STARSHIP_FULL_RPROMPT"
}
precmd_functions+=(_starship_restore_prompt)
zle-line-finish() {
    PROMPT='%F{green}❯%f '
    RPROMPT=''
    zle reset-prompt
}
zle -N zle-line-finish

# Multiline continuation prompt (Level 2 icon-led indentation)
PROMPT2='$(starship prompt --continuation)'
PS2="$PROMPT2"

# =============================================================================
# ZSH-ONLY: eza with tree (override the shared alias)
# =============================================================================
alias ls='eza -a --no-time --long --git --icons=always --group-directories-first --no-user --no-permissions --no-filesize --tree -L 2'

# =============================================================================
# ZSH-ONLY: Global aliases (zsh-specific)
# =============================================================================
alias -g C='| pbcopy'
alias -g logOutput='> ~/Documents/whatHappened.txt'

# =============================================================================
# ZSH-ONLY: FZF
# =============================================================================
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# =============================================================================
# ZSH-ONLY: Zoxide
# =============================================================================
eval "$(zoxide init zsh)"

# =============================================================================
# ZSH-ONLY: NVM
# =============================================================================
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# =============================================================================
# ZSH-ONLY: Knowledge base — history capture uses zsh's fc
# =============================================================================
kb() {
    local core="$HOME/.local/bin/kb-core"
    if [[ "$1" == "add" ]]; then
        local header="$2"
        local n="${3:-1}"
        fc -ln -$n | "$core" __add_stdin "$header"
        return $?
    fi
    "$core" "$@"
}

# Interactive kb: fuzzy search and insert into prompt
kbi() {
    local s
    s="$(kb search)" || return 1
    print -z -- "$s"
}

# =============================================================================
# ZSH-ONLY: Terminal title (chpwd hook)
# =============================================================================
function chpwd() {
    print -Pn "\e]2;💠 Radiant: %j [%~]\a"
}
chpwd # Set title on shell start

# =============================================================================
# ZSH-ONLY: Atuin (history) — must be near end
# =============================================================================
eval "$(atuin init zsh --disable-up-arrow)"
# Keep up-arrow as native history (not Atuin)
bindkey '^[[A' up-line-or-history
bindkey '^[OA' up-line-or-history

# =============================================================================
# ZSH-ONLY: iTerm2 shell integration
# =============================================================================
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# =============================================================================
# direnv — automatic environment switching per project directory
# =============================================================================
eval "$(direnv hook zsh)"

# =============================================================================
# ZSH-ONLY: Auto-sync open shells when theme-switch changes active theme
# =============================================================================
autoload -Uz add-zsh-hook
_theme_format_sync() {
    local cur_file="$HOME/.local/share/theme-format/current"
    local sh_file="$HOME/.local/share/theme-format/shell.sh"
    [[ -r "$cur_file" && -r "$sh_file" ]] || return 0
    local cur
    cur="$(<"$cur_file")"
    if [[ "$cur" != "$THEME_FORMAT_ID" ]]; then
        source "$sh_file"
    fi
}
add-zsh-hook precmd _theme_format_sync

# =============================================================================
# ZSH-ONLY: Neovim (tabnv) OSC 7 (cwd) & OSC 133 (command status) integration
# =============================================================================
if [[ -n "$NVIM" ]]; then
    _tabnv_osc7() { printf '\e]7;file://%s%s\a' "${HOST:-localhost}" "$PWD"; }
    _tabnv_osc133_precmd() {
        local st=$?
        printf '\e]133;D;%d\a\e]133;A\a' "$st"
        _tabnv_osc7
    }
    _tabnv_osc133_preexec() { printf '\e]133;C\a'; }
    add-zsh-hook chpwd _tabnv_osc7
    add-zsh-hook precmd _tabnv_osc133_precmd
    add-zsh-hook preexec _tabnv_osc133_preexec
fi
