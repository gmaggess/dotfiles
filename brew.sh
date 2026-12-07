#!/bin/bash

# Install command-line tools using Homebrew

# Make sure we're using the latest Homebrew
brew update

# Upgrade any already-installed formulae
brew upgrade

# GNU core utilities (those that come with macOS are outdated)
brew install coreutils
brew install moreutils
# GNU `find`, `locate`, `updatedb`, and `xargs`, `g`-prefixed
brew install findutils

brew install thefuck

# generic colouriser  http://kassiopeia.juls.savba.sk/~garabik/software/grc/
brew install grc

# run this script when this file changes guy.
brew install entr

# github util. imho better than hub
brew install gh

# mtr - ping & traceroute. best.
brew install mtr

# allow mtr to run without sudo
mtrlocation=$(brew info mtr | grep Cellar | sed -e 's/ (.*//')
if [ -n "$mtrlocation" ]; then
    sudo chmod 4755 "$mtrlocation/sbin/mtr"
    sudo chown root "$mtrlocation/sbin/mtr"
else
    echo "Warning: could not find mtr Cellar path, skipping sudo setup"
fi

# Install other useful binaries
brew install fzf
brew install starship
brew install git
brew install kubernetes-cli
# Docker CLI, Compose and Buildx; the engine is Kiri (brew-cask.sh), not Docker Desktop
brew install docker docker-compose docker-buildx
brew install pv
brew install rbenv
brew install rename
brew install terminal-notifier
brew install tree
brew install watchman
brew install yarn
brew install z
brew install pygments

brew install zsh zsh-completions

# oh-my-zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# zsh plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] || \
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"


[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || \
    git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

[ -d "$ZSH_CUSTOM/plugins/fzf-tab" ] || \
    git clone https://github.com/Aloxaf/fzf-tab "$ZSH_CUSTOM/plugins/fzf-tab"

# npm packages
brew install diff-so-fancy

# Terminal workflow: editor, multiplexer, files, worktrees, Markdown, skills
# (glow renders previews for the herdr markdown-viewer plugin; leaf is the standalone viewer)
for f in neovim herdr tmux yazi ncdu worktrunk leaf-markdown-viewer glow skillshare lazygit fd; do
    brew list --formula "$f" &>/dev/null || brew install "$f"
done

# Dev tools in daily use on the main Mac
for f in uv go rustup oven-sh/bun/bun maven tree-sitter-cli gitleaks git-filter-repo \
         postgresql@18 redis kafka jupyterlab poppler duti sshpass walk dash-shell zoxide; do
    brew list --formula "${f##*/}" &>/dev/null || brew install "$f"
done
# zoxide init is pre-generated for fast shell startup (.zshrc sources ~/.zoxide.zsh)
command -v zoxide &>/dev/null && zoxide init zsh > "$HOME/.zoxide.zsh"

# Personal Mac only (PERSONAL_MAC=1): mail, Google Workspace, iMessage/WhatsApp CLIs,
# local speech-to-text, local LLM server, summarize
if [ "${PERSONAL_MAC:-0}" = 1 ]; then
    for f in mas himalaya googleworkspace-cli steipete/tap/imsg openclaw/tap/wacli \
             whisper.cpp summarize vllm-project/vllm-metal/vllm-metal; do
        brew list --formula "${f##*/}" &>/dev/null || brew install "$f" || echo "  brew install $f failed, skipped"
    done
fi

brew tap dart-lang/dart
brew trust --formula dart-lang/dart/dart
brew install dart

# Remove outdated versions from the cellar
brew cleanup
