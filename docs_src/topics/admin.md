---
title: The admin site - Gossamer Wings
description: The Gossamer Wings admin site - tables read from migrations, lists with search and filters, forms, references, delete previews, actions, checks, per-row permissions, file columns, history and languages.
---

# The Admin Site

The admin lets staff browse and edit the site's tables. It reads column
types, required columns and references from the apps' migrations, so tables
show up with no extra code.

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
- **A delete page** that lists everything a delete will remove before you
  confirm.
- **A history** of each row: who changed what, and when.

Errors, such as an empty required column, a duplicate unique value or a
reference to a missing row, are shown on their field. Times are shown and
entered in the user's [time zone](timezones.md).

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
| `check` | The app's checks on a row before it is saved |
| `actions` | What staff can do to the rows they select |
| `owner` | The column with the id of the user who owns a row |
| `row_access` | A rule for each row and action, narrowing what the permissions allow |

`hide: #["table"]` leaves tables out. Bookkeeping tables are hidden already
(migrations, sessions, sign-in tokens, failed sign-ins, upload parts, the
admin log, and the memberships and grants the user and group pages edit); a
`Display` for one shows it anyway.

## References

A reference column gets a picker of the other table's rows, labelled by its
`title` column, and the list links to the referenced row. A row's page lists
the rows in other tables that point at it.

Before a delete, the page shows its effects, following each reference's
`on_delete` ([Migrations](migrations.md#references)): rows a cascade deletes,
references it clears, and rows that block it.

## The App's Checks

The admin checks each column's type and whether it is required. `check` adds
the app's rules, returning a message per column, or under `""` for the whole
row:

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

A `Record` is the row as it would be saved, with each column's value by name.
An empty map lets the save go ahead.

## Actions

The list's check boxes pick rows. Staff then either delete them, after a page
listing what the delete removes, or run one of the table's actions:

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

The action's message is shown above the list and recorded in the log. An
action needs the table's `change` permission unless `permission` names
another. A selection with a row the user may not act on gets a 403.

## Permissions

Every admin page needs a signed-in staff user. Each table then needs a
permission per action:

| Permission | Lets a user |
|---|---|
| `admin.<table>.view` | See the table's list and rows |
| `admin.<table>.add` | Add rows |
| `admin.<table>.change` | Change rows, and run actions |
| `admin.<table>.delete` | Delete rows |

A superuser has them all. A table with an `owner` also has `view_own`,
`change_own` and `delete_own`, which cover only the user's own rows. When a
user who can't change every row adds one, the admin makes them its owner.

`row_access` narrows access further, row by row, for rules permissions can't
express:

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
- a user's page has check boxes for their groups and permissions;
- a group's page has check boxes for its permissions and members.

The permissions listed are all those the admin and the site's routes use.

## Files

A `Bytes` column takes a file upload on the form, and shows a download link.
The file's type is detected from its content.

## The Log

Every change made in the admin is recorded in `admin_log`: who, when, which
row, and what changed. The index shows the latest changes, and each row has a
history page.

## Languages

The admin is translated into English, German, French and Spanish. It uses
the ones `[i18n] locales` lists, chosen as for the rest of the site
([Languages](i18n.md)), and falls back to English.

## Changing Its Look

The pages use the templates `admin/base.html`, `admin/index.html`,
`admin/list.html`, `admin/form.html`, `admin/delete.html`,
`admin/history.html` and `admin/password.html`. Write one of the same name in
the project's `templates` folder to replace it
([Change the admin's look](../howto/admin-templates.md)).
