#!/bin/sh
# Installs the wings command on Linux, macOS and FreeBSD: the command in
# PREFIX/bin and its notices in PREFIX/share/doc/wings.
#
#   curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer-wings/main/scripts/install.sh | sh
#
# Run from an unpacked release package, it installs that package. Anywhere
# else it downloads a release and checks its SHA-256.
#
# Usage: install.sh [FOLDER]    FOLDER is an unpacked release package
#
#   PREFIX         where to install (default ~/.local)
#   WINGS_VERSION  the release to download, such as v0.1.2 (default: the latest)
set -eu

exe=wings
repo=gossamer-lang/gossamer-wings

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

# Prints the checksum of FILE.
sha256() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1"
    else
        shasum -a 256 "$1"
    fi | cut -d ' ' -f 1
}

# Downloads a release into FOLDER and unpacks it there.
download() {
    command -v curl >/dev/null 2>&1 || die "the download needs curl"
    case "$(uname -s)" in
        Linux) platform=linux ext=tar.gz ;;
        FreeBSD) platform=freebsd ext=tar.gz ;;
        Darwin) platform=macos ext=zip ;;
        *) die "no install script for $(uname -s); see https://github.com/$repo/releases" ;;
    esac
    case "$(uname -m)" in
        x86_64 | amd64) arch=x86_64 ;;
        arm64 | aarch64) arch=aarch64 ;;
        *) arch=$(uname -m) ;;
    esac
    case "$platform-$arch" in
        linux-x86_64 | freebsd-x86_64 | macos-x86_64 | macos-aarch64) ;;
        *) die "no release package for $platform-$arch; run ./install.sh from a checkout of https://github.com/$repo" ;;
    esac

    tag=${WINGS_VERSION:-}
    if [ -z "$tag" ]; then
        # releases/latest redirects to releases/tag/<tag>.
        latest=$(curl -fsSLI --retry 5 -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest")
        tag=${latest##*/}
    fi
    tag=v${tag#v}
    asset="$exe-${tag#v}-$platform-$arch.$ext"
    url="https://github.com/$repo/releases/download/$tag/$asset"
    printf 'downloading %s\n' "$url"
    curl -fsSL --retry 5 -o "$1/$asset" "$url" || die "could not download $url"
    curl -fsSL --retry 5 -o "$1/$asset.sha256" "$url.sha256" || die "could not download $url.sha256"
    [ "$(sha256 "$1/$asset")" = "$(cut -d ' ' -f 1 "$1/$asset.sha256")" ] ||
        die "$asset does not match its checksum"
    case "$ext" in
        tar.gz) tar -xzf "$1/$asset" -C "$1" ;;
        zip) unzip -q "$1/$asset" -d "$1" ;;
    esac
}

# Installs the unpacked package in FOLDER. The macOS package keeps the command
# at its top level and the notices in notices/.
install_package() {
    if [ -f "$1/bin/$exe" ]; then
        command=$1/bin/$exe notices=$1/share/doc/$exe
    elif [ -f "$1/$exe" ]; then
        command=$1/$exe notices=$1/notices
    else
        die "no $exe command in $1"
    fi
    prefix=${PREFIX:-$HOME/.local}
    mkdir -p "$prefix/bin" "$prefix/share/doc/$exe"
    install -m755 "$command" "$prefix/bin/$exe"
    cp -R "$notices/." "$prefix/share/doc/$exe/"
    version=$("$prefix/bin/$exe" --version) || die "$prefix/bin/$exe does not run on this machine"
    printf 'installed %s in %s/bin\n' "$version" "$prefix"
    case ":$PATH:" in
        *":$prefix/bin:"*) ;;
        *) printf 'add %s/bin to your PATH to run %s\n' "$prefix" "$exe" ;;
    esac
    if ! command -v gos >/dev/null 2>&1; then
        printf '%s builds projects with the Gossamer toolchain; install gos from https://github.com/gossamer-lang/gossamer\n' "$exe"
    fi
}

main() {
    if [ $# -gt 0 ]; then
        install_package "$1"
        return
    fi
    # Piped into a shell, $0 is the shell's name and no package is beside it.
    case "$0" in
        *install.sh)
            here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
            if [ -f "$here/bin/$exe" ]; then
                install_package "$here"
                return
            fi
            ;;
    esac
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM
    download "$tmp"
    install_package "$tmp/${asset%".$ext"}"
}

# Called on the last line, so a download cut short runs nothing.
main "$@"
