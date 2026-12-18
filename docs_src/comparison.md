---
title: Compared - Gossamer Wings
description: What Gossamer Wings includes, next to Django, Axum, FastHTTP, and FastAPI.
---

# Compared

What each framework gives you without writing it yourself. The rows are the
usual features of a full-stack framework, leaving out the ORM.

**Key:** **Yes** = built in. **Partial** = some of it is there. **Add-on** = a separate package from the same project or a third party. **No** = not there.

| Feature | Django | Gossamer Wings | Axum | FastHTTP (Go) | FastAPI |
|---|---|---|---|---|---|
| URL routing | Yes | Yes | Yes | Add-on (fasthttp/router) | Yes |
| Named routes and reverse lookup | Yes | Yes | No | No | Yes (`url_path_for`) |
| Typed request input | Partial (forms) | Yes (`get_with::<In>`) | Yes (extractors) | No | Yes (Pydantic) |
| Ready-made views for list, detail, create and edit | Yes | No | No | No | No |
| Template engine with inheritance | Yes | Yes | Add-on (Askama, Tera) | Go standard library | Yes (Jinja2 through Starlette) |
| Forms: validation and rendering | Yes | Yes | No | No | Partial (parsing only) |
| Admin site | Yes | Yes | No | No | Add-on (SQLAdmin) |
| Users, groups and permissions | Yes | Yes | No | No | Partial (OAuth2 and API-key helpers, no user model) |
| Password hashing | Yes | Yes | No | No | No |
| Password reset by email | Yes | Yes | No | No | No |
| Two-factor sign-in | Add-on (django-otp, django-allauth) | Yes (authenticator app or email, with recovery codes) | No | No | No |
| Sign in with Google, GitHub or any OpenID Connect provider | Add-on (django-allauth) | Yes | No | No | No |
| Bearer JWTs from an identity provider | Add-on (djangorestframework-simplejwt) | Yes (key sets fetched and refreshed) | Add-on (jsonwebtoken) | No | Partial (OAuth2 helpers; verifying is yours) |
| Pluggable authentication backends | Yes | Yes | No | No | No |
| Sessions | Yes | Yes | Add-on (tower-sessions) | No | Yes (signed cookie through Starlette) |
| CSRF protection | Yes | Yes | No | No | No |
| Security headers (HSTS, clickjacking, nosniff) | Yes | Yes (per route or site-wide) | Add-on (tower-http) | No | Partial (HTTPS redirect, trusted hosts) |
| CORS | Add-on (django-cors-headers) | Yes | Add-on (tower-http) | No | Yes |
| Rate limiting | No | Yes (per route) | Add-on (tower_governor) | No | Add-on (slowapi) |
| Middleware | Yes | Yes (off unless listed) | Yes (Tower) | No | Yes |
| One-time notices after a redirect (messages framework) | Yes | No | No | No | No |
| Cache framework (whole pages, parts of pages, values) | Yes | Yes (terndb, opt-in) | No | No | No |
| Translations and language choice | Yes | Yes | No | No | No |
| Time zones | Yes | Yes | No | No | No |
| Static files | Yes | Yes | Add-on (tower-http `ServeDir`) | Yes (`fasthttp.FS`) | Yes |
| File uploads and storage backends | Yes | Yes (folder or database) | Partial (multipart) | Partial (multipart) | Partial (`UploadFile`, no storage layer) |
| Sending email | Yes | Yes | No | No | No |
| Syndication feeds | Yes | Yes (Atom) | No | No | No |
| Sitemaps | Yes | Yes | No | No | No |
| Signals | Yes | Partial (request observers) | No | No | No |
| Pagination | Yes | Yes | No | No | No |
| Command-line tools, including ones apps add | Yes | Yes | No | No | Partial (`fastapi dev` and `run`) |
| Development server | Yes | Yes | No | No | Yes |
| Test client | Yes | Yes | Partial (Tower `oneshot`) | Partial (in-memory listener) | Yes |
| Error page with a traceback in debug mode | Yes | Yes (errors a view returns and panics) | No | No | Partial |
| Logging | Yes | Yes | Add-on (tracing) | No | Partial |
| WebSockets | Add-on (Channels) | Yes | Yes | Add-on (fasthttp/websocket) | Yes |
| Settings system | Yes | Yes (`settings.toml`) | No | No | Add-on (pydantic-settings) |
| Background tasks | No | No | No | No | Yes |
| Automatic OpenAPI docs | No | Yes | Add-on (utoipa) | No | Yes |

Wings also builds a site into one native binary packaged for a server
(`wings build`), stores data in an embedded database unless `settings.toml`
picks PostgreSQL, sets up new projects for coding agents with two MCP servers,
can expose views as MCP tools, and gives users API keys for agents.
