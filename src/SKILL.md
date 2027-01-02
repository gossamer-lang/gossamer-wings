# Gossamer Wings - Skill Card

Read this before writing a Wings site. It covers what Wings adds; for the
language, read `gossamer://skill-card` (the `gossamer` MCP server). When this
card does not cover a question, ask the tools (section 9) instead of guessing.

## 1. What Wings is

A full-stack web framework written in Gossamer over `std::http`, `sqlx`, and
`html::template`. A project is a Gossamer package whose `main` lists its apps and
calls `wings::main` with them; the same program serves the site, applies
migrations, and runs the development tools. terndb is the default database.
`[database] driver = "postgres"` in `settings.toml` selects PostgreSQL. The
build compiles the driver in, so the `wings` command builds with the project's
`postgres` feature when settings name it; a direct `gos` call passes
`--features postgres` itself.

## 2. Project shape

```
project.toml          # depends on Wings
settings.toml         # [server] [database] [secret] [templates] [static]
src/main.gos          # fn main() { wings::main(#[pages::app(), blog::app()]) }
src/<app>/mod.gos     # pub fn app() -> wings::App
src/<app>/views.gos   # views and the app's routes
src/<app>/templates/  # the app's templates, searched before the project's
src/<app>/static/     # the app's static files
templates/ static/    # the project's templates and static files
```

`wings new NAME` writes a project; `wings startapp NAME` adds an app and
lists it in `src/main.gos`.

## 3. Settings

Every key has a default, so `settings.toml` names only what it changes.
`GOSWINGS_<SECTION>_<KEY>` overrides a key (`GOSWINGS_SERVER_ADDR`,
`GOSWINGS_DATABASE_URL`). `wings://settings-reference` lists every key, its
default, and its variable. `[server] debug = true` is development mode:
templates reload on each render, a 500 shows the error with its call stack,
the request, and the settings (secrets masked), a 404 lists the routes, and
the development tools work. A live site runs with it off. `[server] base_url`
is the site's address in mailed links, feeds, and sitemaps
(`views::absolute(ctx, r, path)`); empty takes it from the request.

An app reads its section with `settings::section::<T>(ctx.settings(), "blog")`.

`[server] middleware = ["request_id", "security_headers"]` wraps the whole
site in `std::http` middleware, outermost first. Nothing is on unless you list it,
debug mode included. `gzip_level` (1 to 9, default 6) sets how hard
`compress_gzip` compresses. Prefer a route policy (section 4) for what only some
routes need.

## 4. Routes

A route is a pattern, a handler, and a name. One path may have several routes,
one per kind of request:

```gossamer
pub fn urls() -> Vec<urls::Route> {
    #[
        urls::get("posts/{id}", post_detail, name: POST)
        urls::post("posts", post_create, name: POST_CREATE)
        urls::socket("posts/live", live_posts, name: POSTS_LIVE)
        urls::agent("posts/{id}", post_detail, name: "read-post", about: "Read one post by id")
    ]
}
```

- `get` / `post` / `put` / `delete` / `path` (any method) take a view.
- `socket` takes `Fn(http::Request, websocket::Conn, Ctx)` and handles a
  WebSocket upgrade on the same listener; a plain request to a socket-only
  path is 426.
- `agent` exposes a view to agents as the MCP tool `name`, described by
  `about`; `input: Some(agents::schema::<Body>())` describes its JSON body.
  Agents reach it by tool call only, never over HTTP. Its group's `login` and
  `max_body_bytes` policy applies; a tool, resource or prompt checks `ctx.user()` itself.
- `{id}` captures one segment and `{rest...}` the rest of the path, each
  with its percent-encoding decoded.
  `urls::include("blog/", blog::urls())` mounts an app's routes.
- Keep each name in a `pub const` and build URLs with
  `ctx.reverse(POST, [("id", id)])`, which escapes the values. Never write a
  URL by hand.

A view that takes typed input declares it, and Wings fills it from the
captures, then the query, then the body (a JSON object or a form); a request
that does not fit is a 400 naming the field before the view runs:

```gossamer
struct ShowPost {
    id: i64
    page: i64 = 1
}

fn post_detail(_r: http::Request, input: ShowPost, ctx: Ctx) -> Result<http::Response, HttpError> { .. }

urls::get_with::<ShowPost>("posts/{id}", post_detail, name: POST)
```

A route's policy states what it requires, and Wings checks it only on that route:
`urls::get("api/items", items, policy: Policy { cors: Some(middleware::CorsConfig::permissive()), cache: Some(middleware::CacheControl::no_store()) })`.
A policy sets `cache`, `cors` (the route also handles the preflight),
`security_headers`, `hsts`, `rate_limit` (a 429 past the budget),
`max_body_bytes` (a 413 past it), `session` (the route keeps a session),
`csrf` (an unsafe request needs the token: a 403 otherwise), `login`
(`login_required()` / `login_required(permission: "blog.publish")`: a visitor
not signed in goes to `[auth] login_url`, one without the permission gets
a 403), and `bearer` (`bearer_required(permission: ..)` for an API route: an
`Authorization: Bearer` API key or JWT, no session, no CSRF token, a 401
without one); `include(prefix, routes, policy: ..)` gives a group one, which a
route's fields override.

`wings::main(apps, observers: #[events::log()])` tells observers about every
request (`Matched`, `Answered` with its status and time, `Failed`,
`NotFound`); with none, requests do no event work.

## 5. Views

```gossamer
fn post_detail(_r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let id = ctx.param_int("id").ok_or(HttpError::not_found())?
    let mut db = ctx.db()?
    let post = sqlx::optional::<Post>(&mut db, sqlx::query::select("posts").where_eq("id", id))?
        .ok_or(HttpError::not_found())?
    render::<PostPage>(ctx, "blog/post.html", PostPage { title: post.title, body: post.body })
}
```

- `ctx.site` is the site, built once at startup, which every request
  reads as a `Frozen<Site>`: read it (`ctx.site.settings`,
  `ctx.site.urls`), never write it.
- A view returns `Result<http::Response, HttpError>`. `?` on an
  `errors::Error` is a 500; `HttpError::bad_request(msg)`, `forbidden()`,
  and `not_found()` say otherwise. The error page shows the message only in
  debug mode, or for a status below 500. In debug mode a 500, a panic
  included, shows the debug page with the call stack.
- `render::<T>(ctx, template, data)`, `views::json::<T>(status, value)`,
  `views::text(status, body)`, `views::redirect(url)` build responses. The
  helpers that code a value name its type in the turbofish.
- `ctx.param(name)`, `ctx.param_int(name)`, `ctx.db()`, `ctx.settings()`,
  `ctx.reverse(..)`, `ctx.static_url(file)`.
- On a route whose policy has a session: `ctx.session(key)`,
  `ctx.set_session(key, value)?`, `ctx.remove_session(key)?`, and
  `ctx.user()` (the signed-in `User`: `id`, `username`, `is_staff`,
  `has_perm(p)`). On one with `csrf`, pages get `.csrf_token` and
  `.csrf_field`; a form posts the token back in that field.
- Forms: `let f = web::form::bind_valid::<Signup>(r)`; when
  `!f.is_valid()`, show the page again with `form: f.view()` (a
  `web::form::View`; templates read `.form.values.x` and `.form.errors.x`).
- HTML the site made itself (rendered Markdown) goes into a page with
  `render_html::<T>(ctx, template, data, #[("html", web::markdown::render(text))])`,
  read as `{{.html}}`; the template escapes everything in `data`.
- Languages: `[i18n] locales`, one `<language>.toml` per language decoded by
  `i18n::load::<Messages>(settings, "locales")?`, and
  `i18n::render::<T, Messages>(ctx, r, template, data, messages)`; templates
  read `.t.<message>`, `.locale`, `.locales`.
- Uploads: list `media::app()`; `media::save(ctx, name, bytes)?` and
  `media::serve(ctx, r, id)`.
- An app names other folders it reads in `App { folders: #["locales"] }`, so
  `wings build` packs them.
- Mail: `wings::mail::send(ctx, web::mail::Message { to: #[..], subject, text })`,
  through `[mail] backend` (`console`, `files`, `memory`, `smtp`).
- Pages of a long list: `paginate::query::<Post>(&mut ctx.db()?, select, paginate::number(r), 20)?`
  (or `paginate::of::<T>(items, number, per_page)?`) returns a `Page<T>`:
  `.items`, `.links` (`.number`, `.current`, `.gap`), `.has_next`, `.next`,
  `.has_previous`, `.previous`, `.count`. On PostgreSQL, end the order of a
  column that repeats with the key (`.order_by_desc("published").order_by_desc("id")`),
  so each row is on one page; terndb sorts by one column and keeps equal rows
  in insertion order.
- Times: store instants (`DateTime`); show them with
  `timezone::show(ctx, r, t, "%d %B %Y %H:%M")?` and read form input with
  `timezone::parse(ctx, r, layout, text)?`, both in `[time] zone` or the zone
  the visitor chose through `timezone::app()`.
- Cache (`[cache] enabled = true`, a separate terndb folder):
  `cache::get`, `cache::set(ctx, key, value, ttl_secs: 60)`,
  `cache::get_or_set(ctx, key, || make())`, `cache::get_value::<T>`,
  `cache::set_value::<T>`, and `cache::page(view, ttl_secs: 600)` for a whole
  page. `wings clearcache` empties it.
- `wings::contrib`: `feed(pattern, |r, ctx| ..)`, `sitemap(pattern, |ctx| ..)`
  with `named_pages(ctx, names)`, `markdown_page`, `markdown_folder`, and
  `zip_download`.
- `openapi::app(title, version, paths: #["/api/"])` serves `/openapi.json`
  and `/docs/` from the routes; give each route `about: "..."`.
- `admin::app(tables: #[admin::Display { table, title, list, search, filters, .. }])`
  is the admin site, read from the migrations; it needs `auth::app()`, staff
  users, and `admin.<table>.view|add|change|delete` permissions. `Display`
  also takes `check` (the app's checks of a row: errors by column, `""` for
  the row), `actions` (`admin::Action { name, label, run }` over picked
  rows), `owner` (a user-id column the `_own` permissions read), and
  `row_access` (a rule per row and action). A reference gets a picker of the
  referred table's rows; deletes show what cascades first.
- An app adds commands: `App { commands: #[wings::Command { name, about, run }] }`,
  where `run` takes the settings and the arguments; `wings NAME args` runs one.

## 6. Templates

Go template syntax through `html::template`, escaped by context. A template
only reads fields: compute every value in the view and pass a struct of
exactly what the page shows. A page extends a base with a first line
`{{/* extends "base.html" */}}` and then contains only `define` blocks.
`.static` is the hashed static prefix. `errors/404.html`, `errors/500.html`,
and so on render error pages when they exist.

## 7. Data and migrations

An app lists its migrations, in order, each with an id unique across the
project:

```gossamer
pub fn migrations() -> Vec<Migration> {
    #[Migration { id: "blog.0001_posts", steps: #[
        Step::CreateTable("posts", #[column("id", Type::Id), column("title", Type::Text), column("body", Type::Text)])
    ] }]
}
```

Never edit an applied migration; add the next one (`AddColumn`,
`CreateIndex`, `Unique`, ...). `wings migrate` applies what has not run.
A site with no migrations and no `[database]` section has no database: it
opens nothing, `wings migrate` does nothing, and `ctx.db()` is an error.
Queries go through `sqlx`: build one with `sqlx::query::select(table)` (`insert`, `update`, `delete`), then run it with `sqlx::all::<T>`, `one`, `optional`, `insert` or `exec`
(`sqlx::atomic` for a transaction). A struct a row decodes into
derives `Default` (`#[derive(Default)] struct Post { id: i64, title: String }`);
a field no column names keeps its default. A primary key is `Type::Id`, an
`i64` the database assigns, unless a table needs `Type::UuidId`.

Users: list `wings::auth::app()` (sign-in, sign-out, password reset by mail,
a second factor from an authenticator app or by mail, with recovery codes,
under `accounts/`; its templates are defaults a project overrides with
`templates/auth/<page>.html`). `auth::create_user`, `create_group`,
`add_to_group`, `grant`, `grant_group`, `authenticate`, and
`login(ctx, account)` / `logout(ctx)`. `wings createsuperuser` makes the first
user. Sessions live in a signed cookie, or with `[sessions] store =
"database"` and `wings::sessions::app()` in a table.

Sign-in with other sites: an `[oidc.<name>]` table per provider (`google`,
`github`, `gitlab` are presets; any other name takes an OpenID Connect
`issuer`) with `client_id`, and the secret from
`GOSWINGS_OIDC_<NAME>_CLIENT_SECRET`. Backends recognise users, in the order
`[auth] backends` lists them: `password`, `api_key`, and `jwt` (bearer tokens
from `[jwt] issuer` for one of `[jwt] audiences`, keys from the issuer's key
set; the token's `sub` names a user through `auth_identities`, its scopes
become `scope:<name>` permissions). An app offers its own as
`App { backends: #[auth::Backend { name, sign_in: Some(..) }] }`.

Tests: `let mut c = wings::test::client(#[auth::app(), blog::app()])?` builds
the site on a fresh database; `c.get(path)`, `c.post(path, fields)` (the CSRF
token filled in), `c.db()`, `c.sent_mail()`, `test::location(response)`.

## 8. Tools, resources and prompts for agents

An app may offer a tool with no route behind it:

```gossamer
wings::App {
    name: "blog"
    tools: #[agents::tool::<DayQuery, DaySummary>("summarize-day", "Posts of one day", summarize_day)]
}
```

`run` is `Fn(In, Ctx) -> Result<Out, HttpError>`. Wings refuses input that does
not decode into `In`, naming the field.

A resource is a document at a URI, and a prompt a message a person picks:

```gossamer
resources: #[agents::resource_with::<PostRef>("blog://posts/{id}", post_text, name: "post", about: "One post")]
prompts: #[agents::prompt::<Week>("weekly-summary", "Sums up a week", weekly)]
```

`post_text` is `Fn(PostRef, Ctx) -> Result<agents::Contents, HttpError>` and
returns `agents::text(s)` or `agents::binary(bytes)`. `agents::resource` takes a
`Fn(Ctx)`, and `ctx.param("id")` reads a capture. `weekly` is
`Fn(Week, Ctx) -> Result<Vec<agents::Message>, HttpError>` and returns
`#[agents::user(s)]`; a field with a default is an optional argument.

In production, `[agents] enabled = true` serves all of them
at `[agents] url` to API keys from `wings agent-key <user> [name]` (and, with
the `jwt` backend, to tokens from the identity provider, named in the RFC 9728
metadata the site publishes), each within `[agents] calls_per_minute`;
`ctx.user()` is the token's user.

## 9. The development tools

The `wings` MCP server (`wings mcp`, registered in the project's
`.mcp.json`) inspects the project in its folder, rebuilding the program
for each call, so it always reads the files on disk. Every tool needs
`[server] debug = true`.

| Tool | Does |
|---|---|
| `wings_routes` | every route: method, pattern, name, and an agent route's description |
| `wings_reverse` | the URL of a named route |
| `wings_settings` | the settings in effect, secrets redacted |
| `wings_check` | builds the site as `wings check` does |
| `wings_templates` / `wings_render` | lists templates / renders one with JSON data |
| `wings_request` | an HTTP request served in process: status, headers, body |
| `wings_migrations` / `wings_migrate` | applied and pending migrations / applies them |
| `wings_query` | read-only SQL against the development database |
| `wings_execute` | SQL that writes to it |
| `wings_startapp` | adds an app |

It lists the site's agent routes, tools, resources and prompts beside them.

## 10. After every change

1. `wings_check`.
2. `wings_request` each route you changed, and read the status and body.
3. `gos test`, then `gos test --native` before you finish.

A compile error comes back as the tool's error with the compiler's
diagnostics; fix it and call again.
