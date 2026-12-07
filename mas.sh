#!/bin/bash

# Install Mac App Store apps with mas (https://github.com/mas-cli/mas).
# Sign in to the App Store app first: Apple no longer lets mas sign in for you.
# Apps must already be "purchased" (free apps count) on that Apple ID.

command -v mas &>/dev/null || brew install mas

if ! mas list &>/dev/null; then
    echo "  mas cannot read the App Store. Open App Store, sign in, then re-run ./mas.sh" >&2
    exit 1
fi

installed="$(mas list 2>/dev/null)"

# App with this name already in /Applications (installed by IT, a .dmg or another
# Apple ID)? Checks the bundle path, then Spotlight's display name.
preinstalled_app() {
    local name="$1" d hit
    for d in /Applications "$HOME/Applications"; do
        [ -e "$d/$name.app" ] && { echo "$d/$name.app"; return; }
        hit="$(mdfind -onlyin "$d" "kMDItemContentType == 'com.apple.application-bundle' && kMDItemDisplayName == '$name'" 2>/dev/null | head -1)"
        [ -n "$hit" ] && { echo "$hit"; return; }
    done
}

# Never overwrites: skips apps from this Apple ID and apps pre-installed another way.
install_mas() {
    local id="$1" name="$2" found
    if grep -qE "^ *$id " <<<"$installed"; then
        echo "  $name already installed, skipping."
    elif found="$(preinstalled_app "$name")" && [ -n "$found" ]; then
        echo "  $name pre-installed at $found, leaving it alone."
    else
        echo "  Installing $name..."
        mas install "$id" || echo "  ! $name failed (buy/get it once in the App Store, then re-run)." >&2
    fi
}

# Apple
install_mas 497799835  "Xcode"
install_mas 361285480  "Keynote"
install_mas 361304891  "Numbers"
install_mas 361309726  "Pages"


# Productivity and utilities
install_mas 1569813296 "1Password for Safari"
install_mas 1402042596 "AdBlock"
install_mas 961632517  "Be Focused Pro"
install_mas 1166066070 "Bumpr"
install_mas 411643860  "DaisyDisk"
install_mas 935235287  "Encrypto"
install_mas 412448059  "ForkLift"
install_mas 1528890965 "TextSniper"


# Personal Mac only (skipped unless PERSONAL_MAC=1; setup-a-new-machine.sh asks)
if [ "${PERSONAL_MAC:-0}" = 1 ]; then
    install_mas 904280696  "Things 3"
    install_mas 747648890  "Telegram"
    install_mas 302584613  "Kindle"
    install_mas 472790630  "Bible Study"
fi
