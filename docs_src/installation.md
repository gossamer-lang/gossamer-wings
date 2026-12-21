---
title: Installation
description: Install the wings command on Linux, FreeBSD, macOS or Windows from a release package, or build it from source with the Gossamer toolchain.
---

# Installation

Wings has two parts:

- the **`wings` command**, which creates projects and apps, runs a project's
  commands, and serves the development tools to coding agents;
- the **Wings library**, which each project depends on in its `project.toml`.
  `wings new` writes that dependency for you, at the release of the `wings`
  command that made the project.

Both need the [Gossamer toolchain](https://github.com/gossamer-lang/gossamer)
(`gos`) 0.94.0 or newer on the `PATH`, because `wings run` and the other
project commands build the project with `gos`.
Set `GOS` to the path of a `gos` executable to use that toolchain instead of
the first one on the `PATH`.

```sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer/main/scripts/install.sh | sh
gos --version
```

On Windows, download `gos-VERSION-windows-x86_64-setup.exe` from the
[Gossamer releases](https://github.com/gossamer-lang/gossamer/releases).

## Install Script

On Linux x86_64, FreeBSD x86_64 and macOS, this installs the latest release to
`~/.local/bin`:

```sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer-wings/main/scripts/install.sh | sh
```

Set `PREFIX` to install somewhere else, and `WINGS_VERSION` to pick a release:

```sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer-wings/main/scripts/install.sh | sudo env PREFIX=/usr/local sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer-wings/main/scripts/install.sh | WINGS_VERSION=v0.2.0 sh
```

## Release Packages

Or download the package for your platform from the
[releases page](https://github.com/gossamer-lang/gossamer-wings/releases).

| Platform | Package | Requirements |
|---|---|---|
| Debian, Ubuntu | `wings_VERSION-1_amd64.deb` | Ubuntu 22.04, Debian 12 or newer |
| Fedora, openSUSE, RHEL | `wings-VERSION-1.x86_64.rpm` | glibc 2.35 or newer (Fedora 36 and later) |
| Any Linux x86_64 | `wings-VERSION-x86_64.AppImage` | glibc 2.35 or newer; nothing to install |
| Any Linux x86_64 | `wings-VERSION-linux-x86_64.tar.gz` | glibc 2.35 or newer (Ubuntu 22.04 and later) |
| FreeBSD x86_64 | `wings-VERSION-freebsd-x86_64.tar.gz` | FreeBSD 15 or newer |
| macOS, Apple Silicon | `wings-VERSION-macos-aarch64.zip` | macOS 12 or newer on an M-series Mac |
| macOS, Intel | `wings-VERSION-macos-x86_64.zip` | macOS 12 or newer on an Intel Mac |
| Windows x86_64 | `wings-VERSION-x86_64-setup.exe` | Windows 10 or newer |
| Windows x86_64 | `wings-VERSION-windows-x86_64.zip` | Nothing to install: unzip and run |

Each package has a `.sha256` file beside it on the releases page.

=== "Linux"

    On Debian and Ubuntu, or on Fedora and other RPM distributions:

    ```sh
    sudo apt install ./wings_*_amd64.deb
    sudo dnf install ./wings-*.x86_64.rpm
    ```

    The AppImage runs without installing:

    ```sh
    chmod +x wings-*-x86_64.AppImage
    ./wings-*-x86_64.AppImage --version
    ```

    Or unpack the tarball and run its installer:

    ```sh
    tar -xzf wings-*-linux-x86_64.tar.gz
    cd wings-*-linux-x86_64
    ./install.sh                              # installs to ~/.local/bin
    sudo env PREFIX=/usr/local ./install.sh   # or system-wide
    ```

=== "FreeBSD"

    Unpack the tarball and run its installer:

    ```sh
    tar -xzf wings-*-freebsd-x86_64.tar.gz
    cd wings-*-freebsd-x86_64
    ./install.sh                              # installs to ~/.local/bin
    sudo env PREFIX=/usr/local ./install.sh   # or system-wide
    ```

=== "macOS"

    Unzip the package and double-click `install.command` in the unzipped
    folder. It runs in Terminal, clears the download quarantine, and asks for
    your password to put `wings` in `/usr/local/bin`.

    The script is not notarized, so macOS blocks it the first time it is
    opened. Choose **Done**, open **System Settings > Privacy & Security**,
    choose **Open Anyway** beside `install.command`, then **Open**. Or run it
    from Terminal, where it is not checked:

    ```sh
    bash install.command
    ```

    Not sure which Mac you have? Open the Apple menu and choose About This
    Mac: "Chip" means Apple Silicon, "Processor" means Intel.

=== "Windows"

    Run `wings-VERSION-x86_64-setup.exe`. It installs for the current user or
    for all users, and adds `wings` to the `PATH` unless you untick that box.
    Uninstall it from **Settings > Apps**.

    Or unzip `wings-VERSION-windows-x86_64.zip` and add the folder containing
    `wings.exe` to your `PATH`.

Check the install:

```sh
wings --version
```

Then [start a project](tutorial/part1.md).

## From Source

With the Gossamer toolchain and a Rust toolchain (web-gos builds a small Rust
binding with Cargo the first time):

```sh
git clone https://github.com/gossamer-lang/gossamer-wings
cd gossamer-wings
./install.sh              # installs to ~/.local/bin
./install.sh --system     # or to /usr/local/bin, with sudo
```

On Windows, build the command and add its folder to your `PATH`:

```sh
gos fetch
gos build --release --bin wings     # target/release/wings.exe
```

A project can use a Wings checkout instead of a release:

```sh
wings new mysite --wings ../gossamer-wings
```

## PostgreSQL

A site only opens a database when it needs one: when an app has a migration,
or `settings.toml` has a `[database]` section. The default is terndb, an
embedded database with nothing to install. To use PostgreSQL, set it in
`settings.toml`:

```toml
[database]
driver = "postgres"
url = "host=127.0.0.1 user=app dbname=mysite"
```

`wings run`, `wings migrate`, `wings build` and the other project commands
need nothing more. The driver is compiled in: the `wings` command turns on the
project's `postgres` feature, which `wings new` declares. When you run `gos`
yourself, pass the feature: `gos build --release --features postgres`.
