---
title: Commands
description: Every wings command and the commands a Gossamer Wings project's program accepts, with their arguments.
---

# Commands

## The wings Command

`wings` runs anywhere; the project commands run in a project's folder.
`wings` finds `gos` on the `PATH`, or at the path `GOS` names.

### `wings new NAME [--wings PATH]`

Creates a project in the folder `NAME`, which must not exist. The name is
lowercase letters, digits, `_` and `-`, starting with a letter. The project depends
on the Wings release the command came with, or on the Wings checkout at
`PATH`. It writes a random secret key into `settings.toml`.

### `wings startapp NAME`

Adds an app in `src/NAME`: `mod.gos`, `views.gos` with one route, a template
and a static folder. It lists the app in `src/main.gos` when that file has the
shape `wings new` writes, and prints a note when it can't. An app is a module,
so its name is lowercase letters, digits and `_`, and not a word of the
language (`fn`, `type`) or a module a site already has (`main`, `wings`,
`sqlx`, `web`).

### `wings run`

Builds the project and serves the site at `[server] addr` (and `[tls] addr`)
until you stop it.

### `wings migrate`

Applies every app's migrations that have not run, printing each id. A site
whose apps declare no migrations has nothing to migrate.

### `wings routes`

Prints the route table, in the order routes match: method (`*` for any),
pattern, name.

### `wings check`

Builds the site without serving it, loading the settings, the routes, the
database and every template in the apps' folders, and reports what does not
load. Prints the number of apps and routes and the static prefix.

### `wings createsuperuser`

Asks for a username, an email and a password (read without echo from a
terminal), and creates a user with every permission. Needs `auth::app()`.

### `wings clearcache`

Empties the cache, printing how many entries it removed.

### `wings agent-key USER [NAME]`

Issues an API key for agents to reach the site as `USER`, named `NAME`, and
prints it once ([Agents](../agents.md)).

### `wings build [--target TRIPLE] [--features LIST]`

Builds the site for a server into `dist/NAME-VERSION` (with `-TRIPLE` for
another target): the release program, its templates, static files and
folders, and `settings.toml` with debug off and the secret key left out. It
turns on the feature `[database] driver` names, and those `--features` lists
([Deployment](../topics/deployment.md)).

### `wings mcp`

Serves the development tools to a coding agent over stdio, for the project in
the current folder ([Agents](../agents.md)).

While the project does not build, `wings mcp` still lists the tools, and
calling one returns the compile error. In a project that does not depend on
`gossamer-wings`, it lists only `wings_startapp`, which refuses to run.

### `wings version`, `wings help`

The version, and the list of commands, the project's apps' commands included
when run in a project.

### `wings NAME [ARGS]`

Runs a command one of the project's apps adds ([Add a command](../howto/commands.md)).

## The Project's Program

The program a project builds (`./mysite` in a built folder, or `gos run .`)
accepts `run`, `migrate`, `routes`, `check`, `createsuperuser`, `clearcache`,
`agent-key` and its apps' commands, as `wings` does. With no command it runs
the site. The program prints an error, prefixed with the command, and exits
with status 1.

## Environment

| Variable | Meaning |
|---|---|
| `GOS` | The `gos` executable `wings` builds with |
| `GOSWINGS_<SECTION>_<KEY>` | Overrides a setting ([Settings](settings.md)) |
| `WINGS_TEST_POSTGRES_URL` | The PostgreSQL database tests on the `postgres` feature use |
