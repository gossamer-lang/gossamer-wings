---
title: "Tutorial 3: Views and templates - Gossamer Wings"
description: Read rows into structs, list published posts a page at a time, show one post by its id, and write the templates that render them.
---

# Part 3: Views and Templates

The blog needs two pages: an index of published posts, newest first, and a
page for each post. A draft must not show on either.

## Routes

Replace `src/blog/views.gos`, starting with the imports and routes:

```gossamer
use {
    std::{errors, http, time}
    sqlx
    sqlx::query
    sqlx::query::Op
    wings::{paginate, timezone, urls}
    wings::views::{Ctx, HttpError, render}
}

pub const INDEX: String = "blog-index"
pub const POST: String = "blog-post"

/// How many posts a page of the index lists.
const PER_PAGE: i64 = 10

/// The blog app's routes.
pub fn urls() -> Vec<urls::Route> {
    #[
        urls::get("blog/", index, name: INDEX)
        urls::get_with::<PostId>("blog/{id}/", detail, name: POST)
    ]
}
```

`{id}` in a pattern captures one segment of the path. `get_with::<PostId>`
gives the view a `PostId`, filled from the request before the view runs:

```gossamer
struct PostId {
    id: i64
}
```

The `id` field takes the `{id}` capture. A request for `/blog/abc/` gets a
400 that names the field, and the view never runs. Fields can
also come from the query string and from a form or JSON body; a field with a
default may be left out. [URLs and routing](../topics/urls.md#typed-input)
has the details.

## Rows as Structs

A row decodes into a struct that derives `Default`. Each field reads the
column with the same name, and columns without a field are ignored. A column
that may be NULL is an `Option`:

```gossamer
#[derive(Default)]
struct Post {
    id: i64
    title: String
    body: String
    published: Option<String>
}
```

A `DateTime` column reads as RFC 3339 text. Three small helpers handle times:

```gossamer
/// The current time, in the format the database stores.
fn now() -> Result<String, errors::Error> {
    time::Time::now().utc().format_rfc3339()
}

/// The posts visitors may read: those published by now.
fn published() -> Result<query::Query, errors::Error> {
    Ok(query::select("blog_posts").filter("published", Op::Le, now()?))
}

/// A stored time, as `r`'s visitor reads it.
fn shown(ctx: Ctx, r: http::Request, stored: String) -> Result<String, errors::Error> {
    timezone::show(ctx, r, time::Time::parse_rfc3339(stored)?, "%d %B %Y, %H:%M")
}
```

`published()` returns a query that selects the posts whose publication time
has passed. A draft's `published` is NULL, and a comparison with NULL is never
true, so drafts are left out. Each view can narrow the query further. `timezone::show` writes a time in the site's zone, `[time] zone` in
`settings.toml`, or in a zone the visitor chose.

## The Index

```gossamer
struct Summary {
    title: String
    url: String
    published: String
}

struct IndexPage {
    posts: paginate::Page<Summary>
}

fn index(r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let mut db = ctx.db()?
    let page = paginate::query::<Post>(&mut db, published()?.order_by_desc("published"), paginate::number(r), PER_PAGE)?
    let mut summaries = #[]
    for post in page.items {
        summaries.push(Summary {
            title: post.title
            url: ctx.reverse(POST, [("id", f"{post.id}")])?
            published: shown(ctx, r, post.published.unwrap_or(""))?
        })
    }
    let posts = paginate::page::<Summary>(summaries, page.count, page.number, page.per_page)
    render::<IndexPage>(ctx, "blog/index.html", IndexPage { posts })
}
```

- `ctx.db()` takes a connection from the site's pool. It goes back when the
  view returns.
- `paginate::query` counts the rows the query matches, then reads one page of
  them. `paginate::number(r)` reads `?page=` from the request, and a number
  past the end shows the last page.
- `paginate::page` builds the same page around the summaries the template
  shows, with links to the other pages.
- `ctx.reverse(POST, [("id", ...)])` builds a post's URL from the route's name,
  filling in the capture.
- `?` passes an error up. A database error becomes a 500, which in
  development mode shows what failed and where.

The view works out everything the page shows. The template only reads fields.

## The Post Page

```gossamer
struct PostPage {
    title: String
    body: String
    published: String
}

fn detail(r: http::Request, input: PostId, ctx: Ctx) -> Result<http::Response, HttpError> {
    let mut db = ctx.db()?
    let post = sqlx::optional::<Post>(&mut db, published()?.where_eq("id", input.id))?.ok_or(HttpError::not_found())?
    render::<PostPage>(ctx, "blog/post.html", PostPage {
        title: post.title
        body: post.body
        published: shown(ctx, r, post.published.unwrap_or(""))?
    })
}
```

`sqlx::optional` returns the row a query selects, or `None` if there is none.
A draft, or an id with no post, becomes a 404.

## Templates

Wings looks for a template in each app's `templates` folder first, then in
the project's `templates` folder. Naming the blog's templates `blog/...`
keeps them separate from another app's `index.html`.

`src/blog/templates/blog/index.html`:

```html
{{/* extends "base.html" */}}
{{define "title"}}Blog{{end}}
{{define "content"}}
<h1>Blog</h1>
{{if .posts.items}}
<ul class="posts">
  {{range .posts.items}}<li><a href="{{.url}}">{{.title}}</a> <time>{{.published}}</time></li>{{end}}
</ul>
{{else}}
<p>No posts yet.</p>
{{end}}
{{if or .posts.has_previous .posts.has_next}}
<nav class="pages">
  {{if .posts.has_previous}}<a href="?page={{.posts.previous}}">Newer</a>{{end}}
  {{range .posts.links}}{{if .gap}}...{{else if .current}}<strong>{{.number}}</strong>{{else}}<a href="?page={{.number}}">{{.number}}</a>{{end}} {{end}}
  {{if .posts.has_next}}<a href="?page={{.posts.next}}">Older</a>{{end}}
</nav>
{{end}}
{{end}}
```

`{{range}}` loops over a list, and inside it `.` is the current item. `{{if}}`
takes the first branch when the value is not empty. Everything a template
writes is escaped for where it appears, so a title with `<` in it shows as
text.

`src/blog/templates/blog/post.html`:

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}
<article>
  <h1>{{.title}}</h1>
  <p class="meta">Published {{.published}}</p>
  <p>{{.body}}</p>
</article>
{{end}}
```

Run the site and open <http://127.0.0.1:8000/blog/>. The posts you published
in the admin are listed, newest first, and the draft is not. Open a draft's
address by its id, and you get a 404.

## Error Pages

In development mode a 404 shows the routes the path was tried against. With
`debug = false`, Wings renders `templates/errors/404.html`, which `wings new`
wrote. Other error pages, such as `errors/500.html` and `errors/403.html`,
work the same way.

[Part 4](part4.md) lets visitors comment.
