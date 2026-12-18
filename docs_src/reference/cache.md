---
title: "wings::cache - Gossamer Wings"
description: "Reference for wings::cache: cached pages and values."
---

# wings::cache

The cache for pages and values ([Caching](../topics/cache.md)).

## Types

### `Store`

```gossamer
pub struct Store
```

The cache's database and the default entry lifetime.

## Functions

### `migrations`

```gossamer
pub fn migrations() -> Vec<Migration>
```

The cache's table, created when the folder is new.

### `open`

```gossamer
pub fn open(settings: Settings) -> Result<Store, errors::Error>
```

Opens the cache described by `[cache]`, creating its folder and table if needed.

### `get`

```gossamer
pub fn get(ctx: Ctx, key: String) -> Result<Option<String>, errors::Error>
```

The value stored under `key`, unless there is none or it has expired.

### `set`

```gossamer
pub fn set(ctx: Ctx, key: String, value: String, ttl_secs: i64 = 0) -> Result<(), errors::Error>
```

Stores `value` under `key` for `ttl_secs` seconds, replacing any previous value.

### `delete`

```gossamer
pub fn delete(ctx: Ctx, key: String) -> Result<(), errors::Error>
```

Removes the value stored under `key`.

### `get_or_set`

```gossamer
pub fn get_or_set(ctx: Ctx, key: String, make: Fn() -> Result<String, errors::Error>, ttl_secs: i64 = 0) -> Result<String, errors::Error>
```

The value stored under `key`, or else the value `make` returns, which is stored for `ttl_secs` seconds.

### `get_value`

```gossamer
pub fn get_value<T>(ctx: Ctx, key: String) -> Result<Option<T>, errors::Error>
```

The value of type `T` stored under `key` (see `set_value`).

### `set_value`

```gossamer
pub fn set_value<T>(ctx: Ctx, key: String, value: T, ttl_secs: i64 = 0) -> Result<(), errors::Error>
```

Stores `value`, of any type that can be encoded as JSON, under `key`.

### `clear`

```gossamer
pub fn clear(settings: Settings, expired: bool = false) -> Result<i64, errors::Error>
```

Empties the cache described by `settings`: every entry, or with `expired` only expired entries. Returns how many it removed.

### `page`

```gossamer
pub fn page(view: View, ttl_secs: i64 = 0) -> View
```

`view` with its responses cached for `ttl_secs` seconds, so a request for the same address in that time is served without running the view. Only `GET` and `HEAD` requests on routes without a session are cached, and only `200` responses that set no cookie and whose `Cache-Control` allows it. A response that varies by request headers (`Vary`) is cached separately for each combination of their values; one that varies by every header (`Vary: *`) is not cached. With the cache off, `view` handles every request.

## Constants

### `TABLE`

```gossamer
pub const TABLE: String = "wings_cache"
```

The table that stores the cache's entries.
