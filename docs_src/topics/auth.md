---
title: Users and permissions - Gossamer Wings
description: Gossamer Wings users - sign-in pages, requiring a user or a permission on a route, groups and permissions, authenticator apps and emailed codes, signing in with Google or GitHub, bearer tokens, JWTs, backends, password resets, throttling and API keys.
---

# Users and Permissions

`wings::auth` manages users, groups and permissions, and adds the pages to sign
in and out. Add it to the apps:

```gossamer
wings::main(#[auth::app(), blog::app()])
```

Its migrations create `auth_users`, `auth_groups`, `auth_memberships`,
`auth_grants` and the tables for sign-in codes, reset links, failed attempts,
API keys, authenticator apps (`auth_totp`) and accounts at other sites
(`auth_identities`).

## The Pages

| Page | What it does |
|---|---|
| `accounts/login/` | Sign in by username or email |
| `accounts/logout/` | Sign out (a `POST`) |
| `accounts/password/reset/` | Mails a link to choose a new password |
| `accounts/password/reset/{token}/` | Chooses the new password |
| `accounts/two-factor/` | Asks for the second factor: a code from the user's authenticator app, a recovery code, or a mailed code |
| `accounts/settings/two-factor/` | Chooses the second factor: an authenticator app, email, or none |
| `accounts/settings/two-factor/app/` | Sets up an authenticator app with a QR code, then shows recovery codes |
| `accounts/oidc/{provider}/login/` | Starts signing in with a provider from `[oidc]` |
| `accounts/oidc/{provider}/callback/` | Where the provider sends the visitor back |

Each page has a template that comes with Wings, used until the project writes
one of the same name: `auth/base.html`, `auth/login.html`,
`auth/two_factor.html`, `auth/reset.html`, `auth/reset_confirm.html`,
`auth/two_factor_settings.html`, `auth/two_factor_app.html`,
`auth/recovery_codes.html` and `auth/oidc_error.html`. Write
`templates/auth/login.html` to change the sign-in page. The sign-in page gets
`.providers`, a link (`.url`, `.label`) for each `[oidc]` provider.

A sign-in form sends `login`, `password` and `next`. After signing in, the
visitor goes to `next` when it is a path on this site, or to
`[auth] redirect_url`.

## Requiring a User

A route requires a signed-in user with `login_required()`, and a permission
with `login_required(permission: ...)`:

```gossamer
urls::get("drafts/", drafts, policy: login_required(permission: "blog.edit"))
urls::get("staff/", staff_home, policy: login_required(staff: true))
```

A visitor who is not signed in is sent to `[auth] login_url`, then back. A
user without the permission gets a 403. `login_required` also turns on the
route's CSRF check, so its forms carry the token ([Security](security.md#csrf)). The view reads the user:

```gossamer
fn drafts(_r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let Some(user) = ctx.user() else { return Err(HttpError::forbidden()) }
    if user.has_perm("blog.publish") { .. }
    ..
}
```

`ctx.user()` returns the user on any route with a session, so a page can show
"Signed in as ..." without requiring it. A page gets the user as `.user`.

## Users

```gossamer
let mut db = ctx.db()?
let id = auth::create_user(&mut db, "ada", "ada@example.com", "correct horse battery")?
auth::create_user(&mut db, "root", "root@example.com", "...", is_staff: true, is_superuser: true)?
auth::set_password(&mut db, id, "a new password")?
let found = auth::find_user(&mut db, "ada@example.com")?
let checked = auth::authenticate(&mut db, "ada", "correct horse battery")?
```

Passwords are hashed with Argon2id; the password itself is never stored. A
taken username is an error saying so. A user may be:

- **active** (`is_active`): only an active user can sign in;
- **staff** (`is_staff`): may use the admin site, within their permissions;
- **superuser** (`is_superuser`): has every permission.

`wings createsuperuser` creates the first user from the command line.

## Groups and Permissions

A permission is a name, such as `blog.publish`. Grant it to a user, or to a
group so that all its members have it:

```gossamer
auth::grant(&mut db, user_id, "blog.publish")?
let editors = auth::create_group(&mut db, "editors")?
auth::grant_group(&mut db, editors, "blog.edit")?
auth::add_to_group(&mut db, user_id, editors)?
let held = auth::permissions_of(&mut db, user_id)?
```

`user.has_perm(name)` returns whether a user has a permission. The admin
site's permissions are named `admin.<table>.<action>` ([The admin site](admin.md)).
In the admin, a user's page has checkboxes for their groups and permissions,
and a group's page for its permissions and members, covering every permission
the admin and the site's routes use.

## Signing In and Out in Code

`auth::login(ctx, account)` signs a user in on the current request's session,
under a new session id. `auth::logout(ctx)` signs them out and ends the
session. Both need a route with a session.

## Sessions and Passwords

A signed-in session stores a fingerprint of the user's password hash. When the
password changes, every session that began before it ends, on every device.
With sessions in the database, `sessions::end_for_user` ends a user's sessions
directly ([Sessions](sessions.md)).

## Throttling

Failed sign-ins are counted per address and name (five), per address
(twenty) and per name (fifty), over ten minutes. Past a limit the sign-in page
returns 429 until the window passes. The counts are kept in the database, so
they apply across every server of a site.

Reset mails are capped at five per address and three per email over the same
ten minutes. Past a cap the reset page responds as usual but sends nothing.

## Two-Factor Sign-In

At `accounts/settings/two-factor/` a user picks what sign-in asks for after
their password:

- **An authenticator app** (Google Authenticator, 1Password, Authy and the
  like). `accounts/settings/two-factor/app/` shows a QR code, and a code from
  the app turns it on. The page then shows ten recovery codes, once; each
  signs in once in place of the app, for a lost phone. Setting the app up
  again makes new recovery codes.
- **A code by email**: a six-digit code, mailed after the password, that works
  once, for five minutes. Mail must be set up ([Mail](mail.md)).
- **Nothing more.**

An app code works once: the same code cannot sign in twice, even within its
30 seconds. Three wrong codes end a sign-in attempt, and ten wrong codes for a
user within ten minutes stop the page from taking more for the rest of the
window, however many times the password is entered again.

The app's secret is stored encrypted with a key derived from `[secret] key`,
so a copy of the database alone cannot make codes. Changing `[secret] key`
turns every app off: users sign in with a recovery code and set the app up
again. Authenticator apps show the site's host as its name; set
`[auth] totp_issuer` to show another.

The second factor also applies when the first is another site (below).

## Password Resets

`accounts/password/reset/` mails a link to the address a user gave. The link
works once, for `[auth] reset_ttl_secs` (an hour). The page responds the same
whether or not the address belongs to a user, so it cannot be used to find
out who has an account. Set `[server] base_url` so mailed links use the
site's address.

## Signing In with Another Site

Visitors can sign in with Google, GitHub, GitLab or any OpenID Connect
provider. Register the site with the provider, with
`https://<your site>/accounts/oidc/<name>/callback/` as the redirect URI, and
add a table under `[oidc]`:

```toml
[oidc.google]
client_id = "1234.apps.googleusercontent.com"
# the secret comes from GOSWINGS_OIDC_GOOGLE_CLIENT_SECRET

[oidc.github]
client_id = "Iv1.abcdef"

[oidc.work]
label = "Company account"
issuer = "https://login.example.com/realms/staff"
client_id = "wings"
link_by_email = true
```

The table's name is the URL segment. The names `google`, `github` and
`gitlab` are presets that fill in the provider's endpoints and scopes; any
other name needs an `issuer`, whose endpoints are read from its OpenID
configuration. A plain OAuth 2.0 provider without OpenID Connect gives
`authorization_endpoint`, `token_endpoint`, `userinfo_endpoint`, and the
userinfo fields that hold the user's id, email and username
(`subject_field`, `email_field`, `username_field`). Set `preset` to use a
preset under another name. Keep `client_secret` out of the file:
`GOSWINGS_OIDC_<NAME>_CLIENT_SECRET` sets it.

The sign-in page links to each provider. A sign-in carries a random state,
a nonce and a PKCE challenge, so a callback another site started is refused,
and the ID token's signature, issuer, audience and nonce are checked against
the provider's published keys.

An account at a provider is linked to one user in `auth_identities`. The
first time someone signs in with a provider account:

- if they are already signed in here, the provider account is linked to them;
- otherwise, with `link_by_email = true`, it is linked to the user with the
  same email, if the provider says it verified that email (GitHub's emails
  never count as verified);
- otherwise, with `create_users = true` (the default), a new user is made,
  named after the provider's username or the email, with no password;
- otherwise the sign-in is refused.

`identity::link(&mut db, user_id, issuer, subject)` links an account in code.

## Bearer Tokens

A route for programs rather than browsers takes a token in
`Authorization: Bearer <token>`:

```gossamer
urls::get("api/notes/", list_notes, policy: bearer_required())
urls::post("api/notes/", add_note, policy: bearer_required(permission: "notes.write"))
```

A request without a token, or with one no backend accepts, gets a 401 with
`WWW-Authenticate: Bearer`. A token request has no session and needs no CSRF
token, because a browser never adds the header by itself. To accept either a
browser's session or a token on one route, set both:
`Policy { bearer: Some(true), session: Some(true), login: login_required().login }`.

Two backends read tokens: `api_key` (on by default) takes the keys below, and
`jwt` takes tokens from an identity provider.

## API Keys

Agents and other programs reach the site with API keys:

```sh
wings agent-key ada laptop
```

```gossamer
let key = auth::create_api_key(&mut db, user_id, "laptop")?
auth::revoke_api_key(&mut db, key)?
```

A key is shown once; the site stores only its digest. A request sends it as
`Authorization: Bearer <key>`, to a `bearer_required` route or to the agent
endpoint ([Agents](../agents.md)).

## JWTs from an Identity Provider

When users already have accounts at an identity provider (Auth0, Keycloak,
Microsoft Entra, Okta, Zitadel), a program can send the access token the
provider issued. Turn on the `jwt` backend and say whose tokens to accept:

```toml
[auth]
backends = ["password", "api_key", "jwt"]

[jwt]
issuer = "https://example.eu.auth0.com/"
audiences = ["https://api.example.com"]
```

The provider's signing keys come from its OpenID configuration (or
`jwks_url`), and are fetched again when they expire or a token names a key
the site has not seen. A token must carry the issuer and one of the audiences,
be signed with one of `algorithms` (RS256, RS384, RS512, ES256 and EdDSA by
default) and be within its `exp` and `nbf`, give or take `leeway_secs`. HMAC
tokens are never checked against published keys. For tokens signed with one
fixed key, set `public_key` to its PEM file; for tokens signed with a shared
secret, set `GOSWINGS_JWT_SECRET` and `algorithms = ["HS256"]`.

A token's issuer and subject (`sub`) name a user through `auth_identities`,
as for signing in with a provider, so someone who signed in with
`[oidc.work]` is the same user when a program sends their token from the same
issuer. `create_users = true` makes a user for a subject the site has not
seen, and `link_by_email = true` links one by verified email; both are off by
default. The token's scopes (`scope`, or `scp`) become permissions named
`scope:<name>`, so `bearer_required(permission: "scope:notes.read")`
requires one.

Wings checks tokens; it does not issue them. Sessions stay in cookies, where
signing out and changing a password end them at once.

## Backends

A backend recognises users. `[auth] backends` lists the ones in use, in the
order they are tried:

| Backend | Recognises |
|---|---|
| `password` | The sign-in form's username or email and password |
| `api_key` | `Authorization: Bearer wk_...` keys from `create_api_key` |
| `jwt` | `Authorization: Bearer` JWTs, as `[jwt]` says |

The default is `["password", "api_key"]`. An app can offer its own, for a
company directory for example, and the project turns it on by name:

```gossamer
fn directory() -> auth::Backend {
    auth::Backend {
        name: "directory"
        sign_in: Some(|site: Frozen<Site>, login: String, password: String| -> Result<Option<auth::Account>, errors::Error> {
            if !directory_accepts(login, password)? { return Ok(None) }
            let Some(pool) = site.pool else { return Ok(None) }
            let mut db = pool.acquire()?
            auth::find_user(&mut db, login)
        })
    }
}

wings::App { name: "corp", backends: #[directory()] }
```

```toml
[auth]
backends = ["directory", "password"]
```

`sign_in` checks a name and password and returns the account; `bearer`
checks a token and returns an `auth::Bearer` (the user, and a name for the
token that rate limits count against). A backend returns `None` for a
request it does not recognise, and the next is tried. A name that no app
offers is an error when the site starts.

## Settings

| Key | Default | Meaning |
|---|---|---|
| `[auth] login_url` | `"/accounts/login/"` | Where a route that requires a user sends a visitor |
| `[auth] redirect_url` | `"/"` | Where signing in leads when no `next` is given |
| `[auth] reset_ttl_secs` | `3600` | How long a reset link works |
| `[auth] password_min_len` | `10` | The fewest characters a password may have |
| `[auth] backends` | `["password", "api_key"]` | The backends in use, in the order tried |
| `[auth] totp_issuer` | `""` | The site's name in authenticator apps; the host when empty |
| `[jwt] issuer` | `""` | The `iss` a token must carry |
| `[jwt] audiences` | `[]` | A token's `aud` must contain one of these |
| `[jwt] algorithms` | RS256, RS384, RS512, ES256, EdDSA | The signing algorithms accepted |
| `[jwt] jwks_url` | `""` | The issuer's key set; read from its OpenID configuration when empty |
| `[jwt] public_key` | `""` | A PEM file with the one key tokens are signed with |
| `[jwt] secret` | `""` | The shared secret for HS256, HS384 and HS512 tokens |
| `[jwt] leeway_secs` | `60` | Clock difference allowed on `exp` and `nbf` |
| `[jwt] create_users` | `false` | Make a user for a subject the site has not seen |
| `[jwt] link_by_email` | `false` | Link a new subject to the user with its verified email |
| `[oidc.<name>] ...` | | One provider; see [Settings](../reference/settings.md) |
