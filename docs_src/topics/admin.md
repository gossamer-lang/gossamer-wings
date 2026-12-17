---
title: The admin site - Gossamer Wings
description: The Gossamer Wings admin site - tables read from migrations, lists with search and filters, forms, references, deletes that say what they take, actions, the app's checks, per-row permissions, file columns, history and languages.
---

# The Admin Site

The admin lets staff read and change the site's tables in a browser. It learns
the tables from the apps' migrations: each column's type, which are required,
and what each reference points at. A table needs nothing more to appear.

```gossamer
wings::main(#[auth::app(), blog::app(), admin::app()])
```

The admin needs `wings::auth` for its users. Its pages are under `admin/`;
`admin::app(prefix: "staff/")` moves them.

## What It Shows

- **The index** lists the tables the user may see, and the latest changes.
- **A list** of each table, with search, filters, sorting and pages. Check
  boxes pick rows for an action.
- **A form** to add or change a row, with a field for each column's type: a
  check box for a `Bool`, a date and time in the user's zone for a
  `DateTime`, a picker for a reference, a file upload for `Bytes`.
- **A delete page** that says what the delete takes with it before it asks.
- **A history** of each row: who changed what, and when.

A required column left empty, a value a unique constraint refuses, and a
reference to a row that is not there are each named on their field. Times are
shown and read in the user's [time zone](timezones.md).

## Choosing What to Show

Pass a `Display` per table that needs more than the defaults:

```gossamer
admin::app(tables: #[
    admin::Display {
        table: "blog_posts"
        label: "Posts"
        title: "title"
        list: #["title", "author_id", "published"]
        search: #["title", "body"]
        filters: #["author_id", "published"]
        readonly: #["created"]
        ordering: "-published"
        per_page: 25
    }
])
```

| `Display` field | Effect |
|---|---|
| `table` | The table it describes |
| `label` | The name pages show; the table's name otherwise |
| `title` | The column used as a row's name in links, pickers and delete pages; the first text column otherwise |
| `list` | The columns the list shows, in order; every column otherwise |
| `search` | Text columns a search looks in, ignoring case; no search box if unset |
| `filters` | Columns the list can be narrowed by: yes or no for a `Bool`, a row for a reference, a span for a number, dates for a `DateTime` (today, the past 7 days, this month, this year, or any range), an exact value otherwise |
| `readonly` | Columns shown on the form but never changed through it |
| `hidden` | Columns the admin does not show |
| `ordering` | The column the list is sorted by, `-` first for largest first; newest first otherwise |
| `per_page` | Rows a page of the list shows (50) |
| `check` | The app's checks of a row before it is saved |
| `actions` | What staff can do to the rows they select |
| `owner` | The column with the id of the user a row belongs to |
| `row_access` | A rule for each row and action, narrowing what the permissions allow |

`hide: #["table"]` leaves tables out. The admin already leaves out
bookkeeping tables: migrations, sessions, sign-in tokens, failed sign-ins,
upload parts, its log, and the memberships and grants that the user and group
pages edit. A `Display` naming one shows it after all.

## References

A column that refers to another table is picked from that table's rows, by
the referred table's `title` column, and the list shows that title linked to
the row. A row's page lists the rows of other tables that refer to it.

Before a delete, the page says what else goes, as each reference's
`on_delete` says ([Migrations](migrations.md#references)): the rows a cascade
deletes, the references it clears, and the rows that keep the delete from
happening.

## The App's Checks

The admin checks each column's type and whether it is required. `check` adds
the app's rules, returning a message per column, or under `""` for the row as
a whole:

```gossamer
fn post(ctx: Ctx, row: admin::Record) -> Map<String, String> {
    let mut problems: Map<String, String> = {}
    if let Some(sql::Value::Text(t)) = row.get("title") && t.contains("spam") {
        problems["title"] = "No spam in titles."
    }
    problems
}

admin::Display { table: "blog_posts", check: Some(post) }
```

A `Record` is the row as it would be saved, each column's value by name. An
empty map lets the save go ahead.

## Actions

The list's check boxes pick rows. Staff then delete them, after one page that
says what that comes to, or run one of the table's actions:

```gossamer
fn publish(ctx: Ctx, rows: Vec<admin::Record>) -> Result<String, HttpError> {
    let mut db = ctx.db()?
    for row in rows {
        sqlx::exec(&mut db, query::update("blog_posts").set("published", now()?).where_eq("id", row.get("id").unwrap_or(sql::Value::Null)))?
    }
    Ok(f"Published {rows.len()} posts.")
}

admin::Display {
    table: "blog_posts"
    actions: #[admin::Action { name: "publish", label: "Publish now", run: publish }]
}
```

The action returns a message for the user, shown above the list, and is
written to the log. It needs the table's `change` permission unless it names
another in `permission`. A selection that includes a row the user may not act
on is refused with a 403.

## Permissions

Every admin page needs a signed-in staff user. Each table then needs a
permission per action:

| Permission | Lets a user |
|---|---|
| `admin.<table>.view` | See the table's list and rows |
| `admin.<table>.add` | Add rows |
| `admin.<table>.change` | Change rows, and run actions |
| `admin.<table>.delete` | Delete rows |

A superuser holds them all. A table with an `owner` also takes `view_own`,
`change_own` and `delete_own`, which reach only the rows whose owner column
holds the user's id. When someone without `change` over every row adds one,
the admin fills in its owner with their id.

`row_access` narrows further, row by row, for access permissions cannot say:

```gossamer
fn unlocked(ctx: Ctx, action: String, row: admin::Record) -> bool {
    action == "view" || row.get("locked") != Some(sql::Value::Bool(true))
}

admin::Display { table: "blog_posts", row_access: Some(unlocked) }
```

## Users and Groups

The admin shows `auth_users` and `auth_groups` with pages made for them:

- a user is added with a password, which is hashed, and has a page to set a
  new one; password hashes and API key digests are never shown;
- a user's page ticks their groups and their permissions;
- a group's page ticks its permissions and its members.

The permissions offered are every permission the admin and the site's routes
name.

## Files

A `Bytes` column takes a file upload on the form, and shows a link that
downloads what it holds, with its type read from its bytes.

## The Log

Each change made through the admin is written to `admin_log`: who, when, which
table and row, and what changed. The index lists the latest; a row's history
page lists the row's.

## Languages

The admin's pages are in English, German, French and Spanish. It uses
whichever of those `[i18n] locales` lists, chosen the same way as for the rest
of the site ([Languages](i18n.md)), and English otherwise.

## Changing Its Look

The pages use the templates `admin/base.html`, `admin/index.html`,
`admin/list.html`, `admin/form.html`, `admin/delete.html`,
`admin/history.html` and `admin/password.html`. Write one of the same name in
the project's `templates` folder to replace it
([Change the admin's look](../howto/admin-templates.md)).
