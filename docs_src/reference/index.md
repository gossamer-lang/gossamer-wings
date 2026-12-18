---
title: Reference - Gossamer Wings
description: Reference for Gossamer Wings - commands, settings, template data, the query builder and every module.
---

# Reference

Every command, setting, template value, module, function and type. The
[topic guides](../topics/index.md) explain how they fit together.

## The Project

- [Commands](commands.md): `wings` and the project's program.
- [Settings](settings.md): every key of `settings.toml`, its default, and the
  variable that overrides it.
- [Template data](template-data.md): what each kind of page is given.
- [Query builder and migrations](sqlx.md): sqlx's types, steps and queries.

## Modules

| Module | Holds |
|---|---|
| [`wings`](wings.md) | `App`, `Command`, `main`, and the functions that build and serve a site |
| [`wings::urls`](urls.md) | Routes, patterns and the route table |
| [`wings::views`](views.md) | `Ctx`, `HttpError`, `render`, `redirect`, `json` |
| [`wings::policy`](policy.md) | `Policy`, `login_required` and `bearer_required` |
| [`wings::settings`](settings-module.md) | The settings structs, `load` and `section` |
| [`wings::db`](db.md) | The driver, connections and migrations |
| [`wings::auth`](auth.md) | Users, groups, permissions, sign-in, backends and API keys |
| [`wings::identity`](identity.md) | Signing in with another site, and the `jwt` backend |
| [`wings::two_factor`](two-factor.md) | Authenticator apps and recovery codes |
| [`wings::admin`](admin.md) | The admin site, `Display` and `Action` |
| [`wings::sessions`](sessions.md) | Session stores |
| [`wings::cache`](cache.md) | Cached pages and values |
| [`wings::mail`](mail.md) | The site's mailer |
| [`wings::media`](media.md) | Uploads |
| [`wings::i18n`](i18n.md) | Message catalogs and the visitor's language |
| [`wings::timezone`](timezone.md) | Times shown and read in a zone |
| [`wings::paginate`](paginate.md) | Pages of a long list |
| [`wings::contrib`](contrib.md) | Feeds, sitemaps, Markdown pages, zip downloads |
| [`wings::openapi`](openapi.md) | The OpenAPI document |
| [`wings::events`](events.md) | Request events and observers |
| [`wings::agents`](agents.md) | Tools for agents and the production endpoint |
| [`wings::test`](test.md) | The test client |
| [`wings::debug`](debug.md) | The debug pages |
| [`wings::templates`](templates.md) | Finding and rendering templates |

Wings also uses names from its libraries: `web::form`, `web::validate`,
`web::mail`, `web::feed`, `web::sitemap` and `web::markdown` from
[web-gos](https://github.com/gossamer-lang/web-gos), and `sqlx` from
[sqlx-gos](https://github.com/gossamer-lang/sqlx-gos). A project reaches them
through Wings, without listing them in `project.toml`.
