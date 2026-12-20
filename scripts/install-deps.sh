#!/bin/sh
# Install the Arch packages this repo needs. Single source of the package
# list: README points here instead of duplicating it.
# Usage:
#   sudo scripts/install-deps.sh              core packages (with --needed)
#   sudo scripts/install-deps.sh --with-greeter
#                                             also greetd, for the boot greeter
#   scripts/install-deps.sh --print           list packages, install nothing
set -eu

packages="hyprland quickshell kitty yazi awww grim slurp \
wl-clipboard brightnessctl networkmanager wireplumber pipewire polkit \
hyprpolkitagent iproute2 gawk findutils fontconfig stow zsh upower vim \
ttf-jetbrains-mono-nerd noto-fonts"
greeter_packages="greetd"

print_only=0
with_greeter=0
for arg in "$@"; do
  case "$arg" in
    --print) print_only=1 ;;
    --with-greeter) with_greeter=1 ;;
    *) echo "usage: $0 [--with-greeter] [--print]" >&2; exit 2 ;;
  esac
done
[ "$with_greeter" = 1 ] && packages="$packages $greeter_packages"

if [ "$print_only" = 1 ]; then
  # shellcheck disable=SC2086 # word splitting of the package list is intended
  printf '%s\n' $packages
  exit 0
fi

[ "$(id -u)" = 0 ] || { echo "error: run with sudo: sudo $0" >&2; exit 1; }
command -v pacman >/dev/null 2>&1 || { echo "error: pacman not found (Arch Linux required)" >&2; exit 1; }

# shellcheck disable=SC2086 # word splitting of the package list is intended
exec pacman -S --needed $packages
