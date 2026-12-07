#!/bin/bash
# Install the CLI tools from brew.sh without Homebrew or admin rights.
# Everything lands in ~/.local/bin (already on PATH in .zshrc) or ~/.local/opt.
# ponytail: CLI tools with official macOS binaries only. No GUI apps (casks), and
# no tools that ship only via Homebrew (tmux, ncdu, mtr, grc, coreutils...): ask IT.
set -u
BIN="$HOME/.local/bin" OPT="$HOME/.local/opt" TMP="$(mktemp -d)"
mkdir -p "$BIN" "$OPT"
trap 'rm -rf "$TMP"' EXIT
case "$(uname -m)" in arm64) A='(arm64|aarch64)' NA=arm64 ;; *) A='(x86_64|amd64)' NA=x64 ;; esac
failed=()

# gh_bin <owner/repo> <asset regex> <binary name>: newest release asset -> ~/.local/bin
gh_bin() {
    local url f
    url=$(curl -fsSL "https://api.github.com/repos/$1/releases/latest" |
        grep -o '"browser_download_url": *"[^"]*"' | cut -d'"' -f4 | grep -Ei "$2" | head -1)
    [ -n "$url" ] || { failed+=("$3"); return; }
    rm -rf "$TMP/x" && mkdir "$TMP/x" && f="$TMP/x/${url##*/}"
    curl -fsSL "$url" -o "$f" || { failed+=("$3"); return; }
    case "$f" in
        *.zip) unzip -qo "$f" -d "$TMP/x" ;;
        *.tar.gz | *.tgz) tar -xzf "$f" -C "$TMP/x" ;;
    esac
    f=$(find "$TMP/x" -type f -name "$3" | head -1)
    [ -n "$f" ] && install -m 755 "$f" "$BIN/$3" && echo "  $3 ok" || failed+=("$3")
}

echo "CLI tools (GitHub releases)"
gh_bin junegunn/fzf          "darwin_$A\.tar\.gz$"            fzf
gh_bin ajeetdsouza/zoxide    "$A-apple-darwin\.tar\.gz$"      zoxide
gh_bin starship/starship     "$A-apple-darwin\.tar\.gz$"      starship
gh_bin cli/cli               "macOS_$A\.zip$"                 gh
gh_bin jesseduffield/lazygit "darwin_$A\.tar\.gz$"            lazygit
gh_bin sharkdp/fd            "$A-apple-darwin\.tar\.gz$"      fd
gh_bin sxyazi/yazi           "$A-apple-darwin\.zip$"          yazi
gh_bin charmbracelet/glow    "Darwin_$A\.tar\.gz$"            glow
gh_bin gitleaks/gitleaks     "darwin_$A\.tar\.gz$"            gitleaks
gh_bin so-fancy/diff-so-fancy "/diff-so-fancy$"               diff-so-fancy

echo "Neovim, Node, Go (need their runtime folders)"
curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-macos-${NA/x64/x86_64}.tar.gz" |
    tar -xz -C "$OPT" && ln -sfn "$OPT/nvim-macos-${NA/x64/x86_64}/bin/nvim" "$BIN/nvim" || failed+=(nvim)
node=$(curl -fsSL https://nodejs.org/dist/latest-v24.x/SHASUMS256.txt | grep -o "node-v[0-9.]*-darwin-$NA" | head -1)
curl -fsSL "https://nodejs.org/dist/latest-v24.x/$node.tar.gz" | tar -xz -C "$OPT" &&
    for b in node npm npx; do ln -sfn "$OPT/$node/bin/$b" "$BIN/$b"; done || failed+=(node)
go=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)
rm -rf "$OPT/go" && curl -fsSL "https://go.dev/dl/$go.darwin-${NA/x64/amd64}.tar.gz" | tar -xz -C "$OPT" &&
    for b in go gofmt; do ln -sfn "$OPT/go/bin/$b" "$BIN/$b"; done || failed+=(go)

echo "uv, Rust (official installers; told not to edit shell files, which are symlinks into this repo)"
curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh -s -- -q || failed+=(uv)
curl -fsSL https://sh.rustup.rs | sh -s -- -y -q --profile minimal --no-modify-path &&
    for b in rustup cargo rustc; do ln -sfn "$HOME/.cargo/bin/$b" "$BIN/$b"; done || failed+=(rustup)

echo "oh-my-zsh and plugins"
[ -d "$HOME/.oh-my-zsh" ] || sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
P="$HOME/.oh-my-zsh/custom/plugins"
for r in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting Aloxaf/fzf-tab; do
    [ -d "$P/${r#*/}" ] || git clone -q "https://github.com/$r" "$P/${r#*/}" || failed+=("${r#*/}")
done
"$BIN/zoxide" init zsh > "$HOME/.zoxide.zsh" 2>/dev/null

if [ ${#failed[@]} -gt 0 ]; then echo "Failed: ${failed[*]}"; exit 1; fi
echo "Done. Open a new terminal."
