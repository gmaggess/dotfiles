#!/bin/bash
set -euo pipefail

#
# Bootstrap a new macOS machine
# Run each step interactively with confirmation
#

trap 'echo "Error at line $LINENO (exit code $?)"' ERR

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR"

print_step() {
    printf "\n\e[0;35m━━━ Step %s: %s ━━━\e[0m\n\n" "$1" "$2"
}

confirm() {
    read -r -p "  Run this step? (y/n) " choice
    case "$choice" in
        y|Y) return 0 ;;
        *) echo "  Skipped."; return 1 ;;
    esac
}

total_steps=8
current=0

# Personal apps (WhatsApp, Spotify, PIA, Things, Telegram, Kindle...) only on a personal Mac
read -r -p "  Is this a personal Mac? Personal apps are skipped on work machines. (y/n) " personal
case "$personal" in y|Y) export PERSONAL_MAC=1 ;; *) export PERSONAL_MAC=0 ;; esac
# AI coding tools (Pi, no-mistakes, 100x, Lavish, AXI CLIs): check your employer's policy on a work Mac
read -r -p "  Install AI coding tools (Pi, no-mistakes, 100x, Lavish)? (y/n) " ai_tools
case "$ai_tools" in y|Y) export AI_TOOLS=1 ;; *) export AI_TOOLS=0 ;; esac

# Step 1: Backup old machine
current=$((current + 1))
print_step "$current/$total_steps" "Backup old machine (migration.sh)"
if confirm; then
    ./migration.sh
fi

# Step 2: Xcode Command Line Tools
current=$((current + 1))
print_step "$current/$total_steps" "Install Xcode Command Line Tools"
if confirm; then
    ./xcode.sh
fi

# Step 3: Homebrew + packages
current=$((current + 1))
print_step "$current/$total_steps" "Install Homebrew and packages"
if confirm; then
    ./homebrew.sh
fi

# Step 4: Common tools
current=$((current + 1))
print_step "$current/$total_steps" "Install common tools"
if confirm; then
    ./common.sh
fi

# Step 5: macOS defaults
current=$((current + 1))
print_step "$current/$total_steps" "Set macOS defaults (.osx)"
if confirm; then
    sh .osx
fi

# Step 6: SDKMAN
current=$((current + 1))
print_step "$current/$total_steps" "Install SDKMAN (Java SDK manager)"
if confirm; then
    if [ ! -d "$HOME/.sdkman" ]; then
        curl -s "https://get.sdkman.io" | bash
        echo "  SDKMAN installed. Restart your shell or run: source \"\$HOME/.sdkman/bin/sdkman-init.sh\""
    else
        echo "  SDKMAN already installed, skipping."
    fi
fi

# Step 7: Git identity (kept out of the repo)
current=$((current + 1))
print_step "$current/$total_steps" "Git identity (~/.gitconfig.local)"
if [ -f "$HOME/.gitconfig.local" ]; then
    echo "  ~/.gitconfig.local exists, skipping."
elif confirm; then
    read -r -p "  Name for commits: " git_name
    read -r -p "  Email for commits: " git_email
    printf '[user]\n    name = %s\n    email = %s\n' "$git_name" "$git_email" > "$HOME/.gitconfig.local"
fi

# Step 8: Symlinks
current=$((current + 1))
print_step "$current/$total_steps" "Create symlinks (symlink-setup.sh)"
echo "  Set Git identity in ~/.gitconfig.local; keep credentials in your credential manager."
if confirm; then
    ./symlink-setup.sh
fi

# Mac App Store apps (needs you signed in to the App Store app)
printf "\n  Install Mac App Store apps (mas.sh)? "
if confirm; then
    ./mas.sh || echo "  App Store step incomplete; re-run ./mas.sh after signing in."
fi

# Herdr plugins (after symlinks, so herdr's config is in place)
printf "\n  Install herdr plugins? "
if confirm; then
    ./herdr-setup.sh
fi

# Claude Code user config (CLAUDE.md, settings.json, subagents); never overwrites existing files.
# Private repo only: the public repo has no .claude snapshot, so the step is skipped there.
if [ -x ./claude-setup.sh ] && [ -d ./.claude ]; then
    printf "\n  Restore Claude Code config into ~/.claude? "
    if confirm; then
        ./claude-setup.sh || echo "  Claude config restore failed; run ./claude-setup.sh by hand."
    fi
fi

printf "\n\e[0;32m  [✔] Setup complete!\e[0m\n"

# Apps with no Homebrew or App Store installer: install these by hand.
cat <<'EOF'

  Manual installs still to do:
    - Excalidraw (excalidraw.com: install as a web app from Chrome)
    - Google Docs, Sheets, Slides (open each in Chrome, then Install as app)
    - HP Easy Start Pro (support.hp.com, only if you use an HP printer)
    - SkillHub Desktop (vendor download)
    - Open in Google (personal Automator app: copy ~/Applications/Open in Google.app
      and ~/.local/bin/open-in-google from the old Mac)
    - Claude Code URL Handler (created by Claude Code; nothing to do)
EOF
