---
title: Settings
description: Every Gossamer Wings setting - its key, default, environment variable and meaning.
---

# Settings

A site reads `settings.toml` in its folder. Every key has a default, so the file
lists only what it changes. A missing file is every default.

An environment variable named `GOSWINGS_<SECTION>_<KEY>` sets any key, and
wins over the file. Write a list with commas: `GOSWINGS_STATIC_DIRS="static, shared"`;
a `true` or `false` key takes `true`, `1` or `yes`, and `false`, `0` or `no`.

A value of the wrong type, an unknown middleware, a `[sessions] store` or
`[media] store` that is not one of its choices, a zone the machine does not
know, an `[i18n] default` that `locales` does not list, `[jwt]` settings that
do not fit together, and an `[oidc]` provider without a `client_id` each stop
the site at startup, naming the key. So does an `[auth] backends` name that no
app offers.

An app reads a section of the file with `settings::section::<T>(settings, "name")`
([Projects and apps](../topics/projects.md#settings)).

## `[server]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `addr` | `"127.0.0.1:8000"` | `GOSWINGS_SERVER_ADDR` | Where the site listens |
| `base_url` | `""` | `GOSWINGS_SERVER_BASE_URL` | The site's public address, for links read away from it: mail, feeds, sitemaps. Empty takes it from each request |
| `debug` | `false` | `GOSWINGS_SERVER_DEBUG` | Development mode: templates reload, errors show what failed, and the development tools work |
| `gzip_level` | `6` | `GOSWINGS_SERVER_GZIP_LEVEL` | How hard `compress_gzip` compresses: 1 (least CPU) to 9 (smallest body) |
| `max_body_bytes` | `10485760` | `GOSWINGS_SERVER_MAX_BODY_BYTES` | The largest request body the site accepts |
| `middleware` | `[]` | `GOSWINGS_SERVER_MIDDLEWARE` | `std::http` middleware around every request, outermost first |
| `trusted_proxies` | `[]` | `GOSWINGS_SERVER_TRUSTED_PROXIES` | Proxies whose forwarded headers the site trusts: addresses or ranges |

## `[tls]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `addr` | `""` | `GOSWINGS_TLS_ADDR` | Where the site serves HTTPS; off when empty |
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
| `key` | `""` | `GOSWINGS_SECRET_KEY` | The key that signs cookies, tokens and mailed links |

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
| `trusted_origins` | `[]` | `GOSWINGS_CSRF_TRUSTED_ORIGINS` | Origins the CSRF check accepts besides the site's host |

## `[auth]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `login_url` | `"/accounts/login/"` | `GOSWINGS_AUTH_LOGIN_URL` | Where a route that requires a user sends a visitor who is not signed in |
| `password_min_len` | `10` | `GOSWINGS_AUTH_PASSWORD_MIN_LEN` | The fewest characters a password may have |
| `redirect_url` | `"/"` | `GOSWINGS_AUTH_REDIRECT_URL` | Where signing in leads when the form has no `next` |
| `reset_ttl_secs` | `3600` | `GOSWINGS_AUTH_RESET_TTL_SECS` | How long a password reset link works, in seconds |
| `backends` | `["password", "api_key"]` | `GOSWINGS_AUTH_BACKENDS` | The backends that recognise users, in the order the site tries them: `password`, `api_key`, `jwt`, and any an app offers |
| `totp_issuer` | `""` | `GOSWINGS_AUTH_TOTP_ISSUER` | The site's name in authenticator apps; the site's host when empty |

## `[jwt]`

Bearer JWTs from an identity provider, read when `[auth] backends` lists `jwt`
([JWTs from an identity provider](../topics/auth.md#jwts-from-an-identity-provider)).
With `jwt` listed, `issuer` and `audiences` are required, and `algorithms`
lists HMAC algorithms exactly when `secret` is set.

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `algorithms` | `["RS256", "RS384", "RS512", "ES256", "EdDSA"]` | `GOSWINGS_JWT_ALGORITHMS` | The signing algorithms a token may use; `HS256`, `HS384` or `HS512` with `secret` |
| `audiences` | `[]` | `GOSWINGS_JWT_AUDIENCES` | A token's `aud` must contain one of these |
| `create_users` | `false` | `GOSWINGS_JWT_CREATE_USERS` | Make a user for a subject the site has not seen |
| `issuer` | `""` | `GOSWINGS_JWT_ISSUER` | The `iss` every token must carry |
| `jwks_url` | `""` | `GOSWINGS_JWT_JWKS_URL` | Where the issuer publishes its keys; when empty, the site reads the address from the issuer's OpenID configuration |
| `leeway_secs` | `60` | `GOSWINGS_JWT_LEEWAY_SECS` | The clock difference the site allows on `exp` and `nbf`, in seconds |
| `link_by_email` | `false` | `GOSWINGS_JWT_LINK_BY_EMAIL` | Link a new subject to the user with the token's email, when `email_verified` is true |
| `public_key` | `""` | `GOSWINGS_JWT_PUBLIC_KEY` | A PEM file with the one public key that signs tokens, instead of a key set |
| `secret` | `""` | `GOSWINGS_JWT_SECRET` | A shared secret of at least 32 bytes for HS256, HS384 and HS512 tokens |

## `[oidc.<name>]`

One table per provider users can sign in with
([Signing in with another site](../topics/auth.md#signing-in-with-another-site)).
The name is the URL segment, lowercase letters, digits and `-`; `google`,
`github` and `gitlab` are presets that fill in the provider's endpoints. An
environment variable reaches into a table the file has:
`GOSWINGS_OIDC_GOOGLE_CLIENT_SECRET` sets `[oidc.google] client_secret`.

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `authorization_endpoint` | `""` | `GOSWINGS_OIDC_<NAME>_AUTHORIZATION_ENDPOINT` | Where to send the visitor; discovered from `issuer` when empty |
| `client_id` | `""` | `GOSWINGS_OIDC_<NAME>_CLIENT_ID` | The site's client id at the provider; required |
| `client_secret` | `""` | `GOSWINGS_OIDC_<NAME>_CLIENT_SECRET` | The site's client secret; set it from the environment |
| `create_users` | `true` | `GOSWINGS_OIDC_<NAME>_CREATE_USERS` | Make an account for someone the site has not seen |
| `email_field` | `""` | `GOSWINGS_OIDC_<NAME>_EMAIL_FIELD` | The userinfo field with the email, for a provider without ID tokens (`email`) |
| `issuer` | `""` | `GOSWINGS_OIDC_<NAME>_ISSUER` | The OpenID Connect issuer; empty for a plain OAuth 2.0 provider |
| `label` | `""` | `GOSWINGS_OIDC_<NAME>_LABEL` | The sign-in button's text; the preset's or the table's name when empty |
| `link_by_email` | `false` | `GOSWINGS_OIDC_<NAME>_LINK_BY_EMAIL` | Link a first sign-in to the account with the same email, when the provider verified it |
| `preset` | `""` | `GOSWINGS_OIDC_<NAME>_PRESET` | `google`, `github` or `gitlab`; the table's name when that is one |
| `scopes` | `[]` | `GOSWINGS_OIDC_<NAME>_SCOPES` | The scopes the site asks for; the preset's, or `openid email profile` |
| `subject_field` | `""` | `GOSWINGS_OIDC_<NAME>_SUBJECT_FIELD` | The userinfo field with the user's id (`sub`; GitHub: `id`) |
| `token_auth` | `""` | `GOSWINGS_OIDC_<NAME>_TOKEN_AUTH` | `client_secret_basic` or `client_secret_post`; the preset's or the discovered choice when empty |
| `token_endpoint` | `""` | `GOSWINGS_OIDC_<NAME>_TOKEN_ENDPOINT` | Where the site exchanges codes; discovered from `issuer` when empty |
| `userinfo_endpoint` | `""` | `GOSWINGS_OIDC_<NAME>_USERINFO_ENDPOINT` | Where a plain OAuth 2.0 provider gives the user's details |
| `username_field` | `""` | `GOSWINGS_OIDC_<NAME>_USERNAME_FIELD` | The userinfo field with the username (`preferred_username`; GitHub: `login`) |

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
| `default` | `"en"` | `GOSWINGS_I18N_DEFAULT` | The language for a visitor who reads none of the site's languages |
| `locales` | `["en"]` | `GOSWINGS_I18N_LOCALES` | Every language the site is in, `default` among them |

## `[media]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `dir` | `"media"` | `GOSWINGS_MEDIA_DIR` | The folder where the `folder` store saves files |
| `max_audio_bytes` | `52428800` | `GOSWINGS_MEDIA_MAX_AUDIO_BYTES` | The largest audio file the site accepts |
| `max_document_bytes` | `20971520` | `GOSWINGS_MEDIA_MAX_DOCUMENT_BYTES` | The largest PDF the site accepts |
| `max_image_bytes` | `5242880` | `GOSWINGS_MEDIA_MAX_IMAGE_BYTES` | The largest image the site accepts |
| `max_video_bytes` | `52428800` | `GOSWINGS_MEDIA_MAX_VIDEO_BYTES` | The largest video the site accepts |
| `store` | `"folder"` | `GOSWINGS_MEDIA_STORE` | `folder` or `database` |

## `[time]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `cookie` | `"wings_timezone"` | `GOSWINGS_TIME_COOKIE` | The cookie that stores a visitor's choice of time zone |
| `zone` | `"UTC"` | `GOSWINGS_TIME_ZONE` | The zone the site shows times in: an IANA name, or `UTC` |

## `[cache]`

| Key | Default | Variable | Meaning |
|---|---|---|---|
| `dir` | `"cache"` | `GOSWINGS_CACHE_DIR` | The folder where the cache stores its database |
| `enabled` | `false` | `GOSWINGS_CACHE_ENABLED` | Turns the cache on |
| `ttl_secs` | `300` | `GOSWINGS_CACHE_TTL_SECS` | How long an entry lasts, in seconds, when a call does not set a time |
