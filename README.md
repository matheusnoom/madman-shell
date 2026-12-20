# madman-shell

Hyprland + Quickshell shell ("Fita"): bar, launcher, network/volume/battery
panels, notifications, wallpaper picker and lockscreen.

## Preview

![madman-shell preview](assets/preview.png)

Stow packages: `hypr`, `shell`, `kitty`, `yazi`. Each package mirrors
`$HOME`; Stow creates the symlinks. This repo is independent: it does not
depend on any dotfiles repo. If you also keep shell/terminal configs
elsewhere (prompt, fzf/`ls` colors, terminal art), install them separately
from that repo.

## Requirements (Arch)

```sh
sudo scripts/install-deps.sh              # core packages (single source: that script)
scripts/install-deps.sh --print           # preview the package list, install nothing
```

Optional: `greetd` (graphical login at boot, see below) and `hyprlock`
(emergency lock fallback only; nothing here calls it automatically).

Hardware assumptions:

- Monitor: generic fallback for any output (`hypr/.config/hypr/monitors.lua`); uncomment the fixed-panel override there (e.g. ThinkPad `eDP-1`) if needed.
- Keyboard ABNT2 `br` + `thinkpad60` (`hypr/.config/hypr/input.lua`, mirrored in the greeter).
- Battery and backlight names are probed (`BAT0`/`BAT1`/`BATT`, `intel_backlight`/`amdgpu_bl0`/`acpi_video0`/`nvidia_0`).

## Installation

Order matters: the PAM service must exist before the lock is enabled.

```sh
git clone <url-do-repo> <clone-dir>
cd <clone-dir>   # repo root, wherever you cloned it

sudo scripts/install-pam.sh     # lock screen PAM service (/etc/pam.d/quickshell)
./scripts/install.sh --dry-run  # preview links, changes nothing
./scripts/install.sh            # stow -R hypr shell kitty yazi + fc-cache
```

If files already exist in `$HOME` where links should go, Stow stops with a
conflict. Back up or remove those files, then run again. Never use
`stow --adopt` here. `install.sh` refuses to apply links while a graphical
session is running (`--dry-run` is always safe; `--force` overrides).
Exit Hyprland first, then install.

`install.sh` also creates `~/Pictures/wallpapers` and
`~/Pictures/Screenshots`. It does not reload Hyprland: start a new graphical
session after installing. Environment variables and autostart only apply on
login. If `/etc/pam.d/quickshell` is missing, `install.sh` refuses to install
the shell (use `--force` only if you accept a lock that cannot unlock).

### Post-install: wallpaper (required for the first-login fallback)

No image ships with this repo. Copy one image to this exact path:

```sh
mkdir -p ~/Pictures/wallpapers
cp /path/to/your-image.png ~/Pictures/wallpapers/wallpaper.png
```

Add more images to the same directory; the wallpaper picker (launcher →
wallpaper) and the lockscreen read from there. Screenshots go to
`~/Pictures/Screenshots`.

### Optional: boot greeter (greetd)

```sh
sudo scripts/install-deps.sh --with-greeter   # core packages + greetd
sudo scripts/install-greeter.sh              # black wallpaper (default)
sudo scripts/install-greeter.sh --wallpaper current   # snapshot of live wallpaper
sudo scripts/install-greeter.sh --wallpaper /path/image.png
```

The script stages the candidate QML/config files, tests them as user
`greeter` on VT3, and only then publishes root-owned copies to
`/etc/fita/greeter.lua`, `/usr/share/fita-greeter/`,
`/etc/greetd/config.toml` and `/usr/local/share/fonts/fita/`. A failed test
changes no live greeter file. Before publishing it backs up the previous
files to `/var/backups/fita-greeter/<timestamp>/` and restores them if
publishing fails. The `greeter` user is created if missing, with a
`/usr/bin/nologin` shell. It also installs `/etc/pam.d/quickshell`.

VTs: **1** graphical login, **2** text fallback login, **3** disposable test.

Uninstall/rollback of the greeter: disable the service and restore the
backup, then remove the root copies:

```sh
sudo systemctl disable greetd.service
sudo cp /var/backups/fita-greeter/<timestamp>/greetd-config.toml /etc/greetd/config.toml
sudo rm -rf /etc/fita /usr/share/fita-greeter /usr/local/share/fonts/fita /etc/pam.d/quickshell
```

(Adjust to the backup you want; without a backup, reinstall your distro's
default `greetd` config instead of deleting `config.toml`.)

### Update

```sh
git pull
./scripts/install.sh          # stow -R removes links of deleted/renamed files
sudo scripts/install-greeter.sh   # only when greeter files changed
```

Start a new session for `environment.lua`/autostart changes. Greeter changes
only apply after re-running `install-greeter.sh`.

### Uninstall (user files only)

```sh
# from the repo root
stow -D -t ~ hypr shell kitty yazi
```

This removes only the symlinks. Root greeter/PAM files need the rollback
steps above.

## Scripts

- `scripts/install-deps.sh` — installs the Arch packages (`pacman -S --needed`); `--with-greeter` also installs `greetd`, `--print` only lists them.
- `scripts/check.sh` — preflight: shell/Lua syntax, Python/TOML parse, `stow` dry-run; missing optional tools (shellcheck, qmllint) are skipped.
- `scripts/install-pam.sh` — installs `/etc/pam.d/quickshell` (backup first). Run before `install.sh`.
- `scripts/install.sh` — `stow -R` the packages, creates picture dirs, runs `fc-cache`. No reload.
- `scripts/install-greeter.sh` — stages, tests on VT3, backs up, then publishes the greeter.
- `scripts/normalize-font.py` — normalizes a downloaded TTF so Qt treats it as monospace.

## Lock and suspend (Super+L / Suspend / idle)

The lock (`Lock.qml` + `LockSurface.qml`) uses `WlSessionLock` + `PamContext`
and authenticates through the `quickshell` PAM service. The current wallpaper
comes from `Wallpaper.qml`/`awww query` (last selected image).

> **WARNING:** do not use `SUPER+L`/Suspend (or leave the screen idle for the
> 45 min idle timeout) before installing `/etc/pam.d/quickshell`. Without the
> PAM service the lock stays closed and can only be exited by killing
> Quickshell from a TTY.

| Item | Where to configure | Value / note |
| --- | --- | --- |
| Lock | `SUPER+L` (`hypr/.config/hypr/keybinds.lua`) or lock button | `qs ipc -c fita call fita lock` / `Lock.lock()` |
| Suspend | Suspend button in notifications (`NotifPanel.qml`) | locks first: `Lock.lockAndSuspend()` |
| Idle timeout | `shell/.config/quickshell/fita/Lock.qml` | `idleTimeoutSec: 2700` (45 min); `0` disables; edit and save |

## Greeter (boot login screen)

At boot there is no Wayland session for `WlSessionLock`; login uses `greetd`
+ `Quickshell.Services.Greetd`, with a username typed on screen (label
`USUÁRIO`; crimson border only on error) and password. The session lock keeps
the logged-in user fixed. Both views are `LockSurface.qml`; the backends are
`Lock.qml` (session) and `greeter.qml` (boot).

Pre-login runs as `greeter` (home `/var/lib/greeter`, `nologin` shell), from
root-owned copies in `/etc/fita/greeter.lua` and `/usr/share/fita-greeter/`.
The installer copies to `/usr/local/share/fonts/fita/NBArchitektProR.ttf`
the installed font at
`~/.local/share/fonts/nb-architekt-pro/NBArchitektProR.ttf` or, if absent,
the system JetBrains font
(`/usr/share/fonts/TTF/JetBrainsMonoNLNerdFont-Regular.ttf`).

Greeter wallpaper: default is `black` (solid `Tokens.cVoid` image). It does
not follow the live `awww` wallpaper; use `--wallpaper current` (snapshot) or
`--wallpaper /path/image.png`. The installer sets the real path via
`FITA_GREETER_WALLPAPER`. To resync after changing `LockSurface.qml`,
`greeter.qml`, `greeter.lua` or the wallpaper, run `install-greeter.sh` again
(the session lock picks changes up immediately through Stow; the greeter
only after recopying).

## Colors — where to change each one

Each app keeps its colors in its own native file. There is no generator;
change the hex in the file below.

| What to change | File | Search term |
| --- | --- | --- |
| Any Quickshell color (bar, panels, launcher, lock) | `shell/.config/quickshell/fita/Tokens.qml` | token name, e.g. `cAccent` |
| Focused window border, Hyprland background | `hypr/.config/hypr/colors.lua` | `accent`, `background` |
| Terminal (background, cursor, ANSI 0–15, tabs) | `kitty/.config/kitty/colors.conf` | color name, e.g. `color1` |
| Yazi (cursor, selection, icons) | `yazi/.config/yazi/theme.toml` | old hex, e.g. `#8ca6c4` (replace-all) |

Quickshell alpha variants (lock gradient, bar glass, volume arc) are also
tokens in `Tokens.qml` (`cVeil*`, `cBarGlass`, `cAccentHalf`, `cAccentStrong`).

If you keep your terminal configs in a separate dotfiles repo, its optional
theme package may hold prompt, fzf/`ls` colors and terminal art (for
example `fita/.config/fita-zsh/colors.zsh` there). This repo does not
depend on that repo being installed.

## Notes

- Main shortcuts: `SUPER+SPACE` launcher, `SUPER+SHIFT+R` network,
  `SUPER+SHIFT+B` battery, `Print` region capture (rest in `keybinds.lua`).
- zsh configuration comes from your own shell setup, kept separate from
  this repo; nothing here requires a specific dotfiles layout.

## Font

The display font **does not ship in the repo or Stow**. `ttf-jetbrains-mono-nerd`
is in the dependencies and serves as fallback. To use NB Architekt Pro R:
download it from OnlineWebFonts (CC BY 4.0), install it in
`~/.local/share/fonts/nb-architekt-pro/` and run `fc-cache -f`.
`install-greeter.sh` copies the installed font (or the system JetBrains font)
to `/usr/local/share/fonts/fita/NBArchitektProR.ttf`. In kitty, icon glyphs
are routed to JetBrainsMono Nerd Font with `symbol_map` (NB Architekt Pro R
has no icons); see `kitty/.config/kitty/kitty.conf`. To change the font, edit
`fontUi` in `Tokens.qml` and `font_family` in `kitty.conf`.
`scripts/normalize-font.py` is only a tool to normalize a downloaded TTF as
monospaced (without it Qt lays out glyphs as proportional).
Known limits: volume/mute use `wpctl`, and `FileView.__text` is a Quickshell
0.3.2 internal — both may need updates on a Quickshell upgrade.
