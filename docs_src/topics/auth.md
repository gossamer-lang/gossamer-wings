---
title: Users and permissions
description: Gossamer Wings users - sign-in pages, requiring a user or a permission on a route, groups and permissions, authenticator apps and emailed codes, signing in with Google or GitHub, bearer tokens, JWTs, backends, password resets, throttling and API keys.
---

# Users and Permissions

`wings::auth` manages users, groups and permissions, and adds the pages to sign
in and out. Add it to the apps:

```gossamer
wings::main(#[auth::app(), blog::app()])
```

Its migrations create the user, group and permission tables, plus tables
for sign-in codes, reset links, failed sign-ins, API keys, authenticator apps
and accounts at other sites.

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

Each page uses a template that ships with Wings. To change one, add a
template with the same name, such as `templates/auth/login.html`.
[Template data](../reference/template-data.md#the-account-pages) lists the
templates and what each one gets.

After signing in, the visitor goes to the form's `next` if it is a path on
this site, and otherwise to `[auth] redirect_url`.

## Requiring a User

`login_required()` makes a route require a signed-in user, and
`login_required(permission: ...)` a permission:

```gossamer
urls::get("drafts/", drafts, policy: login_required(permission: "blog.edit"))
urls::get("staff/", staff_home, policy: login_required(staff: true))
```

Visitors who aren't signed in go to `[auth] login_url` and come back after
signing in. Users without the permission get a 403. `login_required` also
turns on the route's [CSRF check](security.md#csrf). The view reads the user:

```gossamer
fn drafts(_r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let Some(user) = ctx.user() else { return Err(HttpError::forbidden()) }
    if user.has_perm("blog.publish") { .. }
    ..
}
```

`ctx.user()` works on any route with a session, so a page can show
"Signed in as ..." without requiring sign-in. Templates get the user as
`.user`.

## Users

```gossamer
let mut db = ctx.db()?
let id = auth::create_user(&mut db, "ada", "ada@example.com", "correct horse battery")?
auth::create_user(&mut db, "root", "root@example.com", "...", is_staff: true, is_superuser: true)?
auth::set_password(&mut db, id, "a new password")?
let found = auth::find_user(&mut db, "ada@example.com")?
let checked = auth::authenticate(&mut db, "ada", "correct horse battery")?
```

Wings stores passwords as Argon2id hashes. Creating a user with a taken
username is an error. A user can be:

- **active** (`is_active`): only an active user can sign in;
- **staff** (`is_staff`): may use the admin site, within their permissions;
- **superuser** (`is_superuser`): has every permission.

`wings createsuperuser` creates the first user from the command line.

## Groups and Permissions

A permission is a name, such as `blog.publish`. Grant it to a user, or to a
group to give it to every member:

```gossamer
auth::grant(&mut db, user_id, "blog.publish")?
let editors = auth::create_group(&mut db, "editors")?
auth::grant_group(&mut db, editors, "blog.edit")?
auth::add_to_group(&mut db, user_id, editors)?
let held = auth::permissions_of(&mut db, user_id)?
```

`user.has_perm(name)` checks one. The admin's permissions follow
`admin.<table>.<action>` ([The admin site](admin.md)). In the admin, a user's
page has checkboxes for their groups and permissions, and a group's page for
its permissions and members.

## Signing In and Out in Code

`auth::login(ctx, account)` signs a user in, with a new session id.
`auth::logout(ctx)` signs them out. Both need a route with a session.

## Sessions and Passwords

Changing a password signs the user out on every device: each session keeps
a fingerprint of the password hash and ends when it no longer matches. With
[database sessions](sessions.md), `sessions::end_for_user` ends a user's
sessions directly.

## Throttling

Wings limits failed sign-ins per ten minutes: five per address and name,
twenty per address, and fifty per name. Past a limit the sign-in page returns
429 until the window passes. The database stores the counts, so they
apply on every server.

Wings limits password reset mails to five per address and three per email in
the same window. Past that, the reset page looks the same but sends nothing.

## Two-Factor Sign-In

At `accounts/settings/two-factor/`, users choose what sign-in asks for after
the password:

- **An authenticator app** (Google Authenticator, 1Password, Authy...). The
  setup page shows a QR code, and a code from the app turns it on. It then
  shows ten recovery codes, once, for a lost phone; each works once. Setting
  the app up again replaces them.
- **An emailed code**: six digits, valid once for five minutes. Needs
  [mail](mail.md).
- **Nothing.**

Each app code works only once. Three wrong codes end a sign-in attempt, and
ten in ten minutes block further tries until the window passes.

Wings encrypts app secrets with a key it derives from `[secret] key`, so a copy
of the database alone can't generate codes. This also means changing
`[secret] key` turns off every app: users sign in with a recovery code and
set it up again. Apps show the site's host as its name; set
`[auth] totp_issuer` to change it.

The second factor also applies after signing in with another site.

## Password Resets

`accounts/password/reset/` mails a link that works once, for
`[auth] reset_ttl_secs` (an hour). The page looks the same whether or not the
address has an account, so nobody can use it to find users. Set
`[server] base_url` so mailed links use the site's real address.

Choosing the new password signs the user in, ends their other sessions and
their other reset links. The page asks a user with an authenticator app for
its code first.

## Signing In with Another Site

Visitors can sign in with Google, GitHub, GitLab or any OpenID Connect
provider. Register your site with the provider, using
`https://<your site>/accounts/oidc/<name>/callback/` as the redirect URI, then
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

The table name appears in the URL. `google`, `github` and `gitlab` are
presets with the endpoints filled in. Other names need an `issuer`, and Wings
reads the endpoints from its OpenID configuration. For a plain OAuth 2.0
provider, give `authorization_endpoint`, `token_endpoint` and
`userinfo_endpoint`, plus the userinfo fields for the id, email and username
(`subject_field`, `email_field`, `username_field`). `preset` uses a preset
under another name. Keep `client_secret` out of the file: set
`GOSWINGS_OIDC_<NAME>_CLIENT_SECRET` instead.

The sign-in page links to each provider. Wings checks the state, nonce and
PKCE verifier when the visitor comes back, and verifies the ID token's
signature, issuer and audience.

The first time someone signs in with a provider account, Wings links it to a
user:

- the user who is already signed in, if any;
- otherwise, with `link_by_email = true`, the user with the same email, if
  the provider verified it (GitHub emails never count as verified);
- otherwise, with `create_users = true` (the default), a new user with no
  password, named after the provider's username or email;
- otherwise Wings refuses the sign-in.

`identity::link(&mut db, user_id, issuer, subject)` links an account from
code.

## Bearer Tokens

Routes for programs rather than browsers take a token in
`Authorization: Bearer <token>`:

```gossamer
urls::get("api/notes/", list_notes, policy: bearer_required())
urls::post("api/notes/", add_note, policy: bearer_required(permission: "notes.write"))
```

Without a valid token, the response is a 401 with
`WWW-Authenticate: Bearer`. Token requests have no session and need no CSRF
token, because browsers never send that header on their own. To accept a
session or a token on one route, set both:
`Policy { bearer: Some(true), session: Some(true), login: login_required().login }`.

Two backends read tokens: `api_key` (on by default) and `jwt`.

## API Keys

Programs and agents can use API keys:

```sh
wings agent-key ada laptop
```

```gossamer
let key = auth::create_api_key(&mut db, user_id, "laptop")?
auth::revoke_api_key(&mut db, key)?
```

Wings shows the key once and stores only its digest. Send it as
`Authorization: Bearer <key>` to a `bearer_required` route or to the
[agent endpoint](../agents.md).

## JWTs from an Identity Provider

If your users have accounts at an identity provider (Auth0, Keycloak,
Microsoft Entra, Okta, Zitadel), programs can send the access tokens it
issues. Turn on the `jwt` backend and name the issuer:

```toml
[auth]
backends = ["password", "api_key", "jwt"]

[jwt]
issuer = "https://example.eu.auth0.com/"
audiences = ["https://api.example.com"]
```

Wings reads the provider's signing keys from its OpenID configuration (or
`jwks_url`), and fetches them again when they expire or a token uses a new
key. A token must name the issuer and one of the audiences, use one of
`algorithms` (RS256, RS384, RS512, ES256 and EdDSA by default), and be within
its `exp` and `nbf`, allowing `leeway_secs`. For tokens signed with a single
key, set `public_key` to its PEM file. For a shared secret, set
`GOSWINGS_JWT_SECRET` and `algorithms = ["HS256"]`.

A token's issuer and subject (`sub`) map to a user the same way provider
sign-in does, so someone who signed in with `[oidc.work]` is the same user
when a program sends their token. `create_users` and `link_by_email`, both
off by default, handle subjects the site hasn't seen. The token's scopes
become permissions named `scope:<name>`, so
`bearer_required(permission: "scope:notes.read")` requires that scope.

Wings only checks tokens; it doesn't issue them. Browser sessions stay in
cookies, so signing out and changing a password take effect at once.

## Backends

A backend recognises users. `[auth] backends` lists the ones in use, in
the order Wings tries them:

| Backend | Recognises |
|---|---|
| `password` | The sign-in form's username or email and password |
| `api_key` | `Authorization: Bearer wk_...` keys from `create_api_key` |
| `jwt` | `Authorization: Bearer` JWTs, as `[jwt]` says |

The default is `["password", "api_key"]`. An app can add its own, such as
a company directory, and the project turns it on by name:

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

`sign_in` checks a name and password and returns the account. `bearer`
checks a token and returns an `auth::Bearer`: the user, plus a name for the
token that rate limits use. Return `None` to let the next backend try.
Listing a name no app offers stops the site at startup.

## Settings

| Key | Default | Meaning |
|---|---|---|
| `[auth] login_url` | `"/accounts/login/"` | Where a route that requires a user sends a visitor |
| `[auth] redirect_url` | `"/"` | Where signing in leads when the form has no `next` |
| `[auth] reset_ttl_secs` | `3600` | How long a reset link works |
| `[auth] password_min_len` | `10` | The fewest characters a password may have |
| `[auth] backends` | `["password", "api_key"]` | The backends in use, in the order Wings tries them |
| `[auth] totp_issuer` | `""` | The site's name in authenticator apps; the host when empty |
| `[jwt] issuer` | `""` | The `iss` a token must carry |
| `[jwt] audiences` | `[]` | A token's `aud` must contain one of these |
| `[jwt] algorithms` | RS256, RS384, RS512, ES256, EdDSA | The signing algorithms a token may use |
| `[jwt] jwks_url` | `""` | The issuer's key set; when empty, Wings reads it from the issuer's OpenID configuration |
| `[jwt] public_key` | `""` | A PEM file with the one key that signs tokens |
| `[jwt] secret` | `""` | The shared secret for HS256, HS384 and HS512 tokens |
| `[jwt] leeway_secs` | `60` | The clock difference Wings allows on `exp` and `nbf` |
| `[jwt] create_users` | `false` | Make a user for a subject the site has not seen |
| `[jwt] link_by_email` | `false` | Link a new subject to the user with its verified email |
| `[oidc.<name>] ...` | | One provider; see [Settings](../reference/settings.md) |
