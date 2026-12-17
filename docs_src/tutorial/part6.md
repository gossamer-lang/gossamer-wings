---
title: "Tutorial 6: Static files - Gossamer Wings"
description: Give an app a stylesheet, link it from a template, and see how Wings serves static files under a content hash so browsers can keep them.
---

# Part 6: Static Files

Stylesheets, scripts and images are **static files**: Wings sends them as they
are. Each app has its static files in its `static` folder, and the project has
shared ones in `static/`.

## A Stylesheet for the Blog

Write `src/blog/static/blog/blog.css`:

```css
.meta, time { color: #666; font-size: 0.9em; }
.comment { border-top: 1px solid #ddd; padding: 0.5rem 0; }
.error { color: #b00020; }
```

As with templates, the file sits in a folder named after the app, so its path
is `blog/blog.css` and cannot clash with another app's `blog.css`.

## Link It

The base template decides what goes in `<head>`. Give it a `head` block that
pages may fill. Open `templates/base.html`:

```html
{{define "title"}}{{end}}{{define "head"}}{{end}}{{define "content"}}{{end -}}
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>{{template "title" .}}</title>
  <link rel="stylesheet" href="{{.static}}site.css">
  {{template "head" .}}
</head>
<body>
  <main>{{template "content" .}}</main>
</body>
</html>
```

The first line defines each block as empty, so a page that doesn't fill one
leaves it out. Then fill `head` in both blog templates, after the `title` line:

```html
{{define "head"}}<link rel="stylesheet" href="{{.static}}blog/blog.css">{{end}}
```

## Hashed URLs

Every page Wings renders gets `.static`, the prefix static files are served
under. Look at a page's source and you will see something like:

```html
<link rel="stylesheet" href="/static/43e12afff9f7/blog/blog.css">
```

The middle part is a hash of every static file's content. When any file
changes, the hash changes, so the URL does too. Wings therefore tells
browsers to keep static files for good: a browser never shows an old
stylesheet, and never asks again for one it has.

In a view, `ctx.static_url("blog/blog.css")` returns the same URL.

## Where Files Are Found

Wings looks in each app's `static` folder, in the order `src/main.gos` lists
the apps, then in the folders `[static] dirs` lists, `static` by default. The
first folder that holds a path wins. `[static] url` sets the prefix, `/static/`
by default.

[Part 7](part7.md) shapes the admin around the blog.
