---
title: wings::policy - Gossamer Wings
description: Reference for wings::policy: what a route requires.
---

# wings::policy

Per-route options ([Route policies](../topics/urls.md#route-policies)).

## Types

### `Policy`

```gossamer
pub struct Policy
```

Per-route options. Each part is off unless set, and a route that sets none has no extra cost.

| Field | Meaning |
|---|---|
| `cache: Option<middleware::CacheControl> = None` | `Cache-Control` on the route's responses. |
| `cors: Option<middleware::CorsConfig> = None` | CORS headers on the route's responses, and the preflight response. |
| `security_headers: Option<middleware::SecurityHeaders> = None` | The std security headers preset. |
| `hsts: Option<middleware::HstsConfig> = None` | `Strict-Transport-Security`. |
| `rate_limit: Option<middleware::RateLimit> = None` | A per-client rate limit; over it, the response is a 429 with `Retry-After`. |
| `max_body_bytes: Option<i64> = None` | The largest request body the route accepts; over it, the response is a 413. |
| `session: Option<bool> = None` | The route has a session, which its view reads and writes through `Ctx`. |
| `csrf: Option<bool> = None` | A request with an unsafe method (`POST`, `PUT`, `DELETE`, ...) must send the CSRF token from the site's cookie, in the `[csrf] field` form field or the `[csrf] header` header, and come from the site's origin; otherwise the response is a 403. Templates get the token as `.csrf_token`. |
| `login: Option<Login> = None` | The route needs a signed-in user (and so a session); other visitors are redirected to `[auth] login_url`. |

### `Login`

```gossamer
pub struct Login
```

What a route requires of the user.

| Field | Meaning |
|---|---|
| `permission: String = ""` | A permission the user must have (`"blog.publish"`); empty for none. |
| `staff: bool = false` | Whether the user must be staff. |

### `RoutePlan`

```gossamer
pub struct RoutePlan
```

What a route's policy does on each request, computed once when the routes are built.

| Field | Meaning |
|---|---|
| `session: bool = false` | Whether the route has a session. |
| `csrf: bool = false` | Whether unsafe requests must send the CSRF token. |
| `login: Option<Login> = None` | What the route requires of the user, if anything. |

| Method | Does |
|---|---|
| `check(&self, r: http::Request) -> Option<Result<http::Response, HttpError>>` | The response to a request the policy refuses before its view runs: the rate limiter's 429, or a 413 for a body over the limit. |
| `finish(&self, response: http::Response) -> http::Response` | `response` with the policy's headers added. |
| `preflight(&self) -> Option<http::Response>` | The CORS preflight response, when the policy sets `cors`. |
| `stateful(&self) -> bool` | Whether the request needs state prepared before the view: a session, a CSRF check, or a user. |

## Functions

### `login_required`

```gossamer
pub fn login_required(permission: String = "", staff: bool = false) -> Policy
```

A policy that requires a signed-in user, and `permission` if given.

### `merged`

```gossamer
pub fn merged(route: Policy, group: Policy) -> Policy
```

`route`'s policy, with each part it leaves unset taken from `group`.

### `plan_of`

```gossamer
pub fn plan_of(policy: Policy) -> Option<RoutePlan>
```

The plan for `policy`; `None` when it sets nothing.
