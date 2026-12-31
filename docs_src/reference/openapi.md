---
title: "wings::openapi"
description: "Reference for wings::openapi: the site's OpenAPI document."
---

# wings::openapi

The OpenAPI document of the site's routes ([API documentation](../topics/openapi.md)).

## Types

### `Info`

```gossamer
pub struct Info
```

What the document covers and where the site serves it.

| Field | Meaning |
|---|---|
| `title: String = "API"` |  |
| `version: String = "0.1.0"` |  |
| `description: String = ""` |  |
| `paths: Vec<String> = #[]` | The document lists only routes whose paths start with one of these (`/api/`); every route if empty. |

### `Operation`

```gossamer
pub struct Operation
```

One method of one path, as listed in the document.

| Field | Meaning |
|---|---|
| `method: String` | The lowercase method: `get`, `post`, `put`, `delete`. |
| `path: String` | The path with `{name}` for each capture: `/posts/{id}`. |
| `id: String` |  |
| `summary: String` |  |
| `tag: String` |  |
| `params: Vec<Param>` |  |
| `body: json::Value` | The schema of the body; null for none. |
| `body_required: bool` |  |
| `login: bool` | Whether the route needs a signed-in user, and which permission, if any. |
| `permission: String` |  |

### `Param`

```gossamer
pub struct Param
```

A path or query parameter.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `place: String` | `path` or `query`. |
| `required: bool` |  |
| `schema: json::Value` |  |

## Functions

### `app`

```gossamer
pub fn app(title: String = "API", version: String = "0.1.0", description: String = "", paths: Vec<String> = #[], prefix: String = "") -> App
```

An app that serves the OpenAPI document of the site's routes at `GET {prefix}openapi.json`, and a page listing them at `GET {prefix}docs/`.

### `document`

```gossamer
pub fn document(urls: Urls, info: Info, session_cookie: String) -> Result<json::Value, errors::Error>
```

The OpenAPI 3.1 document for the routes in `urls` that `info.paths` selects. `session_cookie` is the name of the session cookie, which routes that need a signed-in user read.

### `operations`

```gossamer
pub fn operations(urls: Urls, info: Info) -> Vec<Operation>
```

Each operation of the routes in `urls` that `info.paths` selects, in route order.

## Constants

### `DOCUMENT`

```gossamer
pub const DOCUMENT: String = "openapi"
```

The route that serves the document.

### `PAGE`

```gossamer
pub const PAGE: String = "openapi-docs"
```

The route that serves the page displaying it.
