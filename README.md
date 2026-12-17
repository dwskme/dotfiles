# macOS Dotfiles

Keyboard-first (mouse-compatible) macOS dev setup managed with GNU Stow.

## Stack

| Layer | Tool |
| :--- | :--- |
| **Window Manager** | [OmniWM](https://omniwm.app) (Dwindle BSP, Kanji `一`–`九` workspaces, auto-hiding bar) |
| **Terminal** | Ghostty (native Metal, `JetBrainsMono Nerd Font`) |
| **Multiplexer** | Zellij (compact, frameless, auto-launched) |
| **Shell & Prompt** | Fish (vi-mode) + Starship + Atuin + Zoxide + fzf |
| **Theming** | Wallust (dynamic wallpaper colors + built-in presets) |
| **Core TUIs** | `nvim` (NvChad), `yazi`, `lazygit`, `serie`, `lazydocker`, `k9s`, `lazysql`, `posting`, `tv` (television), `btop`, `herdr`, `tokscale` |

## OmniWM Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Option + 1..9` | Switch workspace (`一`–`九`) |
| `Option + Shift + 1..9` | Move window to workspace |
| `Option + H / J / K / L` | Focus window (left / down / up / right) |
| `Option + Shift + H / J / K / L` | Move window |
| `Option + F` | Toggle fullscreen |
| `Option + Shift + Space` | Toggle floating |
| `Option + E` / `Option + S` | Toggle / swap split |
| `Option + Shift + B` | Balance window sizes |
| `Control + Option + L` | Toggle workspace layout (Dwindle / Niri) |
| `Option + \`` | Toggle Ghostty Quake dropdown |
| `Control + Option + Space` | Command palette |
| `Option + Shift + O` | Workspace overview |
| `Cmd + Tab` / `Option + Tab` | Window switcher (active workspace / all workspaces) |

## Ghostty & Zellij

| Shortcut | Action |
| :--- | :--- |
| `Cmd + Shift + R` | Reload Ghostty config & Wallust colors |
| `Ctrl + F` | Toggle Zellij floating pane |
| `Ctrl + G` | Lock / unlock Zellij (for Neovim) |
| `Ctrl + P` / `Ctrl + T` / `Ctrl + O` | Zellij pane / tab / session modes |

## Theming (Wallust)

```fish
theme                   # fzf picker (Tokyo-Night, Catppuccin-Mocha, Kanagawa, Gruvbox-Dark, ...)
theme Tokyo-Night       # Apply preset directly
wall                    # Pick wallpaper from ~/Pictures, set macOS desktop & regenerate colors
wall /path/to/img       # Apply specific wallpaper + colors
setwall                 # Launch your Rust setwall app (~/.cargo/bin/setwall)
```

Press `Cmd + Shift + R` in Ghostty after switching themes to reload live.

## Shell Aliases

| Command | Tool |
| :--- | :--- |
| `v` | `nvim` |
| `y` | `yazi` (cd on exit) |
| `lg` / `sr` | `lazygit` / `serie` |
| `ld` / `k` / `kx` | `lazydocker` / `kubectl` / `kubectx` |
| `sql` / `post` | `lazysql` / `posting` |
| `tv` | `television` fuzzy finder |
| `hr` / `tok` | `herdr` / `tokscale` |
| `wall` / `setwall` | Wallust wallpaper+theme / Rust `setwall` app |

## Apply / Restow

```fish
stow -R -d ~/dotfiles -t ~/.config .config
```
