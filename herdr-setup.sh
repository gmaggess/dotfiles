#!/bin/bash
# Install the herdr plugins listed in .config/herdr/plugins.txt and link the local ones.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
command -v herdr >/dev/null || { echo "herdr not installed (run brew.sh first)" >&2; exit 1; }
installed="$(herdr plugin list 2>/dev/null || true)"
while read -r repo; do
    [[ -z "$repo" || "$repo" == \#* ]] && continue
    grep -q "github:$repo@" <<<"$installed" && { echo "  $repo already installed"; continue; }
    herdr plugin install "$repo"
done < "$ROOT/.config/herdr/plugins.txt"
for dir in "$ROOT"/.config/herdr/local-plugins/*/; do
    grep -q "local:${dir%/}]" <<<"$installed" || herdr plugin link "${dir%/}"
done
