# `alichtman`'s Dotfiles

I manage my dotfiles from `macOS` and `Fedora-based Linux` machines simultaneously, so these dotfiles were written with compatibility in mind. The `XDG Base Directory Specification` was followed as much as possible.

Dotfiles managed with [`shallow-backup`](https://github.com/alichtman/shallow-backup/).

My default setup consists mainly of:

- `git`
- `neovim`
- `tmux`
- `zsh`

## `tmux` / `vim` Demos

![Tmux Demo](img/tmux.png)
![Vim Demo](img/vim0.png)
![Vim Demo](img/vim1.png)
![Vim Demo](img/vim2.png)
![Vim Demo](img/vim3.png)
![Vim Demo](img/vim4.png)
![Vim Demo](img/vim5.png)
![Vim Demo](img/vim6.png)

## Setup

On a new machine:

```sh
git clone https://github.com/alichtman/dotfiles ~/shallow-backup/dotfiles
bash ~/shallow-backup/dotfiles/.config/dotfiles/setup.sh
```

[`setup.sh`](.config/dotfiles/setup.sh) installs the [`Brewfile`](.config/homebrew/Brewfile), links `gh` into `/usr/local/bin`, runs `shallow-backup --reinstall-dots`, and copies `/etc/zshenv` into place (needs `sudo`).

## `zsh` Startup Chain

1. `/etc/zshenv` (`/etc/zsh/zshenv` on Debian/Ubuntu) sets `XDG_CONFIG_HOME` and `ZDOTDIR=~/.config/zsh`.
2. `zsh` then reads `.zshenv`, `.zprofile` (login shells) and `.zshrc` (interactive shells) from `$ZDOTDIR`.
3. `.zshrc` sources `~/.config/.secrets` if it exists, then `.aliases` and `.zfunctions`.

## Notes

- These configs depend on a number of external programs which are not all documented in the dotfiles.
- I highly recommend that you do not straight up copy these dotfiles. If you want to use them, read through them and understand how they work. Then take the parts of them that are relevant to your workflow.
