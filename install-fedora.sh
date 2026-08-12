#!/usr/bin/env bash
set -Eeuo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/freeflow"
BIN_DIR="$HOME/.local/bin"
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
MODEL_NAME="${FREEFLOW_MODEL:-large-v3-turbo-q5_0}"
USER_ONLY=false
if [[ "${1:-}" == "--user-only" ]]; then
    USER_ONLY=true
elif [[ $# -gt 0 ]]; then
    echo "Usage: $0 [--user-only]" >&2
    exit 2
fi

if ! command -v dnf >/dev/null 2>&1; then
    echo "This installer supports Fedora. See README.md for the required tools." >&2
    exit 1
fi

if [[ "$USER_ONLY" == "false" ]]; then
    echo "Installing Fedora dependencies…"
    sudo dnf install -y alsa-utils wl-clipboard ydotool cmake gcc-c++ git libnotify
else
    echo "User-only installation: skipping system packages."
    for command_name in arecord wl-copy cmake git c++; do
        command -v "$command_name" >/dev/null 2>&1 || {
            echo "Missing required command: $command_name" >&2
            exit 1
        }
    done
fi

mkdir -p "$INSTALL_DIR/bin" "$INSTALL_DIR/models" "$BIN_DIR" "$APP_DIR"
install -m 755 "$SOURCE_DIR/bin/freeflow" "$INSTALL_DIR/bin/freeflow"
install -m 755 "$SOURCE_DIR/bin/freeflow-cleanup" "$INSTALL_DIR/bin/freeflow-cleanup"
install -m 755 "$SOURCE_DIR/bin/freeflow-ui" "$INSTALL_DIR/bin/freeflow-ui"
install -m 644 "$SOURCE_DIR/config.example" "$INSTALL_DIR/config.example"
if [[ ! -f "${XDG_CONFIG_HOME:-$HOME/.config}/freeflow/vocabulary.txt" ]]; then
    mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/freeflow"
    install -m 644 "$SOURCE_DIR/vocabulary.example.txt" \
        "${XDG_CONFIG_HOME:-$HOME/.config}/freeflow/vocabulary.txt"
fi
install -m 644 "$SOURCE_DIR/freeflow.desktop" "$APP_DIR/freeflow.desktop"
install -m 644 "$SOURCE_DIR/freeflow-toggle.desktop" "$APP_DIR/freeflow-toggle.desktop"
ln -sfn "$INSTALL_DIR/bin/freeflow" "$BIN_DIR/freeflow"
ln -sfn "$INSTALL_DIR/bin/freeflow-ui" "$BIN_DIR/freeflow-ui"

if [[ ! -d "$INSTALL_DIR/whisper.cpp/.git" ]]; then
    echo "Downloading whisper.cpp…"
    git clone --depth 1 https://github.com/ggml-org/whisper.cpp.git "$INSTALL_DIR/whisper.cpp"
else
    echo "Updating whisper.cpp…"
    git -C "$INSTALL_DIR/whisper.cpp" pull --ff-only
fi

echo "Building the local transcription engine…"
cmake -S "$INSTALL_DIR/whisper.cpp" -B "$INSTALL_DIR/whisper.cpp/build" \
    -DCMAKE_BUILD_TYPE=Release -DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_EXAMPLES=ON
cmake --build "$INSTALL_DIR/whisper.cpp/build" --config Release -j "$(nproc)"

MODEL_FILE="$INSTALL_DIR/models/ggml-$MODEL_NAME.bin"
if [[ ! -f "$MODEL_FILE" ]]; then
    echo "Downloading the '$MODEL_NAME' multilingual model…"
    "$INSTALL_DIR/whisper.cpp/models/download-ggml-model.sh" "$MODEL_NAME" "$INSTALL_DIR/models"
fi

if [[ "$USER_ONLY" == "false" ]]; then
    echo "Configuring ydotool for Wayland text insertion…"
    "$SOURCE_DIR/setup-paste.sh"
fi

# KDE stores custom shortcuts in kglobalshortcutsrc. kglobalaccel6 normally
# registers a desktop action after its first launch; this makes the app visible
# immediately, while the README documents the reliable GUI fallback.
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" || true
if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kglobalshortcutsrc --group services --group freeflow.desktop \
        --key _launch --delete
    kwriteconfig6 --file kglobalshortcutsrc --group services --group freeflow-toggle.desktop \
        --key _launch "Meta+Alt+Space"
fi

echo
echo "FreeFlow is installed."
echo "Executable: $BIN_DIR/freeflow"
echo "Model:      $MODEL_FILE"
echo
echo "The KDE shortcut Meta+Alt+Space has been configured."
if ! command -v ydotool >/dev/null 2>&1; then
    echo "NOTE: text will be copied to the clipboard, but automatic pasting needs:"
    echo "  sudo dnf install ydotool && $SOURCE_DIR/setup-paste.sh"
fi
echo "Log out and back in once, then press Meta+Alt+Space to dictate."
echo "If KDE has a conflicting shortcut, set '$BIN_DIR/freeflow toggle' in"
echo "System Settings → Keyboard → Shortcuts → Add New → Command or Script."
