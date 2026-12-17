#!/bin/sh
# Installs wings from this unpacked folder into PREFIX (default ~/.local):
# the command in PREFIX/bin and its notices in PREFIX/share/doc/wings.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
prefix=${PREFIX:-$HOME/.local}
exe=wings
mkdir -p "$prefix/bin" "$prefix/share/doc/$exe"
install -m755 "$here/bin/$exe" "$prefix/bin/$exe"
cp -R "$here/share/doc/$exe/." "$prefix/share/doc/$exe/"
printf 'installed %s in %s/bin\n' "$exe" "$prefix"
case ":$PATH:" in
    *":$prefix/bin:"*) ;;
    *) printf 'add %s/bin to your PATH to run %s\n' "$prefix" "$exe" ;;
esac
if ! command -v gos >/dev/null 2>&1; then
    printf '%s builds projects with the Gossamer toolchain; install gos from https://github.com/gossamer-lang/gossamer\n' "$exe"
fi
