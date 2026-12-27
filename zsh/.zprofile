# ==============================================================================
# ~/.zprofile — Login shell environment (runs once per login session)
# Keep PATH and Homebrew setup here so interactive subshells stay lean.
# ==============================================================================

# Homebrew environment (sets HOMEBREW_PREFIX, PATH, MANPATH, INFOPATH, and fpath)
eval "$(/opt/homebrew/bin/brew shellenv)"

# Do not export FPATH so child shells never inherit stale Cellar paths after zsh upgrades
typeset +x FPATH

# User-installed CLI directories (prepended ahead of system defaults)
path=(
  "$HOME/.local/bin"
  "$HOME/.npm-global/bin"
  "$HOME/.antigravity-ide/antigravity-ide/bin"
  $path
)

# Appended CLI directories (lower priority)
path+=(
  "$HOME/.lmstudio/bin"
)

# Keep PATH entries unique while preserving priority order
typeset -U path
export PATH
