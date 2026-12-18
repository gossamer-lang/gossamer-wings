---
title: "wings::auth - Gossamer Wings"
description: "Reference for wings::auth: users, groups, permissions, sign-in and API keys."
---

# wings::auth

Users, groups, permissions, the sign-in pages, backends and API keys ([Users and permissions](../topics/auth.md)).

## Types

### `Account`

```gossamer
pub struct Account
```

A row of `auth_users`.

| Field | Meaning |
|---|---|
| `id: i64 = 0` |  |
| `username: String = ""` |  |
| `email: String = ""` |  |
| `password: String = ""` | The Argon2id hash of the password; never the password itself. |
| `is_active: bool = false` |  |
| `is_staff: bool = false` |  |
| `is_superuser: bool = false` |  |
| `two_factor: bool = false` |  |

### `Backend`

```gossamer
pub struct Backend
```

A way of recognising users. An app lists the backends it offers in `App.backends`, and `[auth] backends` turns them on, in the order they are tried. A backend fills either hook, or both.

| Field | Meaning |
|---|---|
| `name: String` | The name `[auth] backends` uses. |
| `sign_in: Option<Fn(Frozen<Site>, String, String) -> Result<Option<Account>, errors::Error>> = None` | The account a name and password from the sign-in form belong to; `None` if this backend does not know them, so the next is tried. |
| `bearer: Option<Fn(Frozen<Site>, String) -> Result<Option<Bearer>, errors::Error>> = None` | Who an `Authorization: Bearer` token belongs to; `None` if this backend does not know the token, so the next is tried. |

### `Bearer`

```gossamer
pub struct Bearer
```

The user a bearer token belongs to.

| Field | Meaning |
|---|---|
| `user: User` |  |
| `credential: String` | The token's identity for rate limits (`api-key:12`), so each key or subject has its own budget. |

### `Failures`

```gossamer
pub struct Failures
```

Failed attempts stored in the `auth_failures` table, which all of a site's servers share.

| Field | Meaning |
|---|---|
| `pool: db::Pool` |  |

Implements: `throttle::Store`.

## Functions

### `app`

```gossamer
pub fn app() -> App
```

The app: its tables, its pages under `accounts/`, and default templates for those pages, which a project can replace with templates of the same names.

### `migrations`

```gossamer
pub fn migrations() -> Vec<Migration>
```

The tables `wings::auth` uses.

### `password_backend`

```gossamer
pub fn password_backend() -> Backend
```

The `password` backend: a username or email and the password stored for it.

### `api_key_backend`

```gossamer
pub fn api_key_backend() -> Backend
```

The `api_key` backend: the keys `create_api_key` issues (`wk_...`).

### `sign_in_with_backends`

```gossamer
pub fn sign_in_with_backends(site: Frozen<Site>, login: String, plain: String) -> Result<Option<Account>, errors::Error>
```

The account `login` and `plain` sign in as, through the site's backends in order.

### `bearer_user`

```gossamer
pub fn bearer_user(site: Frozen<Site>, token: String) -> Result<Option<Bearer>, errors::Error>
```

The user `token` belongs to, through the site's backends in order.

### `create_user`

```gossamer
pub fn create_user(conn: &mut db::Db, username: String, email: String, plain: String, is_staff: bool = false, is_superuser: bool = false) -> Result<i64, errors::Error>
```

Creates an active user and returns its id. A username that is already taken is an error. An empty `plain` makes an account no password signs in to, as for someone who signs in through another site.

### `set_password`

```gossamer
pub fn set_password(conn: &mut db::Db, id: i64, plain: String) -> Result<(), errors::Error>
```

Replaces user `id`'s password.

### `set_two_factor`

```gossamer
pub fn set_two_factor(conn: &mut db::Db, id: i64, on: bool) -> Result<(), errors::Error>
```

Turns emailed sign-in codes on or off for user `id`.

### `find_user`

```gossamer
pub fn find_user(conn: &mut db::Db, login: String) -> Result<Option<Account>, errors::Error>
```

The user whose username, or else email, is `login`.

### `user_by_id`

```gossamer
pub fn user_by_id(conn: &mut db::Db, id: i64) -> Result<Option<Account>, errors::Error>
```

User `id`.

### `authenticate`

```gossamer
pub fn authenticate(conn: &mut db::Db, login: String, plain: String) -> Result<Option<Account>, errors::Error>
```

The active user for `login`, if `plain` is their password.

### `create_group`

```gossamer
pub fn create_group(conn: &mut db::Db, name: String) -> Result<i64, errors::Error>
```

Creates a group and returns its id.

### `group_id`

```gossamer
pub fn group_id(conn: &mut db::Db, name: String) -> Result<Option<i64>, errors::Error>
```

The id of the group named `name`.

### `add_to_group`

```gossamer
pub fn add_to_group(conn: &mut db::Db, user_id: i64, group: i64) -> Result<(), errors::Error>
```

Puts user `user_id` in group `group`.

### `grant`

```gossamer
pub fn grant(conn: &mut db::Db, user_id: i64, permission: String) -> Result<(), errors::Error>
```

Grants `permission` to user `user_id`.

### `grant_group`

```gossamer
pub fn grant_group(conn: &mut db::Db, group: i64, permission: String) -> Result<(), errors::Error>
```

Grants `permission` to every member of group `group`.

### `permissions_of`

```gossamer
pub fn permissions_of(conn: &mut db::Db, user_id: i64) -> Result<Vec<String>, errors::Error>
```

The permissions user `user_id` has, directly and through their groups, sorted and without duplicates.

### `user_of`

```gossamer
pub fn user_of(conn: &mut db::Db, a: Account) -> Result<User, errors::Error>
```

Account `a` as the request sees it. A superuser gets the permission `*`, so `has_perm` is true for every permission.

### `session_user`

```gossamer
pub fn session_user(site: Frozen<Site>, id: i64, fingerprint: String) -> Result<Option<User>, errors::Error>
```

The session's user, if they still exist, are active, and have the same password as when the session started.

### `login`

```gossamer
pub fn login(ctx: Ctx, a: Account) -> Result<(), errors::Error>
```

Signs `a` in on this request's session, under a new session id.

### `logout`

```gossamer
pub fn logout(ctx: Ctx) -> Result<(), errors::Error>
```

Signs the request's user out and ends its session.

### `finish_sign_in`

```gossamer
pub fn finish_sign_in(ctx: Ctx, account: Account, next: String) -> Result<http::Response, HttpError>
```

Signs `account` in after its first factor (a password, or another site) and redirects to `next`, or first to the page asking for the second factor the account uses: its authenticator app, or a code emailed to it.

### `create_api_key`

```gossamer
pub fn create_api_key(conn: &mut db::Db, user_id: i64, name: String) -> Result<String, errors::Error>
```

Issues an API key named `name` to user `user_id`, which agents use to call the site (`Authorization: Bearer <key>`). The key is returned only once; the table stores only its digest.

### `revoke_api_key`

```gossamer
pub fn revoke_api_key(conn: &mut db::Db, key: String) -> Result<bool, errors::Error>
```

Revokes the API key `key`, and returns whether it existed.

### `user_for_key`

```gossamer
pub fn user_for_key(site: Frozen<Site>, key: String) -> Result<Option<(i64, User)>, errors::Error>
```

The key's id and user, if `key` was issued by the site to an active user.

### `token_digest`

```gossamer
pub fn token_digest(site: Frozen<Site>, kind: String, token: String) -> String
```

The digest of a token of `kind`, keyed with the site's key. Tables store only digests, so a leaked table has no usable tokens.

## Constants

### `HASH_KEY`

```gossamer
pub const HASH_KEY: String = "_auth_hash"
```

The session key for a fingerprint of the user's password hash, so changing a password ends every older session.

### `CODE_TTL_MS`

```gossamer
pub const CODE_TTL_MS: i64 = 5 * 60 * 1000
```

How long an emailed sign-in code, or a sign-in waiting for an app code, stays valid.

### `CODE_ATTEMPTS`

```gossamer
pub const CODE_ATTEMPTS: i64 = 3
```

How many wrong codes are allowed before a sign-in challenge ends.

### `WINDOW_MS`

```gossamer
pub const WINDOW_MS: i64 = 10 * 60 * 1000
```

The time window for counting failed sign-ins and password-reset emails.
