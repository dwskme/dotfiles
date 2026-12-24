#!/usr/bin/env bash
set -euo pipefail

# riceSpice one-click installer (supports --dry-run)
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "==> riceSpice installer (source: $DOTFILES_DIR, dry-run=$DRY_RUN)"

if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] Would symlink .config/{matugen,ricespice,omniwm,ghostty,zellij,fish,btop} and .local/bin/{wall,ricespice,ricespice-macos-tweaks}"
    echo "[dry-run] Would apply macOS speed tweaks and illogical-dark preset"
    exit 0
fi

# 1. Backup
BACKUP_DIR="$HOME/riceSpice-backup/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
for item in omniwm ghostty zellij fish btop matugen ricespice; do
    [ -e "$HOME/.config/$item" ] && cp -RL "$HOME/.config/$item" "$BACKUP_DIR/$item" 2>/dev/null || true
done
echo "==> Backup saved to $BACKUP_DIR"

# 2. Compile native SwiftUI desktop widgets & ensure executable bits
swiftc -O "$DOTFILES_DIR/.local/bin/ricespice-desktop.swift" -o "$DOTFILES_DIR/.local/bin/ricespice-desktop"
chmod +x "$DOTFILES_DIR/.local/bin/wall" \
         "$DOTFILES_DIR/.local/bin/ricespice" \
         "$DOTFILES_DIR/.local/bin/ricespice-desktop" \
         "$DOTFILES_DIR/.local/bin/ricespice-macos-tweaks"

# 3. Symlink .local/bin scripts and .config directories cleanly
mkdir -p "$HOME/.local/bin" "$HOME/.config"
for bin in wall ricespice ricespice-desktop ricespice-macos-tweaks; do
    ln -sfn "$DOTFILES_DIR/.local/bin/$bin" "$HOME/.local/bin/$bin"
done
for cfg in matugen ricespice rift; do
    ln -sfn "$DOTFILES_DIR/.config/$cfg" "$HOME/.config/$cfg"
done

# 4. Apply macOS speed tweaks & initial preset
"$HOME/.local/bin/ricespice-macos-tweaks" apply
open -a OmniWM || true
sleep 2
"$HOME/.local/bin/ricespice" preset apply illogical-dark
"$HOME/.local/bin/ricespice" doctor
echo "==> riceSpice installed successfully!"
