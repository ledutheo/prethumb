#!/bin/bash
#
# Simple installer for prethumb
#
# Usage:
#   ./install.sh                 # installs to ~/.local/bin
#   PREFIX=/usr/local ./install.sh
#   PREFIX=$HOME/bin ./install.sh
#
# It will create the bin directory if needed and copy the script.

set -euo pipefail

# Default to XDG user bin dir
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"

SCRIPT_NAME="prethumb"
SCRIPT_SRC="$(dirname "$0")/prethumb"

if [ ! -f "$SCRIPT_SRC" ]; then
    echo "Error: $SCRIPT_SRC not found."
    echo "Please run this script from the prethumb directory."
    exit 1
fi

echo "Installing $SCRIPT_NAME to $BIN_DIR"

mkdir -p "$BIN_DIR"
install -m 755 "$SCRIPT_SRC" "$BIN_DIR/$SCRIPT_NAME"

echo
echo "✓ Installed: $BIN_DIR/$SCRIPT_NAME"

# Check if in PATH
if ! echo "$PATH" | tr ':' '\n' | grep -qx "$BIN_DIR"; then
    echo
    echo "Note: $BIN_DIR is not in your PATH."
    echo "Add this line to your ~/.bashrc or ~/.zshrc :"
    echo
    echo "    export PATH=\"\$PATH:$BIN_DIR\""
    echo
fi

echo "You can now run:  $SCRIPT_NAME --help"
echo

# Optional dependency check (non-fatal)
echo "Checking for recommended tools (warnings only):"
for cmd in f3d glycin-thumbnailer magick ffmpegthumbnailer; do
    if command -v "$cmd" >/dev/null 2>&1; then
        echo "  ✓ $cmd"
    else
        echo "  ! $cmd (not found) - some formats may not work"
    fi
done

echo
echo "Done."