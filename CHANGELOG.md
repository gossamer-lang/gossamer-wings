# Changelog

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
