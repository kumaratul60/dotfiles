# Dotfiles

Central workspace for reviewing, editing, and maintaining shell configuration files.

## Structure

```text
dotfiles/
├── README.md          # Usage and maintenance guide
├── MAC_SETUP.md       # Quick fresh-Mac bootstrap & Homebrew maintenance guide
├── .gitignore         # Ignores backups, caches, and secrets
├── link.sh            # Symlinks tracked configs into $HOME (with automatic backup)
├── verify.sh          # Syntax, symlink, completion, and stale-FPATH health checks
├── brew-update.sh     # Homebrew preview, update, upgrade, cleanup, and doctor script
├── templates/         # Reference-only configs (gitconfig, gitignore, ssh, zsh helpers)
└── zsh/
    ├── .zprofile      # Login shell setup (Homebrew, PATH, unexported FPATH)
    ├── .zshrc         # Interactive shell setup (OMZ, completions, tools, aliases)
    └── .p10k.zsh      # Powerlevel10k prompt theme configuration
```

## How It Works

Each file in `zsh/` is symlinked into `$HOME`:

- `~/.zprofile` → `~/projects/dotfiles/zsh/.zprofile`
- `~/.zshrc` → `~/projects/dotfiles/zsh/.zshrc`
- `~/.p10k.zsh` → `~/projects/dotfiles/zsh/.p10k.zsh`

Editing either the file in this folder or `~/.zshrc` updates the same file.

## Common Commands

```zsh
# Apply/repair symlinks (backs up existing real files to .backups/<timestamp>/)
./link.sh

# Verify symlinks, syntax, completions, duplicate PATH/fpath, and stale-FPATH recovery
./verify.sh

# Quick shortcuts available in Zsh (work from any directory)
zshverify   # Run verify.sh health checks from anywhere
zshlink     # Run link.sh to apply/repair symlinks from anywhere
dotfiles    # Jump to ~/projects/dotfiles
zshconfig   # Edit ~/.zshrc in $EDITOR (vim)
zprofile    # Edit ~/.zprofile in $EDITOR (vim)
reload      # Full shell restart (`exec zsh`) — recommended after edits
c           # Clear screen
```

## Reloading, Restarting & Editing

```zsh
# Full clean restart (preferred — avoids duplicate hooks or stale state)
exec zsh          # same as: reload

# Quick reload in the current shell (minor alias/option tweaks only)
source ~/.zshrc

# Re-read login environment too (e.g. after editing .zprofile)
source ~/.zprofile

# Edit with nano (default $EDITOR is vim)
nano ~/.zshrc
nano ~/.zprofile

# Syntax-check before restarting
zsh -n ~/.zshrc ~/.zprofile
```

## Mac Setup & Homebrew Maintenance

See [`MAC_SETUP.md`](MAC_SETUP.md) for the quick fresh-Mac bootstrap guide (Homebrew, core packages, Oh My Zsh, Powerlevel10k, and plugins).

```zsh
# Preview removable Homebrew deps/cache, outdated packages, and run brew doctor
./brew-update.sh --dry-run

# Run full preview, update, upgrade (formulae & casks), autoremove, cleanup, and doctor
./brew-update.sh
```

## Adding New Configs Later

1. Copy the config into a matching subfolder (for example `zsh/`, `vim/`, or `git/`).
2. Add a `"repo/path:$HOME/target"` line to the `links=(...)` array in `link.sh`.
3. Run `./link.sh` and `./verify.sh`.

## Notes

- **Secrets**: Never store API keys or tokens in tracked files. Put local overrides in `~/.zshrc.local` if needed (already ignored by `.gitignore`).
- **Powerlevel10k**: If you re-run `p10k configure` and it overwrites the symlink with a regular file, move it back to `zsh/.p10k.zsh` and run `./link.sh`.
- **Version control**: This folder is ready for Git — run `git init` manually whenever you want to track history.
