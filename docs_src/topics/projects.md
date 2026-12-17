---
title: Projects and apps - Gossamer Wings
description: How a Gossamer Wings site is made of a project and apps, what an App holds, the wings command and the commands an app adds.
---

# Projects and Apps

## The Layout

```
project.toml          # the package, which depends on Wings
settings.toml         # the settings (see Settings)
src/main.gos          # the program: lists the apps
src/<app>/mod.gos     # pub fn app() -> wings::App
src/<app>/views.gos   # the app's views and routes
src/<app>/templates/  # the app's templates, searched before the project's
src/<app>/static/     # the app's static files, served before the project's
templates/ static/    # the project's shared templates and static files
tests/                # tests, run by gos test
.mcp.json AGENTS.md   # the setup for coding agents
```

`wings new NAME` writes it, and `wings startapp NAME` adds an app. Neither is
required: a project is any Gossamer program that calls `wings::main`.

## The Program

`src/main.gos` lists the apps and passes them to `wings::main`:

```gossamer
use {blog, pages, wings, wings::{admin, auth}}

fn main() {
    wings::main(#[pages::app(), auth::app(), blog::app(), admin::app()])
}
```

`wings::main` reads `settings.toml`, runs the command the program was
started with (`run` when none), and exits with status 1 after printing any
error. Observers can be passed beside the apps
([Observers and middleware](observers.md)).

## Apps

An app is a value of `wings::App`:

| Field | What it holds |
|---|---|
| `name` | The app's name, used in messages |
| `urls` | Its routes ([URLs and routing](urls.md)) |
| `migrations` | Its tables ([Migrations](migrations.md)) |
| `templates` | A folder of templates, searched before the project's |
| `statics` | A folder of static files, served before the project's |
| `folders` | Other folders it reads at run time, such as messages or Markdown pages, which `wings build` packs with the site |
| `tools` | Tools it offers agents ([Agents](../agents.md)) |
| `default_templates` | Templates it ships as text, used until the project writes one of the same name |
| `commands` | Commands it adds to `wings` |

Every field but `name` is optional. An app that takes settings is a function
of them:

```gossamer
pub fn app(settings: Settings) -> Result<wings::App, errors::Error> {
    Ok(wings::App { name: "notes", urls: views::urls(i18n::load::<Messages>(settings, "locales")?) })
}
```

Apps that come with Wings:

| App | What it adds |
|---|---|
| `auth::app()` | Users, groups, permissions and the sign-in pages ([Users and permissions](auth.md)) |
| `admin::app(..)` | The admin site ([The admin site](admin.md)) |
| `sessions::app()` | The table for sessions stored in the database ([Sessions](sessions.md)) |
| `media::app(..)` | Uploads ([Uploads](media.md)) |
| `i18n::app()` | A route that saves a visitor's language ([Languages](i18n.md)) |
| `timezone::app()` | A route that saves a visitor's time zone ([Time zones](timezones.md)) |
| `openapi::app(..)` | The site's OpenAPI document and its page ([API documentation](openapi.md)) |

## The Order of Apps

Routes match in the order the apps list them, then in the order each app lists
its routes. Templates and static files are looked for in each app's folder in
the same order, then in the project's. Migrations run in app order, except that
a migration runs after the one that creates a table it refers to or changes.

## Commands

The `wings` command creates projects and runs a project's program:

| Command | What it does |
|---|---|
| `wings new NAME [--wings PATH]` | Creates a project in the folder `NAME`, using a Wings checkout at `PATH` if given |
| `wings startapp NAME` | Adds an app in `src/NAME` and lists it in `src/main.gos` |
| `wings run` | Builds the project and serves the site |
| `wings migrate` | Applies the migrations that have not run |
| `wings routes` | Lists the URL table |
| `wings check` | Loads the settings, routes, database and templates, and reports what does not fit |
| `wings createsuperuser` | Creates a user who holds every permission |
| `wings clearcache` | Empties the cache |
| `wings agent-key USER [NAME]` | Issues an API key for agents to reach the site as `USER` |
| `wings build [--target TRIPLE] [--features LIST]` | Builds the site for a server, in `dist/` |
| `wings mcp` | Serves the development tools to a coding agent over stdio |
| `wings help` | Lists the commands, those the project's apps add included |
| `wings NAME [ARGS]` | Runs a command one of the project's apps adds |

`run`, `migrate`, `routes`, `check`, `createsuperuser`, `clearcache` and
`agent-key` build and run the project's program (`gos run . migrate`),
because only it knows the apps. The built program accepts the same commands:
`./mysite migrate`. [Commands](../reference/commands.md) has each one's
options.

`wings` finds the Gossamer toolchain on the `PATH`, or at the path `GOS`
names.

## An App's Commands

An app adds commands in its `commands` list. Each gets the settings and the
arguments after its name, and opens the database itself when it needs one:

```gossamer
pub fn app() -> wings::App {
    wings::App {
        name: "blog"
        commands: #[wings::Command { name: "publish-due", about: "Publishes the posts whose time has come", run: publish_due }]
    }
}

fn publish_due(settings: Settings, args: Vec<String>) -> Result<(), errors::Error> {
    let mut db = wings::db::open(settings)?
    ..
}
```

`wings publish-due` runs it. A name is lowercase letters, digits, `-` and
`_`, and may not be one of the built-in commands; two apps may not add the
same name. [Add a command](../howto/commands.md) shows an example.

## Settings

`settings.toml` lists only what differs from the defaults. Any key can be set
from the environment as `GOSWINGS_<SECTION>_<KEY>`:

```sh
GOSWINGS_SERVER_ADDR=0.0.0.0:8080 GOSWINGS_SECRET_KEY=... ./mysite run
```

A list is written with commas: `GOSWINGS_TEMPLATES_DIRS="templates, shared"`.

An app reads a section of `settings.toml` into a struct, whose fields keep their defaults
where the file leaves them out:

```gossamer
struct BlogSettings {
    per_page: i64 = 10
    title: String = "Blog"
}

let blog = settings::section::<BlogSettings>(ctx.settings(), "blog")?
```

```toml
[blog]
per_page = 20
```

[Settings](../reference/settings.md) lists every key.
