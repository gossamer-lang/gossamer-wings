---
title: Settings - Gossamer Wings
description: Every Gossamer Wings setting - its key, default, environment variable and meaning.
---

# Settings

A site reads `settings.toml` in its folder. Every key has a default, so the file
lists only what it changes. A missing file is every default.

Any key can be set from the environment as `GOSWINGS_<SECTION>_<KEY>`, which
wins over the file. A list is written with commas: `GOSWINGS_STATIC_DIRS="static, shared"`;
a `true` or `false` key takes `true`, `1` or `yes`, and `false`, `0` or `no`.

A value of the wrong type, an unknown middleware, a `[sessions] store` or
`[media] store` that is not one of its choices, a zone the machine does not
know, and an `[i18n] default` that `locales` does not list each stop the site
at startup, naming the key.

An app reads a section of the file with `settings::section::<T>(settings, "name")`
([Projects and apps](../topics/projects.md#settings)).

## `[server]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `addr` | `"127.0.0.1:8000"` | `GOSWINGS_SERVER_ADDR` | Where the site listens |
| `base_url` | `""` | `GOSWINGS_SERVER_BASE_URL` | The site's public address, for links read away from it: mail, feeds, sitemaps. Empty takes it from each request |
| `debug` | `false` | `GOSWINGS_SERVER_DEBUG` | Development mode: templates reload, errors show what failed, and the development tools work |
| `max_body_bytes` | `10485760` | `GOSWINGS_SERVER_MAX_BODY_BYTES` | The largest request body accepted |
| `middleware` | `[]` | `GOSWINGS_SERVER_MIDDLEWARE` | `std::http` middleware around every request, outermost first |
| `trusted_proxies` | `[]` | `GOSWINGS_SERVER_TRUSTED_PROXIES` | Proxies whose forwarded headers are believed: addresses or ranges |

## `[tls]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `addr` | `""` | `GOSWINGS_TLS_ADDR` | Where HTTPS is served; off when empty |
| `cert` | `""` | `GOSWINGS_TLS_CERT` | The certificate chain, a PEM file |
| `key` | `""` | `GOSWINGS_TLS_KEY` | The certificate's private key, a PEM file |

## `[database]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `driver` | `"terndb"` | `GOSWINGS_DATABASE_DRIVER` | `terndb`, or `postgres` in a build with the `postgres` feature |
| `pool` | `8` | `GOSWINGS_DATABASE_POOL` | Connections, or PostgreSQL sessions, shared between requests |
| `url` | `"data"` | `GOSWINGS_DATABASE_URL` | terndb: a folder. PostgreSQL: a libpq connection string |

## `[secret]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `key` | `""` | `GOSWINGS_SECRET_KEY` | The key cookies, tokens and mailed links are signed with |

## `[templates]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `dirs` | `["templates"]` | `GOSWINGS_TEMPLATES_DIRS` | The project's template folders, after each app's |

## `[static]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `dirs` | `["static"]` | `GOSWINGS_STATIC_DIRS` | The project's static folders, after each app's |
| `url` | `"/static/"` | `GOSWINGS_STATIC_URL` | The prefix static URLs start with |

## `[sessions]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `cookie` | `"wings_session"` | `GOSWINGS_SESSIONS_COOKIE` | The session cookie's name |
| `max_age_secs` | `1209600` | `GOSWINGS_SESSIONS_MAX_AGE_SECS` | How long a session lasts, in seconds |
| `secure` | `true` | `GOSWINGS_SESSIONS_SECURE` | Send session and CSRF cookies over HTTPS only (debug mode sends them over HTTP too) |
| `store` | `"cookie"` | `GOSWINGS_SESSIONS_STORE` | `cookie` or `database` |

## `[csrf]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `cookie` | `"wings_csrf"` | `GOSWINGS_CSRF_COOKIE` | The cookie that carries the CSRF token |
| `field` | `"csrf_token"` | `GOSWINGS_CSRF_FIELD` | The form field a form posts the token back in |
| `header` | `"X-CSRF-Token"` | `GOSWINGS_CSRF_HEADER` | The header a script sends the token in |
| `trusted_origins` | `[]` | `GOSWINGS_CSRF_TRUSTED_ORIGINS` | Origins accepted besides the site's host |

## `[auth]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `login_url` | `"/accounts/login/"` | `GOSWINGS_AUTH_LOGIN_URL` | Where a route that requires a user sends a visitor who is not signed in |
| `password_min_len` | `10` | `GOSWINGS_AUTH_PASSWORD_MIN_LEN` | The fewest characters a password may have |
| `redirect_url` | `"/"` | `GOSWINGS_AUTH_REDIRECT_URL` | Where signing in leads when no `next` is given |
| `reset_ttl_secs` | `3600` | `GOSWINGS_AUTH_RESET_TTL_SECS` | How long a password reset link works, in seconds |

## `[mail]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `backend` | `"console"` | `GOSWINGS_MAIL_BACKEND` | `console`, `files`, `memory` or `smtp` |
| `dir` | `"mail"` | `GOSWINGS_MAIL_DIR` | The folder the `files` backend writes to |
| `from` | `"webmaster@localhost"` | `GOSWINGS_MAIL_FROM` | The sender when a message names none |
| `host` | `""` | `GOSWINGS_MAIL_HOST` | The SMTP server |
| `password` | `""` | `GOSWINGS_MAIL_PASSWORD` | The SMTP password |
| `port` | `587` | `GOSWINGS_MAIL_PORT` | The SMTP port |
| `security` | `"starttls"` | `GOSWINGS_MAIL_SECURITY` | `starttls`, `implicit` (TLS from the first byte, port 465), or `plain` (a relay on this machine) |
| `username` | `""` | `GOSWINGS_MAIL_USERNAME` | The SMTP user name |

## `[agents]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `calls_per_minute` | `60` | `GOSWINGS_AGENTS_CALLS_PER_MINUTE` | The most calls one API key can make in a minute; past it, a 429 |
| `enabled` | `false` | `GOSWINGS_AGENTS_ENABLED` | Whether the site accepts agents at `[agents] url` |
| `url` | `"/agents/mcp"` | `GOSWINGS_AGENTS_URL` | Where agents reach the site over MCP |

## `[i18n]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `cookie` | `"wings_locale"` | `GOSWINGS_I18N_COOKIE` | The cookie that stores a visitor's choice of language |
| `default` | `"en"` | `GOSWINGS_I18N_DEFAULT` | The language used when a visitor reads none of the site's languages |
| `locales` | `["en"]` | `GOSWINGS_I18N_LOCALES` | Every language the site is in, `default` among them |

## `[media]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `dir` | `"media"` | `GOSWINGS_MEDIA_DIR` | The folder where the `folder` store saves files |
| `max_audio_bytes` | `52428800` | `GOSWINGS_MEDIA_MAX_AUDIO_BYTES` | The largest audio file accepted |
| `max_document_bytes` | `20971520` | `GOSWINGS_MEDIA_MAX_DOCUMENT_BYTES` | The largest PDF accepted |
| `max_image_bytes` | `5242880` | `GOSWINGS_MEDIA_MAX_IMAGE_BYTES` | The largest image accepted |
| `max_video_bytes` | `52428800` | `GOSWINGS_MEDIA_MAX_VIDEO_BYTES` | The largest video accepted |
| `store` | `"folder"` | `GOSWINGS_MEDIA_STORE` | `folder` or `database` |

## `[time]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `cookie` | `"wings_timezone"` | `GOSWINGS_TIME_COOKIE` | The cookie that stores a visitor's choice of time zone |
| `zone` | `"UTC"` | `GOSWINGS_TIME_ZONE` | The zone times are shown in: an IANA name, or `UTC` |

## `[cache]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `dir` | `"cache"` | `GOSWINGS_CACHE_DIR` | The folder where the cache stores its database |
| `enabled` | `false` | `GOSWINGS_CACHE_ENABLED` | Turns the cache on |
| `ttl_secs` | `300` | `GOSWINGS_CACHE_TTL_SECS` | How long an entry lasts, in seconds, when a call does not set a time |
