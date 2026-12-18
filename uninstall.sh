#!/usr/bin/env bash
set -euo pipefail

# riceSpice rollback script
LATEST="$(ls -1dt "$HOME"/riceSpice-backup/* 2>/dev/null | head -n 1 || true)"
if [ -z "$LATEST" ] || [ ! -d "$LATEST" ]; then
    echo "No backup found in ~/riceSpice-backup/" >&2
    exit 1
fi
echo "==> Restoring from $LATEST"
"$HOME/.local/bin/ricespice-macos-tweaks" restore || true
for item in omniwm ghostty zellij fish btop; do
    if [ -e "$LATEST/config/$item" ]; then
        rm -rf "$HOME/.config/$item"
        cp -R "$LATEST/config/$item" "$HOME/.config/$item"
    fi
done
echo "==> Rollback complete. Restart OmniWM to reload restored configs."
