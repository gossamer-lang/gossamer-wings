---
title: Write error pages - Gossamer Wings
description: Give a Gossamer Wings site custom pages for 404, 500 and other errors.
---

# Write Error Pages

On a live site, Wings renders an error with the template
`errors/<status>.html`, or plain text when the site has none. `wings new`
writes `templates/errors/404.html` and `templates/errors/500.html`.

## 1. Write the Template

`templates/errors/403.html`:

```html
{{/* extends "base.html" */}}
{{define "title"}}Not allowed{{end}}
{{define "content"}}
<h1>Not allowed</h1>
<p>You may not see {{.path}}.</p>
{{end}}
```

An error page gets:

| Value | Holds |
|---|---|
| `.status` | The status, such as `403` |
| `.message` | What went wrong. For a 500 it is `internal server error` unless the site is in debug mode |
| `.path` | The path that was asked for |
| `.static` | The static files' prefix |

An error page has no session, so it gets no `.user` or `.csrf_token`.

## 2. See It

In debug mode a 500 or a 404 shows the debug page instead. To see your
templates, run the site with debug off:

```sh
GOSWINGS_SERVER_DEBUG=false GOSWINGS_SECRET_KEY=dev-key-dev-key-dev-key-dev-key wings run
```

Statuses below 500 other than 404, such as 400, 403 and 405, render their
template in debug mode too.

## Which Status Gets Which Page

| A view or route | Status |
|---|---|
| `Err(HttpError::not_found())`, or no route matches | 404 |
| A route matches the path under another method | 405 |
| `Err(HttpError::forbidden())`, a missing permission, a failed CSRF check | 403 |
| `Err(HttpError::bad_request(..))`, typed input that does not fit | 400 |
| Any other error, or a panic | 500 |

A template that fails to render is logged, and the error is sent as plain
text, so a broken error page never hides the error.
