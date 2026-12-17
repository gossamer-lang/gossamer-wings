---
title: Time zones - Gossamer Wings
description: Keep times as instants in Gossamer Wings, and show and read them in the site's zone or a zone each visitor chooses.
---

# Time Zones

Times are stored as instants: a `DateTime` column stores one in UTC. A zone
only comes in when showing a time to a person or reading one they typed.

```toml
[time]
zone = "Europe/Paris"
```

`[time] zone` is an IANA zone name, or `UTC`, the default. A name the machine
does not know stops the site at startup.

## Showing and Reading Times

```gossamer
let shown = timezone::show(ctx, r, post.published_at, "%d %B %Y, %H:%M")?
let due = timezone::parse(ctx, r, "%Y-%m-%dT%H:%M", form.due)?
```

`show` formats an instant with a strftime layout in the visitor's zone.
`parse` reads text in the visitor's zone and returns the instant. A time the
clock skips or repeats when summer time starts or ends is an error, not a
guess.

To store an instant, write it as RFC 3339 in UTC:
`t.utc().format_rfc3339()?`. To read one back, `time::Time::parse_rfc3339(text)?`.

| Function | Returns |
|---|---|
| `timezone::zone(ctx, r)` | The zone to show this visitor times in |
| `timezone::site_zone(ctx)` | The site's zone |
| `timezone::local(ctx, r, t)` | `t` in the visitor's zone |
| `timezone::show(ctx, r, t, layout)` | `t` formatted in the visitor's zone |
| `timezone::parse(ctx, r, layout, text)` | The instant `text` means in the visitor's zone |

## A Visitor's Zone

List `timezone::app()` to let visitors choose. A form posts `zone`, an IANA
name such as `America/Chicago`, and `next` to `/timezone/`. The choice is
stored in the cookie `[time] cookie`, and an empty `zone` goes back to the
site's zone.

The admin site shows and reads times in the same zone.

## Zone Names in Containers

Zone names come from the host's zone database. A container without one, such
as a `scratch` image, needs the database in the program: put
`tzdata = "all"` under `[project]` in `project.toml`.
