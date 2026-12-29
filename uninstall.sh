#!/usr/bin/env bash
set -euo pipefail

# riceSpice rollback script — stops services, restores macOS defaults & latest backup
LATEST="$(ls -1dt "$HOME"/riceSpice-backup/* 2>/dev/null | head -n 1 || true)"
if [ -z "$LATEST" ] || [ ! -d "$LATEST" ]; then
    echo "No backup found in ~/riceSpice-backup/" >&2
    exit 1
fi

echo "==> Stopping riceSpice widgets & Rift"
pkill -x ricespice-desktop >/dev/null 2>&1 || true
rm -f "$HOME/Library/LaunchAgents/com.ricespice.desktop.plist"
brew services stop acsandmann/tap/rift >/dev/null 2>&1 || true

echo "==> Restoring macOS defaults"
"$HOME/.local/bin/ricespice-macos-tweaks" restore >/dev/null 2>&1 || true

echo "==> Restoring configs from $LATEST"
if [ -d "$LATEST/config" ]; then
    for item in "$LATEST/config"/*; do
        [ -e "$item" ] || continue
        name="$(basename "$item")"
        rm -rf "$HOME/.config/$name"
        cp -R "$item" "$HOME/.config/$name"
    done
fi

echo "==> Rollback complete."
