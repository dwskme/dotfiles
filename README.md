# riceSpice — Material 3 macOS Dotfiles

Fast, keyboard-first `end4-pC`-inspired Material Design 3 setup for macOS.

## Stack
| Layer | Tool |
| :--- | :--- |
| **Window Manager** | **Rift** (Rust, 120Hz spring animations, BSP + Niri scrolling + stack, 5 Kanji workspaces `一`–`五`) |
| **Top Bar** | **StableBar** (unified non-fullscreen bar with native Rift workspaces) |
| **Desktop Widgets & GUI** | **`ricespice-desktop`** (native SwiftUI — 8 draggable M3 widgets + Settings/Wallhaven GUI) |
| **Color Engine** | **`matugen`** (wallpaper → Material 3 palettes for OmniWM, Ghostty, Zellij, Fish, btop, Yazi, Zed, Obsidian, Discord, Spicetify, VS Code, Chrome, macOS) |
| **Wallpaper Picker** | **`setwall`** (GPU shader picker wrapped by `wall`) |
| **Terminal** | **Ghostty** + **Zellij** + **Fish** + **Starship** |

## How It Works
1. Pick a wallpaper via `wall` (`setwall`) or the **Settings GUI** (`ricespice settings` → Local / Wallhaven).
2. `wall` sets the macOS wallpaper, runs `matugen` (Light/Dark + 9 M3 schemes), and live-reloads Ghostty, Fish, Spicetify, OmniWM, and `ricespice-desktop` widgets.
3. `ricespice-desktop` renders 8 always-draggable interactive widgets behind all windows (Cookie Clock, Media + Synced Lyrics, User Profile, CPU/RAM/Disk, Wallpaper Cutout, World Clocks, To-Do, Calendar) and saves positions to `~/.config/ricespice/layout.json`.

## Workspaces (`Option + 1..5`)
* `一` (`1`): **Ghostty** (Terminal)
* `二` (`2`): **Antigravity / Zed** (Code)
* `三` (`3`): **Chrome / Brave** (Web)
* `四` (`4`): **Spotify / Discord** (Media & Chat)
* `五` (`5`): **Misc / Free**

## Keybindings (`Option` = SUPER)
| Shortcut | Action |
| :--- | :--- |
| `Option + 1..5` / `+ Shift` | Switch workspace / Move window |
| `Option + H / J / K / L` / `+ Shift` | Focus / Move window |
| `Option + Q` | Close focused window |
| `Option + F` | Instant in-workspace fullscreen (tiling-friendly) |
| `Option + Shift + Space` | Toggle floating window |
| `Option + E` / `Option + S` | Toggle / Swap Dwindle split |
| `Option + Shift + B` | Balance window sizes |
| `Option + -` / `Option + =` | Shrink / Grow window |
| `Option + Space` / `Option + V` | Unified Command Palette / Clipboard History |
| `Option + Tab` | Workspace Overview |
| `Option + \`` | Ghostty Quake Terminal |
| `Option + 0` / `+ Shift` | Toggle / Assign Scratchpad |
| `Control + Option + L` | Toggle Dwindle / Niri layout |

## Commands
```bash
wall                                  # Pick wallpaper (setwall) & apply M3 theme
wall --random                         # Random wallpaper + M3 theme
wall --mode toggle                    # Toggle Dark / Light
wall --scheme scheme-expressive       # Switch M3 color scheme live
ricespice settings                    # Open native Settings & Wallhaven GUI
ricespice                             # Open interactive TUI (presets, schemes, keys)
ricespice preset apply <name>         # Apply 1-click preset
ricespice preset save <name>          # Save current setup as preset
ricespice widgets on|off|restart      # Control desktop widgets
ricespice doctor                      # Health check
```

## Install / Rollback
```bash
./install.sh --dry-run
./install.sh
./uninstall.sh
```
