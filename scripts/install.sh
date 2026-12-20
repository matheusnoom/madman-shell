#!/bin/sh
# Install stow packages into $HOME. Safe to run again: -R removes stale links.
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
packages="hypr shell kitty yazi"
dry_run=0
force=0

for arg in "$@"; do
  case $arg in
    --dry-run) dry_run=1 ;;
    --force) force=1 ;;
    *) echo "usage: $0 [--dry-run] [--force]" >&2; exit 2 ;;
  esac
done

command -v stow >/dev/null 2>&1 || {
  echo "error: stow is missing (run: sudo $repo/scripts/install-deps.sh)" >&2
  exit 1
}

case " $packages " in
  *" shell "*)
    if [ ! -f /etc/pam.d/quickshell ] && [ "$force" != 1 ]; then
      echo "error: /etc/pam.d/quickshell is missing." >&2
      echo "The lock screen fails closed without it. Install it first:" >&2
      echo "  sudo $repo/scripts/install-pam.sh" >&2
      echo "Or re-run with --force if you really want the shell without a working lock." >&2
      exit 1
    fi
    ;;
esac

# Hyprland and Quickshell reload files from this repo live. Applying links
# mid-session can reload a half-updated config, so refuse unless forced.
# --dry-run is read-only and always allowed.
if [ "$dry_run" != 1 ] && [ "$force" != 1 ]; then
  if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || pgrep -x Hyprland >/dev/null 2>&1; then
    echo "error: a graphical session is active." >&2
    echo "Exit Hyprland first (greeter or TTY login is fine), then run again." >&2
    echo "Use --dry-run for a read-only preview, or --force to apply anyway." >&2
    exit 1
  fi
fi

if [ "$dry_run" = 1 ]; then
  stow -n -R -v -t "$HOME" $packages
  echo "dry run only; nothing changed."
  exit 0
fi

mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots"
if [ ! -f "$HOME/Pictures/wallpapers/wallpaper.png" ]; then
  echo "note: no ~/Pictures/wallpapers/wallpaper.png yet."
  echo "For the first-login fallback, copy one image to that exact path (see README)."
fi

stow -R -v -t "$HOME" $packages

if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f >/dev/null 2>&1 || true
fi

echo "installed: $packages"
echo "Start a new graphical session to apply Hyprland/QML changes."
echo "Environment and autostart only apply on login, not on reload."
