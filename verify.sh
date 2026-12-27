#!/usr/bin/env zsh
# ==============================================================================
# verify.sh — Syntax & runtime health check for the zsh configuration
# ==============================================================================
set -euo pipefail

DOTFILES_DIR="${0:A:h}"

echo "=== 1. Symlink check ==="
for file in .zprofile .zshrc .p10k.zsh; do
  target="$HOME/$file"
  expected="$DOTFILES_DIR/zsh/$file"
  if [[ -L "$target" && "$(readlink "$target")" == "$expected" ]]; then
    echo "OK: $target -> $expected"
  else
    echo "FAIL: $target is not linked to $expected" >&2
    exit 1
  fi
done

echo "=== 2. Syntax check ==="
zsh -n "$DOTFILES_DIR/zsh/.zprofile" "$DOTFILES_DIR/zsh/.zshrc" "$DOTFILES_DIR/zsh/.p10k.zsh"
echo "OK: all files parse cleanly"

echo "=== 3. Clean login + interactive shell check ==="
env -i HOME="$HOME" USER="$USER" LOGNAME="$USER" TERM="${TERM:-xterm-256color}" \
  /opt/homebrew/bin/zsh -l -i -c '
    autoload -Uz vcs_info && vcs_info
    echo "vcs_info:        OK"
    echo "FPATH exported:  $(typeset -p FPATH | grep -q -- "-x" && echo YES || echo NO)"
    echo "path duplicates: $(print -l $path | sort | uniq -d | wc -l | tr -d " ")"
    echo "fpath dupes:     $(print -l $fpath | sort | uniq -d | wc -l | tr -d " ")"
    echo "EDITOR:          ${EDITOR:-unset}"
    echo "HIST/SAVEHIST:   $HISTSIZE / $SAVEHIST"
    echo "TRANSIENT:       $POWERLEVEL9K_TRANSIENT_PROMPT"
    echo "comp _age:       ${+_comps[age]}"
    echo "comp _rg:        ${+_comps[rg]}"
    echo "comp _zoxide:    ${+_comps[zoxide]}"
    echo "syntax-hl:       ${+functions[_zsh_highlight]}"
    echo "autosuggest:     ${+functions[_zsh_autosuggest_start]}"
    echo "fzf widget:      ${+widgets[fzf-history-widget]}"
    echo "zoxide fn:       ${+functions[z]}"
  '

echo "=== 4. Stale FPATH recovery check ==="
env -i HOME="$HOME" USER="$USER" LOGNAME="$USER" TERM="${TERM:-xterm-256color}" \
  FPATH="/opt/homebrew/share/zsh/site-functions:/opt/homebrew/Cellar/zsh/5.9.2/share/zsh/functions" \
  /opt/homebrew/bin/zsh -l -i -c '
    autoload -Uz vcs_info && vcs_info
    [[ ${fpath[(I)*5.9.2*]} -eq 0 ]] && echo "OK: stale 5.9.2 path removed and vcs_info works" || {
      echo "FAIL: stale 5.9.2 path survived" >&2
      exit 1
    }
  '
