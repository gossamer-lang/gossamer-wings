---
title: Users and permissions - Gossamer Wings
description: Gossamer Wings users - sign-in pages, requiring a user or a permission on a route, groups and permissions, two-factor codes, password resets, throttling and API keys.
---

# Users and Permissions

`wings::auth` manages users, groups and permissions, and adds the pages to sign
in and out. Add it to the apps:

```gossamer
wings::main(#[auth::app(), blog::app()])
```

Its migration creates `auth_users`, `auth_groups`, `auth_memberships`,
`auth_grants` and the tables for sign-in codes, reset links, failed attempts
and API keys.

## The Pages

| Page | What it does |
|---|---|
| `accounts/login/` | Sign in by username or email |
| `accounts/logout/` | Sign out (a `POST`) |
| `accounts/password/reset/` | Mails a link to choose a new password |
| `accounts/password/reset/{token}/` | Chooses the new password |
| `accounts/two-factor/` | Asks for the code mailed to a user with sign-in codes on |
| `accounts/settings/two-factor/` | Turns sign-in codes on or off |

Each page has a template that comes with Wings, used until the project writes
one of the same name: `auth/base.html`, `auth/login.html`,
`auth/two_factor.html`, `auth/reset.html`, `auth/reset_confirm.html` and
`auth/two_factor_settings.html`. Write `templates/auth/login.html` to change
the sign-in page.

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

## Two-Factor Codes

A user who turns on sign-in codes at `accounts/settings/two-factor/` gets a
six-digit code by mail after entering their password. A code works once, for
five minutes, and three wrong codes end the attempt. Mail must be set up
([Mail](mail.md)).

## Password Resets

`accounts/password/reset/` mails a link to the address a user gave. The link
works once, for `[auth] reset_ttl_secs` (an hour). The page responds the same
whether or not the address belongs to a user, so it cannot be used to find
out who has an account. Set `[server] base_url` so mailed links use the
site's address.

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
`Authorization: Bearer <key>`. [Agents](../agents.md) covers the endpoint
that takes them.

## Settings

| Key | Default | Meaning |
|---|---|---|
| `[auth] login_url` | `"/accounts/login/"` | Where a route that requires a user sends a visitor |
| `[auth] redirect_url` | `"/"` | Where signing in leads when no `next` is given |
| `[auth] reset_ttl_secs` | `3600` | How long a reset link works |
| `[auth] password_min_len` | `10` | The fewest characters a password may have |
