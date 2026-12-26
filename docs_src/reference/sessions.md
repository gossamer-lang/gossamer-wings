---
title: "wings::sessions"
description: "Reference for wings::sessions: session stores and their table."
---

# wings::sessions

Where sessions are stored ([Sessions](../topics/sessions.md)).

## Types

### `Database`

```gossamer
pub struct Database
```

Sessions stored in the `wings_sessions` table.

| Field | Meaning |
|---|---|
| `pool: db::Pool` |  |

Implements: `session::Backend`.

## Functions

### `app`

```gossamer
pub fn app() -> App
```

The app whose migration creates the database store's table.

### `cookie_secure`

```gossamer
pub fn cookie_secure(settings: Settings) -> bool
```

Whether cookies are sent over HTTPS only: `[sessions] secure`, except in debug mode, where the development server uses HTTP.

### `store`

```gossamer
pub fn store(site: Frozen<Site>) -> session::Store
```

The session cookie `site` sets.

### `decode`

```gossamer
pub fn decode(text: String) -> Map<String, String>
```

The session data in `text`, an object of strings; empty if there is none.

### `encode`

```gossamer
pub fn encode(data: Map<String, String>) -> Result<String, errors::Error>
```

`data` as the text a store saves.

### `end_for_user`

```gossamer
pub fn end_for_user(site: Frozen<Site>, conn: &mut db::Db, user_id: i64) -> Result<(), errors::Error>
```

Ends every session of user `user_id` in the database store. The cookie store cannot end sessions; only changing the key does.

### `remove_expired`

```gossamer
pub fn remove_expired(conn: &mut db::Db) -> Result<i64, errors::Error>
```

Removes every expired session from the database store, and returns how many there were. The store does this itself, about once an hour.

## Constants

### `TABLE`

```gossamer
pub const TABLE: String = "wings_sessions"
```

The table the database store keeps sessions in.

### `USER_KEY`

```gossamer
pub const USER_KEY: String = "_auth_user"
```

The session key for the user's id.
