#!/usr/bin/env bash
# Build the wings command and package it for the host platform into OUT
# (default dist):
#   Linux    wings-VERSION-linux-ARCH.tar.gz, with install.sh inside
#   FreeBSD  wings-VERSION-freebsd-ARCH.tar.gz, with install.sh inside
#   macOS    wings-VERSION-macos-ARCH.zip: wings and install.command
#   Windows  wings-VERSION-windows-ARCH.zip
# With --installers it also builds the release's installers:
#   Linux    wings_VERSION-1_ARCH.deb, wings-VERSION-1.ARCH.rpm and
#            wings-VERSION-ARCH.AppImage (dpkg-deb, rpmbuild, appimagetool);
#            each needs glibc 2.35 or newer
#   Windows  wings-VERSION-ARCH-setup.exe (Inno Setup 6, ImageMagick)
# Each gets a .sha256 beside it, and its path is printed.
# With --host the package is for the machine that builds it, so it may need
# that machine's newer glibc.
#
# Usage: scripts/package.sh [--installers | --host] [OUT]
#
# Needs the Gossamer toolchain, a Rust toolchain, and the libraries where
# project.toml reaches them (../goose-libs/<name> and ../terndb).
# GOS_LLVM_MCPU overrides the portable CPU baseline, and
# MACOSX_DEPLOYMENT_TARGET the oldest macOS.
set -euo pipefail

installers=0
host=0
case "${1:-}" in
    --installers) installers=1; shift ;;
    --host) host=1; shift ;;
esac
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$(mkdir -p "${1:-dist}" && cd "${1:-dist}" && pwd)"

die() { echo "error: $*" >&2; exit 1; }
need() {
    local tool
    for tool in "$@"; do
        command -v "$tool" >/dev/null 2>&1 || die "packaging needs $tool on the PATH"
    done
}

name="Gossamer Wings"
exe=wings
app_id=dev.gossamer.wings
comment="A web framework for Gossamer"
description="wings creates Gossamer Wings projects and apps, runs a project's commands, and serves its development tools to coding agents. Wings is a web framework in the shape of Django, written in Gossamer."
maintainer="Gossamer Wings contributors"
homepage="https://gossamer-lang.github.io/gossamer-wings/"
version="$(awk -F'"' '/^version = / { print $2; exit }' "$root/project.toml")"
[ -n "$version" ] || die "no version in project.toml"

case "$(uname -s)" in
    Linux) platform=linux ;;
    FreeBSD) platform=freebsd ;;
    Darwin) platform=macos ;;
    MINGW* | MSYS* | CYGWIN*) platform=windows ;;
    *) die "unsupported OS: $(uname -s)" ;;
esac
case "$(uname -m)" in
    x86_64 | amd64) arch=x86_64 ;;
    arm64 | aarch64) arch=aarch64 ;;
    *) die "unsupported architecture: $(uname -m)" ;;
esac
base="$exe-$version-$platform-$arch"

# Zips FOLDER as one top-level folder. PowerShell 7's .NET names entries with
# the forward slashes zip readers expect, where Windows PowerShell's writes
# backslashes.
zip_folder() {
    need pwsh
    rm -f "$2"
    pwsh -NoProfile -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::CreateFromDirectory('$(cygpath -w "$1")', '$(cygpath -w "$2")', [System.IO.Compression.CompressionLevel]::Optimal, \$true)"
}

sha256() {
    if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi
}

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT

# A package runs on machines other than the one that built it, so its code
# assumes a CPU every supported machine has, not the builder's own.
if [ -z "${GOS_LLVM_MCPU:-}" ]; then
    if [ "$arch" = x86_64 ]; then export GOS_LLVM_MCPU=x86-64-v2; else export GOS_LLVM_MCPU=generic; fi
fi
(cd "$root" && gos fetch >/dev/null)
(cd "$root" && gos build --release --bin "$exe" --out-dir "$stage/build" >&2)
binary="$stage/build/$exe"
[ "$platform" = windows ] && binary="$binary.exe"
[ -f "$binary" ] || die "the build did not produce $binary"
if { [ "$platform" = linux ] || [ "$platform" = freebsd ]; } && ldd "$binary" | grep -q "not found"; then
    die "unresolved native libraries: $(ldd "$binary" | grep "not found")"
fi
# The Linux packages run on glibc 2.35 (Ubuntu 22.04) and every newer one.
glibc_floor=2.35
if [ "$platform" = linux ] && [ "$host" -eq 0 ]; then
    need objdump
    glibc_needed="$(objdump -T "$binary" | grep -oE 'GLIBC_[0-9]+(\.[0-9]+)+' | sed 's/^GLIBC_//' | sort -Vu | tail -n 1)"
    [ -n "$glibc_needed" ] || die "found no glibc symbol versions in $binary"
    [ "$(printf '%s\n%s\n' "$glibc_needed" "$glibc_floor" | sort -V | tail -n 1)" = "$glibc_floor" ] ||
        die "$exe needs glibc $glibc_needed, newer than the $glibc_floor floor; build on Ubuntu 22.04"
    echo "glibc: $exe needs $glibc_needed, within the $glibc_floor floor" >&2
fi
printed="$("$binary" --version)"
[ "$printed" = "$exe $version" ] || die "$exe --version printed '$printed', not '$exe $version'"

# The license and a short note on what the command needs to run.
notices() {
    local dir="$1"
    mkdir -p "$dir"
    cp "$root/LICENSE" "$dir/LICENSE.txt"
    printf '%s %s\n%s\nThe project commands (run, migrate, routes, check, mcp) build the project with the Gossamer toolchain, gos 0.94.12 or newer, which must be on the PATH.\n%s\n' \
        "$exe" "$version" "$comment." "$homepage" > "$dir/README.txt"
}

icon="$root/docs_src/assets/icon.png"
[ -f "$icon" ] || die "no icon at $icon"

# Writes FILE's checksum beside it and names it on stdout.
publish() {
    (cd "$out" && sha256 "$(basename "$1")" > "$(basename "$1").sha256")
    echo "$1"
}

# The distribution packages install the Linux bundle's bin and share under /usr.
deb_package() {
    local bundle="$1" pkg="$stage/deb" deb_arch depends file
    need dpkg-deb dpkg-shlibdeps
    case "$arch" in
        x86_64) deb_arch=amd64 ;;
        aarch64) deb_arch=arm64 ;;
    esac
    mkdir -p "$pkg/DEBIAN" "$pkg/usr" "$stage/shlibs/debian"
    cp -r "$bundle/bin" "$bundle/share" "$pkg/usr/"
    # dpkg-shlibdeps reads the source package's name from debian/control.
    printf 'Source: %s\n\nPackage: %s\nArchitecture: any\n' "$exe" "$exe" > "$stage/shlibs/debian/control"
    depends="$(cd "$stage/shlibs" && dpkg-shlibdeps -O "$pkg/usr/bin/$exe" | sed -n 's/^shlibs:Depends=//p')"
    [ -n "$depends" ] || die "dpkg-shlibdeps found no libraries for $exe"
    cat > "$pkg/DEBIAN/control" <<EOF
Package: $exe
Version: $version-1
Architecture: $deb_arch
Maintainer: $maintainer
Installed-Size: $(du -sk "$pkg/usr" | cut -f1)
Depends: $depends
Section: devel
Priority: optional
Homepage: $homepage
Description: $comment
 $description
EOF
    file="$out/${exe}_$version-1_$deb_arch.deb"
    dpkg-deb --build --root-owner-group "$pkg" "$file" >/dev/null
    publish "$file"
}

rpm_package() {
    local bundle="$1" top="$stage/rpm" file="$out/$exe-$version-1.$arch.rpm"
    need rpmbuild
    mkdir -p "$top/SPECS"
    # The binary ships as built: rpmbuild's stripping and debug packages would
    # rewrite it.
    cat > "$top/SPECS/$exe.spec" <<EOF
%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none

Name: $exe
Version: $version
Release: 1
Summary: $comment
License: Apache-2.0
URL: $homepage

%description
$description

%install
mkdir -p %{buildroot}/usr
cp -r $bundle/bin $bundle/share %{buildroot}/usr/

%files
/usr/bin/$exe
/usr/share/doc/$exe
EOF
    rpmbuild -bb --quiet --define "_topdir $top" --target "$arch" "$top/SPECS/$exe.spec" >&2
    mv "$top/RPMS/$arch/$(basename "$file")" "$file"
    publish "$file"
}

# The AppImage carries the command for systems without a package manager. Its
# desktop entry opens it in a terminal, as a command-line program.
appimage() {
    local bundle="$1" dir="$stage/$exe.AppDir" file="$out/$exe-$version-$arch.AppImage"
    need appimagetool
    mkdir -p "$dir/usr"
    cp -r "$bundle/bin" "$bundle/share" "$dir/usr/"
    cp "$icon" "$dir/$app_id.png"
    cp "$icon" "$dir/.DirIcon"
    {
        echo "[Desktop Entry]"
        echo "Type=Application"
        echo "Name=$name"
        echo "Exec=$exe"
        echo "Icon=$app_id"
        echo "Terminal=true"
        echo "NoDisplay=true"
        echo "Comment=$comment"
        echo "Categories=Development;"
    } > "$dir/$app_id.desktop"
    if command -v desktop-file-validate >/dev/null 2>&1; then
        desktop-file-validate "$dir/$app_id.desktop"
    fi
    # The AppRun drops the AppImage runtime's variables so the programs wings
    # starts (gos, the project's program) do not inherit them.
    cat > "$dir/AppRun" <<EOF
#!/bin/sh
here="\$(dirname "\$(readlink -f "\$0")")"
exec env -u APPDIR -u APPIMAGE -u ARGV0 -u OWD "\$here/usr/bin/$exe" "\$@"
EOF
    chmod 755 "$dir/AppRun"
    ARCH="$arch" APPIMAGE_EXTRACT_AND_RUN=1 appimagetool --no-appstream \
        ${APPIMAGE_RUNTIME:+--runtime-file "$APPIMAGE_RUNTIME"} "$dir" "$file" >&2
    publish "$file"
}

windows_installer() {
    local bundle="$1" iscc ico="$stage/$exe.ico" setup="$exe-$version-$arch-setup"
    need magick
    iscc="$(command -v iscc || command -v ISCC || true)"
    for candidate in "/c/Program Files (x86)/Inno Setup 6/ISCC.exe" "/c/Program Files/Inno Setup 6/ISCC.exe"; do
        [ -n "$iscc" ] || { [ -f "$candidate" ] && iscc="$candidate"; }
    done
    [ -n "$iscc" ] || die "--installers needs Inno Setup 6 (ISCC.exe)"
    magick "$icon" -define icon:auto-resize=16,32,48,64,128,256 "$ico"
    "$iscc" -Q \
        "-DAppVersion=$version" \
        "-DPayload=$(cygpath -w "$bundle")" \
        "-DIconFile=$(cygpath -w "$ico")" \
        "-DLicenseFile=$(cygpath -w "$root/LICENSE")" \
        "-O$(cygpath -w "$out")" \
        "-F$setup" \
        "$(cygpath -w "$root/scripts/wings.iss")" >&2
    publish "$out/$setup.exe"
}

case "$platform" in
    linux | freebsd)
        bundle="$stage/$base"
        mkdir -p "$bundle/bin"
        install -m755 "$binary" "$bundle/bin/$exe"
        notices "$bundle/share/doc/$exe"
        install -m755 "$root/scripts/install.sh" "$bundle/install.sh"
        tar -czf "$out/$base.tar.gz" -C "$stage" "$base"
        publish "$out/$base.tar.gz"
        if [ "$platform" = linux ] && [ "$installers" -eq 1 ]; then
            deb_package "$bundle"
            rpm_package "$bundle"
            appimage "$bundle"
        fi
        ;;
    macos)
        bundle="$stage/$base"
        mkdir -p "$bundle"
        install -m755 "$binary" "$bundle/$exe"
        codesign --force --sign - "$bundle/$exe"
        codesign --verify --strict "$bundle/$exe"
        notices "$bundle/notices"
        install -m755 "$root/scripts/install.command" "$bundle/install.command"
        rm -f "$out/$base.zip"
        (cd "$stage" && ditto -c -k --keepParent "$base" "$out/$base.zip")
        publish "$out/$base.zip"
        ;;
    windows)
        bundle="$stage/$base"
        mkdir -p "$bundle"
        cp "$binary" "$bundle/$exe.exe"
        notices "$bundle/notices"
        zip_folder "$bundle" "$out/$base.zip"
        publish "$out/$base.zip"
        [ "$installers" -eq 0 ] || windows_installer "$bundle"
        ;;
esac
