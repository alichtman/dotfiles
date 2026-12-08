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
bash ~/shallow-backup/dotfiles/.config/scripts/setup.sh
```

[`setup.sh`](.config/scripts/setup.sh) installs the [`Brewfile`](.config/homebrew/Brewfile), links `gh` into `/usr/local/bin`, installs `shallow-backup` with `uv` if it is missing, runs `shallow-backup --reinstall-dots`, and copies `/etc/zshenv` into place (needs `sudo`).

## `zsh` Startup Chain

`zsh` reads these in order:

1. `/etc/zshenv`, in every shell. It sets `XDG_CONFIG_HOME` and `ZDOTDIR=~/.config/zsh`; without it `zsh` looks in `$HOME` and reads none of the files below.
2. `$ZDOTDIR/.zshenv`, in every shell: environment variables and `PATH`.
3. `/etc/zprofile`, then `$ZDOTDIR/.zprofile`, in login shells. Ours is empty.
4. `/etc/zshrc`, then `$ZDOTDIR/.zshrc`, in interactive shells: prompt, plugins and completion. Ours sources `~/.config/.secrets` if it exists, then `.aliases` and `.zfunctions`.

`/etc/zshenv` must not source `.zshenv` itself: `zsh` reads it next anyway, so it would run twice.

On Debian/Ubuntu the system files live in `/etc/zsh/` (`/etc/zsh/zshenv`, `/etc/zsh/zshrc`) and `/etc/zshenv` is never read. `setup.sh` does not handle that.

## Notes

- These configs depend on a number of external programs which are not all documented in the dotfiles.
- I highly recommend that you do not straight up copy these dotfiles. If you want to use them, read through them and understand how they work. Then take the parts of them that are relevant to your workflow.
