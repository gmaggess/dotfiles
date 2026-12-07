#!/bin/bash
##############################################################################################################
### install of common things
###

# Type `git open` to open the GitHub page or website for a repository.
npm install -g git-open

# fancy listing of recent branches
npm install -g git-recent

# sexy git diffs
npm install -g diff-so-fancy

# trash as the safe `rm` alternative
npm install --global trash-cli


# Node comes from Homebrew (brew.sh); no nvm
# defuddle (web page to Markdown) and pnpm
npm install -g defuddle pnpm @mermaid-js/mermaid-cli

# AI coding tools (skipped unless AI_TOOLS=1; setup-a-new-machine.sh asks).
# Claude Code, Codex and Antigravity CLIs come from brew-cask.sh.
if [ "${AI_TOOLS:-0}" = 1 ]; then
    # Pi coding agent, ACP adapters, agent-friendly CLIs (AXI), Lavish HTML review editor
    npm install -g @earendil-works/pi-coding-agent \
        @agentclientprotocol/claude-agent-acp @agentclientprotocol/codex-acp \
        gh-axi chrome-devtools-axi quota-axi tasks-axi lavish-axi
    # Lavish skill for Claude Code + Codex (lands in ~/.agents/skills)
    npx -y skills add kunchenguid/lavish-axi --skill lavish -g --agent claude-code codex -y || \
        echo "  Lavish skill install failed; re-run the npx skills add line by hand."
    # no-mistakes: local git push gate (AI review, tests, PR, CI watch); installs to ~/.no-mistakes
    command -v no-mistakes &>/dev/null || \
        curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh | sh
    # 100x Engineer skill: not on npm; pinned GitHub release, SHA-256 checked, then linked
    # into Claude Code and Codex. Afterwards run /100x-setup in Claude Code and `100x browsers`.
    X100_VER=0.1.6
    X100_SHA=407a0663a2d4979304ef85dfd103fd6339cf0bbb901386627a601bb0114e3f9a
    X100_TGZ="$(mktemp -d)/100x-engineer-skill-$X100_VER.tgz"
    if command -v 100x &>/dev/null; then
        echo "  100x already installed"
    elif curl -fsSL -o "$X100_TGZ" "https://github.com/DeadInternetStudios/100x-engineer-skill/releases/download/v$X100_VER/100x-engineer-skill-$X100_VER.tgz" \
         && echo "$X100_SHA  $X100_TGZ" | shasum -a 256 -c - \
         && npm install -g "$X100_TGZ" && 100x install --also claude,codex; then
        echo "  100x installed"
    else
        echo "  100x install incomplete (download, checksum or link step failed)"
    fi
fi

# Personal Mac only (PERSONAL_MAC=1)
if [ "${PERSONAL_MAC:-0}" = 1 ]; then
    npm install -g mcp-obsidian agent-desktop oh-my-claude-sisyphus
fi


# add brew bash to /etc/shells if not already there
BASHPATH="$(brew --prefix)/bin/bash"
if ! grep -qF "$BASHPATH" /etc/shells; then
    echo "$BASHPATH" | sudo tee -a /etc/shells
fi
chsh -s "$BASHPATH"
echo "$BASH_VERSION" # should be 4.x+


###
##############################################################################################################
