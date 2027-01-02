---
title: "wings::views"
description: "Reference for wings::views: the request context, responses and errors."
---

# wings::views

What a view receives and returns ([Views](../topics/views.md)).

## Types

### `HttpError`

```gossamer
pub struct HttpError
```

An HTTP error status a view returns instead of a response; the site turns it into an error page.

| Field | Meaning |
|---|---|
| `status: i64` |  |
| `message: String` | What went wrong, shown on the error page only in debug mode. |
| `trace: String = ""` | The call stack that raised the error, shown on the debug page; empty unless the site runs in debug mode. |

| Method | Does |
|---|---|
| `bad_request(message: String) -> HttpError` | A 400 saying what was wrong with the request. |
| `forbidden() -> HttpError` | A 403. |
| `not_found() -> HttpError` | A 404. |

Implements: `From<errors::Error>`.

### `Site`

```gossamer
pub struct Site
```

What every request reads: the settings, the routes, the templates, the database pool, and the URL prefix for static files.

| Field | Meaning |
|---|---|
| `settings: Settings` |  |
| `urls: Urls` |  |
| `templates: Templates` |  |
| `pool: Option<crate::db::Pool>` |  |
| `static_prefix: String` | `[static] url` with the build's content hash: `/static/3fa94c0d1e2b/`. |
| `tools: Vec<agents::Tool> = #[]` | The apps' tools for agents. |
| `resources: Vec<agents::Resource> = #[]` | The apps' resources for agents. |
| `prompts: Vec<agents::Prompt> = #[]` | The apps' prompts for agents. |
| `observers: Vec<events::Observer> = #[]` | The functions notified of each request's events; none by default, in which case requests do no event work. |
| `keys: Keys = Keys {}` | The keys derived from `[secret] key`, one per use. |
| `mailer: mail::Mailer = mail::Mailer::Console` | Where the site's mail goes (`[mail]`). |
| `time_zone: time::Location = time::Location::utc()` | The time zone from `[time] zone`. |
| `cache: Option<cache::Store> = None` | The cache, if `[cache] enabled` is set. |
| `migrations: Vec<sqlx::migrate::Migration> = #[]` | Every app's migrations, in app order, from which the admin reads the schema. |
| `backends: Vec<auth::Backend> = #[]` | The backends `[auth] backends` turns on, in order. |
| `identity: Option<identity::Cache> = None` | Discovered providers and fetched key sets, for `[oidc]` sign-ins and the `jwt` backend. |

### `Keys`

```gossamer
pub struct Keys
```

One key per use, each derived from `[secret] key`, so if one leaks the others stay safe.

| Field | Meaning |
|---|---|
| `session: Vec<u8> = #[]` |  |
| `csrf: Vec<u8> = #[]` |  |
| `tokens: Vec<u8> = #[]` |  |
| `totp: Vec<u8> = #[]` | Encrypts the secrets of authenticator apps. |

### `User`

```gossamer
pub struct User
```

The signed-in user of a request.

| Field | Meaning |
|---|---|
| `id: i64 = 0` |  |
| `username: String = ""` |  |
| `email: String = ""` |  |
| `is_staff: bool = false` |  |
| `permissions: Vec<String> = #[]` | The user's permissions, granted directly and through their groups. |

| Method | Does |
|---|---|
| `has_perm(&self, permission: String) -> bool` | Whether the user has `permission`; a superuser has `*`, which matches every permission. |

### `State`

```gossamer
pub struct State
```

What a route's policy prepares for its view: the session, the CSRF token, and the user. The site saves the session after the view runs.

| Field | Meaning |
|---|---|
| `session: Map<String, String> = {}` |  |
| `session_id: String = ""` | The session's id in the database store; "" for the cookie store or a session not yet saved. |
| `session_changed: bool = false` |  |
| `session_renewed: bool = false` | Save the session under a new id, as after a sign-in, so a session id an attacker planted earlier is useless. |
| `session_ended: bool = false` |  |
| `csrf_token: String = ""` |  |
| `csrf_issued: bool = false` |  |
| `user: Option<User> = None` |  |
| `bearer: bool = false` | The user came from an `Authorization: Bearer` token, so the request has no session. |

### `Ctx`

```gossamer
pub struct Ctx
```

One request's context, passed to its view along with the request. Wings builds the site once and never changes it afterwards, so every request reads the same one.

| Field | Meaning |
|---|---|
| `site: Frozen<Site>` |  |
| `params: Vec<(String, String)>` | The route pattern's captures, by name. |
| `state: Option<MutexCell<State>> = None` | The session, CSRF token, and user the route's policy prepared; `None` if the policy needs none. |

| Method | Does |
|---|---|
| `settings(&self) -> Settings` | The site's settings. |
| `param(&self, name: String) -> Option<String>` | The capture `{name}` of the route's pattern. |
| `param_int(&self, name: String) -> Option<i64>` | The capture `{name}` as an integer; `None` if it is missing or not an integer. |
| `reverse(&self, name: String, args: [(String, String)] = []) -> Result<String, errors::Error>` | The URL of the route named `name`, with its captures filled from `args`. |
| `db(&self) -> Result<crate::db::Db, errors::Error>` | A connection from the pool for this request; it returns to the pool when nothing refers to it any longer. |
| `static_url(&self, file: String) -> String` | The URL of the static file `file`, under the build's hashed prefix. |
| `session(&self, key: String) -> Option<String>` | The session value stored under `key`. |
| `set_session(&self, key: String, value: String) -> Result<(), errors::Error>` | Stores `value` in the session under `key`. |
| `remove_session(&self, key: String) -> Result<(), errors::Error>` | Removes the session value stored under `key`. |
| `end_session(&self) -> Result<(), errors::Error>` | Ends the session: deletes its data and removes its cookie. |
| `renew_session(&self) -> Result<(), errors::Error>` | Stores the session under a new id from now on, as signing in does. |
| `csrf_token(&self) -> String` | The CSRF token a form sends back in `[csrf] field`; "" if the route's policy has no `csrf`. |
| `user(&self) -> Option<User>` | The signed-in user, on a route whose policy has a session or login. |
| `set_user(&self, user: Option<User>) -> Result<(), errors::Error>` | Sets the request's user, as signing in and out do. |

## Functions

### `render`

```gossamer
pub fn render<T>(ctx: Ctx, name: String, data: T) -> Result<http::Response, HttpError>
```

The template `name` rendered with `data`, as an HTML page. `data` must encode as an object; the context adds `static`, the static files' URL prefix.

### `render_with`

```gossamer
pub fn render_with<T>(ctx: Ctx, name: String, data: T, extra: Vec<(String, json::Value)>) -> Result<http::Response, HttpError>
```

Like `render`, with the `extra` values added to `data`'s fields.

### `render_html`

```gossamer
pub fn render_html<T>(ctx: Ctx, name: String, data: T, html: Vec<(String, String)>, extra: Vec<(String, json::Value)> = #[]) -> Result<http::Response, HttpError>
```

Like `render`, but inserts each value in `html` without escaping. Use it for HTML the site produced or sanitized itself, such as rendered Markdown; anything a visitor wrote belongs in `data`, which the template escapes. A template may use these values only between tags, not inside one. `extra` works as in `render_with`.

### `html_response`

```gossamer
pub fn html_response(status: i64, html: String) -> http::Response
```

`html` as a page with `status`.

### `redirect`

```gossamer
pub fn redirect(url: String) -> Result<http::Response, HttpError>
```

A `303 See Other` redirect to `url`, the usual response to a submitted form.

### `json`

```gossamer
pub fn json<T>(status: i64, value: T) -> Result<http::Response, HttpError>
```

`value` as a JSON body with `status`.

### `text`

```gossamer
pub fn text(status: i64, body: String) -> Result<http::Response, HttpError>
```

`body` as plain text with `status`.

### `error_page`

```gossamer
pub fn error_page(site: Frozen<Site>, r: http::Request, err: HttpError) -> http::Response
```

The error page for `err` in response to `r`: the template `errors/<status>.html` if the site has one, plain text otherwise. The message shows only in debug mode, so error details never reach visitors of a live site. In debug mode, a server error or a 404 shows the debug page.

### `site_url`

```gossamer
pub fn site_url(ctx: Ctx, r: http::Request) -> String
```

The site's address, for links used outside the site: `[server] base_url`, or the scheme and host of `r` (through the proxies in `[server] trusted_proxies`). It has no trailing `/`.

### `absolute`

```gossamer
pub fn absolute(ctx: Ctx, r: http::Request, path: String) -> String
```

`path` on this site as an absolute URL (see `site_url`); an absolute URL comes back unchanged.

### `is_local_path`

```gossamer
pub fn is_local_path(target: String) -> bool
```

Whether `target` is a path on this site, so redirecting a visitor to it cannot lead to another site. Browsers treat `//host` and `/\host` as another site, and ignore tabs and line breaks when deciding.
