---
title: "wings::timezone - Gossamer Wings"
description: "Reference for wings::timezone: displaying and parsing times in a time zone."
---

# wings::timezone

Time zones ([Time zones](../topics/timezones.md)).

## Functions

### `site_zone`

```gossamer
pub fn site_zone(ctx: Ctx) -> Location
```

The site's time zone, `[time] zone`.

### `zone`

```gossamer
pub fn zone(ctx: Ctx, r: http::Request) -> Location
```

The time zone for `r`'s visitor: the one they chose, if the host knows it, or else the site's.

### `local`

```gossamer
pub fn local(ctx: Ctx, r: http::Request, t: time::Time) -> time::Time
```

`t` in the time zone of `r`'s visitor.

### `show`

```gossamer
pub fn show(ctx: Ctx, r: http::Request, t: time::Time, layout: String = "%Y-%m-%d %H:%M") -> Result<String, errors::Error>
```

`t` formatted with the strftime `layout`, in `r`'s visitor's time zone.

### `parse`

```gossamer
pub fn parse(ctx: Ctx, r: http::Request, layout: String, text: String) -> Result<time::Time, errors::Error>
```

The moment `text` describes, parsed with the strftime `layout` as a local time for `r`'s visitor. A time their clock skips or repeats (at a daylight-saving change) is an error, as is text that does not match `layout`.

### `app`

```gossamer
pub fn app(prefix: String = "timezone/") -> App
```

An app with one route, `POST {prefix}`, which stores the time zone in a form's `zone` field (an IANA name such as `America/Chicago`) and redirects to the page in its `next` field. An empty `zone` restores the site's zone.

## Constants

### `CHOOSE`

```gossamer
pub const CHOOSE: String = "timezone-choose"
```

The route that stores a visitor's choice of time zone.
