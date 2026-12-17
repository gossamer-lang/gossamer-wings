---
title: "Tutorial 2: Data and the admin - Gossamer Wings"
description: Declare a table in a migration, apply it, create a superuser, and add posts in the Gossamer Wings admin site.
---

# Part 2: Data and the Admin

## The Database

A site opens a database only when an app stores data. By default it is
**terndb**, an embedded database that stores its files in the folder `data`
and needs nothing else installed. To use PostgreSQL instead, see
[Use PostgreSQL](../howto/postgresql.md). Everything in this tutorial works on
both.

## Declare the Posts Table

Tables are declared in **migrations**. Each migration is a list of steps with
an id unique across the project, and runs once. Open `src/blog/mod.gos` and
declare the posts:

```gossamer
use {
    sqlx::migrate::{Migration, Step, Type, column}
    wings
}

/// The blog app: its routes, migrations, templates, and static files.
pub fn app() -> wings::App {
    wings::App {
        name: "blog"
        urls: views::urls()
        migrations: migrations()
        templates: "src/blog/templates"
        statics: "src/blog/static"
    }
}

/// The blog app's tables, one migration per change, in order.
pub fn migrations() -> Vec<Migration> {
    #[
        Migration {
            id: "blog.0001_posts"
            steps: #[
                Step::CreateTable("blog_posts", #[
                    column("id", Type::Id)
                    column("title", Type::Text).required()
                    column("body", Type::Text).required()
                    column("published", Type::DateTime)
                    column("author_id", Type::Int).references("auth_users")
                ])
            ]
        }
    ]
}
```

Each column has a name and a type:

| Type | Stores |
|---|---|
| `Type::Id` | The primary key: a 64-bit id the database gives each new row |
| `Type::Text` | Text |
| `Type::Int`, `Type::Float` | A 64-bit integer, a 64-bit float |
| `Type::Bool` | Yes or no |
| `Type::DateTime` | An instant, kept as RFC 3339 text in UTC |
| `Type::Bytes` | Bytes, such as an image |
| `Type::Uuid`, `Type::UuidId` | A UUID; a UUIDv7 primary key |

`.required()` makes a column `NOT NULL`. `published` may be empty: a post with
no publication time is a draft. `.references("auth_users")` makes `author_id`
point at a user, and the database refuses an id that matches no user. When a
user is deleted, a reference that may be empty is cleared, so their posts
stay.

The table is named `blog_posts`, after the app. Prefixing tables with the app
name keeps two apps from clashing over a table name.

## Users and the Admin

`auth_users` belongs to `wings::auth`, the app that manages users, groups and
permissions. The admin site needs it too. List both in `src/main.gos`:

```gossamer
use {blog, pages, wings, wings::{admin, auth}}

fn main() {
    wings::main(#[pages::app(), auth::app(), blog::app(), admin::app()])
}
```

Apps may be listed in any order. A migration that refers to a table runs after
the migration that creates it.

## Apply the Migrations

```sh
wings migrate
```

```
wings: applied auth.0001_initial
wings: applied blog.0001_posts
wings: applied admin.0001_initial
```

Wings records each migration it applies in the table `sqlx_migrations`, so the
next `wings migrate` applies only new ones. Each migration runs in a
transaction, so if one step fails, the whole migration is rolled back.

!!! warning "Never edit a migration that has run"
    Once a migration has run anywhere, leave it as it is. To change a table,
    add a new migration. [Part 4](part4.md) does that.

## Create a Superuser

A superuser has every permission:

```sh
wings createsuperuser
```

```
Username: admin
Email: admin@example.com
Password:
wings: created superuser admin (id 1)
```

A password needs at least ten characters (`[auth] password_min_len`).

## Use the Admin

Run the site, open <http://127.0.0.1:8000/admin/>, and sign in. The admin
lists every table the apps' migrations declare, apart from bookkeeping tables
such as sessions and migrations. Open **blog_posts** and add a post:

- **title** and **body** are required, so the form shows an error if either is
  empty.
- **published** takes a date and time in your time zone. Set it to now to
  publish the post, or leave it empty for a draft.
- **author_id** is picked from the users.

Add two or three posts, and leave one as a draft. The admin keeps a history of
each row: who changed what, and when.

## What the Admin Knows

The admin read everything it shows from the migration: each column's type,
which ones are required, and what `author_id` refers to. You wrote no admin
code. [Part 7](part7.md) tells it more: which columns to list, what to search,
and an action that publishes posts.

[Part 3](part3.md) shows the posts to visitors.
