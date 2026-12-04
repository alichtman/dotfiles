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

if ! command -v shallow-backup >/dev/null; then
    echo "shallow-backup not found: https://github.com/alichtman/shallow-backup#installation" >&2
    exit 1
fi

# Config and git repo go in first so shallow-backup has nothing to prompt for.
mkdir -p "$CONFIG"
cp "$DOTS/.config/shallow-backup.json" "$CONFIG/"
git init -q "$BACKUP"
shallow-backup --reinstall-dots --no-splash

# shallow-backup cannot write to /etc without root, so zshenv (it sets ZDOTDIR) is copied here.
sudo cp "$DOTS/:etc/zshenv" /etc/zshenv

# Debian/Ubuntu zsh reads /etc/zsh/zshenv instead, so that file gets one line that sources ours.
HOOK='[ -r /etc/zshenv ] && . /etc/zshenv'
if [ -f /etc/zsh/zshenv ] && ! grep -qxF "$HOOK" /etc/zsh/zshenv; then
    echo "$HOOK" | sudo tee -a /etc/zsh/zshenv >/dev/null
fi
