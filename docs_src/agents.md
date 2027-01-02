---
title: Agents
description: Gossamer Wings sets up new projects for coding agents, which check, render, request and migrate them through MCP. A site can offer agents its own MCP tools, resources and prompts.
---

# Agents

Agents get
development tools for building your site, and your site can offer agents tools,
resources and prompts of its own.

## The Development Tools

`wings new` adds two files for agents:

```json
{
  "mcpServers": {
    "gossamer": { "command": "gos", "args": ["mcp"] },
    "wings": { "command": "wings", "args": ["mcp"] }
  }
}
```

`.mcp.json` registers two MCP servers. `AGENTS.md` tells the agent to read
both skill cards first, and what to check after each change.

- **`gossamer`** (`gos mcp`) checks, builds, tests and formats Gossamer, and
  serves the language's skill card as `gossamer://skill-card`.
- **`wings`** (`wings mcp`) inspects and drives the project in the current
  folder, and serves the Wings skill card as `wings://skill-card`.

Every `wings` tool rebuilds the project first, so it always sees the agent's
latest edit. If the project doesn't compile, the tool returns the compiler's
errors.

| Tool | What it does |
|---|---|
| `wings_routes` | Lists every route: method, pattern, name, and an agent route's description |
| `wings_reverse` | Returns the URL of a named route |
| `wings_settings` | Shows the settings in effect, with secrets redacted |
| `wings_check` | Loads the settings, routes, database and templates, as `wings check` does |
| `wings_templates` | Lists the templates and the folder each comes from |
| `wings_render` | Renders one template with JSON data |
| `wings_request` | Serves one HTTP request in process and returns the status, headers and body |
| `wings_migrations` | Lists applied and pending migrations |
| `wings_migrate` | Applies the pending migrations |
| `wings_query` | Runs read-only SQL against the development database |
| `wings_execute` | Runs SQL that writes to the development database |
| `wings_startapp` | Adds an app |

The tools only run with `[server] debug = true` in `settings.toml`, so a
production site never exposes them.

## A Site's Tools

`urls::agent` turns a view into an MCP tool, not reachable over HTTP:

```gossamer
urls::agent("blog/{id}", post_detail_any, name: "read-post", about: "Read one post by id")
```

`input: Some(agents::schema::<Body>())` describes a JSON body the tool takes.

An agent route takes the policy of the group it is in. Under
`include("blog/", routes, policy: login_required("blog.publish"))`, a call by a
user without `blog.publish` gets a 403, and one without a user a 401, as in
`wings mcp`, whose calls have no user. `max_body_bytes` applies too.
`rate_limit` does not: `[agents] calls_per_minute` limits each key.

Tools, resources and prompts, below, have no route and so no policy: check
`ctx.user()` in them.

A typed tool with no route. Input of the wrong shape gets an error that names
the field:

```gossamer
pub struct Search {
    word: String
}

pub struct Found {
    titles: Vec<String>
}

pub fn search(input: Search, ctx: Ctx) -> Result<Found, HttpError> {
    let mut db = ctx.db()?
    let posts = sqlx::all::<Post>(&mut db, query::select("posts"))?
    Ok(Found { titles: posts.filter(|p| p.title.contains(input.word)).map(|p| p.title) })
}

wings::App {
    name: "blog"
    tools: #[agents::tool::<views::Search, views::Found>("search-posts", "Posts whose title contains a word", views::search)]
}
```

## A Site's Resources

A resource is a document an agent reads at a URI. The function runs on each
read:

```gossamer
pub struct PostRef {
    id: i64
}

pub fn post_text(p: PostRef, ctx: Ctx) -> Result<agents::Contents, HttpError> {
    let mut db = ctx.db()?
    let post = sqlx::optional::<Post>(&mut db, query::select("blog_posts").where_eq("id", p.id))?.ok_or(HttpError::not_found())?
    Ok(agents::text(f"# {post.title}\n\n{post.body}"))
}

wings::App {
    name: "blog"
    resources: #[
        agents::resource("blog://about", about, name: "about", about: "What the blog covers")
        agents::resource_with::<PostRef>("blog://posts/{id}", post_text, name: "post", about: "One post", mime_type: "text/markdown")
    ]
}
```

- `{id}` matches text up to a `/`, and `{+path}`, at the end, the rest. Agents
  see a URI with captures as a template.
- `resource` takes a `Fn(Ctx)`, which reads a capture with `ctx.param("id")`.
  `resource_with` decodes the captures into a struct.
- `agents::text` returns text and `agents::binary` bytes, such as an image.

## A Site's Prompts

A prompt is a message a person picks by name in their client, often as a slash
command. The fields of its struct are the arguments they fill in:

```gossamer
pub struct Week {
    number: i64
    tone: String = "friendly"
}

pub fn weekly(w: Week, _ctx: Ctx) -> Result<Vec<agents::Message>, HttpError> {
    Ok(#[agents::user(f"Write a {w.tone} summary of the posts of week {w.number}.")])
}

prompts: #[agents::prompt::<Week>("weekly-summary", "Sums up a week of posts", weekly)]
```

A field with a default, or an `Option`, may be left out. `agents::assistant`
makes a message from the assistant, to show it how to go on.

`wings mcp` lists the site's agent routes, tools, resources and prompts beside
the development tools, so an agent can use them while it builds them.

## Agents in Production

Off by default:

```toml
[agents]
enabled = true
url = "/agents/mcp"        # the default
calls_per_minute = 60      # per key or token subject; past it the response is 429
```

The endpoint serves the site's agent routes, tools, resources and prompts over
Streamable HTTP, never the development tools. It speaks MCP `2026-07-28` and
the versions before it, and keeps no sessions, so any of a site's servers can
take any request. A web page of another site gets a 403 unless `[csrf]
trusted_origins` lists it. Each request carries a user's API key:

```sh
wings agent-key ada laptop
```

The command prints the key once; the site stores only a digest of it. An agent sends
it as `Authorization: Bearer <key>`, and every function reads the key's user
from `ctx.user()`. `auth::revoke_api_key` ends a key.

MCP clients that sign in through OAuth take a token from an identity provider
instead. Turn on the `jwt` backend with the endpoint's address as an audience
([JWTs from an identity provider](topics/auth.md#jwts-from-an-identity-provider)):

```toml
[auth]
backends = ["password", "api_key", "jwt"]

[jwt]
issuer = "https://login.example.com/"
audiences = ["https://example.com/agents/mcp"]
```

The site then publishes `/.well-known/oauth-protected-resource/agents/mcp`
(RFC 9728), naming the issuer, and its 401 responses point to it, so a client
finds where to get a token. Each token's subject has its own
`calls_per_minute`.

## After Every Change

`AGENTS.md` asks the agent to:

1. call `wings_check`;
2. call `wings_request` on each route it changed, and read the status and body;
3. run `gos test`, then `gos test --native` before it finishes.
