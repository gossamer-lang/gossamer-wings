---
title: "wings::db - Gossamer Wings"
description: "Reference for wings::db: the database driver, connections and migrations."
---

# wings::db

The site's database: the driver for this build, connections and migrations ([Databases and queries](../topics/database.md)).

## Types

### `Driver`

```gossamer
pub type Driver = chosen::Driver
```

The database driver for this build: terndb, or, with the `postgres` feature, pgsql-gos's pipelined driver, whose connections share `[database] pool` sessions. It is chosen at compile time, so queries call it directly with no dynamic dispatch.

### `Db`

```gossamer
pub type Db = sqlx::Db<Driver>
```

A connection through [`Driver`].

### `Pool`

```gossamer
pub type Pool = sqlx::Pool<Driver>
```

A pool of connections through [`Driver`], shared between requests.

## Functions

### `dialect`

```gossamer
pub fn dialect() -> sqlx::dialect::Dialect
```

The SQL dialect of this build's database. It needs no connection, so a query with a fixed shape can be rendered at compile time: `const BY_ID: String = comptime { sqlx::query::select("posts").where_eq("id", 0).sql(wings::db::dialect()) }`.

### `register_drivers`

```gossamer
pub fn register_drivers()
```

Registers the driver with `std::database::sql`, for tools that open a database by name.

### `pool`

```gossamer
pub fn pool(settings: Settings) -> Result<Pool, errors::Error>
```

The pool described by `[database]`. Its connections are cheap to keep open, both terndb's and the pipelined PostgreSQL driver's, so each worker keeps one; for PostgreSQL, `[database] pool` limits the sessions they share.

### `open`

```gossamer
pub fn open(settings: Settings) -> Result<Db, errors::Error>
```

One connection to the database described by `[database]`.

### `open_read_only`

```gossamer
pub fn open_read_only(settings: Settings) -> Result<Db, errors::Error>
```

A read-only connection to the database described by `[database]`: terndb opens the folder read-only, and PostgreSQL starts every transaction read-only.

### `migrate`

```gossamer
pub fn migrate(settings: Settings, migrations: Vec<Migration>) -> Result<Vec<String>, errors::Error>
```

Applies the pending migrations in the given order, and returns the ids applied.

## Constants

### `DRIVER`

```gossamer
pub const DRIVER: String = chosen::NAME
```

The `[database] driver` name for this build's driver.
