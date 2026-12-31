---
title: Overview
description: A quick look at what a Gossamer Wings site is made of - tables, queries, routes, views, templates and the admin - before the tutorial builds one.
---

# Wings at a Glance

The main parts of a Wings site, a few lines each. The
[tutorial](tutorial/index.md) builds one step by step, and the
[topic guides](topics/index.md) cover each part in full.

## Declare Your Tables

The same migration runs on terndb (the
embedded database) and on PostgreSQL:

```gossamer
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
```

`wings migrate` applies the migrations that have not run yet.

## Query It

Rows decode into structs by column name. The query builder binds every value,
so user input never becomes SQL:

```gossamer
#[derive(Default)]
struct Post {
    id: i64
    title: String
    body: String
    published: Option<String>
}

let mut db = ctx.db()?
let recent = sqlx::all::<Post>(&mut db, query::select("blog_posts").order_by_desc("published").limit(5))?
let id = sqlx::insert(&mut db, query::insert("blog_posts").set("title", "Hello").set("body", "..."))?
```

## Map URLs to Views

A route has a pattern, a view, and a name:

```gossamer
pub fn urls() -> Vec<urls::Route> {
    #[
        urls::get("blog/", index, name: INDEX)
        urls::get_with::<PostId>("blog/{id}/", detail, name: POST)
    ]
}
```

`get_with::<PostId>` fills a `PostId` struct from the request before the view
runs. If `{id}` is not a number, the request gets a 400 that names the field,
and the view never runs.

## Write Views

A view takes the request and a context, and returns a response or an error:

```gossamer
fn detail(r: http::Request, input: PostId, ctx: Ctx) -> Result<http::Response, HttpError> {
    let mut db = ctx.db()?
    let post = sqlx::optional::<Post>(&mut db, query::select("blog_posts").where_eq("id", input.id))?
        .ok_or(HttpError::not_found())?
    render::<PostPage>(ctx, "blog/post.html", PostPage { title: post.title, body: post.body })
}
```

## Design Templates

Go template syntax, escaped by context, with base pages:

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}
<article>
  <h1>{{.title}}</h1>
  <p>{{.body}}</p>
</article>
{{end}}
```

## Get an Admin Site

Staff browse and edit every table, with search, filters, actions, history and
permissions:

```gossamer
wings::main(#[pages::app(), auth::app(), blog::app(), admin::app()])
```

## Also Included

Users and permissions, sessions, CSRF protection, forms with
validation, mail, uploads, a cache, translations, time zones, pagination, feeds,
sitemaps, OpenAPI documents, WebSockets, a test client, and tools for coding
agents. A site builds into one native program.

[Start the tutorial](tutorial/index.md){ .md-button .md-button--primary }
