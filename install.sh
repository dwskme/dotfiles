#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
#  riceSpice — Clean macOS Setup Installer (Rift + StableBar + matugen + Ghostty)
#  Usage:
#    ./install.sh                Full fresh-Mac install (apps, tools, dots, tweaks)
#    ./install.sh --dots-only    Only backup, compile widgets, symlink & reload
#    ./install.sh --skip-apps    Skip optional GUI apps (Obsidian, Discord, etc.)
#    ./install.sh --dry-run      Preview actions without changing anything
# =============================================================================

DRY_RUN=0
DOTS_ONLY=0
SKIP_APPS=0

for arg in "$@"; do
    case "$arg" in
        --dry-run)   DRY_RUN=1 ;;
        --dots-only) DOTS_ONLY=1 ;;
        --skip-apps) SKIP_APPS=1 ;;
        --help|-h)
            sed -n '4,10p' "${BASH_SOURCE[0]}"
            exit 0
            ;;
        *)
            echo "Unknown flag: $arg (try --help)" >&2
            exit 1
            ;;
    esac
done

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

step() { printf "\n${BLUE}${BOLD}==>${NC} ${BOLD}%s${NC}\n" "$1"; }
ok()   { printf "  ${GREEN}✓${NC} %s\n" "$1"; }
warn() { printf "  ${YELLOW}!${NC} %s\n" "$1"; }
run()  {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf "  ${YELLOW}[dry-run]${NC} %s\n" "$*"
    else
        "$@"
    fi
}

echo ""
printf "${BOLD}  riceSpice macOS Installer${NC}\n"
printf "  Source: %s\n" "$DOTFILES_DIR"
[ "$DRY_RUN" -eq 1 ] && warn "Dry-run mode enabled — no changes will be made."

# -----------------------------------------------------------------------------
# 1. Core Dependencies (skipped on --dots-only)
# -----------------------------------------------------------------------------
if [ "$DOTS_ONLY" -eq 0 ]; then
    step "Checking Xcode Command Line Tools & Homebrew"
    if ! xcode-select -p >/dev/null 2>&1; then
        run xcode-select --install
    else
        ok "Xcode Command Line Tools ready"
    fi

    if ! command -v brew >/dev/null 2>&1; then
        run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        ok "Homebrew ready"
    fi

    step "Installing core CLI & TUI packages"
    run brew tap acsandmann/tap
    run brew tap stablebox/tap
    CORE_FORMULAE=(
        fish starship zellij neovim yazi btop
        lazygit lazydocker k9s lazysql
        fzf television fd ripgrep jq eza bat zoxide atuin fastfetch
        gh stow nowplaying-cli spicetify-cli
        acsandmann/tap/rift
    )
    run brew install "${CORE_FORMULAE[@]}"

    step "Installing core GUI apps & fonts"
    CORE_CASKS=(
        ghostty
        stablebox/tap/stablebar
        raycast
        shottr
        font-jetbrains-mono-nerd-font
        font-rubik
        font-gabarito
    )
    run brew install --cask "${CORE_CASKS[@]}"

    if [ "$SKIP_APPS" -eq 0 ]; then
        step "Installing optional apps (pass --skip-apps to skip)"
        OPT_CASKS=(zed obsidian discord spotify)
        run brew install --cask "${OPT_CASKS[@]}"
    else
        ok "Skipped optional apps"
    fi

    step "Installing matugen (Material 3 color engine)"
    if command -v matugen >/dev/null 2>&1; then
        ok "matugen already installed"
    elif command -v cargo >/dev/null 2>&1; then
        run cargo install matugen
    else
        warn "cargo not found — install Rust (https://rustup.rs) then run: cargo install matugen"
    fi

    if ! command -v setwall >/dev/null 2>&1; then
        warn "setwall not found — install it so 'wall' can launch the GPU wallpaper picker"
    fi
fi

# -----------------------------------------------------------------------------
# 2. Backup Existing Configs
# -----------------------------------------------------------------------------
BACKUP_DIR="$HOME/riceSpice-backup/$(date +%Y%m%d-%H%M%S)"
step "Backing up existing configs to $BACKUP_DIR"
run mkdir -p "$BACKUP_DIR/config"
CONFIG_DIRS=(atuin btop fastfetch fish ghostty lazygit matugen ricespice rift zellij)
for item in "${CONFIG_DIRS[@]}"; do
    if [ -e "$HOME/.config/$item" ]; then
        run cp -RL "$HOME/.config/$item" "$BACKUP_DIR/config/$item" 2>/dev/null || true
    fi
done
if [ -e "$HOME/.config/starship.toml" ]; then
    run cp -L "$HOME/.config/starship.toml" "$BACKUP_DIR/config/starship.toml" 2>/dev/null || true
fi
if [ -e "$HOME/.config/stablebar/config.json" ]; then
    run mkdir -p "$BACKUP_DIR/config/stablebar"
    run cp -L "$HOME/.config/stablebar/config.json" "$BACKUP_DIR/config/stablebar/config.json" 2>/dev/null || true
fi
ok "Backup step complete"

# -----------------------------------------------------------------------------
# 3. Compile Native SwiftUI Desktop Widgets (ricespice-desktop)
# -----------------------------------------------------------------------------
step "Compiling ricespice-desktop (native SwiftUI widgets & Settings GUI)"
run swiftc -O "$DOTFILES_DIR/.local/bin/ricespice-desktop.swift" -o "$DOTFILES_DIR/.local/bin/ricespice-desktop"
run chmod +x \
    "$DOTFILES_DIR/.local/bin/wall" \
    "$DOTFILES_DIR/.local/bin/ricespice" \
    "$DOTFILES_DIR/.local/bin/ricespice-desktop" \
    "$DOTFILES_DIR/.local/bin/ricespice-macos-tweaks"
ok "Compiled & marked scripts executable"

# -----------------------------------------------------------------------------
# 4. Symlink Dotfiles into ~/.config & ~/.local/bin
# -----------------------------------------------------------------------------
step "Symlinking configs into ~/.config and scripts into ~/.local/bin"
run mkdir -p "$HOME/.config" "$HOME/.config/stablebar" "$HOME/.local/bin"

for item in "${CONFIG_DIRS[@]}"; do
    if [ -d "$DOTFILES_DIR/.config/$item" ]; then
        if [ -d "$HOME/.config/$item" ] && [ ! -L "$HOME/.config/$item" ]; then
            run rm -rf "$HOME/.config/$item"
        fi
        run ln -sfn "$DOTFILES_DIR/.config/$item" "$HOME/.config/$item"
    fi
done

run ln -sfn "$DOTFILES_DIR/.config/starship.toml" "$HOME/.config/starship.toml"
run ln -sfn "$DOTFILES_DIR/.config/stablebar/config.json" "$HOME/.config/stablebar/config.json"

for bin in wall ricespice ricespice-desktop ricespice-macos-tweaks; do
    run ln -sfn "$DOTFILES_DIR/.local/bin/$bin" "$HOME/.local/bin/$bin"
done
ok "All symlinks updated"

# -----------------------------------------------------------------------------
# 5. LaunchAgent & macOS Speed Tweaks
# -----------------------------------------------------------------------------
step "Applying macOS speed tweaks & LaunchAgent for desktop widgets"
run "$HOME/.local/bin/ricespice-macos-tweaks" apply

PLIST="$HOME/Library/LaunchAgents/com.ricespice.desktop.plist"
if [ "$DRY_RUN" -eq 1 ]; then
    printf "  ${YELLOW}[dry-run]${NC} Write LaunchAgent %s\n" "$PLIST"
else
    mkdir -p "$HOME/Library/LaunchAgents"
    cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>com.ricespice.desktop</string>
  <key>ProgramArguments</key><array><string>$HOME/.local/bin/ricespice-desktop</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict>
</plist>
EOF
fi
ok "LaunchAgent configured"

# -----------------------------------------------------------------------------
# 6. Start Services & Verify
# -----------------------------------------------------------------------------
step "Starting Rift, StableBar & desktop widgets"
if [ "$DOTS_ONLY" -eq 0 ]; then
    run brew services start acsandmann/tap/rift || true
    run open -a StableBar || true
fi
run "$HOME/.local/bin/ricespice" widgets restart
if [ ! -s "$HOME/.cache/ricespice/palette.json" ]; then
    run "$HOME/.local/bin/ricespice" preset apply illogical-dark || true
fi

if [ "$DRY_RUN" -eq 0 ]; then
    "$HOME/.local/bin/ricespice" doctor
fi

printf "\n${GREEN}${BOLD}Done!${NC} Quick tips:\n"
echo "  • Grant Rift Accessibility in System Settings → Privacy & Security → Accessibility"
echo "  • Run 'ricespice settings' (or Option + ,) to open the theme & Wallhaven GUI"
echo "  • Run 'wall' (or Option + W) to pick a wallpaper & recolor everything"
echo ""
