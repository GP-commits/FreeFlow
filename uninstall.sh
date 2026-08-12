#!/usr/bin/env bash
set -Eeuo pipefail

INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/freeflow"
BIN_LINK="$HOME/.local/bin/freeflow"
UI_BIN_LINK="$HOME/.local/bin/freeflow-ui"
DESKTOP_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/applications/freeflow.desktop"
TOGGLE_DESKTOP_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/applications/freeflow-toggle.desktop"

if [[ -L "$BIN_LINK" && "$(readlink "$BIN_LINK")" == "$INSTALL_DIR/bin/freeflow" ]]; then
    unlink "$BIN_LINK"
fi
if [[ -L "$UI_BIN_LINK" && "$(readlink "$UI_BIN_LINK")" == "$INSTALL_DIR/bin/freeflow-ui" ]]; then
    unlink "$UI_BIN_LINK"
fi
rm -f "$DESKTOP_FILE" "$TOGGLE_DESKTOP_FILE"
rm -rf -- "$INSTALL_DIR"
if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kglobalshortcutsrc --group services --group freeflow.desktop \
        --key _launch --delete
    kwriteconfig6 --file kglobalshortcutsrc --group services --group freeflow-toggle.desktop \
        --key _launch --delete
fi
echo "FreeFlow was removed. Configuration in ~/.config/freeflow was preserved."
