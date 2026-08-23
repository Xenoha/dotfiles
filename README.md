# Dotfiles

Personal configuration files managed with [GNU Stow](https://www.gnu.org/software/stow/).

## What's Included

| Package | Description |
|---------|-------------|
| `nvim`  | Neovim config — Lazy plugin manager, blink.cmp, Telescope, Treesitter, Mason LSP, Biome, Tokyonight |
| `zsh`   | Zsh shell config |
| `tmux`  | Tmux config — vim-tmux-navigator, resurrect, continuum, Tokyo Night theme |
| `aws`   | AWS CLI config (profiles only, no credentials) |

## Requirements

- Ubuntu 22.04+ (tested on 26.04 Wayland)
- [GNU Stow](https://www.gnu.org/software/stow/) (`sudo apt install stow`)
- [Neovim](https://neovim.io/) 0.11+
- [Tmux](https://github.com/tmux/tmux) 3.2+
- [wl-clipboard](https://github.com/bugaevc/wl-clipboard) (`sudo apt install wl-clipboard`) — for Wayland clipboard in tmux
- A [Nerd Font](https://www.nerdfonts.com/) for icons

## Installation

```bash
# Clone the repo
git clone git@github.com:Xenoha/dotfiles.git ~/dotfiles

# Deploy all packages
cd ~/dotfiles
stow nvim zsh tmux aws

# Or deploy selectively
stow nvim tmux
```

## Uninstalling

```bash
# Remove symlinks for a package
cd ~/dotfiles
stow -D nvim

# Remove all
stow -D nvim zsh tmux aws
```

## Updating

After making changes to any config file:

```bash
cd ~/dotfiles
git add -A
git commit -m "description of change"
git push
```

## Post-Install

- **Neovim**: Open `nvim` and Lazy will auto-install plugins. Run `:Mason` to install LSP servers.
- **Tmux**: Press `Ctrl-a I` (capital I) to install TPM plugins.
- **Zsh**: Ensure your shell is set to zsh (`chsh -s $(which zsh)`).
