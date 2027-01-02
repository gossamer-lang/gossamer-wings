---
title: "wings"
description: "Reference for the wings module: apps, commands, the site and its server."
---

# wings

The top of Wings: the `App` a project is made of, its commands, and the functions that build and serve a site. Most projects call only `wings::main` ([Projects and apps](../topics/projects.md)).

## Types

### `App`

```gossamer
pub struct App
```

One app of a project: its routes, the migrations for its tables, and the folders for its templates and static files.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `urls: Vec<Route> = #[]` |  |
| `migrations: Vec<Migration> = #[]` |  |
| `templates: String = ""` | A folder of templates, which the site searches before the project's. |
| `statics: String = ""` | A folder of static files, which the site searches before the project's. |
| `folders: Vec<String> = #[]` | Other folders the app reads at run time, such as its messages or Markdown pages, which `wings build` packages with the site. |
| `tools: Vec<agents::Tool> = #[]` | Tools the app offers agents, in addition to its `agent` routes. |
| `resources: Vec<agents::Resource> = #[]` | Documents the app offers agents, each at a URI. |
| `prompts: Vec<agents::Prompt> = #[]` | Prompts the app offers the people who use agents. |
| `default_templates: Vec<(String, String)> = #[]` | Templates the app includes, as `(name, text)`, which the site uses unless the project has a template of the same name. |
| `commands: Vec<Command> = #[]` | Commands the app adds to `wings`: `wings <name> [args]` runs one. |
| `backends: Vec<auth::Backend> = #[]` | Ways of recognising users the app offers; `[auth] backends` turns them on by name. |

### `Command`

```gossamer
pub struct Command
```

A command an app adds to `wings`. It runs in the project's folder with the site's settings and the arguments after its name, and opens the database itself if it needs one (`wings::db::open(settings)`).

| Field | Meaning |
|---|---|
| `name: String` |  |
| `about: String` | One line for `wings help`. |
| `run: Fn(Settings, Vec<String>) -> Result<(), errors::Error>` |  |

### `Handler`

```gossamer
pub struct Handler
```

Serves `site`: static files under the hashed prefix, the agents endpoint if `[agents]` enables it, then the matching route, or an error page if no route matches.

| Field | Meaning |
|---|---|
| `site: Frozen<Site>` |  |
| `static_dirs: Vec<String>` |  |
| `static_base: String = ""` | The path prefix of static URLs (`/static/`), so other requests skip the static folders; if empty, every request checks them. |
| `agents: Option<agents::Endpoint> = None` | The agents endpoint, if `[agents] enabled` is set (see `handler`). |

Implements: `http::Handler`.

### `TlsListener`

```gossamer
pub struct TlsListener
```

An HTTPS listener: its address and its certificate.

| Field | Meaning |
|---|---|
| `addr: String` |  |
| `config: tls::ServerConfig` |  |

## Functions

### `commands_of`

```gossamer
pub fn commands_of(apps: Vec<App>) -> Result<Vec<Command>, errors::Error>
```

Every command the `apps` add, in app order. A name that is not a plain word (lowercase letters, digits, `-`, `_`), that a built-in command uses, or that two apps add, is an error naming the app.

### `site`

```gossamer
pub fn site(settings: Settings, apps: Vec<App>) -> Result<Site, errors::Error>
```

The site built from `apps` and `settings`: their routes in order, their template and static folders before the project's, and the database pool if the site uses a database (see `uses_database`).

### `uses_database`

```gossamer
pub fn uses_database(settings: Settings, apps: Vec<App>) -> bool
```

Whether the site stores data: an app has migrations, or `settings.toml` (or a `GOSWINGS_DATABASE_*` variable) configures `[database]`. Otherwise the site runs with no database.

### `site_without_database`

```gossamer
pub fn site_without_database(settings: Settings, apps: Vec<App>) -> Result<Site, errors::Error>
```

The site built from `apps`, without a database pool, for the development tools to read while a running server has the database open.

### `backends_of`

```gossamer
pub fn backends_of(settings: Settings, apps: Vec<App>) -> Result<Vec<auth::Backend>, errors::Error>
```

The backends `[auth] backends` names, in its order, from those the `apps` offer. A site whose apps offer none (no `auth::app()`) has none. A name no app offers, or that two apps offer, is an error.

### `keys`

```gossamer
pub fn keys(settings: Settings, needed: bool) -> Result<Keys, errors::Error>
```

The keys derived from `[secret] key`, one per use. A site that signs nothing needs no key; otherwise it needs `[secret] key`, except in debug mode, where the site generates a key at startup and uses it until the process ends.

### `static_dirs`

```gossamer
pub fn static_dirs(settings: Settings, apps: Vec<App>) -> Vec<String>
```

The folders the site serves static files from: each app's, then the project's.

### `handler`

```gossamer
pub fn handler(site: Site, static_dirs: Vec<String> = #[], static_base: String = "") -> Handler
```

The handler that serves `site`, with the agents endpoint if `[agents]` enables it.

### `dispatch`

```gossamer
pub fn dispatch(site: Site, r: http::Request) -> http::Response
```

The response from the route that matches `r`, or the error page. A WebSocket upgrade goes to the `socket` routes, and the route's handler gets its connection.

### `main`

```gossamer
pub fn main(apps: Vec<App>, observers: Vec<events::Observer> = #[])
```

Reads `settings.toml` and runs the command on the program's command line, for `apps`. On failure it prints the error and exits with status 1. While the site serves, it notifies `observers` of every request's events (see `events`).

### `run_command`

```gossamer
pub fn run_command(args: Vec<String>, apps: Vec<App>, observers: Vec<events::Observer> = #[]) -> Result<(), errors::Error>
```

Runs the command in `args` (`run` if empty) for `apps`, with the settings from `settings.toml`.

### `create_superuser`

```gossamer
pub fn create_superuser(settings: Settings, apps: Vec<App>) -> Result<(), errors::Error>
```

Creates a superuser from a username, an email, and a password read from standard input; a terminal reads the password without echo.

### `agent_key`

```gossamer
pub fn agent_key(settings: Settings, apps: Vec<App>, username: String, name: String) -> Result<(), errors::Error>
```

Issues an API key for agents to the user `username`, and prints it once.

### `serve`

```gossamer
pub fn serve(settings: Settings, apps: Vec<App>, observers: Vec<events::Observer> = #[]) -> Result<(), errors::Error>
```

Serves the site at `[server] addr` until the process stops, notifying `observers` of each request's events.

### `server`

```gossamer
pub fn server(settings: Settings) -> http::Server
```

The server `serve` runs a site on, configured from `[server]`, without a listener yet. A debug site can reload while the process runs, so its server releases the site when it stops.

### `tls_listener`

```gossamer
pub fn tls_listener(settings: Settings) -> Result<Option<TlsListener>, errors::Error>
```

The HTTPS listener from `[tls]`. It reads its certificate and key now, so a missing or invalid file stops the site before it serves. `None` if `[tls] addr` is unset.

### `serve_handler`

```gossamer
pub fn serve_handler(server: http::Server, handler: Handler, names: Vec<String>) -> Result<(), errors::Error>
```

Serves `handler` on `server`'s listeners, wrapped in the middleware listed in `names`, first outermost (see `settings::MIDDLEWARE`). With none listed, it serves the handler unwrapped.

### `nothing_to_migrate`

```gossamer
pub fn nothing_to_migrate(apps: Vec<App>) -> String
```

What `wings migrate` reports for a site whose apps have no migrations: which apps it checked and where an app declares tables.

### `migrate`

```gossamer
pub fn migrate(settings: Settings, apps: Vec<App>) -> Result<(), errors::Error>
```

Applies every app's pending migrations, in app order. A site with no migrations has nothing to migrate and opens no database.

### `routes`

```gossamer
pub fn routes(_settings: Settings, apps: Vec<App>) -> Result<(), errors::Error>
```

Prints the routes: each route's method, pattern, and name.

### `check`

```gossamer
pub fn check(settings: Settings, apps: Vec<App>) -> Result<(), errors::Error>
```

Builds the site without serving it, to check that the settings, the routes, the database, and every template in the apps' folders load.

## Constants

### `VERSION`

```gossamer
pub const VERSION: String = "0.3.0"
```

The version of Wings.

### `SKILL_CARD`

```gossamer
pub const SKILL_CARD: String = comptime { fs::read_to_string("SKILL.md").unwrap() }
```

The Wings skill card (`src/SKILL.md`), which the Wings build embeds and `wings mcp` serves as `wings://skill-card`. A missing card fails the build.

### `BUILT_IN_COMMANDS`

```gossamer
pub const BUILT_IN_COMMANDS: [String; 21] = [ "new", "startapp", "run", "migrate", "routes", "check", "createsuperuser", "agent-key", "build", "mcp" "version", "help", "commands", "folders", "mcp-list", "mcp-call", "mcp-resources", "mcp-read" "mcp-prompts", "mcp-prompt", "clearcache" ]
```

The built-in commands of `wings` and the project's program, which no app command may use.
