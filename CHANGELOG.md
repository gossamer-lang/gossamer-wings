# Changelog

## 0.2.1 - Templates without a signed-in user

- Fixed: a template that asks for `.user`, as in `{{if .user}}`, no longer fails when nobody is signed in, on a route without a session, or on an error page. `.user` is empty there. A page's own `user` field is kept.
- `wings check`, and `wings run` in debug mode, say how many migrations have not run.
- `wings new` accepts a name with a hyphen, such as `my-site`.
- A route with captures (`posts/{id}`) costs less to find: its path is matched where it is, without being split into strings.
- A typed view (`get_with` and the others) costs less to call when the request names every field of its input in the path and the query.
- Requires Gossamer 0.94.3, whose server does less work and uses less memory for each request.

## 0.2.0 - Faster routing and Gossamer 0.94.1

- A request costs far less to route: a route without captures or a policy answers straight from the route table, a route with captures (`posts/{id}`) is looked for only among the routes that can match its first path segment, and the error pages, upgrades, and policy checks no longer weigh on a request that needs none of them.
- `[server] gzip_level` (or `GOSWINGS_SERVER_GZIP_LEVEL`) sets how hard the `compress_gzip` observer compresses, from 1 (fastest) to 9 (smallest). It is 6 unless set, which favors small responses.
- Fixed: in a project that is not a Wings site, such as the Wings repository, `wings mcp`, `wings help`, and any command `wings` did not know ran the project's program with that command. When that program was `wings` itself, it started copies of itself without end. The site commands now say that the folder is not a Wings site.
- `wings mcp` in such a project still serves its skill card and settings reference.
- `wings mcp` lists the development tools while the project does not build; calling one answers the compile error.
- Fixed: on PostgreSQL, the admin's list sorted by a column in which rows are equal could show a row on two pages and leave another out. Such rows are now ordered by their key.
- Requires Gossamer 0.94.1, whose server answers requests with much less CPU, holds little memory for a connection between requests, spreads connections over every core, no longer grows its memory while many clients connect and leave, and keeps a site for the life of the server so requests on different cores no longer update reference counts they share.

## 0.1.2 - Gossamer 0.93.5

- New projects from `wings new` start on Gossamer 0.93.5.
- Requires Gossamer 0.93.5, which fixes same-named structs in two modules on the VM, so `wings run` builds such values correctly.

## 0.1.1 - Gossamer 0.93.4

- Lower CPU use while a site is idle.
- A project with a module named like a standard one, such as `collections`, builds when it uses `sync::Map`.
- Requires Gossamer 0.93.4.

## 0.1.0 - Initial release

- The `wings` command: `wings new`, `wings run`, `wings migrate`, and commands an app adds.
- Routing with named routes, typed views that parse a request into a struct, and per-route caching, CORS, security headers, rate limits and body size limits.
- Templates with inheritance, static files, and uploaded media.
- Migrations and queries through sqlx, on the built-in terndb or on PostgreSQL with one setting.
- Users, groups, permissions, sessions, and sign-in by password with a second factor from an authenticator app or by email, with recovery codes.
- Sign-in with Google, GitHub, GitLab or any OpenID Connect provider.
- Bearer tokens on API routes: API keys, or JWTs from an identity provider, checked against its published keys.
- Authentication backends chosen in `settings.toml`, and apps can add their own.
- The agent endpoint takes OAuth tokens from MCP clients and publishes where to get one.
- An admin site with search, filters, bulk and custom actions, file uploads, and per-row permissions.
- Forms, CSRF protection, email, caching, pagination, translations, and time zones.
- OpenAPI descriptions, WebSockets, and observers for logging and metrics.
- MCP tools for coding agents, and a debug page in development.
- A test client, and a build to a single native binary.
- Requires Gossamer 0.93.3.
