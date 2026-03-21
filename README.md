# Dotfiles

Personal shell, editor, and Homebrew configuration for macOS. Configs live in this repository and are symlinked into `$HOME` with [`link.sh`](link.sh).

## Quick start

Clone the repo anywhere you like, then run the linker from the repository root:

```bash
./link.sh
```

The script creates symlinks for:

| Target | Source |
|--------|--------|
| `~/.config/nvim` | `nvim/.config/nvim` |
| `~/.zshrc`, `~/.zprofile`, `~/.zshenv` | `zsh/` |
| `~/.tmux.conf` | `tmux/.tmux.conf` |
| `~/.Brewfile` | `brew/Brewfile` |

If a path already exists and is a regular file or directory, it is renamed to `*.bak.<timestamp>` before linking. Existing symlinks at those paths are removed and replaced.

## Homebrew

After linking, install or update packages from the Brewfile:

```bash
brew bundle --global
```

(`--global` reads `~/.Brewfile`, which points at this repo after `./link.sh`.)

## Layout

```
.
├── brew/Brewfile      # Homebrew Bundle manifest
├── link.sh            # Symlink everything into $HOME
├── nvim/.config/nvim/ # Neovim (init.vim, coc-settings.json, …)
├── tmux/.tmux.conf
└── zsh/               # .zshrc, .zprofile, .zshenv
```

## Requirements

- **Shell:** Bash 4+ is fine for `link.sh`; your interactive shell is zsh per the bundled configs.
- **Neovim / tmux / Homebrew:** Install as needed for your machine; the Brewfile lists what this setup expects when using Homebrew.
