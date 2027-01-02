---
title: "wings::agents"
description: "Reference for wings::agents: tools, resources and prompts for AI agents, and the production endpoint."
---

# wings::agents

The tools, resources and prompts a site offers agents, and the endpoint they use ([Agents](../agents.md)).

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

### `Resource`

```gossamer
pub struct Resource
```

A document an app offers agents at a URI, and the function that reads it.

| Field | Meaning |
|---|---|
| `uri: String` |  |
| `name: String` |  |
| `about: String` |  |
| `mime_type: String` |  |

### `Prompt`

```gossamer
pub struct Prompt
```

Messages an app offers under a name, which a person picks to start or steer a conversation, the arguments they fill in, and the function that writes the messages.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `about: String` |  |
| `arguments: Vec<mcp::Argument>` |  |

### `Contents`

```gossamer
pub type Contents = mcp::Contents
```

What a resource contains: `text` or `binary` makes it.

### `Message`

```gossamer
pub type Message = mcp::Message
```

One message of a prompt: `user` or `assistant` makes it.

### `Endpoint`

```gossamer
pub struct Endpoint
```

The production endpoint for agents, at `[agents] url`: MCP over Streamable HTTP, accepting bearer tokens the site's backends accept (API keys from `wings agent-key`, and with the `jwt` backend, tokens from the identity provider), each limited to `[agents] calls_per_minute`.

| Method | Does |
|---|---|
| `serve(&self, r: http::Request) -> http::Response` | The response to an agent's request: a 401 without a token the backends accept, a 429 over the token's calls per minute, and the MCP reply otherwise. |
| `metadata(&self, r: http::Request) -> http::Response` | The Protected Resource Metadata (RFC 9728) for the endpoint: its URL and the `[jwt]` issuer that grants tokens for it. A 404 unless the `jwt` backend is on. |

## Functions

### `tool`

```gossamer
pub fn tool<In, Out>(name: String, about: String, run: Fn(In, Ctx) -> Result<Out, HttpError>) -> Tool
```

A tool called `name` that decodes its input into `In`, runs `run`, and returns its `Out` as JSON. Input that does not decode is a 400 that names the field.

### `resource`

```gossamer
pub fn resource(uri: String, read: Fn(Ctx) -> Result<Contents, HttpError>, name: String, about: String, mime_type: String = "text/plain") -> Resource
```

The resource at `uri` (`blog://about`), which `read` reads. A `{name}` in the URI matches any text up to a `/`, and a `{+name}` at its end matches the rest; `ctx.param(name)` gets the text.

### `resource_with`

```gossamer
pub fn resource_with<In>(uri: String, read: Fn(In, Ctx) -> Result<Contents, HttpError>, name: String, about: String, mime_type: String = "text/plain") -> Resource
```

A `resource` whose `read` takes the URI's captures as an `In`. Captures that do not fit are an error that names the field.

### `prompt`

```gossamer
pub fn prompt<In>(name: String, about: String, write: Fn(In, Ctx) -> Result<Vec<Message>, HttpError>) -> Prompt
```

The prompt `name`, whose arguments are the fields of `In`. A field with a default, or an `Option`, may be left out. Arguments that do not fit are an error that names the field.

### `text`

```gossamer
pub fn text(body: String) -> Contents
```

Text, as a resource's contents.

### `binary`

```gossamer
pub fn binary(bytes: Vec<u8>) -> Contents
```

Bytes, such as an image, as a resource's contents.

### `user`

```gossamer
pub fn user(body: String) -> Message
```

A prompt's message from the person who uses it.

### `assistant`

```gossamer
pub fn assistant(body: String) -> Message
```

A prompt's message from the assistant, which shows it how to begin or go on.

### `schema`

```gossamer
pub fn schema<T>() -> json::Value
```

The JSON Schema of `T`, for an `agent` route's `input`.

### `check_names`

```gossamer
pub fn check_names(urls: Urls, tools: Vec<Tool>, resources: Vec<Resource> = #[], prompts: Vec<Prompt> = #[]) -> Result<(), errors::Error>
```

Rejects a name or URI used twice among `urls`' agent routes and `tools`, among `resources`, and among `prompts`; one the development tools hold (`wings_`, `wings:`); a URI that is not one; and anything missing a name or description.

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

### `mcp_resources`

```gossamer
pub fn mcp_resources(site: Site) -> Vec<mcp::Resource>
```

The MCP resources of `site`.

### `resources_for`

```gossamer
pub fn resources_for(site: Frozen<Site>, user: Option<User>) -> Vec<mcp::Resource>
```

The MCP resources of `site` read as `user`, which each gets from `ctx.user()`.

### `mcp_prompts`

```gossamer
pub fn mcp_prompts(site: Site) -> Vec<mcp::Prompt>
```

The MCP prompts of `site`.

### `prompts_for`

```gossamer
pub fn prompts_for(site: Frozen<Site>, user: Option<User>) -> Vec<mcp::Prompt>
```

The MCP prompts of `site` filled in as `user`, which each gets from `ctx.user()`.

### `endpoint`

```gossamer
pub fn endpoint(site: Frozen<Site>) -> Endpoint
```

The endpoint that serves `site`'s agent routes, tools, resources and prompts.

### `metadata_path`

```gossamer
pub fn metadata_path(site: Frozen<Site>) -> String
```

The path of the endpoint's OAuth 2.0 Protected Resource Metadata (RFC 9728), which MCP clients read to find the identity provider to get a token from: `/.well-known/oauth-protected-resource/agents/mcp`.
