---
title: wings::auth - Gossamer Wings
description: Reference for wings::auth: users, groups, permissions, sign-in and API keys.
---

# wings::auth

Users, groups, permissions, the sign-in pages and API keys ([Users and permissions](../topics/auth.md)).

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

### `create_user`

```gossamer
pub fn create_user(conn: &mut db::Db, username: String, email: String, plain: String, is_staff: bool = false, is_superuser: bool = false) -> Result<i64, errors::Error>
```

Creates an active user and returns its id. A username that is already taken is an error.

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

How long an emailed sign-in code stays valid.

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
