---
title: Keep sessions in the database
description: Move Gossamer Wings sessions from signed cookies into a database table, so the server can end them.
---

# Keep Sessions in the Database

By default a session is stored in a signed cookie: the server stores nothing,
and can't end a session before it expires. Storing sessions in a table lets
the server end them, and keeps cookies small.

## 1. List the Sessions App

Its migration creates the `wings_sessions` table:

```gossamer
wings::main(#[auth::app(), sessions::app(), blog::app()])
```

## 2. Choose the Store

```toml
[sessions]
store = "database"
```

## 3. Migrate

```sh
wings migrate
```

```
wings: applied sessions.0001_initial
```

The cookie now contains only a session's id. Sessions started before the
change end, since their cookies contained the data itself.

## Ending Sessions

```gossamer
sessions::end_for_user(ctx.site, &mut db, user_id)?
```

ends all of a user's sessions, as a password change does. Signing out ends
the current one.

## Expired Sessions

A session lasts `[sessions] max_age_secs`, two weeks by default, and an
expired one is never read again. The store removes expired sessions from the
table about once an hour, when a new session starts;
`sessions::remove_expired(&mut conn)` removes them at once.
