#!/usr/bin/env zsh
# ==============================================================================
# link.sh — Symlink dotfiles from this project into $HOME
# Safe and idempotent: backs up existing non-symlink files before replacing.
# ==============================================================================
set -euo pipefail

DOTFILES_DIR="${0:A:h}"
BACKUP_DIR="$DOTFILES_DIR/.backups/$(date +%Y%m%d-%H%M%S)"
backed_up=0

# List of "repo-relative-path:target-in-HOME" mappings
links=(
  "zsh/.zprofile:$HOME/.zprofile"
  "zsh/.zshrc:$HOME/.zshrc"
  "zsh/.p10k.zsh:$HOME/.p10k.zsh"
)

for entry in "${links[@]}"; do
  src="$DOTFILES_DIR/${entry%%:*}"
  dest="${entry#*:}"

  if [[ ! -e "$src" ]]; then
    echo "SKIP (missing source): $src" >&2
    continue
  fi

  # Already linked to the exact target
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "OK (already linked): $dest -> $src"
    continue
  fi

  # Back up real files or symlinks pointing elsewhere
  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
    backed_up=1
    echo "BACKUP: $dest -> $BACKUP_DIR/$(basename "$dest")"
  fi

  ln -s "$src" "$dest"
  echo "LINKED: $dest -> $src"
done

if (( backed_up )); then
  echo "Backups saved in: $BACKUP_DIR"
fi
