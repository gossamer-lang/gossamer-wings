---
title: wings::agents - Gossamer Wings
description: Reference for wings::agents: tools for AI agents and the production endpoint.
---

# wings::agents

Tools a site offers agents, and the endpoint agents use to call them ([Agents](../agents.md)).

## Types

### `Tool`

```gossamer
pub struct Tool
```

A tool an app offers agents without a route: its name, description, input JSON Schema, and the function that handles it.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `about: String` |  |
| `input: json::Value` |  |

### `Endpoint`

```gossamer
pub struct Endpoint
```

The production endpoint for agents, at `[agents] url`: MCP over Streamable HTTP, accepting only API keys issued by `wings::auth` (`wings agent-key`), each limited to `[agents] calls_per_minute`.

| Method | Does |
|---|---|
| `serve(&self, r: http::Request) -> http::Response` | The response to an agent's request: a 401 without a valid key, a 429 over the key's calls per minute, and the MCP reply otherwise. |

## Functions

### `tool`

```gossamer
pub fn tool<In, Out>(name: String, about: String, run: Fn(In, Ctx) -> Result<Out, HttpError>) -> Tool
```

A tool called `name` that decodes its input into `In`, runs `run`, and returns its `Out` as JSON. Input that does not decode is a 400 that names the field.

### `schema`

```gossamer
pub fn schema<T>() -> json::Value
```

The JSON Schema of `T`, for an `agent` route's `input`.

### `check_names`

```gossamer
pub fn check_names(urls: Urls, tools: Vec<Tool>) -> Result<(), errors::Error>
```

Rejects duplicate names among `urls`' agent routes and `tools`, tool names that start with the development tools' prefix, and tools missing a name or description.

### `mcp_tools`

```gossamer
pub fn mcp_tools(site: Site) -> Vec<mcp::Tool>
```

The MCP tools of `site`: each `agent` route, then each app tool.

### `tools_for`

```gossamer
pub fn tools_for(site: Frozen<Site>, user: Option<User>) -> Vec<mcp::Tool>
```

The MCP tools of `site` called as `user`: each view and tool gets the user from `ctx.user()`.

### `endpoint`

```gossamer
pub fn endpoint(site: Frozen<Site>) -> Endpoint
```

The endpoint that serves `site`'s agent routes and tools.
