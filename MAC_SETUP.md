# Quick Mac Setup & Reference Guide

Copy-paste reference for bootstrapping a fresh Mac, maintaining Homebrew, and picking optional Senior Staff Architect / AI Engineer DX tools.

> **Reference only:** Nothing in this guide or [`templates/`](templates/) runs automatically or modifies your system unless you explicitly copy/run it.

---

## 1. Routine Homebrew Maintenance

Run the helper script from this repo:

```zsh
# Preview only (no upgrades or deletions)
./brew-update.sh --dry-run

# Full update, upgrade, cleanup, and doctor check
./brew-update.sh
```

Or run the commands directly anywhere:

```zsh
# Preview what would be removed
brew autoremove --dry-run
brew cleanup --dry-run

# Full update & cleanup
brew update &&
brew upgrade &&
brew upgrade --cask &&
brew autoremove &&
brew cleanup &&
brew doctor
```

> **Tip:** `brew doctor` exits non-zero even for minor warnings — read the output rather than assuming the upgrade failed.

> **After Homebrew upgrades `zsh`:** Run `exec zsh` in open terminals. If you use `herdr` (or another persistent multiplexer), restart it from a clean shell (`herdr server stop && herdr`) so it doesn't hold an old `FPATH` in memory.

---

## 2. Reproducibility Snapshot (`Brewfile`)

To capture everything installed on a Mac so another machine can rebuild in one command:

```zsh
# Export current formulae, casks, and taps to a Brewfile
brew bundle dump --file="$HOME/projects/dotfiles/Brewfile" --force

# On a new Mac, install everything in one shot
brew bundle --file="$HOME/projects/dotfiles/Brewfile"
```

---

## 3. Core Setup (Installed on This Mac)

### A. Install Homebrew

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### B. Core CLI & Workspace Tools

```zsh
brew install zsh gh fzf ripgrep zoxide fnm tmux herdr go pipx btop htop ollama
```

| Tool                 | Purpose                                                  |
| :------------------- | :------------------------------------------------------- |
| `zsh`                | Latest Zsh shell (paired with Oh My Zsh)                 |
| `gh`                 | GitHub CLI (PRs, CI checks, issues, `gh auth setup-git`) |
| `herdr`              | Terminal workspace manager for AI coding agents          |
| `tmux`               | Terminal multiplexer                                   |
| `fzf`                | Fuzzy finder (`Ctrl+R` history search, `Ctrl+T` files) |
| `ripgrep` (`rg`)     | Fast code/file search (wired into `fzf` in `.zshrc`)   |
| `zoxide` (`z`, `zi`) | Smart directory jumper                                 |
| `fnm`                | Fast Node.js version manager                           |
| `go`, `pipx`         | Go toolchain & isolated Python CLI installs            |
| `btop`, `htop`       | System/resource monitors                               |
| `ollama`             | Local LLM runner                                       |

### C. Editors, Terminal Apps & Nerd Font

```zsh
brew install --cask visual-studio-code zed iterm2 font-jetbrains-mono-nerd-font

# Optional apps (also commonly used / installed here)
brew install --cask cursor postman stats
brew install --cask wezterm   # optional alternative terminal emulator
```

**Enable CLI launchers (`code` / `zed`):**

- **VS Code:** Command Palette (`Cmd+Shift+P`) → `Shell Command: Install 'code' command in PATH`
- **Zed:** Command Palette (`Cmd+Shift+P`) → `cli: install`

### D. Node.js, npm & Version Managers (`fnm` / `nvm` / `mise`)

Pick **one** version manager to avoid drift:

- **`fnm` (recommended, fast, pre-commented in `zsh/.zshrc`):**

  ```zsh
  fnm install --lts
  fnm default lts-latest
  node -v && npm -v
  ```

  Uncomment the `fnm env --use-on-cd` block in [`zsh/.zshrc`](zsh/.zshrc) for automatic switching via `.nvmrc` / `.node-version`.

- **`nvm` (alternative):**

  ```zsh
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh | bash
  # Restart shell, then:
  nvm install --lts
  nvm alias default 'lts/*'
  ```

- **`mise` (all-in-one alternative for Node + Python + Go + CLI tools):**
  ```zsh
  brew install mise
  # See templates/zshrc-helpers.example for the activation snippet
  ```

**User-owned global `npm` prefix (no `sudo npm install -g`):**

```zsh
mkdir -p "$HOME/.npm-global"
npm config set prefix "$HOME/.npm-global"
```

_(Already on `PATH` in `zsh/.zprofile`.)_

### E. Switch Default Shell to Homebrew Zsh

```zsh
grep -qxF /opt/homebrew/bin/zsh /etc/shells || echo /opt/homebrew/bin/zsh | sudo tee -a /etc/shells
chsh -s /opt/homebrew/bin/zsh
```

### F. Oh My Zsh, Powerlevel10k, Highlighting & Autocomplete

```zsh
# Oh My Zsh (unattended so it doesn't overwrite dotfiles)
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# Prompt theme
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"

# Autocomplete (history suggestions + 170+ extra tab completions)
git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"

# Syntax highlighting (valid/invalid commands colored as you type)
git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
```

### G. Link & Verify Dotfiles

```zsh
~/projects/dotfiles/link.sh
exec zsh
zshverify
```

---

## 4. Senior Staff Architect / AI Engineer DX Checklist (Optional Reference)

None of these are required — pick only what solves a real need.

### A. AI / Python & API Tooling

```zsh
brew install uv ruff yq xh
```

| Tool   | Why it helps                                                               |
| :----- | :------------------------------------------------------------------------- |
| `uv`   | Replaces `pip`/`venv`/`pyenv`/`poetry`; much faster for Python/AI repos    |
| `ruff` | All-in-one Python linter + formatter                                       |
| `yq`   | Query/edit YAML (great for `litellm.yaml`, K8s, GitHub Actions)            |
| `xh`   | Fast, readable HTTP client for testing LLM/REST APIs (cleaner than `curl`) |

### B. Secrets Hygiene & Security

```zsh
brew install direnv age sops gitleaks
```

| Tool           | Why it helps                                                      |
| :------------- | :---------------------------------------------------------------- |
| `direnv`       | Auto-loads per-project `.envrc` so API keys stay scoped to a repo |
| `age` + `sops` | Encrypt `.env` / YAML secrets safely                              |
| `gitleaks`     | Scan repos to catch leaked API keys before pushing                |

> Keep local API keys and machine-specific overrides in `~/.zshrc.local` (ignored by `.gitignore`), never in tracked dotfiles.

### C. Git & Code Review DX

```zsh
brew install git-delta lazygit
```

| Tool        | Why it helps                                             |
| :---------- | :------------------------------------------------------- |
| `git-delta` | Side-by-side syntax-highlighted diffs                    |
| `lazygit`   | Fast keyboard-driven Git TUI (hunks, rebases, stashes)   |

### D. Everyday Terminal Productivity

```zsh
brew install eza bat fd just watchexec hyperfine dust glow
```

| Tool        | Why it helps                                                     |
| :---------- | :--------------------------------------------------------------- |
| `eza`       | Modern `ls` with icons and git status                            |
| `bat`       | `cat` with syntax highlighting & line numbers                    |
| `fd`        | Fast, intuitive alternative to `find`                            |
| `just`      | Per-project task runner (`just dev`, `just eval`, `just test`)   |
| `watchexec` | Auto-rerun commands/tests on file changes                        |
| `hyperfine` | Quick CLI / script / startup benchmarking                        |
| `dust`      | Fast visual disk-usage breakdown (great for model/cache cleanup) |
| `glow`      | Render Markdown specs/READMEs nicely in the terminal             |

### E. Containers, Cloud & macOS Productivity (Pick as Needed)

```zsh
# Local containers (pick one: OrbStack is lightweight & fast on Apple Silicon)
brew install --cask orbstack
# or: brew install colima docker docker-compose

# Cloud / K8s (only if needed)
brew install kubectl helm terraform awscli

# macOS launcher, clipboard & snippets
brew install --cask raycast
# Optional key remapping (e.g. CapsLock -> Esc/Ctrl)
brew install --cask karabiner-elements
```

---

## 5. Keep-Awake (`caffeinate` / `pmset`) & `herdr` Server

### A. Prevent Sleep with `caffeinate`

```zsh
# Normal (default: prevents idle sleep until Ctrl+C)
caffeinate

# Prevent idle sleep only (display may still sleep)
caffeinate -i

# Prevent idle + disk + system sleep (keep background jobs/servers awake; -s applies on AC power)
caffeinate -ims

# Prevent idle sleep for 1 hour (3600 seconds)
caffeinate -t 3600

# Combined: prevent idle + disk + system sleep for 1 hour (3600 seconds)
caffeinate -ims -t 3600

# Keep awake only while a command or process PID is running
caffeinate -i <command>
caffeinate -w <pid>

# Run in the background (detached so closing the terminal doesn't stop it)
nohup caffeinate -ims >/dev/null 2>&1 &

# Inspect running caffeinate processes before stopping
pgrep -fl caffeinate

# Stop a specific instance by PID, or stop ALL caffeinate processes
kill <pid>
pkill caffeinate
```

| Flag        | Meaning                                                         |
| :---------- | :-------------------------------------------------------------- |
| `-d`        | Prevent display from sleeping                                   |
| `-i`        | Prevent system from idle sleeping                               |
| `-m`        | Prevent disk from idle sleeping                                 |
| `-s`        | Prevent system from sleeping (AC power only)                    |
| `-u`        | Declare user active (turns display on; 5s default without `-t`) |
| `-t <secs>` | Release assertion after `<secs>` (`3600` = 1h, `7200` = 2h)     |
| `-w <pid>`  | Release assertion when process `<pid>` exits                    |

### B. Inspect Sleep Assertions (`pmset`)

```zsh
# Check active sleep-preventing assertions (display, idle, and user-idle locks)
pmset -g assertions | grep -E "NoDisplaySleep|NoIdleSleep|PreventUserIdle"

# View all active power assertions (full output)
pmset -g assertions

# View current power/sleep settings
pmset -g
```

### C. `herdr` Server Commands

```zsh
# Stop the running herdr server cleanly via the API socket
herdr server stop

# Restart herdr from a clean shell (e.g., after upgrading zsh via Homebrew)
herdr server stop && herdr

# Check local client and running server status
herdr status server

# Reload config.toml in the running server without restarting
herdr server reload-config

# Run as a headless server
herdr server
```

---

## 6. Reference Templates (`templates/`)

Copy only the parts you want — none are linked by `link.sh`:

| Template                                                                   | Purpose                                                                                                               |
| :------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------- |
| [`templates/gitconfig.example`](templates/gitconfig.example)               | Recommended `~/.gitconfig` (`main`, `pull.rebase`, `rerere`, `zdiff3`, `histogram`, `delta`, SSH signing)             |
| [`templates/gitignore_global.example`](templates/gitignore_global.example) | Global `~/.gitignore_global` (`.DS_Store`, `.env`, `.venv`, caches, logs)                                             |
| [`templates/ssh_config.example`](templates/ssh_config.example)             | macOS `~/.ssh/config` (`AddKeysToAgent`, `UseKeychain`, GitHub + remote devbox example)                               |
| [`templates/zshrc-helpers.example`](templates/zshrc-helpers.example)       | Optional aliases/functions (`brewup`, `mkcd`, `ports`, `serve`, `eza`/`bat`/`fd`, `direnv`, `mise`, `~/.zshrc.local`) |
