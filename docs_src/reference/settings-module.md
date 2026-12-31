---
title: "wings::settings"
description: "Reference for wings::settings: the settings structs and how a site reads them."
---

# wings::settings

The settings a site reads from `settings.toml` and `GOSWINGS_*` variables. [Settings](settings.md) lists every key.

## Types

### `Server`

```gossamer
pub struct Server
```

`[server]`: where and how the site serves.

| Field | Meaning |
|---|---|
| `addr: String = "127.0.0.1:8000"` |  |
| `debug: bool = false` | Development mode: templates reload on every render, and error pages show what failed. |
| `max_body_bytes: i64 = 10_485_760` | The largest request body accepted, in bytes. |
| `middleware: Vec<String> = #[]` | The middleware every request goes through, outermost first (`["request_id", "security_headers"]`); none unless listed. See `MIDDLEWARE` for the names. |
| `gzip_level: i64 = 6` | How hard `compress_gzip` compresses, from 1 (least CPU per response) to 9 (smallest body). |
| `trusted_proxies: Vec<String> = #[]` | Reverse proxies whose forwarded headers the site trusts for the client's address and the site's URL: addresses or prefixes (`"10.0.0.0/8"`). |
| `base_url: String = ""` | The site's address for links used outside the site: emailed links, feeds, and sitemaps (`https://example.com`). If empty, each request supplies it. |

### `Database`

```gossamer
pub struct Database
```

`[database]`: the driver, its URL, and how many connections to pool.

| Field | Meaning |
|---|---|
| `driver: String = "terndb"` |  |
| `url: String = "data"` | terndb: a folder; postgres: a libpq connection string. |
| `pool: i64 = 8` |  |

### `Secret`

```gossamer
pub struct Secret
```

`[secret]`: the key that signs cookies and tokens.

| Field | Meaning |
|---|---|
| `key: String = ""` |  |

### `Tls`

```gossamer
pub struct Tls
```

`[tls]`: an HTTPS listener alongside `[server] addr`, serving the same site. Off unless `addr` is set.

| Field | Meaning |
|---|---|
| `addr: String = ""` | Where the site serves HTTPS: `0.0.0.0:8443`. |
| `cert: String = ""` | The certificate chain, a PEM file. |
| `key: String = ""` | The certificate's private key, a PEM file. |

### `Sessions`

```gossamer
pub struct Sessions
```

`[sessions]`: where sessions live, and their cookie.

| Field | Meaning |
|---|---|
| `store: String = "cookie"` | `cookie` stores the whole session in a signed cookie. `database` stores it in the `wings_sessions` table (add `wings::sessions::app()`), with its id in the cookie, so the server can end a session. |
| `cookie: String = "wings_session"` |  |
| `max_age_secs: i64 = 1_209_600` |  |
| `secure: bool = true` | Send session and CSRF cookies over HTTPS only. In debug mode they go over HTTP too, for a development server. |

### `Csrf`

```gossamer
pub struct Csrf
```

`[csrf]`: the cookie, form field, and header for the CSRF token.

| Field | Meaning |
|---|---|
| `cookie: String = "wings_csrf"` |  |
| `field: String = "csrf_token"` |  |
| `header: String = "X-CSRF-Token"` |  |
| `trusted_origins: Vec<String> = #[]` | Origins accepted in addition to the site's host. |

### `Auth`

```gossamer
pub struct Auth
```

`[auth]`: the sign-in pages, how long a password reset link lasts, and the backends that recognise users.

| Field | Meaning |
|---|---|
| `login_url: String = "/accounts/login/"` | Where a route that requires a user sends a visitor who is not signed in. |
| `redirect_url: String = "/"` | Where to go after signing in when the request has no `next`. |
| `reset_ttl_secs: i64 = 3600` |  |
| `password_min_len: i64 = 10` |  |
| `backends: Vec<String> = #["password", "api_key"]` | The backends that recognise users, tried in this order: `password` (the sign-in form), `api_key` (`Authorization: Bearer wk_...`), `jwt` (bearer tokens checked as `[jwt]` says), and any an app adds. |
| `totp_issuer: String = ""` | The name authenticator apps show for the site; "" uses the site's host. |

### `Jwt`

```gossamer
pub struct Jwt
```

`[jwt]`: bearer tokens from an identity provider, accepted when `[auth] backends` lists `jwt`. A token's issuer and subject name a user who signed in with that provider (see `[oidc]`), or one `create_users` makes.

| Field | Meaning |
|---|---|
| `issuer: String = ""` | The `iss` every token must carry. |
| `audiences: Vec<String> = #[]` | A token's `aud` must contain one of these. |
| `algorithms: Vec<String> = #["RS256", "RS384", "RS512", "ES256", "EdDSA"]` | The signing algorithms accepted. With `secret`, list `HS256`, `HS384`, or `HS512` instead. |
| `jwks_url: String = ""` | Where the issuer publishes its keys; if empty, the site reads the address from the issuer's OpenID configuration. Unused with `public_key` or `secret`. |
| `public_key: String = ""` | A PEM file with the one public key that signs tokens, instead of a key set. |
| `secret: String = ""` | A shared secret for HS256 / HS384 / HS512 tokens, instead of public keys. Set it with `GOSWINGS_JWT_SECRET` rather than in the file. |
| `leeway_secs: i64 = 60` | Clock difference allowed on `exp` and `nbf`, in seconds. |
| `create_users: bool = false` | Create a user for a subject the site has not seen. |
| `link_by_email: bool = false` | Link a subject the site has not seen to the user with the token's email, when the token says the provider verified it (`email_verified`). |

### `OidcProvider`

```gossamer
pub struct OidcProvider
```

One `[oidc.<name>]` table: a provider users can sign in with. The name is the URL segment (`/accounts/oidc/google/login/`), and a name that is a preset (`google`, `github`, `gitlab`) fills in the provider's endpoints.

| Field | Meaning |
|---|---|
| `label: String = ""` | The label on the sign-in button; "" uses the preset's or the table's name. |
| `preset: String = ""` | The preset to start from; "" uses the table's name when it is one. |
| `issuer: String = ""` | The OpenID Connect issuer, whose endpoints the site discovers. Leave it empty for a plain OAuth 2.0 provider and give the endpoints. |
| `client_id: String = ""` |  |
| `client_secret: String = ""` | Set with `GOSWINGS_OIDC_<NAME>_CLIENT_SECRET` rather than in the file. |
| `scopes: Vec<String> = #[]` |  |
| `authorization_endpoint: String = ""` |  |
| `token_endpoint: String = ""` |  |
| `userinfo_endpoint: String = ""` |  |
| `token_auth: String = ""` | `client_secret_basic` or `client_secret_post`; "" for the preset's or the discovered choice. |
| `subject_field: String = ""` | The userinfo fields with the user's id, email, and preferred username, for a provider without ID tokens. |
| `email_field: String = ""` |  |
| `username_field: String = ""` |  |
| `create_users: bool = true` | Create an account for someone the site has not seen. |
| `link_by_email: bool = false` | Link a new sign-in to the account with the same email, when the provider says it verified the email. |

### `Mail`

```gossamer
pub struct Mail
```

`[mail]`: how the site sends email.

| Field | Meaning |
|---|---|
| `backend: String = "console"` | `console` prints each message, `files` writes it to `dir`, `memory` keeps it for tests, and `smtp` sends it. |
| `from: String = "webmaster@localhost"` |  |
| `dir: String = "mail"` |  |
| `host: String = ""` |  |
| `port: i64 = 587` |  |
| `username: String = ""` |  |
| `password: String = ""` |  |
| `security: String = "starttls"` | `starttls`, `implicit` (port 465), or `plain` (a relay on this machine). |

### `Agents`

```gossamer
pub struct Agents
```

`[agents]`: the production endpoint through which agents call the site's agent routes and tools, using API keys from `wings agent-key`.

| Field | Meaning |
|---|---|
| `enabled: bool = false` | Off unless set, so a site only serves agents when its owner enables it. |
| `url: String = "/agents/mcp"` |  |
| `calls_per_minute: i64 = 60` | The most calls one key can make per minute; above that, the response is a 429. |

### `I18n`

```gossamer
pub struct I18n
```

`[i18n]`: the site's languages (see `wings::i18n`).

| Field | Meaning |
|---|---|
| `default: String = "en"` | The language used when a visitor accepts none of the site's. |
| `locales: Vec<String> = #["en"]` | All of the site's languages, including `default`. |
| `cookie: String = "wings_locale"` | The cookie that stores a visitor's choice. |

### `Cache`

```gossamer
pub struct Cache
```

`[cache]`: the cache for pages and values (see `wings::cache`), stored in a terndb database in a separate folder. Off unless `enabled`.

| Field | Meaning |
|---|---|
| `enabled: bool = false` |  |
| `dir: String = "cache"` |  |
| `ttl_secs: i64 = 300` | How long an entry lasts, in seconds, when a call gives no time. |

### `Time`

```gossamer
pub struct Time
```

`[time]`: the time zone the site displays times in (see `wings::timezone`). The site stores times as absolute moments, and uses the zone only to display and parse them.

| Field | Meaning |
|---|---|
| `zone: String = "UTC"` | An IANA zone name (`Europe/Paris`) or `UTC`. |
| `cookie: String = "wings_timezone"` | The cookie that stores a visitor's chosen time zone. |

### `Media`

```gossamer
pub struct Media
```

`[media]`: where the site stores uploaded files, and the size limit for each kind (see `wings::media`). `[server] max_body_bytes` also limits requests.

| Field | Meaning |
|---|---|
| `store: String = "folder"` | `folder` stores files in `dir`; `database` stores them in a table. |
| `dir: String = "media"` |  |
| `max_image_bytes: i64 = 5_242_880` |  |
| `max_audio_bytes: i64 = 52_428_800` |  |
| `max_video_bytes: i64 = 52_428_800` |  |
| `max_document_bytes: i64 = 20_971_520` |  |

### `Templates`

```gossamer
pub struct Templates
```

`[templates]`: where to look for templates, after each app's folder.

| Field | Meaning |
|---|---|
| `dirs: Vec<String> = #["templates"]` |  |

### `Static`

```gossamer
pub struct Static
```

`[static]`: the URL prefix for static files, and the folders to read them from, after each app's.

| Field | Meaning |
|---|---|
| `url: String = "/static/"` |  |
| `dirs: Vec<String> = #["static"]` |  |

### `Settings`

```gossamer
pub struct Settings
```

A site's settings, read from `settings.toml`. Every section and key has a default, so the file only needs what it changes.

| Field | Meaning |
|---|---|
| `server: Server = Server {}` |  |
| `tls: Tls = Tls {}` |  |
| `database: Database = Database {}` |  |
| `secret: Secret = Secret {}` |  |
| `templates: Templates = Templates {}` |  |
| `statics: Static = Static {}` |  |
| `sessions: Sessions = Sessions {}` |  |
| `csrf: Csrf = Csrf {}` |  |
| `auth: Auth = Auth {}` |  |
| `jwt: Jwt = Jwt {}` |  |
| `oidc: Map<String, OidcProvider> = {}` | The OpenID Connect and OAuth 2.0 providers users can sign in with, by name. |
| `mail: Mail = Mail {}` |  |
| `agents: Agents = Agents {}` |  |
| `i18n: I18n = I18n {}` |  |
| `media: Media = Media {}` |  |
| `time: Time = Time {}` |  |
| `cache: Cache = Cache {}` |  |
| `raw: json::Value = json::Value::Null` | The whole document with environment overrides applied, which `section` reads an app's section from. |

## Functions

### `load`

```gossamer
pub fn load(path: String) -> Result<Settings, errors::Error>
```

The settings in `path`, with each `GOSWINGS_<SECTION>_<KEY>` environment variable overriding its key. A missing file means all defaults.

### `parse`

```gossamer
pub fn parse(text: String, vars: Map<String, String>) -> Result<Settings, errors::Error>
```

The settings in `text`, with the overrides in `vars`.

### `section`

```gossamer
pub fn section<T>(settings: Settings, name: String) -> Result<T, errors::Error>
```

The app section `[name]` of `settings`, decoded into a `T`; a missing section gives `T`'s defaults.

### `reference`

```gossamer
pub fn reference() -> String
```

Every settings key as a Markdown table: the key, its default, and the environment variable that overrides it.

## Constants

### `ENV_PREFIX`

```gossamer
pub const ENV_PREFIX: String = "GOSWINGS_"
```

The prefix of an environment variable that overrides a setting: `GOSWINGS_SERVER_ADDR` sets `[server] addr`.

### `MIDDLEWARE`

```gossamer
pub const MIDDLEWARE: [String; 10] = [ "request_id", "logger", "recoverer", "etag", "security_headers", "hsts", "cors", "no_store", "compress_gzip", "safe_defaults" ]
```

The middleware names `[server] middleware` accepts. Each is the `std::http::middleware` of that name, with these settings: `security_headers` uses the strict preset, `hsts` one year for this host, `cors` any origin, and `no_store` sets `Cache-Control: no-store` on every response.
