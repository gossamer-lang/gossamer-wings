---
title: Databases and queries - Gossamer Wings
description: Gossamer Wings databases - terndb and PostgreSQL, connections, the sqlx query builder, decoding rows into structs, raw SQL, transactions and constraint errors.
---

# Databases and Queries

## Choosing a Database

A Wings site uses one of two databases, chosen while compiling:

- **terndb**, the default: an embedded database written in Gossamer. It stores
  its files in the folder set by `[database] url` (`data` by default) and needs
  nothing installed. It suits a site on one server.
- **PostgreSQL**, through the pipelined driver pgsql-gos, for a site on several
  servers or one that already has a PostgreSQL database.

```toml
[database]
driver = "postgres"
url = "host=127.0.0.1 user=app dbname=mysite"
pool = 8
```

The `wings` command builds the project with the feature named by
`[database] driver`. Because the driver is fixed at build time, a query calls it directly,
with no dispatch in between. [Use PostgreSQL](../howto/postgresql.md) has the
steps.

Both run the same migrations and queries, enforce the same constraints, and
roll back the same way. A site with no migrations and no `[database]` section
opens no database at all.

## Connections

```gossamer
let mut db = ctx.db()?
```

`ctx.db()` takes a connection from the site's pool. It returns to the pool
when nothing refers to it anymore. Outside a view, in a command or a test,
`wings::db::open(settings)` opens one connection, and
`wings::db::open_read_only(settings)` one that can never write.

## Rows as Structs

A query's rows decode into a struct that derives `Default`. Each field reads
the column with the same name, and columns without a field are skipped:

```gossamer
#[derive(Default)]
struct Post {
    id: i64
    title: String
    published: Option<String>
}
```

| Column type | Field type |
|---|---|
| `Id`, `Int` | `i64` |
| `Float` | `f64` |
| `Bool` | `bool` |
| `Text`, `Uuid`, `UuidId` | `String` |
| `DateTime` | `String`, RFC 3339 in UTC (`time::Time::parse_rfc3339` reads it) |
| `Bytes` | `Vec<u8>` |

A column that may be NULL decodes into an `Option` of its type.

## The Query Builder

Statements are built from values and rendered for the database. Values
are always bound as arguments, never pasted into SQL text, so a value cannot
change what a statement does.

```gossamer
use {sqlx, sqlx::query, sqlx::query::Op}

// Reading
let all = sqlx::all::<Post>(&mut db, query::select("blog_posts"))?
let one = sqlx::one::<Post>(&mut db, query::select("blog_posts").where_eq("id", 7))?
let maybe = sqlx::optional::<Post>(&mut db, query::select("blog_posts").where_eq("id", 7))?
let n = sqlx::count(&mut db, query::count("blog_posts").filter("published", Op::Le, now))?

// Writing
let id = sqlx::insert(&mut db, query::insert("blog_posts").set("title", "Hello").set("body", "..."))?
let changed = sqlx::exec(&mut db, query::update("blog_posts").set("title", "Hi").where_eq("id", id))?
let removed = sqlx::exec(&mut db, query::delete("blog_posts").where_eq("id", id))?
```

| Function | Returns |
|---|---|
| `sqlx::all::<T>(db, q)` | Every row `q` selects |
| `sqlx::one::<T>(db, q)` | The one row `q` selects; none, or more than one, is an error |
| `sqlx::optional::<T>(db, q)` | The row `q` selects, or `None`; more than one is an error |
| `sqlx::count(db, q)` | The number a `query::count` counts |
| `sqlx::insert(db, q)` | The primary key of the inserted row |
| `sqlx::insert_uuid(db, q)` | The UUIDv7 key of the row inserted into a `UuidId` table |
| `sqlx::exec(db, q)` | The number of rows an update or delete changed |

A select narrows and orders with:

| Method | Does |
|---|---|
| `.columns(["id", "title"])` | Reads only these columns |
| `.where_eq(column, value)` | Keeps rows where `column` equals `value` |
| `.filter(column, Op::Lt, value)` | Keeps rows where `column` compares to `value`: `Eq`, `Ne`, `Lt`, `Gt`, `Le`, `Ge`, `Like`, `ILike` |
| `.any(#[compare(..), compare(..)])` | Keeps rows that meet at least one comparison (an `OR` group) |
| `.order_by(column)`, `.order_by_desc(column)` | Sorts, smallest or largest first |
| `.limit(n)`, `.offset(n)` | Keeps at most `n` rows; skips the first `n` |

Conditions are joined by `AND`. A comparison with NULL is never true, on
terndb as on PostgreSQL: `.filter("published", Op::Le, now)` leaves out rows whose
`published` is NULL.

`Like` and `ILike` take a pattern, where `%` stands for any run of characters
and `_` for any one; `ILike` ignores case. `query::contains_pattern(word)`
makes a pattern that finds `word` anywhere, with any `%` and `_` in it matched
literally:

```gossamer
let found = sqlx::all::<Post>(&mut db, query::select("blog_posts").filter("title", Op::ILike, query::contains_pattern(word)))?
```

## SQL Text

For what the builder can't express, such as a join, write SQL in the
database's dialect:

```gossamer
let rows = sqlx::fetch_all::<Line>(&mut db, "SELECT p.title, u.username FROM blog_posts p JOIN auth_users u ON u.id = p.author_id WHERE p.id = $1", #[sql::Value::Int(id)])?
```

`fetch_all`, `fetch_one` and `fetch_optional` read rows as the builder's
functions do. The text is sent as written, so it is tied to one database
(terndb, for example, has no joins). `query::raw(driver, text, args)` makes a
statement for one driver. The builder's functions run it on that driver and
refuse it on any other.

A statement whose shape never changes can be rendered once, while compiling:

```gossamer
const BY_ID: String = comptime { sqlx::query::select("blog_posts").where_eq("id", 0).sql(wings::db::dialect()) }
```

## Transactions

`sqlx::atomic` runs statements in a transaction. It commits when the closure
returns `Ok`, and rolls every statement back when it returns an error:

```gossamer
let id = sqlx::atomic(&mut db, |tx| {
    let id = sqlx::insert(tx, query::insert("orders").set("customer", customer))?
    sqlx::insert(tx, query::insert("order_lines").set("order_id", id).set("item", item))?
    Ok(id)
})?
```

Inside, each statement sees the ones before it. Other connections see none of
them until the commit. On terndb, a transaction locks the database for writing
from its first write until it ends, and other connections' reads wait for the
commit.

## Constraint Errors

The database refuses a write that breaks a unique constraint, leaves a
required column empty, or references a row that does not exist. The
connection reports which one, so a view can tell the visitor what went wrong:

```gossamer
let saved = sqlx::insert(&mut db, query::insert("auth_users").set("username", name))
if let Err(e) = saved && db.is_unique_violation(e) {
    typed.add_error("username", "That name is taken.")
    return show_form(r, ctx, typed)
}
let id = saved?
```

`db.is_foreign_key_violation(e)` and `db.is_not_null_violation(e)` detect the
other two. Each works the same on terndb and PostgreSQL.

## Without a Database

A site with no migrations and no `[database]` section has no database:
nothing is opened or created on disk, `wings migrate` reports that no app
declares a table, and `ctx.db()` returns an error saying how to add one.
