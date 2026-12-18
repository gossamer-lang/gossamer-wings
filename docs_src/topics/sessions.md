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

A route with `csrf` or `login` has one too. A route with none of these
touches no cookie and does no session work.

| Method | Does |
|---|---|
| `ctx.session(key)` | The value stored under `key`, or `None` |
| `ctx.set_session(key, value)` | Stores `value` under `key` |
| `ctx.remove_session(key)` | Removes `key` |
| `ctx.renew_session()` | Moves the session to a new id, as signing in does |
| `ctx.end_session()` | Clears the session and removes the cookie |

The session is saved after the view returns, and only if the view changed
it. To store a struct, encode it: `ctx.set_session("cart", json::encode(cart)?)`.

## Where Sessions Live

By default the whole session is stored in a cookie signed with the site's
secret key. The browser can read it but not change it, and the server stores
nothing. A large session makes every request larger, and the server can't end
a session before it expires.

To keep sessions on the server, list `sessions::app()`, whose migration creates
the `wings_sessions` table, and set the store:

```toml
[sessions]
store = "database"
```

The cookie then contains only the session's id. The server can end a session,
and ends all of a user's sessions when their password changes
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
`[secret] key`, one per use, so a key leaked from one use can't be used for
another. `wings new` writes a random key into `settings.toml`. On a live site,
set it in `GOSWINGS_SECRET_KEY` and keep it out of the file. Changing it ends
every session and turns off every authenticator app.

A site that signs anything refuses to start without a key, except in debug
mode, which generates a temporary one that lasts until the process ends.
