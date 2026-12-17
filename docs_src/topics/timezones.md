---
title: Time zones - Gossamer Wings
description: Keep times as instants in Gossamer Wings, and show and read them in the site's zone or a zone each visitor chooses.
---

# Time Zones

Times are kept as instants: a `DateTime` column holds one, in UTC. Only showing
a time to a person, and reading one a person typed, uses a zone.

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

`show` writes an instant by a strftime layout in the visitor's zone. `parse`
reads text in the visitor's zone and returns the instant. A time the clock
skips or repeats, at a change to or from summer time, is an error, not a
guess.

To store an instant, write it as RFC 3339 in UTC:
`t.utc().format_rfc3339()?`. To read one back, `time::Time::parse_rfc3339(text)?`.

| Function | Answers |
|---|---|
| `timezone::zone(ctx, r)` | The zone to show this visitor times in |
| `timezone::site_zone(ctx)` | The site's zone |
| `timezone::local(ctx, r, t)` | `t` in the visitor's zone |
| `timezone::show(ctx, r, t, layout)` | `t` written in the visitor's zone |
| `timezone::parse(ctx, r, layout, text)` | The instant `text` names in the visitor's zone |

## A Visitor's Zone

List `timezone::app()` to let visitors choose. A form posts `zone`, an IANA
name such as `America/Chicago`, and `next` to `/timezone/`. The choice is kept
in the cookie `[time] cookie`, and an empty `zone` returns to the site's.

The admin site shows and reads times in the same zone.

## Zone Names in Containers

Zone names come from the host's zone database. A container without one, such
as a `scratch` image, needs the database in the program: put
`tzdata = "all"` under `[project]` in `project.toml`.
