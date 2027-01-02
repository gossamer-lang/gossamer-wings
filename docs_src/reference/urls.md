---
title: "wings::urls"
description: "Reference for wings::urls: routes, patterns, typed input and the route table."
---

# wings::urls

Routes and the table they compile into ([URLs and routing](../topics/urls.md)).

## Types

### `View`

```gossamer
pub type View = Fn(http::Request, Ctx) -> Result<http::Response, HttpError>
```

A view: a request and its context in, a response or an HTTP error out.

### `SocketView`

```gossamer
pub type SocketView = Fn(http::Request, websocket::Conn, Ctx)
```

A socket handler: the upgrade request, the open connection, and the context. The connection closes when the handler returns.

### `Route`

```gossamer
pub struct Route
```

A route: a pattern, a handler, and the requests it handles: an HTTP method (any method when empty), `SOCKET` for a WebSocket upgrade, or `AGENT` for an agent's tool call. `reverse` builds URLs by `name`, which is also an agent route's tool name. `about` describes the route, and `input` is the JSON Schema of its typed input (null for none); an agent route's tool and the site's OpenAPI document use both.

| Field | Meaning |
|---|---|
| `method: String` |  |
| `pattern: String` |  |
| `name: String` |  |
| `about: String = ""` |  |
| `input: json::Value = json::Value::Null` |  |
| `app: String = ""` | The app the route belongs to, which the site fills in. |
| `policy: Policy = Policy {}` | What the route requires (see `Policy`); nothing unless set. |

### `Urls`

```gossamer
pub struct Urls
```

A compiled route table: which route matches a request's path and method, and each named route's URL.

| Method | Does |
|---|---|
| `resolve(&self, method: String, path: String, upgrade: bool = false) -> Match` | The route for `method` and `path`. A WebSocket `upgrade` only matches `socket` routes, and any other request only matches method routes; `agent` routes run only as tools, never here. Of the routes whose pattern matches, the first that accepts the method wins; a `GET` route also handles `HEAD`. |
| `has_socket_routes(&self) -> bool` | Whether any route is a `socket` route (see the `sockets` field). |
| `event_name(&self, index: i64) -> String` | The name events use for the route at `index`: its name, or its pattern if it has none. |
| `plan(&self, index: i64) -> Option<RoutePlan>` | The plan of the route at `index` from `Match::Found`. |
| `stateful(&self) -> bool` | Whether any route uses request state: a session, a CSRF check, or a login, each signed with the site's key. |
| `preflight(&self, path: String) -> Option<http::Response>` | The CORS preflight response for `path`, from the first matching route whose policy sets `cors`. |
| `documented(&self) -> Vec<RouteDoc>` | Every route reachable over HTTP (not `socket` or `agent` routes), in table order, as the OpenAPI document describes them. |
| `agents(&self) -> Vec<AgentRoute>` | Every `agent` route, in table order. |
| `captures_of(&self, name: String) -> Vec<String>` | The names of the captures in the pattern of the route named `name`, in order; empty when no route has that name. |
| `reverse(&self, name: String, args: [(String, String)] = []) -> Result<String, errors::Error>` | The URL of the route named `name`, with its captures filled from `args`. An unknown name, or a capture whose value is missing from `args` or has no segment, is an error. |
| `table(&self) -> Vec<(String, String, String)>` | `(method, pattern, name)` of every route, in the order they match. |

### `Match`

```gossamer
pub enum Match
```

The result of matching a request's path and method.

| Variant | Meaning |
|---|---|
| `Found(View, Vec<(String, String)>, i64)` | A route matches, with the path's captures and the route's index. |
| `Upgrade(SocketView, Vec<(String, String)>)` | A `socket` route matches the upgrade, with the path's captures. |
| `WrongMethod(Vec<String>)` | A route matches the path but not the method; these methods would. |
| `UpgradeRequired` | Only a `socket` route matches the path, and the request is not an upgrade. |
| `NotFound` |  |

### `RouteDoc`

```gossamer
pub struct RouteDoc
```

What the site's OpenAPI document says about a route (see `Route`).

| Field | Meaning |
|---|---|
| `method: String` |  |
| `pattern: String` |  |
| `name: String` |  |
| `about: String` |  |
| `input: json::Value` |  |
| `app: String` |  |
| `policy: Policy` |  |

### `AgentRoute`

```gossamer
pub struct AgentRoute
```

An `agent` route as a tool: its name, pattern, description, input schema, view, and the plan of its policy, if it has one.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `pattern: String` |  |
| `about: String` |  |
| `input: json::Value` |  |
| `view: View` |  |
| `plan: Option<RoutePlan>` |  |

## Functions

### `path`

```gossamer
pub fn path(pattern: String, view: View, name: String = "", policy: Policy = Policy
```

A view for every method at `pattern` (`"posts/{id}"`), named `name` for `reverse`.

### `get`

```gossamer
pub fn get(pattern: String, view: View, name: String = "", policy: Policy = Policy
```

A view for `GET` (and `HEAD`) at `pattern`.

### `post`

```gossamer
pub fn post(pattern: String, view: View, name: String = "", policy: Policy = Policy
```

A view for `POST` at `pattern`.

### `put`

```gossamer
pub fn put(pattern: String, view: View, name: String = "", policy: Policy = Policy
```

A view for `PUT` at `pattern`.

### `delete`

```gossamer
pub fn delete(pattern: String, view: View, name: String = "", policy: Policy = Policy
```

A view for `DELETE` at `pattern`.

### `path_with`

```gossamer
pub fn path_with<In>(pattern: String, view: Fn(http::Request, In, Ctx) -> Result<http::Response, HttpError>, name: String = "", policy: Policy = Policy
```

A view taking typed input `In` for every method at `pattern`: Wings fills `In` from the captures, then the query, then the body (see `input::decode`), and a request that does not fit gets a 400 before the view runs.

### `get_with`

```gossamer
pub fn get_with<In>(pattern: String, view: Fn(http::Request, In, Ctx) -> Result<http::Response, HttpError>, name: String = "", policy: Policy = Policy
```

A view taking typed input `In` for `GET` (and `HEAD`) at `pattern`.

### `post_with`

```gossamer
pub fn post_with<In>(pattern: String, view: Fn(http::Request, In, Ctx) -> Result<http::Response, HttpError>, name: String = "", policy: Policy = Policy
```

A view taking typed input `In` for `POST` at `pattern`.

### `put_with`

```gossamer
pub fn put_with<In>(pattern: String, view: Fn(http::Request, In, Ctx) -> Result<http::Response, HttpError>, name: String = "", policy: Policy = Policy
```

A view taking typed input `In` for `PUT` at `pattern`.

### `delete_with`

```gossamer
pub fn delete_with<In>(pattern: String, view: Fn(http::Request, In, Ctx) -> Result<http::Response, HttpError>, name: String = "", policy: Policy = Policy
```

A view taking typed input `In` for `DELETE` at `pattern`.

### `socket`

```gossamer
pub fn socket(pattern: String, handler: SocketView, name: String = "") -> Route
```

A handler for a WebSocket upgrade at `pattern`.

### `agent`

```gossamer
pub fn agent(pattern: String, view: View, name: String, about: String, input: Option<json::Value> = None) -> Route
```

A view that agents call as the tool `name`, described by `about`, taking a body that matches the JSON Schema `input` (any JSON when null). Agents can only call it as a tool, never over HTTP.

### `include`

```gossamer
pub fn include(prefix: String, routes: Vec<Route>, policy: Policy = Policy
```

`routes` mounted under `prefix` (`"blog/"`), as a site mounts an app's routes. Each route takes from `policy` any parts it leaves unset.

### `valid_tool_name`

```gossamer
pub fn valid_tool_name(name: String) -> bool
```

Whether `name` is a valid tool name: letters, digits, `_`, `-`, and `.`.

### `compile_all`

```gossamer
pub fn compile_all(routes: Vec<Route>) -> Result<Urls, errors::Error>
```

Builds the route table. A pattern that does not compile, two routes with the same name, an `agent` route without a name or `about`, and a name starting with `wings_` (reserved for the development tools) are each an error that names the route.

## Constants

### `SOCKET`

```gossamer
pub const SOCKET: String = "SOCKET"
```

The method name of a `socket` route.

### `AGENT`

```gossamer
pub const AGENT: String = "AGENT"
```

The method name of an `agent` route.

### `RESERVED_PREFIX`

```gossamer
pub const RESERVED_PREFIX: String = "wings_"
```

The prefix of the development tools' names, which no route may take.
