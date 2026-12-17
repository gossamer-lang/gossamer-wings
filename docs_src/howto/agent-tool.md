---
title: Offer a tool to agents - Gossamer Wings
description: Let AI agents call a Gossamer Wings site over MCP - a typed tool, trying it in development, and turning on the production endpoint with API keys.
---

# Offer a Tool to Agents

A site can offer typed tools that AI agents call over MCP. A tool takes JSON
input decoded into a struct, and returns a struct as JSON.

## 1. Write the Tool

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
    let posts = sqlx::all::<Post>(&mut db, query::select("blog_posts").filter("title", Op::ILike, query::contains_pattern(input.word)))?
    Ok(Found { titles: posts.map(|p| p.title) })
}
```

Input that doesn't decode into `Search` is refused before the function runs,
with an error naming the field. The tool reads the calling user from
`ctx.user()`.

## 2. List It in the App

```gossamer
use wings::agents

pub fn app() -> wings::App {
    wings::App {
        name: "blog"
        urls: views::urls()
        tools: #[agents::tool::<views::Search, views::Found>("search-posts", "Published posts whose title contains a word", views::search)]
    }
}
```

The description is what an agent reads to decide when to call the tool, so
say what it does and what it returns. A name is letters, digits, `_`, `-` and
`.`, and may not start with `wings_`.

A view the site already has can be a tool too, with `urls::agent`
([Agents](../agents.md#a-sites-tools)).

## 3. Try It in Development

`wings mcp` lists the site's tools next to the development tools, so a coding
agent working on the site can call `search-posts` while it builds the site.

## 4. Turn On the Endpoint

A live site accepts agents only when configured to:

```toml
[agents]
enabled = true
```

Agents then reach the site's tools over MCP at `/agents/mcp`, each request
carrying an API key:

```sh
./mysite agent-key ada research-bot
```

The key is printed once. The agent sends it as `Authorization: Bearer <key>`,
and calls as that user, up to `[agents] calls_per_minute` (60) a minute. Past
that it gets a 429. `auth::revoke_api_key` ends a key.

This endpoint serves only the site's tools and agent routes, never the
development tools.
