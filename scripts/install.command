#!/usr/bin/env bash
# Installs the wings command beside this script into /usr/local/bin, clears
# its download quarantine, and signs it ad hoc for its new place.
#
# Double-click this file to run it in Terminal, or run: bash install.command
# Opened from Finder, the downloaded script is itself checked by Gatekeeper,
# which asks once (System Settings > Privacy & Security > Open Anyway); run
# by bash, it is not checked.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${PREFIX:-/usr/local}/bin"

die() { echo "error: $*" >&2; exit 1; }

[ -f "$SCRIPT_DIR/wings" ] || die "wings not found beside this script"

# sudo only where the folder is not the user's to write.
run() {
    if [ -w "$TARGET_DIR" ] || { [ ! -e "$TARGET_DIR" ] && [ -w "$(dirname "$TARGET_DIR")" ]; }; then
        "$@"
    else
        sudo "$@"
    fi
}

echo "Installing wings to $TARGET_DIR (may prompt for your password)..."
run mkdir -p "$TARGET_DIR"
run cp "$SCRIPT_DIR/wings" "$TARGET_DIR/wings"
run chmod 755 "$TARGET_DIR/wings"
run xattr -d com.apple.quarantine "$TARGET_DIR/wings" 2>/dev/null || true
run codesign --force --sign - --timestamp=none "$TARGET_DIR/wings" >/dev/null 2>&1 || true
echo "  Installed $TARGET_DIR/wings"
"$TARGET_DIR/wings" --version

path_has() {
    case ":${PATH}:" in *":$1:"*) return 0 ;; *) return 1 ;; esac
}
if ! path_has "$TARGET_DIR"; then
    case "${SHELL##*/}" in
        zsh)  shell_rc="$HOME/.zshrc" ;;
        bash) shell_rc="$HOME/.bash_profile" ;;
        fish) shell_rc="$HOME/.config/fish/config.fish" ;;
        *)    shell_rc="your shell profile" ;;
    esac
    echo ""
    echo "Note: $TARGET_DIR is not in your PATH, so 'wings' won't resolve"
    echo "in the shell. Add it to $shell_rc. For zsh or bash:"
    echo ""
    echo "    export PATH=\"$TARGET_DIR:\$PATH\""
fi
if ! command -v gos >/dev/null 2>&1; then
    echo ""
    echo "wings builds projects with the Gossamer toolchain. Install gos:"
    echo "    https://github.com/gossamer-lang/gossamer"
fi
