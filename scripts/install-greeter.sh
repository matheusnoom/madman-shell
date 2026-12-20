#!/bin/bash
# Install the root-owned greeter. The exact candidate files are tested on
# VT3 first; live files in /etc and /usr/share change only after the test.
set -euo pipefail
umask 022
PATH=/usr/sbin:/usr/bin:/sbin:/bin

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

wallpaper_choice=black
while (($#)); do
  case $1 in
    --wallpaper)
      [[ $# -ge 2 ]] || fail "usage: sudo $0 [--wallpaper black|current|PATH]"
      wallpaper_choice=$2; shift 2 ;;
    --wallpaper=*) wallpaper_choice=${1#--wallpaper=}; shift ;;
    *) fail "usage: sudo $0 [--wallpaper black|current|PATH]" ;;
  esac
done
[[ -n $wallpaper_choice ]] || fail "usage: sudo $0 [--wallpaper black|current|PATH]"
(( EUID == 0 )) || fail "run with: sudo $0"

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
assets=/usr/share/fita-greeter
config=/etc/fita/greeter.lua
test_unit=fita-greeter-test.service
test_config=/etc/greetd/fita-test.toml
qml_dir="$repo/shell/.config/quickshell/fita"
# Transitive closure of local QML types used by greeter.qml (via LockSurface).
# Add a file here whenever greeter.qml or LockSurface.qml starts using one.
qml_files=(greeter.qml LockSurface.qml LockBackdrop.qml LockClock.qml LockField.qml Tokens.qml Clock.qml)
previous_vt=
test_started=0
stage=
backup_dir=

cleanup() {
  if [[ -n $previous_vt ]]; then chvt "$previous_vt" >/dev/null 2>&1 || true; fi
  if (( test_started )); then systemctl stop "$test_unit" >/dev/null 2>&1 || true; fi
  rm -f "$test_config"
  [[ -n $stage ]] && rm -rf "$stage"
}
trap cleanup EXIT

required=("$repo/hypr/.config/hypr/greeter.lua" "$repo/system/etc/greetd/config.toml" \
  "$repo/system/etc/pam.d/quickshell" "$repo/system/usr/share/fita-greeter/wallpaper-black.png")
for f in "${qml_files[@]}"; do required+=("$qml_dir/$f"); done
for file in "${required[@]}"; do [[ -f $file ]] || fail "missing file: $file"; done
for command in greetd Hyprland qs usermod useradd systemd-run chvt fgconsole fc-cache; do
  command -v "$command" >/dev/null || fail "missing command: $command"
done

# Greeter account: create it if missing, always with a nologin shell.
if ! id greeter >/dev/null 2>&1; then
  useradd --system --home-dir /var/lib/greeter --shell /usr/bin/nologin --no-create-home greeter
fi
usermod --shell /usr/bin/nologin --home /var/lib/greeter --lock greeter
install -d -o greeter -g greeter -m 0700 /var/lib/greeter /var/lib/greeter/.cache

user_home=$HOME
if [[ -n ${SUDO_USER:-} && $SUDO_USER != root ]]; then
  user_home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
fi

# Greeter cannot read the live wallpaper (other user, no awww, private home).
case $wallpaper_choice in
  black) wallpaper_src="$repo/system/usr/share/fita-greeter/wallpaper-black.png" ;;
  current)
    wallpaper_src=$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -n 1)
    if [[ -z $wallpaper_src || ! -f $wallpaper_src ]] && [[ -n ${SUDO_USER:-} ]]; then
      runtime_dir="/run/user/$(id -u "$SUDO_USER")"
      wayland_sock=$(find "$runtime_dir" -maxdepth 1 -name 'wayland-*' ! -name '*.lock' 2>/dev/null | head -n 1)
      if [[ -n $wayland_sock ]]; then
        wallpaper_src=$(runuser -u "$SUDO_USER" -- env XDG_RUNTIME_DIR="$runtime_dir" \
          WAYLAND_DISPLAY="$(basename "$wayland_sock")" \
          PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
          awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -n 1)
      fi
    fi
    if [[ -z $wallpaper_src || ! -f $wallpaper_src ]]; then
      wallpaper_src="$user_home/Pictures/wallpapers/wallpaper.png"
      [[ -f $wallpaper_src ]] || fail "wallpaper file missing: $wallpaper_src"
      printf 'WARNING: current wallpaper not found; using %s.\n' "$wallpaper_src" >&2
    fi ;;
  *) wallpaper_src=$wallpaper_choice; [[ -f $wallpaper_src ]] || fail "wallpaper file missing: $wallpaper_src" ;;
esac

# Font only: safe to install before the test. It is picked by family name
# and is not pointed to by any live config.
install -d -o root -g root -m 0755 /usr/local/share/fonts/fita
user_font="$user_home/.local/share/fonts/nb-architekt-pro/NBArchitektProR.ttf"
system_font=/usr/share/fonts/TTF/JetBrainsMonoNLNerdFont-Regular.ttf
if [[ -f $user_font ]]; then font_src=$user_font
elif [[ -f $system_font ]]; then font_src=$system_font
else fail "font missing: install NB Architekt Pro R at $user_font or the ttf-jetbrains-mono-nerd package"; fi
install -o root -g root -m 0644 "$font_src" /usr/local/share/fonts/fita/NBArchitektProR.ttf
fc-cache -f /usr/local/share/fonts/fita >/dev/null

# PAM service for the session lock. Additive file; safe before the test.
# Delegate to install-pam.sh so backup and verification stay in one place.
"$repo/scripts/install-pam.sh"

# Stage the exact candidate files and test them on VT3. Live paths are
# not touched in this phase, so a failed test changes nothing.
stage=$(mktemp -d /run/fita-greeter-test.XXXXXX)
chmod 0755 "$stage"
for f in "${qml_files[@]}"; do
  install -o root -g root -m 0644 "$qml_dir/$f" "$stage/$f"
done
install -o root -g root -m 0644 "$wallpaper_src" "$stage/wallpaper.png"
sed "s|/usr/share/fita-greeter|$stage|g" "$repo/hypr/.config/hypr/greeter.lua" > "$stage/greeter.lua"
chmod 0644 "$stage/greeter.lua"
sed -e 's|^runfile = .*|runfile = "/run/fita-greeter-test.run"|' \
    -e 's/^vt = .*/vt = 3/' \
    -e "s|/etc/fita/greeter.lua|$stage/greeter.lua|" \
    "$repo/system/etc/greetd/config.toml" > "$test_config"
chown root:root "$test_config"; chmod 0644 "$test_config"

systemctl stop "$test_unit" >/dev/null 2>&1 || true
systemctl reset-failed "$test_unit" >/dev/null 2>&1 || true
previous_vt=$(fgconsole)
printf 'Testing candidate greeter on VT3; video will return to VT%s automatically.\n' "$previous_vt"
systemd-run --unit=fita-greeter-test --property=Restart=no \
  --property=TimeoutStopSec=10s /usr/bin/greetd --config "$test_config"
test_started=1

processes_ready() {
  ps -eo user=,tty=,comm= | awk '
    $1 == "greeter" && $2 == "tty3" && $3 == "Hyprland" { hyprland = 1 }
    $1 == "greeter" && $2 == "tty3" && $3 == "qs" { quickshell = 1 }
    END { exit !(hyprland && quickshell) }'
}

ready=0
for _ in {1..20}; do
  if processes_ready; then
    sleep 2
    if processes_ready; then ready=1; break; fi
  fi
  systemctl is-active --quiet "$test_unit" || break
  sleep 1
done
# A live process is not enough: reject QML load errors in the test journal.
if (( ready )) && journalctl -u "$test_unit" --since "-2min" --no-pager 2>/dev/null \
    | grep -qi 'is not a type\|QQmlComponent\|failed to load qml'; then
  ready=0
fi

if (( ! ready )); then
  journalctl -u "$test_unit" -n 80 --no-pager >&2 || true
  fail "candidate greeter did not start; live greeter files were not changed"
fi
printf 'Test OK: Hyprland and Quickshell ran as greeter on VT3.\n'
chvt "$previous_vt"; previous_vt=
systemctl stop "$test_unit"; test_started=0
rm -f "$test_config"
rm -rf "$stage"; stage=

# Publish. Back up live files first; restore them if publishing fails.
backup_dir="/var/backups/fita-greeter/$(date +%Y%m%d-%H%M%S)"
install -d -m 0755 "$backup_dir"
[[ -f /etc/greetd/config.toml ]] && cp -a /etc/greetd/config.toml "$backup_dir/greetd-config.toml"
[[ -f $config ]] && cp -a "$config" "$backup_dir/greeter.lua"
[[ -f /etc/pam.d/quickshell ]] && cp -a /etc/pam.d/quickshell "$backup_dir/pam-quickshell"
[[ -d $assets ]] && cp -a "$assets" "$backup_dir/assets"
printf 'backup of previous greeter files: %s\n' "$backup_dir"

restore_backup() {
  [[ -f $backup_dir/greetd-config.toml ]] && cp -a "$backup_dir/greetd-config.toml" /etc/greetd/config.toml
  [[ -f $backup_dir/greeter.lua ]] && cp -a "$backup_dir/greeter.lua" "$config"
  [[ -f $backup_dir/pam-quickshell ]] && cp -a "$backup_dir/pam-quickshell" /etc/pam.d/quickshell
  if [[ -d $backup_dir/assets ]]; then
    rm -rf "$assets"; cp -a "$backup_dir/assets" "$assets"
  fi
}

publish() {
  install -d -o root -g root -m 0755 "$assets" /etc/fita /etc/greetd
  for f in "${qml_files[@]}"; do
    install -o root -g root -m 0644 "$qml_dir/$f" "$assets/$f"
  done
  install -o root -g root -m 0644 "$wallpaper_src" "$assets/wallpaper.png"
  install -o root -g root -m 0644 "$repo/hypr/.config/hypr/greeter.lua" "$config"
  install -o root -g root -m 0644 "$repo/system/etc/greetd/config.toml" /etc/greetd/config.toml
  rm -f /etc/greetd/config.toml.orig
}

if ! publish; then
  restore_backup
  fail "publish failed; previous greeter files restored from $backup_dir"
fi

systemctl enable greetd.service getty@tty1.service getty@tty2.service >/dev/null
printf '\nInstallation complete.\n'
printf 'Reboot and enter your username and password on the login screen.\n'
printf 'VT2 remains as text fallback.\n'
printf 'Rollback: restore the files in %s (see README).\n' "$backup_dir"
