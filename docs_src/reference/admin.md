---
title: "wings::admin - Gossamer Wings"
description: "Reference for wings::admin: the admin site and how it shows each table."
---

# wings::admin

The admin site ([The admin site](../topics/admin.md)).

## Types

### `Record`

```gossamer
pub type Record = Map<String, sql::Value>
```

A row as the admin reads and writes it: each column's value, by name.

### `Check`

```gossamer
pub type Check = Fn(Ctx, Record) -> Map<String, String>
```

Checks a row before it is saved, the way the app would. Returns the problems with each column by name, and with the whole row under `""`. An empty map means the row is valid.

### `RowAccess`

```gossamer
pub type RowAccess = Fn(Ctx, String, Record) -> bool
```

Whether the user may perform an action (`"view"`, `"change"` or `"delete"`) on one row their table permissions already allow. It can only restrict what the permissions allow.

### `Action`

```gossamer
pub struct Action
```

An action staff can run on the rows they select in a table's list. `run` gets the rows and returns a message for the user.

| Field | Meaning |
|---|---|
| `name: String` | The name the form sends and the admin log records. |
| `label: String` |  |
| `permission: String = "change"` | The table permission it needs: `admin.<table>.<permission>`, or `<permission>_own` for a row the user can only act on as its owner. |
| `run: Fn(Ctx, Vec<Record>) -> Result<String, HttpError>` |  |

### `Display`

```gossamer
pub struct Display
```

How the admin shows one table. Every part is optional.

| Field | Meaning |
|---|---|
| `table: String` |  |
| `label: String = ""` | The name shown on pages; the table's name by default. |
| `title: String = ""` | The column used as a row's title in links, pickers, and delete pages; the first text column by default. |
| `list: Vec<String> = #[]` | The columns shown in the list, in order; every column by default. |
| `search: Vec<String> = #[]` | Text columns to search; with none, the list has no search box. |
| `filters: Vec<String> = #[]` | Columns the list can be filtered by: yes or no for a `Bool`, a row of the referenced table for a reference, a range for a number or a time, and an exact value for anything else. |
| `readonly: Vec<String> = #[]` | Columns shown in the form but not editable. |
| `hidden: Vec<String> = #[]` | Columns the admin does not show. |
| `ordering: String = ""` | The column to sort the list by, with a leading `-` for descending (`"-published"`); newest first by default. |
| `per_page: i64 = 50` |  |
| `check: Option<Check> = None` | The app's checks on a row before it is saved, in addition to the admin's checks of each column's type and whether it is required. |
| `actions: Vec<Action> = #[]` | Actions staff can run on selected rows, in addition to deleting them. |
| `owner: String = ""` | The column holding the id of the `wings::auth` user who owns a row, used by the `_own` permissions. |
| `row_access: Option<RowAccess> = None` | A per-row check, for access rules the permissions cannot express. |

### `Table`

```gossamer
pub struct Table
```

A table as defined by the apps' migrations.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `app: String` | The app whose migration created it: the part of the migration's id before the first `.`. |
| `columns: Vec<Column>` |  |
| `uniques: Vec<Vec<String>>` | Each set of columns that must be unique across rows. |

| Method | Does |
|---|---|
| `key(&self) -> Option<Column>` | The primary key column, if the table has one. |

### `Words`

```gossamer
pub struct Words
```

The words the admin's pages use, in one language.

## Functions

### `schema`

```gossamer
pub fn schema(migrations: Vec<Migration>) -> Vec<Table>
```

The tables that result from applying `migrations` in order. Raw SQL steps for a single driver (`Step::Raw`) are ignored.

### `migrations`

```gossamer
pub fn migrations() -> Vec<Migration>
```

The admin's table: its change log.

### `words`

```gossamer
pub fn words() -> Result<i18n::Catalogs<Words>, errors::Error>
```

The admin's text in each language it is translated into, English first.

### `app`

```gossamer
pub fn app(prefix: String = "admin/", tables: Vec<Display> = #[], hide: Vec<String> = #[]) -> App
```

The admin site under `prefix`, showing the apps' tables except those in `hide`, each as its `Display` in `tables` describes. Also add `wings::auth::app()`, since the admin needs its users. The pages use each language in `[i18n] locales` that the admin is translated into, and English otherwise.

## Constants

### `LOG`

```gossamer
pub const LOG: String = "admin_log"
```

The table that records each change made through the admin.

### `HIDDEN_TABLES`

```gossamer
pub const HIDDEN_TABLES: [String; 8] = [ "sqlx_migrations", "wings_sessions", "wings_media_parts", "auth_tokens", "auth_failures", "auth_memberships", "auth_grants", LOG ]
```

Tables the admin hides: internal tables nobody edits by hand, and the memberships and grants that the user and group pages edit. A `Display` for one of them shows it anyway.
