---
title: Use PostgreSQL - Gossamer Wings
description: Switch a Gossamer Wings site from terndb to PostgreSQL, run it, test on it, and build for it.
---

# Use PostgreSQL

## 1. Create a Database

```sh
createuser app
createdb -O app mysite
```

## 2. Add It to the Settings

```toml
[database]
driver = "postgres"
url = "host=127.0.0.1 user=app dbname=mysite"
pool = 8
```

`url` is a libpq connection string: `host`, `port`, `user`, `password`,
`dbname`, `sslmode`, or a Unix socket folder as `host=/var/run/postgresql`.
Keep a password out of the file: `GOSWINGS_DATABASE_URL="... password=..."`.

`pool` limits how many connections the site opens. The driver pipelines
statements over each one, so a few connections serve many requests at once.

## 3. Migrate and Run

```sh
wings migrate
wings run
```

The `wings` command builds the project with its `postgres` feature, which
`wings new` declares in `project.toml`:

```toml
[features]
postgres = ["wings/postgres"]
```

A project made without it needs those two lines.

## Calling gos Yourself

When you build or test with `gos` directly, pass the feature:

```sh
gos build --release --features postgres
WINGS_TEST_POSTGRES_URL="host=/var/run/postgresql dbname=mysite_test" gos test --features postgres
```

Tests on PostgreSQL get a fresh schema per test client in the database set in
`WINGS_TEST_POSTGRES_URL`, dropped afterwards.

## What Changes

Nothing in the code: the migrations, queries, constraints and transactions
behave the same on both. SQL you write by hand with `fetch_all` or
`Step::Raw` is in PostgreSQL's dialect, with `$1` placeholders.

The cache still uses terndb, in a separate folder, so keep the `terndb`
feature on alongside `postgres`. It is on by default.

## Moving Data From terndb

A build supports one database, so moving a site's data takes a command you
write ([Add a command](commands.md)), run twice. Built for terndb, it writes
each table's rows to JSON files. Built for PostgreSQL, after `wings migrate`,
it reads them back, table by table, in the order the migrations create them.
