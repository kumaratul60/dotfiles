#!/usr/bin/env zsh
# ==============================================================================
# brew-update.sh — Preview, update, upgrade, clean up, and check Homebrew
# Usage:
#   ./brew-update.sh            # Full run (preview, update, upgrade, clean, doctor)
#   ./brew-update.sh --dry-run  # Preview only (no upgrades or deletions)
# ==============================================================================
set -euo pipefail

dry_run=0
case "${1:-}" in
  "")
    ;;
  --dry-run|-n)
    dry_run=1
    ;;
  --help|-h)
    echo "Usage: $(basename "$0") [--dry-run|-n]"
    exit 0
    ;;
  *)
    echo "Unknown option: $1" >&2
    echo "Usage: $(basename "$0") [--dry-run|-n]" >&2
    exit 1
    ;;
esac

if (( ! $+commands[brew] )); then
  echo "ERROR: Homebrew is not installed or not in PATH." >&2
  exit 1
fi

echo "=== 1. Preview removable formulae & cache ==="
brew autoremove --dry-run
brew cleanup --dry-run

if (( dry_run )); then
  echo "=== 2. Check outdated packages (dry run) ==="
  brew outdated || true
  brew outdated --cask || true

  echo "=== 3. Health check ==="
  brew doctor || echo "Note: brew doctor reported warnings above."
  echo "Dry run complete — no changes were made."
  exit 0
fi

echo "=== 2. Update Homebrew & package definitions ==="
brew update

echo "=== 3. Upgrade formulae ==="
brew upgrade

echo "=== 4. Upgrade casks ==="
brew upgrade --cask

echo "=== 5. Remove unused dependencies & old downloads ==="
brew autoremove
brew cleanup

echo "=== 6. Health check ==="
brew doctor || echo "Note: brew doctor reported warnings above."

echo "Done. If zsh was upgraded, run 'exec zsh' (and restart long-running multiplexers like 'herdr server' when convenient)."
