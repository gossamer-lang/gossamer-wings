---
title: Observers and middleware
description: Watch every request in Gossamer Wings with observers, and wrap the whole site in std::http middleware listed in settings.
---

# Observers and Middleware

## Observers

An observer is a function the site calls for each event of each request, on
the request's goroutine:

```gossamer
wings::main(#[pages::app(), blog::app()], observers: #[events::log()])
```

| Event | When | Fields |
|---|---|---|
| `Event::Matched` | A route matched | `route` (its name, or its pattern), `method`, `path` |
| `Event::Answered` | The site sent the response | `route`, `status`, `micros` since the request arrived |
| `Event::Failed` | The view returned an error | `route`, `error` |
| `Event::NotFound` | No route matched | `method`, `path` |

`events::log()` writes one `slog` record per completed request and one per
failure. A custom observer matches the events it cares about:

```gossamer
fn slow(e: events::Event) {
    if let events::Event::Answered { route, status, micros } = e && micros > 500_000 {
        eprintln(f"slow: {route} answered {status} in {micros / 1000} ms")
    }
}

wings::main(apps, observers: #[slow])
```

With no observers, the site creates no events.

## Middleware for the Whole Site

`std::http` middleware wraps every request when `[server] middleware` lists
it, outermost first:

```toml
[server]
middleware = ["request_id", "security_headers", "compress_gzip"]
```

| Name | Does |
|---|---|
| `request_id` | Adds an `X-Request-Id` to every response |
| `logger` | Writes one `[http] <status> <bytes>b` line per response to stderr |
| `recoverer` | Replaces the body of a 5xx response with `internal server error` |
| `etag` | Sets a strong `ETag` derived from the response body |
| `security_headers` | The strict security headers preset |
| `hsts` | `Strict-Transport-Security` for a year, for this host |
| `cors` | CORS headers allowing any origin |
| `no_store` | `Cache-Control: no-store` on every response |
| `compress_gzip` | Gzips a body of 1 KiB or more for a client that accepts gzip, and marks responses `Vary: Accept-Encoding` |
| `safe_defaults` | Strict security headers, HSTS and a request id in one |

`[server] gzip_level` sets how hard `compress_gzip` compresses, from 1 to 9. The
default, 6, sends small bodies. A lower level spends less CPU on each response
and sends a larger one: for a JSON list of a few KiB, level 1 takes about half
the CPU time and its body is about a tenth larger.

Nothing is on unless you list it, even in debug mode. An unknown name stops
the site at startup. For something only some routes need, use a
[route policy](urls.md#route-policies), which costs nothing on the other
routes.
