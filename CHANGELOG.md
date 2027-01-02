# Changelog

## 0.3.0 - Deeper MCP support

- Apps offer agents resources: `agents::resource("blog://posts/{id}", ...)` runs a function when an agent reads the URI, and returns text or bytes. `resource_with` takes the URI's captures as a struct.
- Apps offer prompts: `agents::prompt::<In>(name, about, write)`, with the fields of `In` as its arguments.
- `/agents/mcp` and `wings mcp` serve both, and the current MCP version, `2026-07-28`.
- `/agents/mcp` keeps no sessions, so a site on several servers needs no sticky routing for agents.
- `/agents/mcp` refuses requests from other sites' web pages. `[csrf] trusted_origins` lists the ones to accept.
- Fixed: an agent route follows the `login` and `max_body_bytes` policy of its group. Under `include("blog/", routes, policy: login_required("blog.publish"))`, any API key could call the group's agent routes; a user without the permission now gets a 403.
- Fixed: with `[csrf] trusted_origins` set, forms on the site itself got a 403.
- Requires Gossamer 0.94.12.

## 0.2.3 - Less work for each request

- Routes with captures (`posts/{id}`) cost less to find: Wings now checks the routes without captures once per request, not twice.
- Typed views (`get_with` and the others) cost less to call when the request names every input field.

## 0.2.2 - Fixes for routes, sessions and password resets

- Fixed: a route decodes its captures, so `/tags/hello%20world` gives `tags/{tag}` the text `hello world`, and `reverse` with that text gives the path back. A typed view decodes its fields the same way.
- Fixed: a percent-encoded path reaches the route it spells: `/caf%C3%A9` matches the pattern `café`.
- Fixed: `reverse` with an empty value for a capture is an error. It built a URL such as `/files/` that no route matches, since a capture never matches nothing.
- Fixed: with sessions in the database, two requests of one visitor that saved the session at the same moment could leave one of them with a 500.
- Fixed: a new password chosen from a mailed reset link no longer signs in a user who has an authenticator app until they enter its code.
- A new password ends the user's other reset links.
- Fixed: a reset mail goes to the account with that email address even when another account's username is spelled like it.
- Fixed: a route's `max_body_bytes` counts the body's bytes. An upload that is not text counted as up to three times its size, and got a 413 under the limit.
- Fixed: a template keeps its `user` field when someone is signed in, as it already did when nobody is.
- Fixed: `cache::page` keeps a page first requested with `HEAD` as the response to a `GET`: the view runs as for a `GET`.
- Wings removes expired sessions in the database, expired reset links, and sign-in codes nobody entered; they used to stay in their tables. `sessions::remove_expired` removes expired sessions on request.
- `wings startapp` refuses a name that cannot be a module, such as `fn`, `main`, or `wings`, instead of writing an app the project cannot build.
- A 405 lists `HEAD` in `Allow` beside `GET`.
- A typed view responds to `?x=nan` or `?x=inf` for a number with a 400 that names the value, not `found null`.
- The admin says `1 row` and `1 byte`, in every language it speaks. A list's count is `.count_text` in `admin/list.html`.
- A page's links cost the same to build however many pages the list has.

## 0.2.1 - Templates without a signed-in user

- Fixed: a template that asks for `.user`, as in `{{if .user}}`, no longer fails when nobody is signed in, on a route without a session, or on an error page. `.user` is empty there. A page keeps its `user` field.
- `wings check`, and `wings run` in debug mode, say how many migrations have not run.
- `wings new` accepts a name with a hyphen, such as `my-site`.
- A route with captures (`posts/{id}`) costs less to find: Wings matches its path in place, without splitting it into strings.
- A typed view (`get_with` and the others) costs less to call when the request names every field of its input in the path and the query.
- Requires Gossamer 0.94.3, whose server does less work and uses less memory for each request.

## 0.2.0 - Faster routing and Gossamer 0.94.1

- A request costs far less to route: a route without captures or a policy responds straight from the route table, Wings looks for a route with captures (`posts/{id}`) only among the routes that can match its first path segment, and the error pages, upgrades, and policy checks no longer weigh on a request that needs none of them.
- `[server] gzip_level` (or `GOSWINGS_SERVER_GZIP_LEVEL`) sets how hard the `compress_gzip` observer compresses, from 1 (fastest) to 9 (smallest). It is 6 unless set, which favors small responses.
- Fixed: in a project that is not a Wings site, such as the Wings repository, `wings mcp`, `wings help`, and any command `wings` did not know ran the project's program with that command. When that program was `wings` itself, it started copies of itself without end. The site commands now say that the folder is not a Wings site.
- `wings mcp` in such a project still serves its skill card and settings reference.
- `wings mcp` lists the development tools while the project does not build; calling one returns the compile error.
- Fixed: on PostgreSQL, the admin's list sorted by a column in which rows are equal could show a row on two pages and leave another out. Such rows are now ordered by their key.
- Requires Gossamer 0.94.1, whose server handles requests with much less CPU, keeps little memory for a connection between requests, spreads connections over every core, no longer grows its memory while many clients connect and leave, and keeps a site for the life of the server so requests on different cores no longer update reference counts they share.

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
