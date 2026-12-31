---
title: Security
description: What Gossamer Wings does to keep a site safe - escaping, bound queries, CSRF checks, signed cookies, password hashing, throttling, security headers, rate limits and checked uploads - and what you still have to do.
---

# Security

Wings makes the safe way the default. This page lists what Wings does for you,
and what each site still has to decide.

## Cross-Site Scripting

Templates escape every value for where it appears: text, an attribute, a
URL or a script, so a visitor's `<script>` shows as text. Only `render_html`
inserts HTML unchanged; use it for HTML the site made or sanitized.
`web::markdown::render` is safe for visitors' text: HTML in it shows as text
([Templates](templates.md#escaping)).

## SQL Injection

The query builder passes every value as a bound argument, never as SQL
text. Hand-written SQL (`fetch_all`, `Step::Raw`) should do the same with `?`
or `$1` arguments: never build SQL text from a value.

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

Anything else gets a 403. `login_required` routes check CSRF too. Templates
get the token as `.csrf_token` and the field name as `.csrf_field`. A script
sends the token in the header:

```js
fetch("/posts/", { method: "POST", headers: { "X-CSRF-Token": token }, body })
```

A form that uploads files sends the token as a field. A `bearer_required()`
API needs no CSRF check: browsers never add an `Authorization` header on
their own, and token requests ignore the session cookie.

## Cookies and Secrets

- Wings signs session and CSRF cookies, marks them `HttpOnly` and
  `SameSite=Lax`, and sends them over HTTPS only unless the site is in debug
  mode.
- Each use derives a separate key from `[secret] key`. Keep the key out of
  `settings.toml` on a live site: set `GOSWINGS_SECRET_KEY`.
- The debug page and the development tools mask secrets: the secret key,
  passwords, tokens, cookies and `Authorization` headers.

## Passwords and Sign-In

- Wings stores passwords as Argon2id hashes. Signing in as a name that doesn't
  exist takes as long as one that does.
- Wings [throttles](auth.md#throttling) failed sign-ins, with counts in the
  database so every server sees them.
- Changing a password ends every older session.
- Wings stores reset links, sign-in codes and recovery codes as digests, and
  each works once. All but recovery codes expire.
- Wings encrypts authenticator app secrets, accepts each app code once, and
  limits wrong codes per user.
- Signing in with another site checks the state, nonce and PKCE verifier, and
  the ID token's signature, issuer and audience. It links accounts by email
  only with `link_by_email`, and only if the provider verified the email.
- Bearer JWTs must name the `[jwt]` issuer and an audience, and use an
  algorithm from `[jwt] algorithms`. A published key only verifies its own
  algorithm, never an HMAC one.
- `[auth] password_min_len` sets the shortest password (ten characters).

## Redirects

Before redirecting to a URL a visitor supplied, check it with
`views::is_local_path(url)` so it can't lead to another site. The sign-in
page does this for `next`.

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

An upload's type comes from its bytes, not from what the upload claims.
Wings accepts only images, audio, video and PDF files, each within its size
limit ([Uploads](media.md)).

## The Admin and Development Tools

- Every admin page needs a signed-in staff user and a permission per table
  and action, and the admin logs every change.
- The development tools (`wings mcp`) work only with `debug = true`, so a live
  site never serves them.
- A live site shows no error details: the debug page needs `debug = true`.

## What You Still Have to Do

- Serve the site over HTTPS ([Serve HTTPS](../howto/https.md), or a proxy).
- Keep `[secret] key` and database passwords secret, and `debug = false` on a
  live site.
- Decide which routes need a user, a permission, a CSRF check or a rate
  limit.
- Check that a user may act on the specific row, not just that they have
  the permission: being allowed to edit posts doesn't mean every post.
