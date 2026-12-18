---
title: "wings::events - Gossamer Wings"
description: "Reference for wings::events: request events and observers."
---

# wings::events

Events during a request, and the observers notified of them ([Observers and middleware](../topics/observers.md)).

## Types

### `Event`

```gossamer
pub enum Event
```

A point in a request's handling that observers are notified of.

| Variant | Meaning |
|---|---|
| `Matched { route: String, method: String, path: String }` | A route matched the request: its name (or pattern), method, and path. |
| `Answered { route: String, status: i64, micros: i64 }` | The response was sent: the route's name ("" if none matched), the status, and the time since the request arrived, in microseconds. |
| `Failed { route: String, error: String }` | The route's view returned an error. |
| `NotFound { method: String, path: String }` | No route matched the request's path. |

### `Observer`

```gossamer
pub type Observer = Fn(Event)
```

A function the site calls with every event, on the request's goroutine.

## Functions

### `log`

```gossamer
pub fn log() -> Observer
```

An observer that writes one `slog` record per response and one per failure.
