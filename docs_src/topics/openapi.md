---
title: API documentation - Gossamer Wings
description: Describe a Gossamer Wings site's routes in an OpenAPI 3.1 document, generated from what each route declares, with a page that lists them.
---

# API Documentation

`openapi::app()` serves an OpenAPI 3.1 document of the site's routes at
`/openapi.json`, and a page that lists them at `/docs/`:

```gossamer
wings::main(#[blog::app(), openapi::app(title: "Blog API", version: "1.0", paths: #["/api/"])])
```

| Argument | Default | Meaning |
|---|---|---|
| `title` | `"API"` | The document's title |
| `version` | `"0.1.0"` | The API's version |
| `description` | `""` | What the API is for |
| `paths` | every route | Only the routes under these prefixes |
| `prefix` | `""` | Where the document and page are served: `api/` serves `api/openapi.json` |

## What It Describes

Each route is described from what it declares, so the document cannot drift
from the code:

- its method and pattern; each capture is a path parameter;
- its `about`, as the operation's summary;
- its [typed input](urls.md#typed-input): for `GET` and `DELETE` the fields
  are query parameters, for other methods a JSON or form body, with the JSON
  Schema of the struct; fields with defaults and `Option`s are optional;
- whether it needs a signed-in user, described as the session cookie it reads.

Socket and agent routes are left out, since neither is a plain HTTP route.

```gossamer
urls::post_with::<NewPost>("api/posts", create, name: "post-create", about: "Writes a post", policy: login_required(permission: "blog.write"))
```
