#!/bin/bash

# Install GUI apps, fonts and app-style CLI tools using Homebrew Cask.
# App Store apps are in mas.sh; apps with no installer are listed at the end of
# setup-a-new-machine.sh as a manual-install reminder.

brew update

install_cask() {
    if brew list --cask "$1" &>/dev/null; then
        echo "  $1 already installed, skipping."
    else
        brew install --cask "$1" || echo "  ! $1 failed to install, continuing." >&2
    fi
}

# Terminals and editors
install_cask ghostty
install_cask wezterm
install_cask neovide-app
install_cask visual-studio-code
install_cask cursor
install_cask zed
install_cask sublime-text
install_cask sublime-merge

# Development
install_cask docker-desktop
install_cask postman
install_cask dbeaver-community
install_cask redis-insight
install_cask openlens
install_cask dash
install_cask drawio
install_cask libracoder/kiri/kiri

# AI apps
install_cask chatgpt
install_cask claude
install_cask google-gemini
install_cask github-copilot-app
install_cask perplexity
install_cask granola

# Command-line tools distributed as casks
install_cask claude-code
install_cask codex
install_cask copilot-cli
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
install_cask slack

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
    install_cask photosweeper-x
    install_cask hermes-desktop
fi
