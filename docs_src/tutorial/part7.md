---
title: "Tutorial 7: Shaping the admin - Gossamer Wings"
description: Tell the Gossamer Wings admin which columns to list, search and filter, add the app's checks of a row, an action that publishes posts, and per-row permissions.
---

# Part 7: Shaping the Admin

By default, the admin knows only what the migrations tell it. A `Display`
for a table adds more: what to call the table, which columns to list, what to
search and filter by, what to check before a row is saved, and what staff can
do to many rows at once.

## Display the Blog's Tables

Add to `src/blog/mod.gos`, and import `wings::admin`:

```gossamer
/// How the admin shows the blog's tables.
pub fn admin() -> Vec<admin::Display> {
    #[
        admin::Display {
            table: "blog_posts"
            label: "Posts"
            title: "title"
            list: #["title", "author_id", "published"]
            search: #["title", "body"]
            filters: #["author_id", "published"]
            ordering: "-published"
            owner: "author_id"
            check: Some(admin_checks::post)
            actions: #[admin::Action { name: "publish", label: "Publish now", run: admin_checks::publish }]
        }
        admin::Display {
            table: "blog_comments"
            label: "Comments"
            title: "name"
            list: #["name", "post_id", "created"]
            search: #["name", "body"]
            filters: #["post_id", "created"]
        }
    ]
}
```

and pass it to the admin in `src/main.gos`:

```gossamer
wings::main(#[pages::app(), auth::app(), blog::app(), admin::app(tables: blog::admin())])
```

What each field does:

- `label` is the table's name on the admin's pages.
- `title` is the column used as a row's name: in links, in the picker of a
  column that refers to it, and on delete pages. A comment's post is now picked by
  its title, not its id.
- `list` is the columns the list shows. `ordering` sorts it, `-` first for
  newest first.
- `search` adds a search box that looks in those text columns, matching
  without regard to case.
- `filters` narrows the list: a reference by the row it points to, a time by today,
  the past seven days, this month, this year, or any range.
- `owner` is the column that points at a row's user, for the `_own`
  permissions below. When someone who can't change every post adds one, the
  admin sets `author_id` to their id.

## The App's Checks

The admin already checks each column's type and whether it is required. An
app adds its rules with `check`, which returns the problems with each column.
Write `src/blog/admin_checks.gos`:

```gossamer
use {
    std::{database::sql, time}
    sqlx
    sqlx::query
    wings::admin
    wings::views::{Ctx, HttpError}
}

/// Refuses a post whose title is longer than a line, or whose body is too short to read.
pub fn post(_ctx: Ctx, row: admin::Record) -> Map<String, String> {
    let mut problems: Map<String, String> = {}
    if let Some(sql::Value::Text(title)) = row.get("title") && title.len() > 120 {
        problems["title"] = "Keep a title under 120 characters."
    }
    if let Some(sql::Value::Text(body)) = row.get("body") && body.trim().len() < 20 {
        problems["body"] = "Write at least 20 characters."
    }
    problems
}
```

A `Record` is the row about to be saved, with each column's value by name. An
empty map lets the save go ahead. A problem with the whole row goes under `""`.

## An Action

The list has a check box on each row. Staff pick rows, then an action: either
delete them, after a page listing what the delete removes, or one of the
table's `actions`. Add to `admin_checks.gos`:

```gossamer
/// Publishes the picked posts as of now.
pub fn publish(ctx: Ctx, rows: Vec<admin::Record>) -> Result<String, HttpError> {
    let now = time::Time::now().utc().format_rfc3339()?
    let mut db = ctx.db()?
    for row in rows {
        let id = row.get("id").unwrap_or(sql::Value::Null)
        sqlx::exec(&mut db, query::update("blog_posts").set("published", now).where_eq("id", id))?
    }
    Ok(f"Published {rows.len()} posts.")
}
```

The action returns a message, which the admin shows above the list. The
action is recorded in the admin's log like any other change.

## Permissions

Every admin page needs a signed-in staff user. Each table then needs a
permission per action: `admin.blog_posts.view`, `.add`, `.change` and
`.delete`. A superuser has them all. An action needs `change` unless it names
another permission.

A table with an `owner` also takes `admin.blog_posts.view_own`,
`.change_own` and `.delete_own`, which cover only the user's own rows. To let
writers manage the posts they wrote and no one else's:

1. In the admin, open **auth_groups** and add a group named `writers`.
2. On the group's page, tick `admin.blog_posts.view_own`,
   `admin.blog_posts.add`, `admin.blog_posts.change_own` and
   `admin.blog_posts.delete_own`.
3. Add a user, tick **is_staff**, and put them in `writers`.

Signed in as that user, the admin lists only their posts.

## Test It

Add a test to `tests/blog.gos`, and list the admin with the blog's display in
`site()`: `admin::app(tables: blog::admin())`.

```gossamer
#[test]
fn staff_publish_a_draft_from_the_admin() -> Result<(), errors::Error> {
    let mut c = site()?
    let mut db = c.db()?
    auth::create_user(&mut db, "editor", "editor@example.com", "correct horse battery", is_superuser: true, is_staff: true)?
    c.get("/accounts/login/")
    assert_eq(c.post("/accounts/login/", #[("login", "editor"), ("password", "correct horse battery")]).status, 303)
    let done = c.post("/admin/blog_posts/", #[("action", "publish"), ("ids", "2")])
    assert_eq(done.status, 303)
    assert(c.get("/blog/").body.contains("Not yet"))
    Ok(())
}
```

[The admin site](../topics/admin.md) lists every `Display` field, per-row
rules, file columns, the log and the admin's languages.

[Part 8](part8.md) ships the blog.
