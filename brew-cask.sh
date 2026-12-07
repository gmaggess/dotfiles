#!/bin/bash

# Install GUI apps, fonts and app-style CLI tools using Homebrew Cask.
# App Store apps are in mas.sh; apps with no installer are listed at the end of
# setup-a-new-machine.sh as a manual-install reminder.

brew update

# Prints the first app bundle or command this cask would install that already
# exists on the Mac (put there by IT, an installer or by hand). Empty = none.
preinstalled() {
    brew info --cask --json=v2 "$1" 2>/dev/null | /usr/bin/python3 -c '
import json, os, shutil, sys
try:
    cask = json.load(sys.stdin)["casks"][0]
except Exception:
    sys.exit(0)
for art in cask.get("artifacts", []):
    if not isinstance(art, dict):
        continue
    for app in art.get("app", []):
        name = app if isinstance(app, str) else ""
        for d in ("/Applications", os.path.expanduser("~/Applications")):
            if name and os.path.exists(os.path.join(d, name)):
                print(os.path.join(d, name)); sys.exit(0)
    for b in art.get("binary", []):
        if isinstance(b, str):
            hit = shutil.which(os.path.basename(art.get("target") or b))
            if hit:
                print(hit); sys.exit(0)
'
}

# Never overwrites: skips casks Homebrew already manages and apps that were
# pre-installed some other way (e.g. by IT on a work laptop). No --force, no --adopt.
install_cask() {
    local found
    if brew list --cask "$1" &>/dev/null; then
        echo "  $1 already installed, skipping."
    elif found="$(preinstalled "$1")" && [ -n "$found" ]; then
        echo "  $1 pre-installed at $found, leaving it alone."
    else
        brew install --cask "$1" || echo "  ! $1 failed to install, continuing." >&2
    fi
}

# Terminals and editors
install_cask ghostty
install_cask neovide-app
install_cask visual-studio-code
install_cask zed
install_cask sublime-text
install_cask sublime-merge

# Development
install_cask postman
install_cask dbeaver-community
install_cask redis-insight
install_cask atomicjar/tap/testcontainers-desktop
install_cask drawio
install_cask libracoder/kiri/kiri

# AI apps
install_cask chatgpt
install_cask claude
install_cask google-gemini
install_cask github-copilot-app
install_cask granola

# Command-line tools distributed as casks
install_cask claude-code
install_cask codex
install_cask antigravity-cli
install_cask anthropics/tap/ant
install_cask xdevplatform/tap/xurl
install_cask gcloud-cli
install_cask azure-cli
install_cask mactex-no-gui    # LaTeX, several GB

# Productivity and utilities
install_cask 1password
install_cask alfred
install_cask obsidian
install_cask rectangle-pro
install_cask clop
install_cask vorssaint
install_cask appcleaner
install_cask keka
install_cask logi-options+

# Browsers, cloud, communication, media
install_cask google-chrome
install_cask firefox@esr
install_cask google-drive

# Fonts
install_cask font-fira-code
install_cask font-fira-code-nerd-font
install_cask font-source-code-pro
install_cask font-montserrat
install_cask font-symbols-only-nerd-font
install_cask font-jetbrains-mono
install_cask font-meslo-lg-nerd-font

# Personal Mac only (skipped unless PERSONAL_MAC=1; setup-a-new-machine.sh asks)
if [ "${PERSONAL_MAC:-0}" = 1 ]; then
    install_cask whatsapp
    install_cask spotify
    install_cask private-internet-access
    install_cask tailscale-app
    install_cask hermes-desktop
fi
