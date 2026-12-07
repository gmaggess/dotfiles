# Migrating to a new Mac

How to set up a new machine (for example a work laptop) from this public repo.
The public repo holds shell, Git, Neovim, herdr and Ghostty config plus the install
scripts. Personal data, tokens and machine-specific settings are not in it; they go
in local `*.local` files on the new machine.

## Before you start

- macOS on Apple Silicon or Intel, with an admin account (Homebrew and `chsh` need `sudo`).
- On a managed (work) laptop, check what IT allows before changing macOS defaults
  or installing apps.
- Have your Git name and email for this machine ready.

## 1. Get the repo

```bash
xcode-select --install          # Git and the compilers; wait for it to finish
mkdir -p ~/dev
git clone https://github.com/gmaggess/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
```

## 2. Run the setup script

```bash
./setup-a-new-machine.sh
```

It first asks **"Is this a personal Mac?"** Answer **n** on a work laptop: personal apps (WhatsApp, Spotify, PIA, Tailscale, Hermes desktop, Things, Telegram, Kindle, Bible Study) are then skipped. Re-running a list later with `PERSONAL_MAC=1 ./brew-cask.sh` or `PERSONAL_MAC=1 ./mas.sh` adds them.

Next it asks **"Install AI coding tools?"** Yes installs Pi, the Claude/Codex ACP adapters, the AXI CLIs (gh, chrome-devtools, quota, tasks), Lavish (HTML review editor + skill), no-mistakes (git push gate) and the 100x Engineer skill (pinned release, SHA-256 checked). On a work laptop, check your employer's AI tool policy before answering yes. Re-run later with `AI_TOOLS=1 ./common.sh`.

**No Homebrew allowed** (common on managed laptops)? Answer **n** to the Homebrew, common tools, App Store and herdr steps, and run `./no-brew.sh` instead. It needs no admin rights and installs the main CLI tools (fzf, zoxide, starship, gh, lazygit, fd, yazi, glow, gitleaks, diff-so-fancy, Neovim, Node, Go, uv, Rust), plus oh-my-zsh and its plugins, into `~/.local`. GUI apps and Homebrew-only tools (tmux, ncdu and others) are not covered; get those from IT.

It then asks before every step. Suggested answers for a new machine:

| # | Step | Answer | What it does |
|---|------|--------|--------------|
| 1 | Backup old machine (`migration.sh`) | **No** | Only for the *old* Mac: copies SSH keys, GPG, Sublime packages etc. to `~/migration`. |
| 2 | Xcode Command Line Tools | Yes | Skips itself if already installed. |
| 3 | Homebrew and packages | Yes | Installs Homebrew, then `brew.sh` (CLI tools, including neovim, herdr, tmux, yazi, ncdu, worktrunk, leaf, glow, skillshare, lazygit, fd; dev tools such as uv, go, rustup, bun, maven, gitleaks, postgresql, redis, kafka and zoxide; Docker CLI with Compose and Buildx) and `brew-cask.sh` (about 49 apps, Kiri as the Docker engine instead of Docker Desktop, AI/cloud CLIs and fonts; a failed cask is reported and skipped). |
| 4 | Common tools | Yes, see note | Global npm tools (Node itself comes from Homebrew), plus the AI coding tools if you said yes above. **It also switches your login shell to Homebrew bash.** The config is zsh-first, so run `chsh -s /bin/zsh` afterwards. |
| 5 | macOS defaults (`.osx`) | Check first | Rewrites many system settings. Read `.osx` and skip it on a managed laptop if unsure. |
| 6 | SDKMAN | Only if you need Java | |
| 7 | Git identity | Yes | Writes your name and email to `~/.gitconfig.local` (never committed). Skips if the file exists. |
| 8 | Symlinks (`symlink-setup.sh`) | Yes | Links the dotfiles from `install-manifest.tsv` into `~`. Existing files are reported, not overwritten. |
| - | Mac App Store apps (`mas.sh`) | Yes, after signing in to the App Store app | Installs Xcode, Things, Telegram and the other App Store apps with `mas`. Already-installed apps are skipped. |
| - | Herdr plugins (`herdr-setup.sh`) | Yes | Installs the plugins in `.config/herdr/plugins.txt` and links the local skillshare panel. |

At the end the script prints a list of apps that have no installer (web apps, vendor downloads) to install by hand.

You can re-run the script, or any single script it calls, at any time; each step skips
work that is already done.

## 3. First launch

- Open a new terminal (Ghostty) so the new shell config loads.
- Run `nvim` once: plugins and Treesitter parsers install on first start.
- Optional: `wt config shell install` so worktrunk can change directory.
- If you installed the AI coding tools: sign in to Claude Code (`claude`) and Codex (`codex login`), then in Claude Code run `/100x-setup` once and `100x browsers` once; check with `100x doctor` and `no-mistakes doctor`. In each repo you want gated, run `no-mistakes init`.

## 4. Machine-specific settings

Put anything specific to this machine in local files. They are sourced automatically
and are not tracked:

| File | Use for |
|------|---------|
| `~/.gitconfig.local` | Git identity, work Git hosts (see `.gitconfig.local.example`) |
| `~/.zshrc.local` | Environment variables, proxies, PATH additions (see `.zshrc.local.example`) |
| `~/.aliases.local` | Aliases for this machine only |

Secrets (API keys, tokens) belong in the Keychain or a password manager. Load them at
runtime, for example:

```bash
export MY_TOKEN="$(security find-generic-password -s my-token -w 2>/dev/null)"
```

Never paste a token into a file inside this repo; the pre-commit hook will reject it.

## 5. Check it worked

```bash
readlink ~/.zshrc                  # points into ~/dev/dotfiles
git config user.email              # the address you entered in step 7
echo $SHELL                        # /bin/zsh
herdr plugin list                  # plugins from plugins.txt
nvim --headless +qa && echo ok     # Neovim starts without errors
```

## Staying up to date

The repo is updated from the personal Mac every week. On the new machine:

```bash
cd ~/dev/dotfiles && git pull
```

Symlinked files take effect right away (open a new shell). Re-run `./symlink-setup.sh`
if new files were added, `./brew.sh` for new tools, and `./herdr-setup.sh` for new
herdr plugins.

## Rolling back

- `symlink-setup.sh` never overwrites an existing file; it prints `Conflict (preserved)`
  and leaves it. To undo a link, delete it (`rm ~/.zshrc`); the repo copy is untouched.
  To use the repo version of a conflicting file, move yours aside and re-run the script.
- Back to the default macOS shell: `chsh -s /bin/zsh`.
- Homebrew packages: `brew uninstall <name>`.
