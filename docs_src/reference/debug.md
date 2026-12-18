---
title: "wings::debug - Gossamer Wings"
description: "Reference for wings::debug: the debug pages."
---

# wings::debug

The pages a site in debug mode shows on a failure ([Debugging](../topics/debugging.md)).

## Functions

### `start`

```gossamer
pub fn start()
```

For a site in debug mode, turns on call stacks for errors views return, and prints each panic with the call stack where it was raised. Both slow down every failure, so a live site never turns them on.

### `trace`

```gossamer
pub fn trace() -> String
```

The caller's call stack, if `start` has run; "" otherwise.

### `panic_page`

```gossamer
pub fn panic_page(site: Frozen<Site>, r: http::Request, p: http::Panic) -> http::Response
```

The debug page for the panic `p` in a view of `site` handling `r`: its message, and the call stack where it was raised.

### `page`

```gossamer
pub fn page(site: Frozen<Site>, r: http::Request, err: HttpError) -> http::Response
```

The debug page for `err` in response to `r`: HTML for a browser, plain text for other clients.
