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
# ZSH-ONLY: Oh-My-Zsh (commented out — kept for future use)
# =============================================================================
# To re-enable Oh-My-Zsh, uncomment the block below.
# NOTE: Also re-enable the Powerlevel10k block at the bottom.

# # Enable Powerlevel10k instant prompt (must be near the top)
# if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#   source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
# fi

# export ZSH="$HOME/.oh-my-zsh"
# ZSH_THEME="powerlevel10k/powerlevel10k"

# # Oh-My-Zsh settings
# # CASE_SENSITIVE="true"
# # HYPHEN_INSENSITIVE="true"
# # zstyle ':omz:update' mode disabled
# # zstyle ':omz:update' mode auto
# # zstyle ':omz:update' mode reminder
# # zstyle ':omz:update' frequency 13
# ENABLE_CORRECTION="true"

# plugins=(git zsh-autosuggestions zsh-syntax-highlighting web-search history dirhistory jsontools macos)

# source $ZSH/oh-my-zsh.sh

# # Unalias noisy web-search shortcuts (keep plugin active)
# unalias archive ask baidu bing brs bsg chatgpt claudeai ddg deepl \
#         dockerhub ducky ecosia gems github givero goodreads google \
#         gopkg grok image map news npmpkg packagist ppai qwant reddit \
#         rscrate rsdoc scholar sp stackoverflow wiki wolframalpha \
#         yahoo yandex youtube 2>/dev/null

# # Powerlevel10k config
# [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# =============================================================================
# ZSH-ONLY: Completion system
# compinit MUST be called before fzf-tab, and fzf-tab MUST be loaded before
# autosuggestions/syntax-highlighting (per fzf-tab README requirements).
# =============================================================================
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

# Autosuggestion style — use Stormfather Slate to match Cosmere theme
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#607D8B"

# Accept suggestion with → arrow.
# Ghostty's terminfo reports kcuf1=\EOC (^[OC) for the right arrow key.
# We bind both sequences so autosuggestion accept works regardless of
# whether the terminal sends SS3 (^[O…) or CSI (^[[…) arrow codes.
bindkey '^[OC' autosuggest-accept # Ghostty / SS3 right arrow (primary)
bindkey '^[[C' autosuggest-accept # CSI right arrow (fallback)

# =============================================================================
# ZSH-ONLY: Starship prompt
# =============================================================================
eval "$(starship init zsh)"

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
eval "$(atuin init zsh)"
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

# ==============
# Adding Autocompletion scripts
# ==============
fpath=(~/.config/shell/completions $fpath)
autoload -Uz compinit && compinit
