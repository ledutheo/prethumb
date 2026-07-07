#!/bin/bash
#
# Small uninstaller for prethumb
#
# Usage:
#   ./uninstall.sh
#   PREFIX=$HOME/bin ./uninstall.sh
#
# It will:
#   - Backup the current installed script before removal
#   - Remove $PREFIX/bin/prethumb
#   - Show the backup location

set -euo pipefail

SCRIPT_NAME="prethumb"
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"
TARGET="$BIN_DIR/$SCRIPT_NAME"

echo "Uninstalling $SCRIPT_NAME from $BIN_DIR"

if [ ! -f "$TARGET" ]; then
    echo "Nothing to uninstall: $TARGET does not exist."
    exit 0
fi

# Create a backup before removing
BACKUP="${TARGET}.uninstalled.$(date +%Y%m%d-%H%M%S)"
echo "Creating backup: $BACKUP"
cp -p "$TARGET" "$BACKUP"

# Remove the installed script
rm -f "$TARGET"

echo "✓ Removed: $TARGET"
echo "  Backup saved at: $BACKUP"
echo
echo "Done. You can remove the backup manually if you want:"
echo "  rm \"$BACKUP\""