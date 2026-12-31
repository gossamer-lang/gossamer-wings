---
title: URLs and routing
description: Route patterns, captures, route names and reverse, typed input filled from the path, query and body, groups of routes, and route policies in Gossamer Wings.
---

# URLs and Routing

Each app lists its routes. A route binds a pattern and a method to a view,
and may have a name, a policy and a description:

```gossamer
pub const INDEX: String = "blog-index"
pub const POST: String = "blog-post"
pub const CREATE: String = "blog-create"

pub fn urls() -> Vec<urls::Route> {
    #[
        urls::get("blog/", index, name: INDEX)
        urls::get("blog/feed.json", feed)
        urls::get_with::<ShowPost>("blog/{id}/", detail, name: POST)
        urls::post_with::<NewPost>("blog/", create, name: CREATE, policy: login_required())
    ]
}
```

## Patterns

A pattern is a path without its leading `/`. Its segments are:

- **literal** text, which matches as written: `blog`, `feed.json`;
- a **capture** `{name}`, which matches one segment and passes it to the view;
- a **rest capture** `{name...}`, which matches the rest of the path, slashes
  included. It must come last.

A capture never matches nothing: `files/{rest...}` matches `/files/a` and
`/files/a/b`, but not `/files` or `/files/`, and `tags/{tag}` does not match
`/tags/`. Give the bare path a separate route, `files/`, when it has a page.

Wings decodes a path's percent-encoding: `/tags/hello%20world` gives the view
`hello world` for `tags/{tag}`, and `/caf%C3%A9` matches the literal `café`.
`reverse` encodes a value again, so a capture's value gives its path back.

A pattern that ends in `/` matches a path that ends in `/`, and its URL keeps
the slash. `""` is the site's root.

## Methods

| Function | Handles |
|---|---|
| `urls::get(pattern, view)` | `GET`, and `HEAD` |
| `urls::post(pattern, view)` | `POST` |
| `urls::put(pattern, view)` | `PUT` |
| `urls::delete(pattern, view)` | `DELETE` |
| `urls::path(pattern, view)` | Every method; the view reads `r.method` |
| `urls::socket(pattern, handler)` | A WebSocket upgrade ([WebSockets](websockets.md)) |
| `urls::agent(pattern, view, name, about)` | A tool call from an agent, never HTTP ([Agents](../agents.md)) |

Each takes `name: ""`, `policy: Policy {}` and `about: ""` as named arguments
(`socket` takes a name only). One path can handle several methods with one
route each.

## Matching

Routes match in the order their app lists them, and apps in the order the
program lists them. The first route whose pattern and method fit wins, so
list `blog/feed.json` before `blog/{id}/`, or the capture takes it.

A path that no pattern matches is a 404. A path that a pattern matches under
another method is a 405 with an `Allow` header naming the methods that match. Both render
`errors/404.html` or `errors/405.html` when the site has one
([Write error pages](../howto/error-pages.md)).

## Names and reverse

The rest of the site builds URLs from route names, so a URL only changes in
one place. Keep names in `pub const`s, prefixed with the app's name, so they
stay unique across the site:

```gossamer
let url = ctx.reverse(POST, [("id", f"{post.id}")])?
```

`reverse` fills each capture from the pairs, escaping each value for a URL.
A name no route has, or a capture the pairs leave out or give an empty
value, is an error. Two routes with one name stop the site at startup.

`wings routes` prints the table: each route's method, pattern and name.

## Groups of Routes

`urls::include` mounts a list of routes under a prefix, and can give them all
a policy:

```gossamer
urls::include("api/", api::urls(), policy: Policy { cors: Some(middleware::CorsConfig::permissive()) })
```

Fields set on the route win; the group's policy fills in the others.

## Typed Input

A view that takes input declares it as a struct, and the route declares it with
`get_with`, `post_with`, `put_with`, `delete_with` or `path_with`:

```gossamer
struct ShowPost {
    id: i64
    page: i64 = 1
    highlight: Option<String>
}

fn detail(r: http::Request, input: ShowPost, ctx: Ctx) -> Result<http::Response, HttpError> {
    ..
}

urls::get_with::<ShowPost>("blog/{id}/", detail, name: POST)
```

Wings fills each field by name from, in order:

1. the route's captures,
2. the query string,
3. the body: a JSON object, or a form's fields.

The first source that has a field gives its value. Wings parses text as the
field's type: a number, a bool, or text. A request may leave out a field with
a default, or an `Option`; any other field is required.

A request that doesn't match, such as one missing a required field, with a
number that doesn't parse, or with a body that isn't an object, gets a 400
naming the field, and the view never runs. Wings works out the input's shape
once, when it builds the routes, so decoding does no reflection per request.

Typed input also describes the route in the site's
[OpenAPI document](openapi.md).

## Route Policies

A route's policy declares what it needs. Wings prepares each policy once at
startup and applies it only to its route. Fields left unset cost nothing.

```gossamer
urls::get("api/items", items, policy: Policy {
    cors: Some(middleware::CorsConfig::permissive())
    cache: Some(middleware::CacheControl::no_store())
    rate_limit: Some(middleware::RateLimit::per_ip(60, 1))
})
```

| Field | Effect |
|---|---|
| `cache` | `Cache-Control` on the route's responses |
| `cors` | CORS headers, and the response to a preflight `OPTIONS` request |
| `security_headers` | The `std::http` security headers: `SecurityHeaders::strict()` adds CSP, COOP and Permissions-Policy |
| `hsts` | `Strict-Transport-Security`: `HstsConfig::safe_default()` is one year |
| `rate_limit` | A per-client budget: `RateLimit::per_ip(capacity, refill_per_sec)`. Past it the response is 429 with `Retry-After` |
| `max_body_bytes` | The largest body the route takes; past it the response is 413 |
| `session` | The route has a session ([Sessions](sessions.md)) |
| `csrf` | A request with any method but `GET`, `HEAD`, `OPTIONS` and `TRACE` must carry the CSRF token; otherwise the response is 403 ([Security](security.md#csrf)) |
| `login` | The route needs a signed-in user, and optionally a permission or staff ([Users and permissions](auth.md)) |

`policy::login_required()` sets `login` and also turns on the CSRF check,
since a forged request would ride on a signed-in visitor's cookies:

```gossamer
urls::get("drafts/", drafts, policy: login_required(permission: "blog.edit"))
urls::get("staff/", staff_home, policy: login_required(staff: true))
```

For something every route needs, list `std::http` middleware in
`[server] middleware` instead ([Observers and middleware](observers.md)).

## Describing a Route

`about: "..."` describes what a route does. The site's OpenAPI document shows it,
and an agent route needs one, since it is the tool's description.
