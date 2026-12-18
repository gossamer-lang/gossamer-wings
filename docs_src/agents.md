---
title: Agents - Gossamer Wings
description: Gossamer Wings sets up new projects for coding agents. Agents can check, render, request and migrate the project through MCP, and your views can become MCP tools.
---

# Agents

Wings works as well with a coding agent as it does in an editor. Agents get
development tools for building your site, and your site can offer tools to
agents.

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
| `wings_templates` | Lists the templates and where each is found |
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

A route can serve agents as well as browsers. `urls::agent` turns a view into
an MCP tool. Agents call it as a tool; it isn't reachable over HTTP:

```gossamer
urls::agent("blog/{id}", post_detail_any, name: "read-post", about: "Read one post by id")
```

`input: Some(agents::schema::<Body>())` describes a JSON body the tool takes.

An app can also offer a typed tool with no route behind it. The input is
decoded into `In` before `run` is called, and input of the wrong shape is
refused with an error that names the field:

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

The `wings` development server lists the site's agent routes and app tools
beside the development tools, so an agent can call them while it builds them.

## Agents in Production

A deployed site accepts agents only when you turn it on:

```toml
[agents]
enabled = true
url = "/agents/mcp"        # the default
calls_per_minute = 60      # per key or token subject; past it the response is 429
```

The endpoint serves MCP over Streamable HTTP and serves the site's agent
routes and app tools, never the development tools. Each request carries an
API key that `wings::auth` issued to a user:

```sh
wings agent-key ada laptop
```

The key is printed once; the site stores only a digest of it. An agent sends
it as `Authorization: Bearer <key>`, and views and tools read the key's user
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
