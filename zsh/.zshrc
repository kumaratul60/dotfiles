# ==============================================================================
# ~/.zshrc — Interactive Zsh configuration
# Structured to avoid duplicating Oh My Zsh defaults (history, auto_cd, keybindings,
# menu select, and substring matching are already provided by OMZ lib/*).
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Powerlevel10k Instant Prompt (MUST stay at the very top)
# ------------------------------------------------------------------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ------------------------------------------------------------------------------
# 2. Core Environment & Oh My Zsh Options (must be set before sourcing OMZ)
# ------------------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

COMPLETION_WAITING_DOTS="true"
# Set to "false" if you prefer not to be prompted about command typos
ENABLE_CORRECTION="true"

# Style for zsh-autosuggestions (subtle gray)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'

# Default editor (switch to 'nvim' if you install Neovim)
export EDITOR='vim'
export VISUAL="$EDITOR"

# Custom Ollama endpoint (default Ollama port is 11434; keep if intentional)
export OLLAMA_HOST="http://127.0.0.1:11435"

# ------------------------------------------------------------------------------
# 3. Function Path (fpath) Hygiene & Extra Completions
# ------------------------------------------------------------------------------
# Never export FPATH, drop missing directories (e.g. after Homebrew upgrades),
# keep Homebrew's unversioned functions symlink, and load zsh-completions/src
# BEFORE Oh My Zsh runs compinit so all 170+ completions register on fresh shells.
typeset +x FPATH
typeset -U fpath
fpath=(${^fpath}(N-/))
if [[ -d /opt/homebrew/share/zsh/functions ]]; then
  fpath+=(/opt/homebrew/share/zsh/functions)
fi
if [[ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src" ]]; then
  fpath+=("${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src")
fi

# ------------------------------------------------------------------------------
# 4. Oh My Zsh Plugins & Load
# ------------------------------------------------------------------------------
# Note:
# - zsh-completions/src is added to fpath above (do not list it here)
# - fzf plugin runs `fzf --zsh` (no separate ~/.fzf.zsh needed)
# - zoxide and zsh-syntax-highlighting are initialized below
plugins=(
  git
  zsh-autosuggestions
  fzf
)

source "$ZSH/oh-my-zsh.sh"

# ------------------------------------------------------------------------------
# 5. History & Directory Additions (extends OMZ defaults without duplicating)
# ------------------------------------------------------------------------------
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS   # Keep only the most recent copy of duplicate commands
setopt HIST_REDUCE_BLANKS     # Strip superfluous whitespace before saving
setopt PUSHD_SILENT           # Don't print the directory stack after pushd/cd

# ------------------------------------------------------------------------------
# 6. Completion UX Additions (menu select & matcher-list already set by OMZ)
# ------------------------------------------------------------------------------
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# ------------------------------------------------------------------------------
# 7. Tool Integrations
# ------------------------------------------------------------------------------
# fzf: use ripgrep (ignores .git, includes dotfiles) and clean inline layout
if (( $+commands[rg] )); then
  export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'

# zoxide: smart directory jumper (`z <dir>`, `zi` for interactive picker)
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# fnm: opt-in automatic Node version switching (enable after running `fnm install <ver>`)
# if (( $+commands[fnm] )); then
#   eval "$(fnm env --use-on-cd --shell zsh)"
# fi

# ------------------------------------------------------------------------------
# 8. Convenience Aliases (OMZ already provides .., ..., md, rd, d, l, ll, la)
# ------------------------------------------------------------------------------
alias zshconfig='${EDITOR:-vim} ~/.zshrc'   # Or run: nano ~/.zshrc
alias zprofile='${EDITOR:-vim} ~/.zprofile' # Or run: nano ~/.zprofile
alias zshverify='"$HOME/projects/dotfiles/verify.sh"' # Run health checks from any directory
alias zshlink='"$HOME/projects/dotfiles/link.sh"'     # Apply/repair symlinks from any directory
alias dotfiles='cd "$HOME/projects/dotfiles"'
alias reload='exec zsh'                     # Full clean restart (preferred over `source ~/.zshrc`)
alias c='clear'

# ------------------------------------------------------------------------------
# 9. Powerlevel10k Prompt Config
# ------------------------------------------------------------------------------
# Transient prompt is configured inside ~/.p10k.zsh (POWERLEVEL9K_TRANSIENT_PROMPT)
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ------------------------------------------------------------------------------
# 10. Final Hygiene & Syntax Highlighting (MUST stay at the very bottom)
# ------------------------------------------------------------------------------
typeset -U path fpath
if [[ -r "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
