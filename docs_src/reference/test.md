---
title: "wings::test - Gossamer Wings"
description: "Reference for wings::test: the test client and test databases."
---

# wings::test

The test client ([Testing](../topics/testing.md)).

## Types

### `Client`

```gossamer
pub struct Client
```

A site under test, and the cookies a browser would keep.

| Field | Meaning |
|---|---|
| `handler: Handler` |  |

| Method | Does |
|---|---|
| `site(&self) -> Frozen<Site>` | The site under test. |
| `ctx(&self) -> Ctx` | A context like the one a view gets, for calling the site's functions. |
| `db(&self) -> Result<db::Db, errors::Error>` | A connection to the client's database. |
| `sent_mail(&self) -> Vec<mail::Message>` | The emails the site sent, oldest first. |
| `cookie(&self, name: String) -> Option<String>` | The value of the cookie `name` the site last set. |
| `get(&mut self, target: String) -> http::Response` | The response to a `GET` of `target` (a path, with a query if any). |
| `post(&mut self, target: String, fields: Vec<(String, String)>) -> http::Response` | The response to a form `POST` of `fields` to `target`, with the CSRF token from the site's cookie added if `fields` has none. |
| `get_with(&mut self, target: String, headers: Vec<(String, String)>) -> http::Response` | The response to a `GET` of `target` with extra `headers`. |
| `post_files(&mut self, target: String, fields: Vec<(String, String)>, files: Vec<(String, String, Vec<u8>)>) -> http::Response` | The response to a `multipart/form-data` `POST` of `fields` and `files` (each a field name, a file name and the bytes) to `target`, as a file upload form sends it, with the CSRF token as a field. |
| `json(&mut self, method: String, target: String, body: String) -> http::Response` | The response to a `method` request to `target` with a JSON `body`, with the CSRF token in its header. |
| `request(&mut self, r: http::Request) -> http::Response` | The response to `r`, sent with the client's cookies; any cookies the response sets are kept. |

### `TestDatabase`

```gossamer
pub struct TestDatabase
```

A database for one test: a new terndb folder, or, with the `postgres` feature, a new schema in `WINGS_TEST_POSTGRES_URL`. It is deleted when the last copy of the handle is dropped.

Implements: `Drop`.

## Functions

### `database`

```gossamer
pub fn database(s: &mut Settings) -> Result<TestDatabase, errors::Error>
```

Points `s` at a new, unmigrated database for one test. Keep the handle for as long as the test uses the database.

### `client`

```gossamer
pub fn client(apps: Vec<App>, settings_toml: String = "") -> Result<Client, errors::Error>
```

A client for a site made of `apps`, with `settings_toml` applied over the test defaults (debug mode, email in memory, a fixed key).

### `location`

```gossamer
pub fn location(r: http::Response) -> String
```

A redirect's `Location` header; "" for any other response.

### `header`

```gossamer
pub fn header(r: http::Response, name: String) -> String
```

The value of `r`'s header `name`, matched case-insensitively; "" if absent.

## Constants

### `HOST`

```gossamer
pub const HOST: String = "testserver"
```

The host name in a test client's requests.
