#!/bin/bash
# Install the PAM service used by the lock screen. Run this before install.sh.
set -euo pipefail

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "run with: sudo $0"

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
src="$repo/system/etc/pam.d/quickshell"
dst=/etc/pam.d/quickshell
[[ -f $src ]] || fail "missing file: $src"

# Back up a different existing file before replacing it.
if [[ -f $dst ]] && ! cmp -s "$src" "$dst"; then
  backup="/var/backups/pam-quickshell.$(date +%Y%m%d-%H%M%S)"
  install -d -m 0755 /var/backups
  cp -a "$dst" "$backup"
  printf 'backup of old file: %s\n' "$backup"
fi

install -o root -g root -m 0644 "$src" "$dst"
grep -q 'include.*login' "$dst" || fail "installed file looks wrong: $dst"
printf 'installed %s\n' "$dst"
