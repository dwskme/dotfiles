# riceSpice — Material 3 macOS Dotfiles

Fast, keyboard-first, `end4-pC`-inspired **Material Design 3** setup for macOS — powered by **Rift** (Rust), **StableBar**, **`matugen`**, **`setwall`**, **Ghostty**, and a native SwiftUI desktop widget & Settings suite (`ricespice-desktop`).

> **Zero SIP changes. Zero `sudo` hacks. Zero Electron bloat.**

---

## Stack

| Layer | Tool | Purpose |
| :--- | :--- | :--- |
| **Window Manager** | [Rift](https://github.com/acsandmann/rift) | Rust tiling WM (120Hz spring animations, BSP + Niri scrolling + Stack, 5 Kanji workspaces `一`–`五`) |
| **Top Bar** | [StableBar](https://github.com/stablebox/StableBar) | Single unified bar synced to Rift workspaces (clean labels, no app-icon clutter) |
| **Desktop Widgets & GUI** | `ricespice-desktop` | Native SwiftUI: 8 always-draggable M3 widgets + Settings & Wallhaven browser |
| **Color Engine** | [matugen](https://github.com/InioX/matugen) | Wallpaper → Material 3 palettes for Ghostty, Zellij, Fish, btop, Yazi, Zed, Obsidian, Discord, Spicetify, VS Code, Chrome & macOS |
| **Wallpaper Picker** | `setwall` | GPU-accelerated animated picker wrapped by `wall` |
| **Terminal & Shell** | Ghostty · Zellij · Fish · Starship | Native Metal terminal with live M3 theme reload |
| **Core TUIs** | `nvim`, `yazi`, `lazygit`, `lazydocker`, `k9s`, `lazysql`, `btop`, `tv`, `fzf` | Keyboard-first daily dev tools |

---

## Quick Start

```bash
git clone https://github.com/dwskme/dotfiles.git ~/dotfiles
cd ~/dotfiles

# Preview everything first
./install.sh --dry-run

# Full fresh-Mac setup (Homebrew, Rift, StableBar, Ghostty, TUIs, fonts, matugen, widgets)
./install.sh

# Skip optional apps (Zed, Obsidian, Discord, Spotify)
./install.sh --skip-apps

# Existing Mac — just backup, compile widgets, symlink & reload
./install.sh --dots-only

# Rollback to latest backup
./uninstall.sh
```

> **One-time macOS step:** After installing, grant **Rift** permission in **System Settings → Privacy & Security → Accessibility**, and set **Control Center → Automatically hide and show the menu bar → Always**.

---

## How It Works

```text
wall (setwall GPU picker) or riceSpice Settings GUI (Local / Wallhaven)
  └── sets macOS wallpaper + Dark/Light mode + Graphite accent (-1)
  └── runs matugen (9 Material 3 schemes)
        ├── Ghostty (live USR2 reload) · Zellij · Fish · btop · Yazi
        ├── Zed · Obsidian CSS · Discord CSS · Spicetify · VS Code · Chrome
        └── ~/.cache/ricespice/palette.json
              └── live-watched by ricespice-desktop (8 draggable M3 widgets)
```

---

## Workspaces (`一`–`五`)

| Key | Kanji | Dedicated Apps |
| :--- | :---: | :--- |
| `Option + 1` | `一` | **Ghostty** (Terminal) |
| `Option + 2` | `二` | **Antigravity / Zed** (Code) |
| `Option + 3` | `三` | **Chrome / Brave** (Web) |
| `Option + 4` | `四` | **Spotify / Discord** (Media & Chat) |
| `Option + 5` | `五` | **Misc / Free** |

---

## Rift Keybindings (`Option` = SUPER)

| Shortcut | Action |
| :--- | :--- |
| `Option + 1..5` / `+ Shift` | Switch workspace / Move window to workspace |
| `Option + H / J / K / L` / `+ Shift` | Focus / Move window tile |
| `Option + Q` | Close focused window |
| `Option + F` / `+ Shift` | Fullscreen (edge-to-edge below StableBar) / Within gaps |
| `Option + Shift + Space` | Toggle floating window (centered) |
| `Option + E` | Toggle split orientation |
| `Option + Shift + B` | Balance window sizes |
| `Option + -` / `Option + =` | Shrink / Grow focused window |
| `Option + Tab` | Rift Overview |
| `Option + \` | Switch to last workspace |
| `Option + Z` | Toggle Rift on current Space |
| `Ctrl + Option + 1..4` | Per-workspace layout: BSP / Scrolling / Master-Stack / Stack |
| `Option + Enter` | Open Ghostty |
| `Option + W` | Pick wallpaper (`wall`) |
| `Option + ,` | Open `riceSpice Settings` GUI |

---

## Daily Commands

```bash
wall                              # Launch setwall picker & apply Material 3 theme
wall --random                     # Random wallpaper + M3 theme
wall --mode toggle                # Toggle Dark / Light mode
wall --scheme scheme-expressive   # Switch M3 color scheme live
ricespice settings                # Open Settings & Wallhaven GUI (1080p/2K/4K)
ricespice                         # Open interactive TUI (presets, schemes, keys)
ricespice preset save <name>      # Save current setup as a preset
ricespice preset apply <name>     # Apply a saved preset in one command
ricespice widgets on|off|restart  # Control desktop widgets
ricespice doctor                  # Health check (Rift, StableBar, widgets, themes)
```

---

## Desktop Widgets (`ricespice-desktop`)

All 8 widgets are **native SwiftUI**, sit **behind all app windows**, live-recolor with `matugen`, and are **always draggable** (positions save automatically to `~/.config/ricespice/layout.json`):

1. **Cookie Analog Clock** — click to cycle shapes (Cookie / Hexagon / Flower / Circle / Squircle)
2. **Media + Synced Lyrics** — `nowplaying-cli` + live karaoke lyrics from `lrclib.net`
3. **User Profile Card** — avatar, uptime, weather, Lock / Settings / Sleep
4. **CPU / RAM / Disk Tiles** — native Darwin metrics (click for Activity Monitor)
5. **Shaped Wallpaper Cutout** — auto-synced to live desktop wallpaper (click to cycle shapes)
6. **World Clocks** — Tokyo / London / New York mini analog clocks
7. **Interactive To-Do** — add, check, and delete tasks inline
8. **Month Calendar** — current week strip with today highlight

---

## Repo Layout

```text
~/dotfiles
├── install.sh              # Modular macOS installer (--dots-only, --skip-apps, --dry-run)
├── uninstall.sh            # Stops services & restores latest ~/riceSpice-backup
├── .config/
│   ├── rift/config.toml    # Rift WM config, Kanji workspaces, Option keybinds
│   ├── stablebar/          # StableBar config.json (synced, clean label-only workspaces)
│   ├── matugen/            # Material 3 config & app templates
│   ├── ricespice/presets/  # Saved 1-click theme presets
│   ├── ghostty/ · zellij/ · fish/ · btop/ · nvim/ · atuin/ · fastfetch/ · lazygit/
│   └── starship.toml
└── .local/bin/
    ├── wall                # setwall → matugen → app reload pipeline
    ├── ricespice           # CLI / TUI control center & doctor
    ├── ricespice-desktop.swift
    └── ricespice-macos-tweaks
```
