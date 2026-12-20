#!/usr/bin/env bash
# Build the wings command from this checkout and install it on Linux, macOS
# or FreeBSD. Needs the Gossamer toolchain and a Rust toolchain.
#
# Usage: ./install.sh [--system]
#   --system  install to /usr/local, with sudo
#   Default:  install to PREFIX, or ~/.local
#
# To install a release without building it, see scripts/install.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die() { echo "error: $*" >&2; exit 1; }

system=0
case "${1:-}" in
    "") ;;
    --system) system=1 ;;
    -h | --help)
        sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    *) die "unknown argument: $1" ;;
esac

case "$(uname -s)" in
    Linux | FreeBSD | Darwin) ;;
    *) die "on Windows, run the setup program from https://github.com/gossamer-lang/gossamer-wings/releases" ;;
esac
command -v gos >/dev/null 2>&1 ||
    die "gos not found on the PATH; install it from https://github.com/gossamer-lang/gossamer"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

bash "$root/scripts/package.sh" --host "$tmp"
if [ "$(uname -s)" = Darwin ]; then
    unzip -q "$tmp"/wings-*.zip -d "$tmp/package"
else
    mkdir "$tmp/package"
    tar -xzf "$tmp"/wings-*.tar.gz -C "$tmp/package"
fi

if [ "$system" -eq 1 ]; then
    sudo env PREFIX=/usr/local PATH="$PATH" sh "$root/scripts/install.sh" "$tmp"/package/wings-*
else
    sh "$root/scripts/install.sh" "$tmp"/package/wings-*
fi
