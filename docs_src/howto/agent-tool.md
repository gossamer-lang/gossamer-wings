---
title: Offer tools and resources to agents
description: Let AI agents use a Gossamer Wings site over MCP - a typed tool, a resource, a prompt, trying them in development, and turning on the production endpoint with API keys.
---

# Offer Tools and Resources to Agents

A site can offer AI agents typed tools to call, resources to read and prompts
to start from, over MCP. A tool takes its JSON input as a struct, and returns a
struct as JSON.

## 1. Write the Tool

```gossamer
pub struct Search {
    word: String
}

pub struct Found {
    titles: Vec<String>
}

/// The posts whose title contains a word.
pub fn search(input: Search, ctx: Ctx) -> Result<Found, HttpError> {
    let mut db = ctx.db()?
    let posts = sqlx::all::<Post>(&mut db, query::select("blog_posts").filter("title", Op::ILike, query::contains_pattern(input.word)))?
    Ok(Found { titles: posts.map(|p| p.title) })
}
```

Wings refuses input that doesn't decode into `Search` before the function
runs, with an error naming the field. The tool reads the calling user from
`ctx.user()`.

## 2. List It in the App

```gossamer
use wings::agents

pub fn app() -> wings::App {
    wings::App {
        name: "blog"
        urls: views::urls()
        tools: #[agents::tool::<views::Search, views::Found>("search-posts", "Posts whose title contains a word", views::search)]
    }
}
```

The description is what an agent reads to decide when to call the tool, so
say what it does and what it returns. A name is letters, digits, `_`, `-` and
`.`, and may not start with `wings_`.

A view the site already has can be a tool too, with `urls::agent`
([Agents](../agents.md#a-sites-tools)).

## 3. Add a Resource and a Prompt

A resource is a document at a URI. This one reads one post:

```gossamer
pub struct PostRef {
    id: i64
}

pub fn post_text(p: PostRef, ctx: Ctx) -> Result<agents::Contents, HttpError> {
    let mut db = ctx.db()?
    let post = sqlx::optional::<Post>(&mut db, query::select("blog_posts").where_eq("id", p.id))?.ok_or(HttpError::not_found())?
    Ok(agents::text(f"# {post.title}\n\n{post.body}"))
}
```

A prompt is a message a person picks by name:

```gossamer
pub struct Topic {
    topic: String
}

pub fn outline(t: Topic, _ctx: Ctx) -> Result<Vec<agents::Message>, HttpError> {
    Ok(#[agents::user(f"Outline a post about {t.topic}. Search the blog first, so it repeats nothing.")])
}
```

List both in the app:

```gossamer
resources: #[agents::resource_with::<views::PostRef>("blog://posts/{id}", views::post_text, name: "post", about: "One post", mime_type: "text/markdown")]
prompts: #[agents::prompt::<views::Topic>("outline-post", "Outlines a new post", views::outline)]
```

## 4. Try Them in Development

`wings mcp` lists the site's tools, resources and prompts next to the
development tools, so a coding agent working on the site can call
`search-posts` while it builds the site.

## 5. Turn On the Endpoint

Off by default:

```toml
[agents]
enabled = true
```

Agents then reach all three over MCP at `/agents/mcp`, each request carrying an
API key:

```sh
./mysite agent-key ada research-bot
```

The command prints the key once. The agent sends it as `Authorization: Bearer <key>`,
and calls as that user, up to `[agents] calls_per_minute` (60) a minute. Past
that it gets a 429. `auth::revoke_api_key` ends a key.

This endpoint never serves the development tools.
