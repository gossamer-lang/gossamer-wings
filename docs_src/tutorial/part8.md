---
title: "Tutorial 8: Shipping - Gossamer Wings"
description: Build a Gossamer Wings site for a server, set its secret key and address, migrate, and run it, with an optional tool for agents.
---

# Part 8: Shipping

The site runs on your machine in development mode. On a server it runs as a
native program with development mode off.

## Before You Build

Run the tests on both tiers:

```sh
gos test
gos test --native
```

## Build

```sh
wings build
```

```
wings: built dist/mysite-0.1.0
wings: on the server, set GOSWINGS_SECRET_KEY and GOSWINGS_SERVER_ADDR, then run ./mysite migrate and ./mysite run in that folder
```

`dist/mysite-0.1.0` contains:

- `mysite`, the site as one native program built with `--release`;
- the templates and static files of every app and of the project;
- `settings.toml`, with `debug` turned off and the secret key left out.

The name and version come from `project.toml`. Change the version before the
next build: `wings build` won't overwrite an existing folder. To build for
another platform `gos` supports, pass its target:
`wings build --target x86_64-unknown-linux-musl`.

## Run It on the Server

Copy the folder to the server. Then, in it:

```sh
export GOSWINGS_SECRET_KEY="a long random string, kept secret"
export GOSWINGS_SERVER_ADDR=0.0.0.0:8000
./mysite migrate
./mysite run
```

Any setting can be given as an environment variable named
`GOSWINGS_<SECTION>_<KEY>`, so secrets stay out of files. The **secret
key** signs session cookies, CSRF tokens and mailed links. Keep it the same
across restarts and across every server of the site, or signed-in visitors
are signed out.

The program accepts the same commands as `wings` does in the project:
`./mysite routes`, `./mysite check`, `./mysite createsuperuser`.

## On a Live Site

With `debug = false`:

- an error page shows the status, not what failed;
- templates are read once and kept;
- session and CSRF cookies go over HTTPS only (`[sessions] secure`), so put
  the site behind HTTPS: [Serve HTTPS](../howto/https.md) or
  [Run behind a proxy](../howto/proxy.md);
- the development tools for coding agents are turned off.

[Deployment](../topics/deployment.md) covers PostgreSQL, several servers,
uploads and the cache on a live site.

## A Tool for Agents

A site can offer typed tools to AI agents over MCP. Add to
`src/blog/views.gos`:

```gossamer
pub struct Search {
    word: String
}

pub struct Found {
    titles: Vec<String>
}

/// The published posts whose title contains a word.
pub fn search(input: Search, ctx: Ctx) -> Result<Found, HttpError> {
    let mut db = ctx.db()?
    let posts = sqlx::all::<Post>(&mut db, published()?.filter("title", Op::ILike, query::contains_pattern(input.word)))?
    Ok(Found { titles: posts.map(|p| p.title) })
}
```

and list it in the app, in `src/blog/mod.gos` (with `use wings::agents`):

```gossamer
tools: #[agents::tool::<views::Search, views::Found>("search-posts", "Published posts whose title contains a word", views::search)]
```

In development, `wings mcp` lists the tool next to the development tools, so a
coding agent can call it while it works on the site. A live site accepts agents
once `[agents] enabled = true` is set, each with an API key from
`wings agent-key USER`. [Agents](../agents.md) has the details.

## Done

That's the whole blog: tables, pages, a form, tests, styles, an admin and a
build. [What next](next.md) suggests where to go from here.
