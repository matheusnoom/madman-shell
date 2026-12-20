#!/bin/sh
# Preflight checks for a fresh clone: script syntax, Lua syntax, Python/TOML
# parse, and a stow dry-run. Tools that are not installed are reported as
# skipped, not failed. Exit status is non-zero only if a check fails.
set -u

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
cd "$repo"
failures=0

run() {
  desc=$1; shift
  if "$@" >/dev/null 2>&1; then
    echo "ok: $desc"
  else
    echo "FAIL: $desc" >&2
    failures=$((failures + 1))
  fi
}

skip() { echo "skip: $1 (not installed)"; }

# --- shell syntax, interpreter taken from each script's shebang ---
for script in scripts/*.sh; do
  case $(sed -n '1s|^#!||p' "$script") in
    *bash*) run "bash -n $script" bash -n "$script" ;;
    *)      run "sh -n $script" sh -n "$script" ;;
  esac
done

# --- Lua syntax (parse only; hl.* globals are provided by Hyprland) ---
if command -v luac >/dev/null 2>&1; then
  for lua in hypr/.config/hypr/*.lua; do
    run "luac -p $lua" luac -p "$lua"
  done
else
  skip "luac"
fi

# --- Python helper and TOML configs parse ---
if command -v python3 >/dev/null 2>&1; then
  run "python parse scripts/normalize-font.py" \
    python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' scripts/normalize-font.py
  run "toml parse system/etc/greetd/config.toml" \
    python3 -c 'import sys,tomllib; tomllib.load(open(sys.argv[1],"rb"))' system/etc/greetd/config.toml
else
  skip "python3"
fi

# --- optional linters ---
if command -v shellcheck >/dev/null 2>&1; then
  run "shellcheck scripts/*.sh" shellcheck -S warning scripts/*.sh
else
  skip "shellcheck"
fi
if command -v qmllint >/dev/null 2>&1; then
  run "qmllint shell/.config/quickshell/fita" qmllint shell/.config/quickshell/fita
else
  skip "qmllint"
fi

# --- stow dry-run with the same package list as install.sh ---
packages=$(sed -n 's/^packages="\(.*\)"/\1/p' scripts/install.sh)
if [ -z "$packages" ]; then
  echo "FAIL: could not read packages= from scripts/install.sh" >&2
  failures=$((failures + 1))
elif command -v stow >/dev/null 2>&1; then
  tmp=$(mktemp -d)
  # shellcheck disable=SC2086 # word splitting of the package list is intended
  if stow -n -t "$tmp" $packages >/dev/null 2>&1; then
    echo "ok: stow dry-run ($packages)"
  else
    echo "FAIL: stow dry-run ($packages)" >&2
    failures=$((failures + 1))
  fi
  rm -rf "$tmp"
else
  skip "stow"
fi

if [ "$failures" -gt 0 ]; then
  echo "check: $failures failure(s)" >&2
  exit 1
fi
echo "check: all enabled checks passed"
