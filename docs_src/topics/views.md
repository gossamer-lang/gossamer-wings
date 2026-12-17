---
title: Views - Gossamer Wings
description: Gossamer Wings views - the request context, building responses, rendering pages, redirects, JSON, errors and error pages.
---

# Views

A view takes the request and a context, and returns a response or an
`HttpError`:

```gossamer
fn index(r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let mut db = ctx.db()?
    let posts = sqlx::all::<Post>(&mut db, query::select("blog_posts").order_by_desc("id"))?
    render::<Index>(ctx, "blog/index.html", Index { posts: links(ctx, posts)? })
}
```

A view with [typed input](urls.md#typed-input) takes it between the two:
`fn detail(r: http::Request, input: ShowPost, ctx: Ctx)`.

## The Request

`r` is a `std::http::Request`: `r.method`, `r.path`, `r.query`,
`r.query_pairs`, `r.headers` and `r.body`. `r.header_value(name)` reads a
header whatever its case, `""` when absent.

## The Context

`Ctx` gives the view what it needs from the site:

| Method | Returns |
|---|---|
| `ctx.param(name)` | A path capture, as an `Option<String>` |
| `ctx.param_int(name)` | A path capture read as an integer; `None` when it is missing or not one |
| `ctx.db()` | A connection from the site's pool ([Databases](database.md)) |
| `ctx.settings()` | The settings in effect |
| `ctx.reverse(name, args)` | The URL of a named route ([URLs](urls.md#names-and-reverse)) |
| `ctx.static_url(file)` | The hashed URL of a static file ([Static files](static.md)) |
| `ctx.user()` | The signed-in user, on a route with a session or a login ([Users](auth.md)) |
| `ctx.session(key)`, `ctx.set_session(key, value)` | Session values ([Sessions](sessions.md)) |
| `ctx.csrf_token()` | The CSRF token, on a route with `csrf` |

`ctx.site` is the site itself: settings, routes, templates, the database pool
and the mailer. It is built once at startup and shared, read-only, by every
request. A connection from `ctx.db()` returns to the pool when nothing refers
to it anymore, usually when the view returns.

## Responses

| Response | Built by |
|---|---|
| A rendered page | `render::<T>(ctx, template, data)` |
| A page with extra values | `render_with::<T>(ctx, template, data, extra)` |
| A page with HTML the site generated | `render_html::<T>(ctx, template, data, html)` |
| JSON | `views::json::<T>(status, value)` |
| Plain text | `views::text(status, body)` |
| HTML you built | `views::html_response(status, html)` |
| A redirect | `views::redirect(url)`, a `303 See Other` |
| Anything else | `http::Response::text(status, body).with_header(name, value)` |

`render` encodes `data` as JSON, so any struct with public or private fields
works, nested values included. The template reads it by field name
([Templates](templates.md)).

`render_html` inserts each named piece of HTML into the page unchanged. Use it
for HTML the site generated or sanitized, such as rendered Markdown. Anything
a visitor wrote belongs in `data`, where it is escaped:

```gossamer
render_html::<Shown>(ctx, "blog/post.html", shown, #[("html", web::markdown::render(post.body))])
```

The template writes it as `{{.html}}`.

Redirecting after handling a form stops a reload from sending the form
twice. Before redirecting to a URL a visitor gave (`?next=`), check it with
`views::is_local_path(url)`, so the redirect cannot lead to another site.

## Absolute URLs

Mail, feeds and sitemaps need a URL with its scheme and host.
`views::absolute(ctx, r, path)` makes one, from `[server] base_url` when it is
set, or from the host the request was sent to. Behind a reverse proxy, list
the proxy in `[server] trusted_proxies` so its forwarded headers are trusted
([Run behind a proxy](../howto/proxy.md)).

## Errors

A view returns an error with `Err`:

```gossamer
let post = found.ok_or(HttpError::not_found())?
if !mine { return Err(HttpError::forbidden()) }
if title == "" { return Err(HttpError::bad_request("a post needs a title")) }
return Err(HttpError { status: 409, message: "that name is taken" })
```

Any other error passed up with `?` becomes a 500. The site turns an
`HttpError` into a page:

- with `debug = true`, a 500 or a 404 shows the debug page: the error, the
  call stack where it was raised, the request and the settings, with secrets
  and cookies masked ([Debugging](debugging.md));
- otherwise the template `errors/<status>.html` renders, with `.status`,
  `.message` and `.path`, or plain text when there is none
  ([Write error pages](../howto/error-pages.md)).

The message of a 500 shows only in debug mode, so a failure's details never
reach a visitor of a live site. The message of a status below 500, such as a
400 saying what was wrong with the request, shows on both.

A view that panics also returns a 500, and in debug mode shows the debug page
for the panic.
