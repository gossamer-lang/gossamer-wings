---
title: "Tutorial 1: Projects and pages - Gossamer Wings"
description: Create a Gossamer Wings project, run the development server, add an app, and link two pages by route name.
---

# Part 1: Projects and Pages

## Create a Project

From the folder where you keep your code:

```sh
wings new mysite
cd mysite
```

The name is lowercase letters, digits and `_`, starting with a letter.
`wings new` writes:

```
mysite/
  project.toml          the package: its name and its dependency on Wings
  settings.toml         the site's settings
  src/main.gos          the program, which lists the site's apps
  src/pages/            the first app
    mod.gos             the app: its routes, migrations and folders
    views.gos           its views and routes
    templates/pages/    its templates
    static/pages/       its static files
  templates/            templates every app shares: base.html, error pages
  static/site.css       static files every app shares
  .mcp.json AGENTS.md   the setup for coding agents
  .gitignore
```

`src/main.gos` is the whole program:

```gossamer
use {pages, wings}

fn main() {
    wings::main(#[pages::app()])
}
```

`wings::main` reads `settings.toml` and runs the command the program was
started with: serving the site, applying migrations, listing routes, and so on.

## Run It

```sh
wings run
```

```
wings: serving on http://127.0.0.1:8000/
```

Open <http://127.0.0.1:8000/> and you will see the pages app's index page.
`wings run` builds the project and serves it. Stop it with Ctrl-C, and run it
again after you change the code.

`settings.toml` starts in development mode, with `debug = true`. In
development mode templates are read again on every request, and a failure
shows a page with the error, the call stack and the request. A live site
never shows these.

## Projects and Apps

A **project** is the site: its settings and the list of apps it runs. An
**app** is one part of the site: its routes, its tables, its templates and its
static files. The admin site and user accounts are apps that come with Wings.
Your apps sit beside them, and an app written for one site can be listed in
another.

Add an app for the blog:

```sh
wings startapp blog
```

It writes `src/blog/` and lists the app in `src/main.gos`:

```gossamer
use {blog, pages, wings}

fn main() {
    wings::main(#[pages::app(), blog::app()])
}
```

Open `src/blog/mod.gos`. An app is a plain value:

```gossamer
use {sqlx::migrate::Migration, wings}

/// The blog app: its routes, migrations, templates, and static files.
pub fn app() -> wings::App {
    wings::App {
        name: "blog"
        urls: views::urls()
        migrations: migrations()
        templates: "src/blog/templates"
        statics: "src/blog/static"
    }
}

/// The blog app's tables, one migration per change, in order.
pub fn migrations() -> Vec<Migration> {
    #[]
}
```

## A First View

A **view** takes a request and returns a response. Replace
`src/blog/views.gos` with:

```gossamer
use {std::http, wings::urls, wings::views::{Ctx, HttpError, text}}

/// The route name `reverse` uses for the blog index's URL.
pub const INDEX: String = "blog-index"

/// The blog app's routes.
pub fn urls() -> Vec<urls::Route> {
    #[urls::get("blog/", index, name: INDEX)]
}

fn index(_r: http::Request, _ctx: Ctx) -> Result<http::Response, HttpError> {
    text(200, "The posts will be listed here.")
}
```

`urls::get("blog/", index, name: INDEX)` sends a `GET` of `/blog/` to `index`.
A pattern has no leading `/`. The route's **name** is how the rest of the site
builds its URL, so a URL can change in one place. Keep names in `pub const`s,
so a typo is a compile error, not a broken link.

The view returns `Result<http::Response, HttpError>`. `text(200, ...)` is a
plain-text response. An error, such as `Err(HttpError::not_found())`, becomes
an error page.

Run the site and open <http://127.0.0.1:8000/blog/>.

## Link the Pages

The home page should link to the blog. Open `src/pages/views.gos` and give the
page the blog's URL, built from the route's name:

```gossamer
use {std::http, blog, wings::urls, wings::views::{Ctx, HttpError, render}}

/// The route name `reverse` uses for the pages index's URL.
pub const INDEX: String = "pages-index"

/// The pages app's routes.
pub fn urls() -> Vec<urls::Route> {
    #[urls::get("", index, name: INDEX)]
}

struct Index {
    title: String
    blog_url: String
}

fn index(_r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    render::<Index>(ctx, "pages/index.html", Index { title: "My site", blog_url: ctx.reverse(blog::views::INDEX)? })
}
```

`render::<Index>` renders a template with an `Index` value. The template reads
its fields by name. `ctx.reverse(name)` returns the URL of the route with that
name, or an error if no route has it.

Then the template, `src/pages/templates/pages/index.html`:

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}
<h1>{{.title}}</h1>
<p>Welcome. Read the <a href="{{.blog_url}}">blog</a>.</p>
{{end}}
```

The first line says the page extends `templates/base.html`, which holds the
HTML around every page. The page fills the base's `title` and `content`
blocks. `{{.title}}` writes the field `title`, escaped for HTML.

## Check the Routes

```sh
wings routes
```

```
GET     /                                        pages-index
GET     /blog/                                   blog-index
```

`wings check` builds the whole site without serving it, and reports anything
that does not load:

```sh
wings check
```

```
wings: 2 app(s), 2 route(s), static files at /static/43e12afff9f7/
```

[Part 2](part2.md) gives the blog a table of posts.
