---
title: Topic guides - Gossamer Wings
description: Guides to each part of Gossamer Wings - projects, routing, views, templates, databases, migrations, forms, users, the admin, security, caching and more.
---

# Topic Guides

Each guide explains one part of Wings: what it does, how to use it, and the
choices it makes. The [reference](../reference/index.md) lists every name.

## The Basics

- [Projects and apps](projects.md): how a site is put together, and the
  commands that run it.
- [URLs and routing](urls.md): patterns, names, typed input and route
  policies.
- [Views](views.md): the request context, responses and errors.
- [Templates](templates.md): the template language, inheritance and what a
  page is given.

## Data

- [Databases and queries](database.md): connections, the query builder,
  decoding rows, transactions.
- [Migrations](migrations.md): tables, columns, references and changing a
  schema.
- [Forms and validation](forms.md): binding a form to a struct and showing
  it again.

## Users and Security

- [Users and permissions](auth.md): sign-in, groups, permissions,
  authenticator apps, signing in with Google or GitHub, bearer tokens and
  JWTs, backends, password resets.
- [Sessions](sessions.md): data kept between requests.
- [Security](security.md): CSRF, headers, rate limits, secrets and what
  Wings checks for you.
- [The admin site](admin.md): reading and changing tables in a browser.

## Common Needs

- [Static files](static.md)
- [Uploads](media.md)
- [Caching](cache.md)
- [Mail](mail.md)
- [Languages](i18n.md)
- [Time zones](timezones.md)
- [Pagination](pagination.md)
- [Feeds, sitemaps and Markdown](contrib.md)
- [API documentation](openapi.md)
- [WebSockets](websockets.md)
- [Observers and middleware](observers.md)

## Building and Running

- [Testing](testing.md)
- [Debugging](debugging.md)
- [Deployment](deployment.md)
- [Agents](../agents.md)
