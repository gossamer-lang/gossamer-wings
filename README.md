# Gossamer Wings

[![Test](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/test.yml/badge.svg)](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/test.yml)
[![Docs](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/docs.yml/badge.svg)](https://gossamer-lang.github.io/gossamer-wings/)

A full-stack web framework for Gossamer, with routing, typed views, templates, static
files, migrations, an embedded database, users and an admin site. Switching to PostgreSQL
is one line in `settings.toml`, and a site builds to a single native binary.

Read the [documentation](https://gossamer-lang.github.io/gossamer-wings/) for the tutorial,
guides and reference.

## Install

Wings needs the [Gossamer toolchain](https://github.com/gossamer-lang/gossamer) 0.94.3 or
newer. On Linux, macOS and FreeBSD, install it and then the `wings` command, both into
`~/.local/bin`:

```sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer/main/scripts/install.sh | sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer-wings/main/scripts/install.sh | sh
wings --version
```

On Windows, run the setup programs from the
[Gossamer](https://github.com/gossamer-lang/gossamer/releases) and
[Wings](https://github.com/gossamer-lang/gossamer-wings/releases) releases. The Wings
releases also have `.deb`, `.rpm` and AppImage packages.

Building `wings` from source also needs a Rust toolchain:

```sh
git clone https://github.com/gossamer-lang/gossamer-wings
cd gossamer-wings
./install.sh
```

See the [installation guide](https://gossamer-lang.github.io/gossamer-wings/installation/)
for every package and option.

## Start a Project

```sh
wings new mysite
cd mysite
wings run          # http://127.0.0.1:8000
```

The [tutorial](https://gossamer-lang.github.io/gossamer-wings/tutorial/) builds a blog from
here.

`src/main.gos` is the whole program. It lists the site's apps, and `wings::main` serves them:

```gossamer
use {pages, wings}

fn main() {
    wings::main(#[pages::app()])
}
```

## Requests

A route can set a `Policy` for cache headers, CORS, security headers, a rate limit and
a body size limit. `get_with::<In>` parses a request into a struct before the view runs.
Observers passed to `wings::main(apps, observers: ..)` handle logging and metrics.
Site-wide middleware stays off until you list it under `[server] middleware`.

## Users

`auth::app()` adds users, groups and permissions, with sign-in by password, a second
factor from an authenticator app or by email, and sign-in with Google, GitHub, GitLab
or any OpenID Connect provider (`[oidc.<name>]`). API routes take bearer tokens:
API keys the site issues, or JWTs from an identity provider (`[jwt]`). The backends
in `[auth] backends` recognise users, and an app can add its own.

## Agents

`wings new` sets up a project for coding agents. It writes `AGENTS.md` and an
`.mcp.json` that registers two MCP servers:

- `gossamer` (`gos mcp`): checks, builds, tests, formatting, and the language's skill card.
- `wings` (`wings mcp`): the project's routes, settings, templates, migrations and database,
  requests to the site, and the Wings skill card (`src/SKILL.md`). Each tool rebuilds the
  project first, so it sees the current code. The tools only run with
  `[server] debug = true`.

`urls::agent(pattern, view, name, about)` turns a view into an MCP tool, and an app's
`tools` list adds typed tools with no route. `urls::socket` serves WebSockets on the same
port as the pages.

## Development

```sh
gos fetch                             # the libraries, at the tags in project.toml
gos fmt --check . && gos lint .
gos test . && gos test --native .
wings new mysite --wings .            # a project using this checkout
scripts/package.sh --host dist        # the release package for this machine
scripts/build-docs.sh --serve         # the documentation site at http://127.0.0.1:8000
```

CI runs the tests on Linux, macOS and Windows (`test.yml`), builds release packages
for each `v*` tag (`release.yml`), and publishes the docs to GitHub Pages (`docs.yml`).
