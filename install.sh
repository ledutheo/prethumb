#!/bin/bash
#
# prethumb installer / uninstaller
#
# Usage:
#   ./install.sh                    # install to ~/.local/bin (default)
#   PREFIX=$HOME/bin ./install.sh   # custom location
#   ./install.sh --uninstall        # remove the installed script
#   ./install.sh --help
#
# Features:
#   - Creates the bin directory if needed
#   - Backs up existing installation before overwriting
#   - More safety checks (permissions, existing version, tools)
#   - Uninstall support

set -euo pipefail

SCRIPT_NAME="prethumb"
SCRIPT_SRC="$(dirname "$0")/prethumb"

# Defaults
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"
TARGET="$BIN_DIR/$SCRIPT_NAME"

# Colors (if terminal supports)
if [ -t 1 ]; then
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    RED='\033[0;31m'
    NC='\033[0m'
else
    GREEN='' YELLOW='' RED='' NC=''
fi

usage() {
    cat <<EOF
prethumb installer

Usage:
  ./install.sh [options]
  PREFIX=/path ./install.sh

Options:
  --uninstall, -u     Uninstall $SCRIPT_NAME
  --help, -h          Show this help

Environment:
  PREFIX              Installation prefix (default: $HOME/.local)
                      Resulting binary: \$PREFIX/bin/$SCRIPT_NAME

Examples:
  ./install.sh
  PREFIX=$HOME/bin ./install.sh
  ./install.sh --uninstall
EOF
}

check_source() {
    if [ ! -f "$SCRIPT_SRC" ]; then
        echo -e "${RED}Error:${NC} $SCRIPT_SRC not found."
        echo "Please run this script from the prethumb source directory."
        exit 1
    fi
    if [ ! -r "$SCRIPT_SRC" ]; then
        echo -e "${RED}Error:${NC} Cannot read $SCRIPT_SRC"
        exit 1
    fi
}

check_write_permission() {
    mkdir -p "$BIN_DIR" 2>/dev/null || true

    if [ ! -w "$BIN_DIR" ]; then
        echo -e "${RED}Error:${NC} No write permission to $BIN_DIR"
        echo "Try with sudo (for system install) or choose another PREFIX:"
        echo "  PREFIX=\$HOME/bin ./install.sh"
        exit 1
    fi
}

check_existing() {
    if [ -f "$TARGET" ]; then
        echo -e "${YELLOW}Warning:${NC} $TARGET already exists."

        # Try to get current version
        if "$TARGET" --help >/dev/null 2>&1; then
            echo "  Current installed version seems functional."
        fi

        local backup="${TARGET}.bak.$(date +%Y%m%d-%H%M%S)"
        echo "  Creating backup: $backup"
        cp -p "$TARGET" "$backup"
        echo -e "  ${GREEN}Backup created.${NC}"
    fi
}

install_script() {
    echo "Installing $SCRIPT_NAME to $BIN_DIR"

    check_source
    check_write_permission
    check_existing

    # Use install if available, fallback to cp+chmod
    if command -v install >/dev/null 2>&1; then
        install -m 755 "$SCRIPT_SRC" "$TARGET"
    else
        cp "$SCRIPT_SRC" "$TARGET"
        chmod 755 "$TARGET"
    fi

    echo
    echo -e "${GREEN}✓ Installed:${NC} $TARGET"

    # PATH check
    if ! echo "$PATH" | tr ':' '\n' | grep -qx "$BIN_DIR"; then
        echo
        echo -e "${YELLOW}Note:${NC} $BIN_DIR is not in your PATH."
        echo "Add this to your shell config (~/.bashrc, ~/.zshrc, etc.):"
        echo
        echo "    export PATH=\"\$PATH:$BIN_DIR\""
        echo
    fi

    echo "You can now run:  $SCRIPT_NAME --help"
    echo

    verify_install
}

verify_install() {
    if [ -x "$TARGET" ]; then
        echo -e "${GREEN}Verification:${NC} Installed script is executable."
        if "$TARGET" --help >/dev/null 2>&1; then
            echo -e "${GREEN}Verification:${NC} $SCRIPT_NAME --help works."
        else
            echo -e "${YELLOW}Warning:${NC} $TARGET runs but --help failed."
        fi
    else
        echo -e "${RED}Warning:${NC} Installed file is not executable."
    fi
}

uninstall_script() {
    echo "Uninstalling $SCRIPT_NAME from $BIN_DIR"

    if [ ! -f "$TARGET" ]; then
        echo -e "${YELLOW}Nothing to uninstall.${NC} $TARGET does not exist."
        exit 0
    fi

    # Optional backup before removal
    local backup="${TARGET}.uninstalled.$(date +%Y%m%d-%H%M%S)"
    echo "  Backing up before removal: $backup"
    cp -p "$TARGET" "$backup" || true

    rm -f "$TARGET"
    echo -e "${GREEN}✓ Removed:${NC} $TARGET"
    echo "  Backup kept at: $backup"
    echo
    echo "If you also want to remove backups, run:"
    echo "  rm -f $BIN_DIR/$SCRIPT_NAME.bak.* $BIN_DIR/$SCRIPT_NAME.uninstalled.*"
}

check_dependencies() {
    echo "Checking recommended tools (non-fatal):"

    local missing=0

    # Core for 3D (the main value of this tool)
    for cmd in f3d; do
        if command -v "$cmd" >/dev/null 2>&1; then
            echo "  ✓ $cmd (required for most 3D formats)"
        else
            echo "  ! $cmd (MISSING) - 3D formats (obj, stl, glb, ply, etc.) will not work"
            missing=1
        fi
    done

    # Image thumbnails
    for cmd in glycin-thumbnailer magick; do
        if command -v "$cmd" >/dev/null 2>&1; then
            echo "  ✓ $cmd"
        else
            echo "  ! $cmd (missing) - some image formats may fall back or fail"
        fi
    done

    # Video
    if command -v ffmpegthumbnailer >/dev/null 2>&1; then
        echo "  ✓ ffmpegthumbnailer"
    else
        echo "  ! ffmpegthumbnailer (missing) - video thumbnails disabled"
    fi

    # Optional
    if command -v blender-thumbnailer >/dev/null 2>&1; then
        echo "  ✓ blender-thumbnailer"
    else
        echo "  ! blender-thumbnailer (optional) - .blend files"
    fi

    if [ $missing -eq 1 ]; then
        echo
        echo -e "${YELLOW}Tip:${NC} On Manjaro/Arch:"
        echo "  sudo pacman -S f3d glycin imagemagick ffmpegthumbnailer"
    fi
}

main() {
    # Handle arguments
    case "${1:-}" in
        -h|--help)
            usage
            exit 0
            ;;
        -u|--uninstall)
            uninstall_script
            exit 0
            ;;
    esac

    # Normal install path
    echo "prethumb installer"
    echo "Target: $TARGET"
    echo

    install_script
    check_dependencies

    echo
    echo "Done. Enjoy fast thumbnails!"
}

main "$@"