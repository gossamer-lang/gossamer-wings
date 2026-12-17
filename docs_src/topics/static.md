---
title: Static files - Gossamer Wings
description: How Gossamer Wings serves stylesheets, scripts and images - where they are found, hashed URLs that browsers keep for good, and linking them from templates and views.
---

# Static Files

Static files are sent as they are: stylesheets, scripts, images, fonts. Each
app has its static files in its `statics` folder, and the project has shared
ones in `static/`.

```
src/blog/static/blog/blog.css
src/blog/static/blog/logo.svg
static/site.css
```

Keep an app's files under a folder named after it, so two apps' `style.css`
never clash.

## Linking Them

Every page gets `.static`, the prefix files are served under:

```html
<link rel="stylesheet" href="{{.static}}blog/blog.css">
<img src="{{.static}}blog/logo.svg" alt="">
```

In a view, `ctx.static_url("blog/blog.css")` returns the same URL.

## Hashed URLs

Files are served under `[static] url` plus a hash of every static file's path
and content: `/static/3f9a12c4e5b6/blog/blog.css`. When any file is added,
removed or changed, the hash changes, and so does every URL. Wings therefore
sends them with `Cache-Control: public, max-age=31536000, immutable`: a browser
caches each file for a year, never asks for it again, and never shows an old one.

The hash is computed when the site starts, so restart `wings run` after
adding or changing a static file.

## Where Files Are Found

| In order | Folder |
|---|---|
| 1 | Each app's `statics` folder, in the order the program lists the apps |
| 2 | Each folder `[static] dirs` lists, `["static"]` by default |

The first folder holding a path wins, so the project can replace an app's file
by writing one at the same path in `static/`.

| Key | Default | Meaning |
|---|---|---|
| `[static] url` | `"/static/"` | The prefix static URLs start with |
| `[static] dirs` | `["static"]` | The project's static folders, after the apps' |

## On a Live Site

`wings build` packs every static folder with the program, and the program
serves them itself. To have a proxy or a CDN serve them instead, point it at
the packed folders under the same prefix; the hashed URLs work the same
there.

Files visitors upload are not static files: see [Uploads](media.md).
