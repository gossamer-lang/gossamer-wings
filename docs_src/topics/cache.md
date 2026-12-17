---
title: Caching - Gossamer Wings
description: Cache whole pages, or values that are slow to compute, in the Gossamer Wings cache, with expiry, per-header variants, and a command to empty it.
---

# Caching

The cache stores things that are slow to produce: whole pages, or values a
view computes. It is a terndb database in a separate folder from the site's
database, so it works the same for a site on PostgreSQL.

Turn it on in `settings.toml`:

```toml
[cache]
enabled = true
ttl_secs = 300
```

With the cache off, every call behaves as if the cache were empty: pages run
their view, and `get_or_set` computes its value each time. Code that uses the
cache runs unchanged without it.

## Whole Pages

`cache::page` wraps a view and caches its responses for a time:

```gossamer
urls::get("archive/", cache::page(archive, ttl_secs: 600))
```

A request for the same address within that time is served from the cache,
without running the view. Only responses that are safe to reuse are cached:

- a `GET` or `HEAD` of a route with no session;
- a `200` that sets no cookie, and whose `Cache-Control` does not forbid it
  (`no-store`, `private`).

A response that varies by a request header (`Vary: Accept-Language`) is cached
once for each value of that header.

## Values

```gossamer
// Text, made only when it is not kept.
let html = cache::get_or_set(ctx, "sidebar", || ctx.site.templates.render("sidebar.html", data), ttl_secs: 60)?

// Any value with a JSON form.
cache::set_value::<Vec<Post>>(ctx, "popular", posts, ttl_secs: 60)?
let popular = cache::get_value::<Vec<Post>>(ctx, "popular")?    // Option<Vec<Post>>

// Text by key.
cache::set(ctx, "motd", "Hello", ttl_secs: 3600)?
let motd = cache::get(ctx, "motd")?
cache::delete(ctx, "motd")?
```

A `ttl_secs` of 0, or none, uses `[cache] ttl_secs`. An expired entry reads as
missing.

Keys are global to the site, so start each with the app's name
(`blog:popular`) to keep apps from colliding.

## Emptying It

```sh
wings clearcache
```

empties the cache. `cache::clear(settings, expired: true)` removes only
expired entries.

## Settings

| Key | Default | Meaning |
|---|---|---|
| `[cache] enabled` | `false` | Turns the cache on |
| `[cache] dir` | `"cache"` | The folder for the cache database |
| `[cache] ttl_secs` | `300` | How long an entry lasts when a call sets no time |

Each server of a site has its cache folder. A site built without the `terndb`
feature has no cache, so keep that feature on alongside `postgres`.
