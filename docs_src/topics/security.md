---
title: Security - Gossamer Wings
description: What Gossamer Wings does to keep a site safe - escaping, bound queries, CSRF checks, signed cookies, password hashing, throttling, security headers, rate limits and checked uploads - and what is left to you.
---

# Security

Wings makes the safe way the default. This page lists what Wings does for you,
and what each site still has to decide.

## Cross-Site Scripting

Templates escape every value for where it appears: text, an attribute, a URL
or a script. A comment a visitor writes as `<script>` shows as text. Only
`render_html` inserts HTML unchanged, for HTML the site generated or sanitized;
`web::markdown::render` is safe for text from visitors, since HTML in it is
shown as text ([Templates](templates.md#escaping)).

## SQL Injection

The query builder binds every value as an argument, never pasting it into SQL
text. SQL a site writes by hand (`fetch_all`, `Step::Raw`) takes its values the
same way, as `?` or `$1` arguments: never build SQL text from a value.

## CSRF

Another site can make a visitor's browser post a form to yours, carrying the
visitor's cookies. A route with `csrf: Some(true)` refuses such a request:

```gossamer
let forms = Policy { session: Some(true), csrf: Some(true) }
urls::get("posts/new/", new_post, policy: forms)
urls::post("posts/", create, policy: forms)
```

A request whose method is not `GET`, `HEAD`, `OPTIONS` or `TRACE` must:

1. carry the token from the site's CSRF cookie, in the form field
   `[csrf] field` (`csrf_token`) or the header `[csrf] header`
   (`X-CSRF-Token`), and
2. come from the site's origin, or one `[csrf] trusted_origins` lists,
   by its `Origin` or `Referer` header.

Anything else gets a 403. A route with `login_required` checks CSRF too. A
page gets the token as `.csrf_token` and the field's name as `.csrf_field`. A script sends the token in the header:

```js
fetch("/posts/", { method: "POST", headers: { "X-CSRF-Token": token }, body })
```

A form that sends files carries the token as one of its fields. An API that
agents or programs call with a bearer token (`bearer_required()`) needs no
CSRF check: a browser never adds an `Authorization` header by itself, and a
token request ignores the session cookie.

## Cookies and Secrets

- Session and CSRF cookies are signed, `HttpOnly`, `SameSite=Lax`, and sent
  over HTTPS only unless the site is in debug mode.
- Each use derives a separate key from `[secret] key`. Keep the key out of
  `settings.toml` on a live site: set `GOSWINGS_SECRET_KEY`.
- The debug page and the development tools mask secrets: the secret key,
  passwords, tokens, cookies and `Authorization` headers.

## Passwords and Sign-In

- Passwords are hashed with Argon2id. A sign-in for a name that does not exist
  takes as long as one that does.
- Failed sign-ins are throttled per address and name, per address, and per
  name, with the counts kept in the database so every server sees them
  ([Users](auth.md#throttling)).
- A password change ends every session that began before it.
- Reset links, sign-in codes and recovery codes are stored as digests, work
  once, and expire (recovery codes last until used).
- Authenticator app secrets are stored encrypted with a key derived from
  `[secret] key`, and each app code signs in once. Wrong second-factor codes
  are limited per user, across sign-ins.
- Signing in with another site checks a random state, a nonce and a PKCE
  verifier, and the ID token's signature, issuer and audience. An account
  there is linked by email only when `link_by_email` is set and the provider
  verified the email.
- Bearer JWTs must name the `[jwt]` issuer and one of its audiences, and are
  checked only with the algorithms `[jwt] algorithms` lists; a key from a key
  set verifies only its own algorithm, never an HMAC one.
- `[auth] password_min_len` sets the shortest password (ten characters).

## Redirects

A view that redirects to a URL a visitor gave checks it with
`views::is_local_path(url)` first, so the redirect cannot lead to another site.
The sign-in page does this for its `next`.

## Headers, HTTPS and Rate Limits

A route policy adds what a route needs ([URLs](urls.md#route-policies)):

| Policy field | Adds |
|---|---|
| `security_headers: Some(SecurityHeaders::strict())` | `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, a content security policy, COOP and `Permissions-Policy` |
| `hsts: Some(HstsConfig::safe_default())` | `Strict-Transport-Security` for a year |
| `rate_limit: Some(RateLimit::per_ip(60, 1))` | A request budget per client address; over it, a 429 with `Retry-After` |
| `max_body_bytes: Some(65_536)` | A 413 for a larger body |
| `cors: Some(CorsConfig::new(..))` | Which other origins may call the route from a browser |

For the whole site, list middleware in `[server] middleware`:
`["security_headers", "hsts"]` ([Observers and middleware](observers.md)).
`[server] max_body_bytes` limits every request, ten megabytes by default.

## Uploads

An upload's type is detected from its bytes, never taken from what the upload
claims. Only images, audio, video and PDF files are accepted, each within its
size limit ([Uploads](media.md)).

## The Admin and Development Tools

- Every admin page needs a signed-in staff user and a permission per table
  and action; every change is logged.
- The development tools (`wings mcp`) work only with `debug = true`, so a live
  site never serves them.
- A live site shows no error details: the debug page needs `debug = true`.

## What Is Left to You

- Serve the site over HTTPS ([Serve HTTPS](../howto/https.md), or a proxy).
- Keep `[secret] key` and database passwords secret, and `debug = false` on a
  live site.
- Decide which routes need a user, a permission, a CSRF check or a rate
  limit.
- Check that a user may act on the specific row, not just that they have the
  permission. A user who may edit posts should not always be able to edit
  every post.
