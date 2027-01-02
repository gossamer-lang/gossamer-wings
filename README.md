# Gossamer Wings

[![Test](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/test.yml/badge.svg)](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/test.yml)
[![Docs](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/docs.yml/badge.svg)](https://gossamer-lang.github.io/gossamer-wings/)

A high-performance, batteries-included full-stack web framework for Gossamer, with a focus
on correctness and development speed. Routing, typed views, templates, static files,
migrations, an embedded database, users and an admin site are built in. A site builds to
one native binary.

[Documentation](https://gossamer-lang.github.io/gossamer-wings/): tutorial, guides and
reference.

## Install

Needs the [Gossamer toolchain](https://github.com/gossamer-lang/gossamer) 0.94.12 or newer.

Linux, macOS and FreeBSD:

```sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer/main/scripts/install.sh | sh
curl -fsSL https://raw.githubusercontent.com/gossamer-lang/gossamer-wings/main/scripts/install.sh | sh
wings --version
```

Windows: the setup programs from the
[Gossamer](https://github.com/gossamer-lang/gossamer/releases) and
[Wings](https://github.com/gossamer-lang/gossamer-wings/releases) releases. The Wings
releases also have `.deb`, `.rpm` and AppImage packages.

From source, with a Rust toolchain:

```sh
git clone https://github.com/gossamer-lang/gossamer-wings
cd gossamer-wings
./install.sh
```

[Installation guide](https://gossamer-lang.github.io/gossamer-wings/installation/).

## Start a Project

```sh
wings new mysite
cd mysite
wings run          # http://127.0.0.1:8000
```

Example `main.gos`:

```gossamer
use {pages, wings}

fn main() {
    wings::main(#[pages::app()])
}
```

The [tutorial](https://gossamer-lang.github.io/gossamer-wings/tutorial/) builds a blog from
here.

## Requests

- Route policies: cache headers, CORS, security headers, a rate limit, a body size limit.
- Typed input: `get_with::<In>` parses a request into a struct before the view runs.
- Observers for logging and metrics: `wings::main(apps, observers: ..)`.
- Site-wide middleware: `[server] middleware`, off by default.
- WebSockets on the same port: `urls::socket`.

## Users

- `auth::app()`: users, groups, permissions and password sign-in.
- Second factor: an authenticator app or email.
- Sign-in with Google, GitHub, GitLab or any OpenID Connect provider (`[oidc.<name>]`).
- Bearer tokens on API routes: API keys, or JWTs from an identity provider (`[jwt]`).
- Backends: `[auth] backends`. Apps can add more.

## Agents

`wings new` writes `AGENTS.md` and an `.mcp.json` with two MCP servers:

- `gossamer` (`gos mcp`): checks, builds, tests, formatting, and the language's skill card.
- `wings` (`wings mcp`): the project's routes, settings, templates, migrations and database,
  requests to the site, and the Wings skill card (`src/SKILL.md`). Needs
  `[server] debug = true`.

`urls::agent(pattern, view, name, about)` turns a view into an MCP tool. An app's `tools`
list adds typed tools with no route, `resources` documents agents read by URI, and `prompts`
messages people start from.

## Development

```sh
gos fetch                             # the libraries, at the tags in project.toml
gos fmt --check . && gos lint .
gos test . && gos test --native .
wings new mysite --wings .            # a project using this checkout
scripts/package.sh --host dist        # the release package for this machine
scripts/build-docs.sh --serve         # the documentation site at http://127.0.0.1:8000
```

CI: tests on Linux, macOS and Windows (`test.yml`), release packages for each `v*` tag
(`release.yml`), docs to GitHub Pages (`docs.yml`).
