---
title: "Tutorial 4: Forms"
description: Add a comments table in a second migration, then a comment form with validation, CSRF protection and a redirect after posting.
---

# Part 4: Forms

Visitors will comment on posts. That takes a table, a form on the post page,
and a view that checks what the visitor sent and saves it.

## A Second Migration

The posts migration has run, so the comments get a new migration.
Add it after the first in `src/blog/mod.gos`, and import `OnDelete`:

```gossamer
use {
    sqlx::migrate::{Migration, OnDelete, Step, Type, column}
    wings
}
```

```gossamer
        Migration {
            id: "blog.0002_comments"
            steps: #[
                Step::CreateTable("blog_comments", #[
                    column("id", Type::Id)
                    column("post_id", Type::Int).required().references("blog_posts", on_delete: OnDelete::Cascade)
                    column("name", Type::Text).required()
                    column("body", Type::Text).required()
                    column("created", Type::DateTime).required()
                ])
            ]
        }
```

`on_delete: OnDelete::Cascade` deletes a post's comments with it. Without it,
a required reference is `Restrict`: the database would refuse to delete a post
that has comments. Before you confirm a delete, the admin lists everything it
will remove.

```sh
wings migrate
```

```
wings: applied blog.0002_comments
```

## Routes with a Policy

A form that changes data needs protection from other sites posting to it
(cross-site request forgery). A route's **policy** declares what it needs. The
post page and the comment route both keep a session and check a CSRF token:

```gossamer
pub const COMMENT: String = "blog-comment"

/// The blog app's routes.
pub fn urls() -> Vec<urls::Route> {
    let forms = Policy { session: Some(true), csrf: Some(true) }
    #[
        urls::get("blog/", index, name: INDEX)
        urls::get_with::<PostId>("blog/{id}/", detail, name: POST, policy: forms)
        urls::post_with::<PostId>("blog/{id}/comments/", comment, name: COMMENT, policy: forms)
    ]
}
```

Add `wings::policy::Policy` and `web::{form, validate}` to the imports, and
`redirect` beside `render`:

```gossamer
use {
    std::{errors, http, time}
    sqlx
    sqlx::query
    sqlx::query::Op
    web::{form, validate}
    wings::{paginate, timezone, urls}
    wings::policy::Policy
    wings::views::{Ctx, HttpError, redirect, render}
}
```

With `csrf`, a `POST` must carry the token the site gave the page, and must
come from the site's origin. Anything else gets a 403. Each route turns on
only what it needs, and a route that turns on nothing costs nothing extra.

## The Form's Data

A form binds into a struct. A type that implements `validate::Validate`
checks the value after binding, and reports each problem by field:

```gossamer
struct NewComment {
    name: String
    body: String
}

impl validate::Validate for NewComment {
    fn validate(&self) -> Result<(), validate::Errors> {
        let mut errors = validate::Errors::new()
        if self.name.trim() == "" {
            errors.add("name", validate::FieldError::new("name", "Say who you are.", "required"))
        }
        if self.body.trim() == "" {
            errors.add("body", validate::FieldError::new("body", "Write a comment first.", "required"))
        }
        errors.into_result()
    }
}
```

## Showing the Post and Its Form

The post page now shows the comments and the form. The form is either empty,
or filled with what a visitor sent and the errors in it, so both views build
the page with one function:

```gossamer
#[derive(Default)]
struct Comment {
    name: String
    body: String
    created: String
}

struct Line {
    name: String
    body: String
    written: String
}

struct PostPage {
    title: String
    body: String
    published: String
    comments: Vec<Line>
    form: form::View
    action: String
}

fn detail(r: http::Request, input: PostId, ctx: Ctx) -> Result<http::Response, HttpError> {
    show(r, ctx, input.id, form::Form::<NewComment> {})
}

/// The post `id` with its comments, and the comment form as `typed` left it.
fn show(r: http::Request, ctx: Ctx, id: i64, typed: form::Form<NewComment>) -> Result<http::Response, HttpError> {
    let mut db = ctx.db()?
    let post = sqlx::optional::<Post>(&mut db, published()?.where_eq("id", id))?.ok_or(HttpError::not_found())?
    let mut comments = #[]
    for c in sqlx::all::<Comment>(&mut db, query::select("blog_comments").where_eq("post_id", id).order_by("created"))? {
        comments.push(Line { name: c.name, body: c.body, written: shown(ctx, r, c.created)? })
    }
    render::<PostPage>(ctx, "blog/post.html", PostPage {
        title: post.title
        body: post.body
        published: shown(ctx, r, post.published.unwrap_or(""))?
        comments
        form: typed.view()
        action: ctx.reverse(COMMENT, [("id", f"{id}")])?
    })
}
```

`typed.view()` is the form as a template reads it: `.form.values.name` is
what the visitor typed in `name`, and `.form.errors.name` what was wrong with it. Both
are empty for a new form.

## Handling the Post

```gossamer
fn comment(r: http::Request, input: PostId, ctx: Ctx) -> Result<http::Response, HttpError> {
    let typed = form::bind_valid::<NewComment>(r)
    let Some(new) = typed.value.filter(|_| typed.is_valid()) else {
        return show(r, ctx, input.id, typed)
    }
    let mut db = ctx.db()?
    sqlx::optional::<Post>(&mut db, published()?.where_eq("id", input.id))?.ok_or(HttpError::not_found())?
    sqlx::insert(&mut db, query::insert("blog_comments")
        .set("post_id", input.id).set("name", new.name.trim()).set("body", new.body.trim()).set("created", now()?))?
    redirect(ctx.reverse(POST, [("id", f"{input.id}")])? + "#comments")
}
```

1. `form::bind_valid` reads the form fields into a `NewComment`, converting
   each to its field's type, then runs `validate`.
2. If anything is wrong, the view shows the post page again with what the
   visitor typed and what was wrong.
3. Otherwise the view checks the post is published, saves the comment, and
   responds with `redirect`, a `303 See Other` to the post. Redirecting after a
   successful post stops a reload from posting the form twice.

## The Template

Replace `src/blog/templates/blog/post.html`:

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}
<article>
  <h1>{{.title}}</h1>
  <p class="meta">Published {{.published}}</p>
  <p>{{.body}}</p>
</article>
<section id="comments">
  <h2>Comments</h2>
  {{range .comments}}
  <div class="comment">
    <p><strong>{{.name}}</strong> <time>{{.written}}</time></p>
    <p>{{.body}}</p>
  </div>
  {{else}}
  <p>No comments yet.</p>
  {{end}}
  <form method="post" action="{{.action}}">
    <input type="hidden" name="{{.csrf_field}}" value="{{.csrf_token}}">
    <p><label>Name <input name="name" value="{{.form.values.name}}"></label> <span class="error">{{.form.errors.name}}</span></p>
    <p><label>Comment <textarea name="body">{{.form.values.body}}</textarea></label> <span class="error">{{.form.errors.body}}</span></p>
    <button>Post comment</button>
  </form>
</section>
{{end}}
```

A page whose route checks CSRF gets `.csrf_field` and `.csrf_token`, and the
hidden field sends the token back. `{{range}} ... {{else}} ... {{end}}` shows
the `else` part for an empty list.

Run the site, open a post, and leave a comment. Then send the form with an
empty comment: the page comes back with your name still in its field and
"Write a comment first." beside the comment box.

[Part 5](part5.md) turns these checks into tests.
