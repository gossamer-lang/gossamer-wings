# Gossamer Wings

[![Test](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/test.yml/badge.svg)](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/test.yml)
[![Docs](https://github.com/gossamer-lang/gossamer-wings/actions/workflows/docs.yml/badge.svg)](https://gossamer-lang.github.io/gossamer-wings/)

A full-stack web framework for Gossamer. It includes routing, typed views, templates,
static files, migrations, an embedded database, users and an admin site. PostgreSQL is one line in
`settings.toml`. A site builds to a single native binary.

Documentation: <https://gossamer-lang.github.io/gossamer-wings/>

## Install

Release packages of the `wings` command for Linux (`.deb`, `.rpm`, AppImage, tarball),
FreeBSD, macOS, and Windows (installer and zip) are on the
[releases page](https://github.com/gossamer-lang/gossamer-wings/releases). Wings needs the
[Gossamer toolchain](https://github.com/gossamer-lang/gossamer) 0.93.1 or newer on the `PATH`.

```sh
wings new mysite
cd mysite && wings run
```

From a checkout:

```sh
gos fetch                             # the libraries, at the tags in project.toml
gos build --bin wings                 # target/debug/wings
wings new mysite --wings .            # a project using this checkout
```

`main` passes the project's apps to `wings::main`:

```gossamer
use {pages, wings}

fn main() {
    wings::main(#[pages::app()])
}
```

## Requests

Each route can set options with a `Policy`: cache headers, CORS, security headers,
a rate limit and a body size limit. `get_with::<In>` parses a request into a struct.
Observers passed to `wings::main(apps, observers: ..)` handle logging and metrics.
Site-wide middleware is off until you list it under `[server] middleware`.

## Agents

`wings new` sets a project up for coding agents. It writes `AGENTS.md` and an
`.mcp.json` that registers two MCP servers:

- `gossamer` (`gos mcp`): checking, building, testing, formatting, and the language's skill card.
- `wings` (`wings mcp`): the project's routes, settings, templates, migrations, and database,
  requests to the site, and the Wings skill card (`src/SKILL.md`). Each tool rebuilds the
  project first, so it always works on the current code. The tools only run with
  `[server] debug = true`.

`urls::agent(pattern, view, name, about)` makes a view available as an MCP tool, and an
app's `tools` list adds typed tools that have no route. `urls::socket` serves WebSockets
on the same port as the pages.

## Development

```sh
gos fmt --check . && gos lint .
gos test . && gos test --native .
scripts/package.sh --host dist        # the release package for this machine
scripts/build-docs.sh --serve         # the documentation site at http://127.0.0.1:8000
```

`.github/workflows/test.yml` runs the tests on Linux, macOS, and Windows,
`release.yml` builds the release packages for a `v*` tag, and `docs.yml` publishes
the site to GitHub Pages.
