---
title: Sessions - Gossamer Wings
description: Keep values between a visitor's requests in Gossamer Wings, in a signed cookie or in the database.
---

# Sessions

A session stores string values by key across one visitor's requests. A route
has a session when its policy turns one on:

```gossamer
urls::get("cart/", cart, policy: Policy { session: Some(true) })

fn cart(_r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let n = ctx.session("items").and_then(|v| v.to_i64()).unwrap_or(0)
    ctx.set_session("items", f"{n + 1}")?
    text(200, f"{n + 1} items")
}
```

A route with `csrf` or `login` has one too. A route that sets none of them
reads and writes no cookie and does no session work.

| Method | Does |
|---|---|
| `ctx.session(key)` | The value kept under `key`, or `None` |
| `ctx.set_session(key, value)` | Keeps `value` under `key` |
| `ctx.remove_session(key)` | Forgets `key` |
| `ctx.renew_session()` | Keeps the session under a new id, as signing in does |
| `ctx.end_session()` | Forgets everything and removes the cookie |

The session is saved after the view returns, and only when the view changed
it. To keep a struct, encode it: `ctx.set_session("cart", json::encode(cart)?)`.

## Where Sessions Live

By default the whole session lives in a cookie signed with the site's secret
key. The browser can read it but cannot change it, and the server stores
nothing. A session that grows large makes every request larger, and the
server cannot end it before it expires.

To keep sessions on the server, list `sessions::app()`, whose migration creates
the `wings_sessions` table, and set the store:

```toml
[sessions]
store = "database"
```

The cookie then holds only the session's id. The server can end a session, and
ends every one of a user's sessions when their password changes
([Keep sessions in the database](../howto/database-sessions.md)).

## The Cookie

| Key | Default | Meaning |
|---|---|---|
| `[sessions] store` | `"cookie"` | `cookie` or `database` |
| `[sessions] cookie` | `"wings_session"` | The cookie's name |
| `[sessions] max_age_secs` | `1209600` | How long a session lasts: two weeks |
| `[sessions] secure` | `true` | Send the cookie over HTTPS only |

The cookie is `HttpOnly` and `SameSite=Lax`. In debug mode it goes over HTTP
too, since the development server uses plain HTTP.

## The Secret Key

Sessions, CSRF tokens and mailed links are signed with keys derived from
`[secret] key`, one per use, so a key that leaks from one use opens no other.
`wings new` writes a random key into `settings.toml`. On a live site, give it
in `GOSWINGS_SECRET_KEY` and keep it out of the file. Changing it ends every
session.

A site that signs anything refuses to start without a key, except in debug
mode, which makes one up that lasts until the process ends.
