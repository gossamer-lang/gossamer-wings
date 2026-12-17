---
title: Testing - Gossamer Wings
description: Test a Gossamer Wings site with its in-process test client - a fresh database per test, cookies and CSRF tokens handled, forms, JSON, files, headers, mail - on the VM, natively, and on PostgreSQL.
---

# Testing

`wings::test::client(apps)` builds the site with a fresh, migrated database,
and sends requests through it in-process, with no port opened:

```gossamer
use {std::errors, blog, wings::{auth, test}}

#[test]
fn a_member_signs_in() -> Result<(), errors::Error> {
    let mut c = test::client(#[auth::app(), blog::app()])?
    let mut db = c.db()?
    auth::create_user(&mut db, "ada", "ada@example.com", "correct horse battery")?
    c.get("/accounts/login/")
    let r = c.post("/accounts/login/", #[("login", "ada"), ("password", "correct horse battery")])
    assert_eq(r.status, 303)
    assert_eq(test::location(r), "/")
    Ok(())
}
```

Tests live in `tests/`, or in a `#[cfg(test)] mod tests` at the end of the
file they test. `gos test` runs them.

## The Client

The client builds the site in debug mode, with mail stored in memory and a
fixed secret key. `test::client(apps, settings_toml)` sets more:

```gossamer
let c = test::client(apps, "[i18n]\nlocales = [\"en\", \"de\"]\n[cache]\nenabled = true\n")?
```

| Method | Sends |
|---|---|
| `c.get(target)` | A `GET` of a path, with a query if any |
| `c.get_with(target, headers)` | A `GET` with headers as well |
| `c.post(target, fields)` | A form `POST`, adding the CSRF token when the form has none |
| `c.post_files(target, fields, files)` | A `multipart/form-data` `POST`; each file is a field name, a file name and bytes |
| `c.json(method, target, body)` | A request with a JSON body, the CSRF token in its header |
| `c.request(r)` | Any `http::Request`, with the client's cookies |

It stores the cookies each response sets, like a browser. A `GET` of a page
whose route checks CSRF sets the CSRF cookie, so `GET` a form's page before
posting it, as a browser would.

| Method | Returns |
|---|---|
| `c.db()` | A connection to the client's database |
| `c.ctx()` | A context as a view gets one, for calling the site's functions |
| `c.site()` | The site under test |
| `c.sent_mail()` | The mail the site sent, oldest first |
| `c.cookie(name)` | The value of a cookie the site set |
| `test::location(r)` | The `Location` of a redirect |
| `test::header(r, name)` | A response header, matched case-insensitively |

A response's `status` and `body` are fields.

## The Database

Each client has a separate database: a fresh terndb folder, removed when the
test ends. Tests do not see each other's rows, and run in any order.

A test that needs a database without a site can create one:

```gossamer
let mut settings = Settings {}
let _db = test::database(&mut settings)?
wings::db::migrate(settings, blog::app().migrations)?
```

`test::database` points `settings` at a fresh database and removes it when the
handle `_db` is dropped, so keep the handle for as long as the test needs the
database.

## On PostgreSQL

Build with the `postgres` feature and name a database the tests may use:

```sh
WINGS_TEST_POSTGRES_URL="host=/var/run/postgresql dbname=mysite_test" gos test --features postgres
```

Each client gets a fresh schema in that database, dropped when the client is
done.

## Native Tests

`gos test` runs the tests on the Gossamer VM, which starts quickly.
`gos test --native` builds them as native code, as the site runs in
production. Run both before shipping. `gos test --run NAME` runs the tests
whose names match.

## Testing Views Directly

A view is a function. `c.ctx()` gives it a context:

```gossamer
let ctx = c.ctx()
let html = cache::get_or_set(ctx, "sidebar", || Ok("built"))?
```
