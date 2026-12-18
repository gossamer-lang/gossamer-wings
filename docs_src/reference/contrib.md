---
title: "wings::contrib - Gossamer Wings"
description: "Reference for wings::contrib: feeds, sitemaps, Markdown pages and zip downloads."
---

# wings::contrib

Routes many sites want ([Feeds, sitemaps and Markdown](../topics/contrib.md)).

## Functions

### `feed`

```gossamer
pub fn feed(pattern: String, build: Fn(http::Request, Ctx) -> Result<feed::Feed, HttpError>, name: String = "") -> Route
```

A route that serves `GET pattern` with the Atom feed `build` creates for the request. A feed's URLs must be absolute; `views::absolute(ctx, r, path)` makes one.

### `sitemap`

```gossamer
pub fn sitemap(pattern: String, build: Fn(Ctx) -> Result<Vec<sitemap::Url>, HttpError>, name: String = "") -> Route
```

A route that serves `GET pattern` with a sitemap of the pages `build` lists. A page's `loc` can be a path on the site (`/blog/hello/`), which is made absolute (see `views::site_url`). If there are more pages than one sitemap holds (`web::sitemap::MAX_URLS`), they are split into parts at `pattern?section=N`, and `pattern` serves an index of the parts.

### `named_pages`

```gossamer
pub fn named_pages(ctx: Ctx, names: Vec<String>) -> Result<Vec<sitemap::Url>, errors::Error>
```

The pages of the routes named in `names`, which must have no captures, for a sitemap: `contrib::sitemap("sitemap.xml", |ctx| Ok(contrib::named_pages(ctx, #["home", "about"])?))`.

### `markdown_page`

```gossamer
pub fn markdown_page(pattern: String, file: String, template: String, name: String = "") -> Route
```

A route that serves `GET pattern` with the Markdown file `file`, rendered in the template `template`, which gets the first heading as `.title` and the page as `.html`.

### `markdown_folder`

```gossamer
pub fn markdown_folder(prefix: String, dir: String, template: String, name: String = "") -> Vec<Route>
```

A route that serves `GET {prefix}<page>` with `<page>.md` from the folder `dir` or its subfolders, and `{prefix}` itself with `index.md`.

### `zip_download`

```gossamer
pub fn zip_download(name: String, files: Vec<(String, Vec<u8>)>) -> Result<http::Response, errors::Error>
```

A zip archive named `name` containing `files` (each a path in the archive and its bytes), as a download.

## Constants

### `SITEMAP_SECTION`

```gossamer
pub const SITEMAP_SECTION: String = "section"
```

The query parameter that selects one part of a split sitemap.
