#!/usr/bin/env bash
# New machine setup: install the Brewfile, then restore the dotfiles with shallow-backup.
set -euo pipefail

DOTS="${XDG_DATA_HOME:-$HOME/.local/share}/shallow-backup/dotfiles" # must match dotfiles_path in shallow-backup.json

[ -d "$DOTS/.git" ] || git clone https://github.com/alichtman/dotfiles "$DOTS"

# Homebrew is installed on macOS if missing; on Linux it is only used if already there.
if ! command -v brew >/dev/null && [ "$(uname -s)" = Darwin ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
fi
if command -v brew >/dev/null; then
    brew bundle --file "$DOTS/.config/homebrew/Brewfile"
fi

# The Brewfile installs shallow-backup. Without Homebrew, or if it's older than v7.0, it comes from GitHub with uv,
# which is installed first if missing.
# UV_NO_MODIFY_PATH keeps the installer out of the shell profiles: .zshenv already has ~/.local/bin on PATH.
if ! { shallow-backup --help 2>/dev/null || true; } | grep -e --restore-dots-from-repo >/dev/null; then
    export PATH="$HOME/.local/bin:$PATH"
    command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
    uv tool install --force git+https://github.com/alichtman/shallow-backup
fi

# Uses the config in the repo, and asks before replacing files that are different.
shallow-backup --no-splash --restore-dots-from-repo "$DOTS"

# shallow-backup cannot write to /etc without root, so zshenv (it sets ZDOTDIR) is copied here.
sudo cp "$DOTS/:etc/zshenv" /etc/zshenv
