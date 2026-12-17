---
title: Feeds, sitemaps and Markdown - Gossamer Wings
description: Atom feeds, sitemaps, Markdown pages and zip downloads in Gossamer Wings.
---

# Feeds, Sitemaps and Markdown

`wings::contrib` has routes that many sites need.

## Feeds

```gossamer
contrib::feed("feed.xml", atom)

fn atom(r: http::Request, ctx: Ctx) -> Result<feed::Feed, HttpError> {
    let base = views::site_url(ctx, r)
    let mut entries: Vec<feed::Entry> = #[]
    for post in newest(ctx)? {
        entries.push(feed::Entry {
            title: post.title
            url: base + ctx.reverse(POST, [("id", f"{post.id}")])?
            updated: time::Time::parse_rfc3339(post.published)?
            author: post.author
            html: markdown::render(post.body)
        })
    }
    Ok(feed::Feed { title: "Blog", url: base + "/", self_url: base + "/feed.xml", author: "Blog", entries })
}
```

`contrib::feed` serves `GET feed.xml` with the Atom feed the function builds.
A feed's URLs are absolute: `views::site_url(ctx, r)` returns the site's
address, from `[server] base_url` or the request, and `views::absolute(ctx, r,
path)` makes one URL absolute. `feed` and `markdown` are `web::feed` and
`web::markdown`.

## Sitemaps

```gossamer
contrib::sitemap("sitemap.xml", pages)

fn pages(ctx: Ctx) -> Result<Vec<sitemap::Url>, HttpError> {
    let mut out = contrib::named_pages(ctx, #[INDEX, ABOUT])?
    for post in all_posts(ctx)? {
        out.push(sitemap::Url { loc: ctx.reverse(POST, [("id", f"{post.id}")])?, lastmod: Some(post.updated) })
    }
    Ok(out)
}
```

A page's `loc` may be a path on the site, which is made absolute.
`contrib::named_pages(ctx, names)` lists the routes with those names, which
must have no captures. A site with more than 50,000 pages gets an index of
sitemaps, each part at `sitemap.xml?section=N`, as the protocol requires.

## Markdown Pages

```gossamer
contrib::markdown_page("about/", "pages/about.md", "page.html", name: ABOUT)
contrib::markdown_folder("docs/", "pages/docs", "page.html")
```

`markdown_page` serves one Markdown file at one path. `markdown_folder`
serves `pages/docs/<page>.md` at `docs/<page>`, including subfolders,
and `docs/` itself with `index.md`. The template reads the page's first heading
as `{{.title}}` and the page as `{{.html}}`:

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}<article>{{.html}}</article>{{end}}
```

List the folder in the app's `folders` so `wings build` packs it.

## Markdown in Your Pages

`web::markdown::render(text)` turns Markdown into HTML. It is safe for text
from visitors: HTML in it is shown as text. Put the result in a page with
`views::render_html`, which inserts it unchanged:

```gossamer
render_html::<Shown>(ctx, "blog/post.html", shown, #[("html", web::markdown::render(post.body))])
```

## Zip Downloads

```gossamer
fn export(_r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let posts = json::encode(all_posts(ctx)?)?
    Ok(contrib::zip_download("export.zip", #[("posts.json", posts.bytes())])?)
}
```

`contrib::zip_download(name, files)` returns a zip archive of the files (each a
path and its bytes) as a download named `name`.
