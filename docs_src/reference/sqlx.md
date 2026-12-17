---
title: Query builder and migrations - Gossamer Wings
description: Reference for sqlx, the query builder and migrations Gossamer Wings uses - connections, queries, decoding, transactions, column types, steps and references.
---

# Query Builder and Migrations

Wings runs its queries and migrations through [sqlx-gos](https://github.com/gossamer-lang/sqlx-gos).
In a Wings project, a connection is a `wings::db::Db`, which is `sqlx::Db` over the
driver for the build ([Databases and queries](../topics/database.md), [Migrations](../topics/migrations.md)).

## sqlx

Connections, pools, rows, and the functions that run a query and decode its rows.

### Types

#### `Db`

```gossamer
pub struct Db<D: sql::Driver>
```

A connection through the driver `D`, with its SQL dialect.

| Method | Does |
|---|---|
| `dialect(&self) -> Dialect` | The SQL dialect of the connection's driver. |
| `execute(&mut self, text: String, args: Vec<sql::Value>) -> Result<i64, errors::Error>` | Runs `text` with `?` placeholders bound to `args`, and returns the number of rows changed. The placeholders are rewritten for the dialect. |
| `query(&mut self, text: String, args: Vec<sql::Value>) -> Result<Rows<D>, errors::Error>` | Runs `text` with `?` placeholders bound to `args`, and returns its rows. |
| `fetch(&mut self, text: String, args: Vec<sql::Value>) -> Result<Rows<D>, errors::Error>` | Runs the SQL `text`, written in the driver's dialect and sent unchanged, with `args` bound, and returns its rows. |
| `last_insert_id(&self) -> Option<i64>` | The row id assigned by the most recent statement on the connection. |
| `is_unique_violation(&self, e: errors::Error) -> bool` | Whether `e` is a unique constraint violation. |
| `is_foreign_key_violation(&self, e: errors::Error) -> bool` | Whether `e` is a foreign key violation, from a write or a delete. |
| `is_not_null_violation(&self, e: errors::Error) -> bool` | Whether `e` is a NOT NULL violation. |

#### `Pool`

```gossamer
pub struct Pool<D: sql::Driver>
```

Connections shared between goroutines, each given out as a [`Db`].  A connection returns to the pool when the last copy of its `Db` is dropped, and keeps its prepared statements, which a driver stores in the connection's shared state. Idle connections wait in the shard of the worker thread that last used them, so a goroutine takes a connection from its own worker's shard without touching the others. A pool from [`pool`] has at most `size` connections open, and an `acquire` beyond that waits for one to be returned; a pool from [`worker_pool`] opens as many as goroutines use at once.

| Method | Does |
|---|---|
| `acquire(&self) -> Result<Db<D>, errors::Error>` | A connection from the pool, opened if none is idle. |
| `dialect(&self) -> Dialect` | The SQL dialect of the pool's driver. |

#### `Rows`

```gossamer
pub struct Rows<D: sql::Driver>
```

The rows a query returned, read one at a time.

| Method | Does |
|---|---|
| `columns(&self) -> Vec<String>` | The column names, in order. |
| `next_row(&mut self) -> Result<Option<Row>, errors::Error>` | The next row, or `None` after the last. |

#### `Row`

```gossamer
pub struct Row
```

One row of a result, with its values read by column name.

| Method | Does |
|---|---|
| `value(&self, column: String) -> Result<sql::Value, errors::Error>` | The value of `column`, which must exist in the row. |
| `is_null(&self, column: String) -> bool` | Whether `column` is NULL. |
| `get_i64(&self, column: String) -> Result<i64, errors::Error>` | `column` as an integer. |
| `get_f64(&self, column: String) -> Result<f64, errors::Error>` | `column` as a float. |
| `get_bool(&self, column: String) -> Result<bool, errors::Error>` | `column` as a bool. |
| `get_text(&self, column: String) -> Result<String, errors::Error>` | `column` as text. |
| `get_blob(&self, column: String) -> Result<Vec<u8>, errors::Error>` | `column` as bytes. |

### Functions

#### `open`

```gossamer
pub fn open<D: sql::Driver>(driver: D, name: String, url: String) -> Result<Db<D>, errors::Error>
```

Opens a connection through `driver`, registered as `name`; sqlx renders queries in that driver's dialect. The connection closes when the last copy of the `Db` is dropped.

#### `pool`

```gossamer
pub fn pool<D: sql::Driver>(driver: D, name: String, url: String, size: i64) -> Result<Pool<D>, errors::Error>
```

A pool of up to `size` connections through `driver`, registered as `name`. Connections are opened when first needed.

#### `worker_pool`

```gossamer
pub fn worker_pool<D: sql::Driver>(driver: D, name: String, url: String) -> Result<Pool<D>, errors::Error>
```

A pool through `driver`, registered as `name`, that opens a new connection whenever none is idle. It suits databases whose connections are cheap to keep open, such as an embedded one: it keeps as many open as goroutines have used at the same time.

#### `all`

```gossamer
pub fn all<T: Default, D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<Vec<T>, errors::Error>
```

Every row `q` selects, each decoded into a `T`.

#### `one`

```gossamer
pub fn one<T: Default, D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<T, errors::Error>
```

The one row `q` selects; no rows, or more than one, is an error.

#### `optional`

```gossamer
pub fn optional<T: Default, D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<Option<T>, errors::Error>
```

The row `q` selects, or `None`; more than one is an error.

#### `fetch_all`

```gossamer
pub fn fetch_all<T: Default, D: sql::Driver>(db: &mut Db<D>, text: String, args: Vec<sql::Value>) -> Result<Vec<T>, errors::Error>
```

Every row the SQL `text` selects with `args` bound, each decoded into a `T`. The text is written in the driver's dialect and sent unchanged, like Rust's `sqlx::query_as` and Go's `sqlx.Select`; each connection prepares it once.

#### `fetch_one`

```gossamer
pub fn fetch_one<T: Default, D: sql::Driver>(db: &mut Db<D>, text: String, args: Vec<sql::Value>) -> Result<T, errors::Error>
```

The one row the SQL `text` selects with `args` bound, read as in [`fetch_all`]; no rows, or more than one, is an error.

#### `fetch_optional`

```gossamer
pub fn fetch_optional<T: Default, D: sql::Driver>(db: &mut Db<D>, text: String, args: Vec<sql::Value>) -> Result<Option<T>, errors::Error>
```

The row the SQL `text` selects with `args` bound, or `None`; more than one is an error.

#### `count`

```gossamer
pub fn count<D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<i64, errors::Error>
```

The result of `q`, a [`query::count`].

#### `exec`

```gossamer
pub fn exec<D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<i64, errors::Error>
```

Runs an update, a delete, or another statement that returns no rows, and returns the number of rows changed.

#### `insert`

```gossamer
pub fn insert<D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<i64, errors::Error>
```

Runs an insert of one row and returns its primary key: the connection's last insert id, or the key from `RETURNING` where the dialect supports it.

#### `insert_uuid`

```gossamer
pub fn insert_uuid<D: sql::Driver>(db: &mut Db<D>, q: Query) -> Result<String, errors::Error>
```

Runs an insert of one row into a table whose key is a [`migrate::Type::UuidId`], gives the row a new UUIDv7, and returns it. If the caller keeps the id and retries the insert, the key prevents a duplicate row.

#### `atomic`

```gossamer
pub fn atomic<R, D: sql::Driver>(db: &mut Db<D>, f: Fn(&mut Db<D>) -> Result<R, errors::Error>) -> Result<R, errors::Error>
```

Runs `f` in a transaction on `db`: commits if `f` returns `Ok`, and rolls back otherwise. If a transaction is already open, `f` joins it. On a dialect without `Caps.transactions`, other connections wait for it, and a rollback cannot undo the statements already run, so `f` must be safe to run again.


## sqlx::query

Statements built value by value and rendered for each database.

### Types

#### `Arg`

```gossamer
pub trait Arg
```

A value a query can bind: the integer, float, text, bool, and byte types, an `Option` of one (`None` binds NULL), and `sql::Value` itself.

| Method | Does |
|---|---|
| `fn value(self) -> sql::Value` |  |

#### `Op`

```gossamer
pub enum Op
```

A comparison between a column and a value in a `WHERE` clause.

| Variant | Meaning |
|---|---|
| `Eq` |  |
| `Ne` |  |
| `Lt` |  |
| `Gt` |  |
| `Le` |  |
| `Ge` |  |
| `Like` |  |
| `ILike` | Case-insensitive `LIKE`, where the dialect supports it. |

#### `Cond`

```gossamer
pub enum Cond
```

One comparison, or a group of them joined by `OR`.

| Variant | Meaning |
|---|---|
| `Compare(String, Op, sql::Value)` |  |
| `Any(Vec<Cond>)` |  |

#### `Kind`

```gossamer
pub enum Kind
```

The kind of query.

| Variant | Meaning |
|---|---|
| `Select` |  |
| `Count` |  |
| `Insert` |  |
| `Update` |  |
| `Delete` |  |
| `Raw` |  |

#### `Query`

```gossamer
pub struct Query
```

A query built as a value and rendered for a dialect: a select, count, insert, update, or delete on one table, or SQL text written for one driver. Conditions are joined with `AND`.

| Method | Does |
|---|---|
| `columns(self, columns: [String]) -> Query` | The columns a select reads, in order. |
| `filter<A: Arg>(self, column: String, op: Op, value: A) -> Query` | Matches rows where `column` compares to `value` by `op`. |
| `where_eq<A: Arg>(self, column: String, value: A) -> Query` | Matches rows where `column` equals `value`. |
| `any(self, conds: Vec<Cond>) -> Query` | Matches rows that meet at least one of `conds`; the dialect must support `OR`. |
| `set<A: Arg>(self, column: String, value: A) -> Query` | The value an insert writes to `column`, or an update sets it to. |
| `order_by(self, column: String) -> Query` | Sorts by `column`, smallest first. |
| `order_by_desc(self, column: String) -> Query` | Sorts by `column`, largest first. |
| `limit(self, n: i64) -> Query` | Returns at most `n` rows. |
| `offset(self, n: i64) -> Query` | Skips the first `n` rows. |
| `id_column(self, column: String) -> Query` | The primary key column whose value an insert returns; `id` unless set. |
| `counted(self) -> Query` | A count of the rows this select matches, keeping its conditions and dropping its columns, order, limit, and offset: the total for pagination. |
| `reads(self) -> bool` | Whether the query returns rows. |
| `sql(self, dialect: Dialect) -> String` | The query's SQL for `dialect`, for a query whose shape is fixed at compile time: `const BY_ID: String = comptime { once, at compile time, and a call binds its arguments with `sqlx::fetch_one`. A query the dialect cannot render is a bug, so it panics, which in a `comptime` block fails the build. |
| `render(self, dialect: Dialect) -> Result<(String, Vec<sql::Value>), errors::Error>` | The query's SQL for `dialect` and the arguments it binds, in order. A comparison the dialect does not support is an error that names it. Bytes bind as base64 text if the dialect has no binary type. |

### Functions

#### `contains_pattern`

```gossamer
pub fn contains_pattern(text: String) -> String
```

A `LIKE` pattern that matches any text containing `text`. `%`, `_`, and `\` in `text` are escaped with `\` (LIKE's default escape character) so they match literally.

#### `select`

```gossamer
pub fn select(table: String) -> Query
```

A select of every column of `table`; `columns` limits it.

#### `count`

```gossamer
pub fn count(table: String) -> Query
```

A count of the rows of `table` that match the conditions.

#### `insert`

```gossamer
pub fn insert(table: String) -> Query
```

An insert of one row into `table`; `set` gives each column's value.

#### `update`

```gossamer
pub fn update(table: String) -> Query
```

An update of the rows of `table` that match the conditions.

#### `delete`

```gossamer
pub fn delete(table: String) -> Query
```

A delete of the rows of `table` that match the conditions.

#### `raw`

```gossamer
pub fn raw(driver: String, text: String, args: Vec<sql::Value>) -> Query
```

SQL text written for the driver `driver`, with `?` placeholders bound to `args` in order. Running it through another driver is an error.

#### `compare`

```gossamer
pub fn compare<A: Arg>(column: String, op: Op, value: A) -> Cond
```

An `OR` group of comparisons, for [`Query::any`].


## sqlx::migrate

Migrations: tables, columns, references and the steps that change a schema.

### Types

#### `Type`

```gossamer
pub enum Type
```

A column type, which each dialect maps to one of its own types.

| Variant | Meaning |
|---|---|
| `Id` | The table's primary key: a 64-bit row id assigned by the database. The default. |
| `UuidId` | The table's primary key: a UUIDv7 that sqlx generates before the insert (`sqlx::insert_uuid`). |
| `Uuid` | A UUID, stored as hyphenated text. |
| `Text` |  |
| `Bool` |  |
| `Int` | A 64-bit integer. |
| `Float` | A 64-bit float. |
| `DateTime` | A point in time, stored as RFC 3339 text. |
| `Bytes` | Bytes; stored as base64 text if the database has no binary type. |

#### `OnDelete`

```gossamer
pub enum OnDelete
```

What deleting a row does to the rows that reference it.

| Variant | Meaning |
|---|---|
| `Default` | `SetNull` for a column that can be NULL, `Restrict` for a `required` one: an optional reference is cleared, and a required reference prevents the delete. |
| `Restrict` | The delete is refused while any row references it. |
| `Cascade` | The rows that reference it are deleted too. |
| `SetNull` | The rows that reference it are kept, with the reference set to NULL. |

#### `Reference`

```gossamer
pub struct Reference
```

A column's reference to a row of `table`.

| Field | Meaning |
|---|---|
| `table: String` |  |
| `column: String = ""` | The referenced column of `table`; its primary key if empty. |
| `on_delete: OnDelete = OnDelete::Default` |  |

#### `Column`

```gossamer
pub struct Column
```

A column, in a new table or added to an existing one.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `ty: Type` |  |
| `required: bool = false` | Whether every row must have a value: `NOT NULL`. |
| `references: Option<Reference> = None` | The row of another table, or of this one, that the column references. |

| Method | Does |
|---|---|
| `required(&self) -> Column` | The column, declared `NOT NULL`. |
| `references(&self, table: String, column: String = "", on_delete: OnDelete = OnDelete::Default) -> Column` | The column, referencing a row of `table` by its primary key, or by `column` if given: `column("author_id", Type::Int).references("auth_users")`. The database refuses a value that matches no row of `table`. |
| `on_delete(&self) -> OnDelete` | What deleting a referenced row does to rows in this column, with [`OnDelete::Default`] resolved. |

#### `Step`

```gossamer
pub enum Step
```

One schema change, written once and rendered for each dialect.

| Variant | Meaning |
|---|---|
| `CreateTable(String, Vec<Column>)` | A table and its columns, created if it does not exist. |
| `DropTable(String)` |  |
| `AddColumn(String, Column)` | A column added to a table, NULL in existing rows. |
| `DropColumn(String, String)` |  |
| `CreateIndex(String, String)` | An index over one column of a table. |
| `DropIndex(String, String)` |  |
| `Unique(String, Vec<String>)` | No two rows can have the same values in these columns. |
| `DropUnique(String, Vec<String>)` |  |
| `Raw(String, String)` | SQL written for one driver, run on that driver and skipped on others, so a migration can include a version for each driver. |

#### `Migration`

```gossamer
pub struct Migration
```

Steps applied together under an id that is unique in the program, such as `"auth.0001_initial"`.

| Field | Meaning |
|---|---|
| `id: String` |  |
| `steps: Vec<Step>` |  |

### Functions

#### `column`

```gossamer
pub fn column(name: String, ty: Type) -> Column
```

A column named `name` of type `ty`.

#### `render`

```gossamer
pub fn render(step: Step, d: Dialect) -> Result<Vec<String>, errors::Error>
```

The SQL statements for `step` on `d`, in order: none for a [`Step::Raw`] written for another driver, and more than one where a UUID key needs indexes.

#### `type_name`

```gossamer
pub fn type_name(ty: Type, d: Dialect) -> String
```

The SQL type for `ty` on `d`.

#### `run`

```gossamer
pub fn run<D: sql::Driver>(db: &mut Db<D>, migrations: Vec<Migration>) -> Result<Vec<String>, errors::Error>
```

Applies each pending migration in `migrations`, in order, and returns the ids applied. A migration's steps and its record are written in one transaction. On a dialect whose rollback cannot undo changes, the steps completed before a failure remain, so every step is safe to run again.

#### `ordered`

```gossamer
pub fn ordered(migrations: Vec<Migration>) -> Result<Vec<Migration>, errors::Error>
```

`migrations` in an order they can run in: as listed, except that a migration that references or changes a table created by another runs after it, so apps can be listed in any order. Each app's migrations (the id before the first `.`) keep their order.

#### `applied`

```gossamer
pub fn applied<D: sql::Driver>(db: &mut Db<D>) -> Result<Vec<String>, errors::Error>
```

The ids of the migrations that have run on `db`.

### Constants

#### `TABLE`

```gossamer
pub const TABLE: String = "sqlx_migrations"
```

The table that records which migrations have run.
