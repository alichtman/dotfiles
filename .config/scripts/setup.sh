#!/usr/bin/env bash
# New machine setup: install the Brewfile, then restore the dotfiles with shallow-backup.
set -euo pipefail

BACKUP="$HOME/shallow-backup" # must match backup_path in shallow-backup.json
DOTS="$BACKUP/dotfiles"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

[ -d "$DOTS/.git" ] || git clone https://github.com/alichtman/dotfiles "$DOTS"

# Homebrew is installed on macOS if missing; on Linux it is only used if already there.
if ! command -v brew >/dev/null && [ "$(uname -s)" = Darwin ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
fi
if command -v brew >/dev/null; then
    brew bundle --file "$DOTS/.config/homebrew/Brewfile"
fi

# git/config calls gh at /usr/local/bin/gh on every machine, so link it there if missing.
if command -v gh >/dev/null && [ ! -e /usr/local/bin/gh ]; then
    sudo mkdir -p /usr/local/bin
    sudo ln -sf "$(command -v gh)" /usr/local/bin/gh
fi

# The Brewfile installs shallow-backup. Without Homebrew it comes from uv, which is installed first if missing.
# UV_NO_MODIFY_PATH keeps the installer out of the shell profiles: .zshenv already has ~/.local/bin on PATH.
if ! command -v shallow-backup >/dev/null; then
    export PATH="$PATH:$HOME/.local/bin"
    command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
    uv tool install shallow-backup
fi

# Config and git repo go in first so shallow-backup has nothing to prompt for.
mkdir -p "$CONFIG"
cp "$DOTS/.config/shallow-backup.json" "$CONFIG/"
git init -q "$BACKUP"
shallow-backup --reinstall-dots --no-splash

# shallow-backup cannot write to /etc without root, so zshenv (it sets ZDOTDIR) is copied here.
sudo cp "$DOTS/:etc/zshenv" /etc/zshenv
