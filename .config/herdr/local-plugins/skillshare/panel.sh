#!/bin/sh
# Menu over skillshare. Read-only choices first; nothing here syncs to targets.
PATH="/opt/homebrew/bin:$PATH"
while :; do
  clear
  skillshare status 2>&1
  printf '\n[l] list skills  [c] check updates  [d] doctor  [u] web dashboard  [q] close\n> '
  read -r k || exit 0
  case "$k" in
    l) skillshare list ;;
    c) skillshare check ;;
    d) skillshare doctor ;;
    u) skillshare ui ;;
    q|"") exit 0 ;;
  esac
  printf '\nEnter to go back... '; read -r _ || exit 0
done
