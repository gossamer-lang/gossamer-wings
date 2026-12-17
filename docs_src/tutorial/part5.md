---
title: "Tutorial 5: Tests - Gossamer Wings"
description: Test a Gossamer Wings site with its test client - a fresh database per test, cookies, CSRF tokens - on the VM and as native code.
---

# Part 5: Tests

Clicking through the blog after each change gets slow, and misses things.
Tests send the same requests and check the responses every time.

## The Test Client

`wings::test::client(apps)` builds the site with a fresh, migrated database,
and sends requests through it without opening a port. It keeps cookies, as a
browser does, and fills in the CSRF token when a form has none. Each client
has a separate database, removed when the test ends.

Write `tests/blog.gos`:

```gossamer
use {
    std::{errors, time}
    sqlx
    sqlx::query
    blog
    pages
    wings::{admin, auth, test}
}

/// A client for the site, with a post published an hour ago and a draft.
fn site() -> Result<test::Client, errors::Error> {
    let c = test::client(#[pages::app(), auth::app(), blog::app(), admin::app()])?
    let mut db = c.db()?
    let an_hour_ago = (time::Time::now() - time::Duration::from_secs(3600)).utc().format_rfc3339()?
    sqlx::insert(&mut db, query::insert("blog_posts").set("title", "Hello").set("body", "The first post.").set("published", an_hour_ago))?
    sqlx::insert(&mut db, query::insert("blog_posts").set("title", "Not yet").set("body", "A draft."))?
    Ok(c)
}

#[test]
fn the_index_lists_published_posts_only() -> Result<(), errors::Error> {
    let mut c = site()?
    let page = c.get("/blog/")
    assert_eq(page.status, 200)
    assert(page.body.contains("Hello"), page.body)
    assert(!page.body.contains("Not yet"), page.body)
    Ok(())
}

#[test]
fn a_draft_is_not_found() -> Result<(), errors::Error> {
    let mut c = site()?
    assert_eq(c.get("/blog/1/").status, 200)
    assert_eq(c.get("/blog/2/").status, 404)
    assert_eq(c.get("/blog/abc/").status, 400)
    Ok(())
}
```

A test is a function marked `#[test]`. One that returns a `Result` can use
`?`, and fails with the error it returns. `assert_eq(a, b)` fails when the two
differ, and `assert(condition, message)` shows the message when the condition
is false. Here the message is the page that came back.

## Testing the Form

```gossamer
#[test]
fn a_comment_is_posted_and_shown() -> Result<(), errors::Error> {
    let mut c = site()?
    c.get("/blog/1/")
    let posted = c.post("/blog/1/comments/", #[("name", "Ada"), ("body", "Nice <b>post</b>.")])
    assert_eq(posted.status, 303)
    assert_eq(test::location(posted), "/blog/1/#comments")
    let page = c.get("/blog/1/").body
    assert(page.contains("Ada") && page.contains("Nice &lt;b&gt;post&lt;/b&gt;."), page)
    Ok(())
}

#[test]
fn an_empty_comment_is_shown_again_with_what_is_wrong() -> Result<(), errors::Error> {
    let mut c = site()?
    c.get("/blog/1/")
    let refused = c.post("/blog/1/comments/", #[("name", "Ada"), ("body", " ")])
    assert_eq(refused.status, 200)
    assert(refused.body.contains("Write a comment first.") && refused.body.contains("value=\"Ada\""), refused.body)
    Ok(())
}

#[test]
fn a_comment_without_its_token_is_refused() -> Result<(), errors::Error> {
    let mut c = site()?
    c.get("/blog/1/")
    assert_eq(c.post("/blog/1/comments/", #[("name", "Ada"), ("body", "Hi"), ("csrf_token", "forged")]).status, 403)
    Ok(())
}

#[test]
fn deleting_a_post_deletes_its_comments() -> Result<(), errors::Error> {
    let mut c = site()?
    c.get("/blog/1/")
    c.post("/blog/1/comments/", #[("name", "Ada"), ("body", "First!")])
    let mut db = c.db()?
    sqlx::exec(&mut db, query::delete("blog_posts").where_eq("id", 1))?
    assert_eq(sqlx::count(&mut db, query::count("blog_comments"))?, 0)
    Ok(())
}
```

- Each `POST` follows a `GET` of the post page, as in a browser. The `GET`
  sets the CSRF cookie that the form's token is checked against.
- The comment test also checks escaping: the `<b>` a visitor typed comes back
  as text.
- The last test checks the `Cascade` the comments migration declared.

## Run Them

```sh
gos test
```

```
  PASS the_index_lists_published_posts_only (3 assertions, 21ms)
  PASS a_draft_is_not_found (3 assertions, 18ms)
  PASS a_comment_is_posted_and_shown (3 assertions, 24ms)
  PASS an_empty_comment_is_shown_again_with_what_is_wrong (2 assertions, 19ms)
  PASS a_comment_without_its_token_is_refused (1 assertion, 17ms)
  PASS deleting_a_post_deletes_its_comments (1 assertion, 20ms)
test: 6 passed, 0 failed, 13 assertion(s), 0 ignored, 0 skipped, 0 doc-test(s), across 2 file(s), 1 with no tests
```

`gos test` runs the tests on the Gossamer VM, which starts quickly.
`gos test --native` builds them as native code, as the site runs in
production. Run both before you ship. `gos test --run comment` runs only the
tests whose names match.

To run the same tests on PostgreSQL, build with the `postgres` feature and
name a database the tests may use. Each client gets a fresh schema in it,
dropped afterwards:

```sh
WINGS_TEST_POSTGRES_URL="host=/var/run/postgresql dbname=mysite_test" gos test --features postgres
```

[Testing](../topics/testing.md) covers more of the client: JSON requests,
file uploads, headers, sent mail and cookies.

[Part 6](part6.md) styles the blog.
