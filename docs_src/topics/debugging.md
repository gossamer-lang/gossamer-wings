---
title: Debugging - Gossamer Wings
description: Find what went wrong in a Gossamer Wings site - the debug page for errors and panics, the 404 page that lists routes, wings check, and the development tools.
---

# Debugging

## The Debug Page

With `debug = true`, a view that returns a 500 shows a page with:

- the error, with the chain of errors that led to it;
- the call stack where the error was raised, most recent call last;
- the request: method, path, query and headers;
- the settings in effect.

Secrets are masked: the secret key, passwords, tokens, cookies and
`Authorization` headers. A browser gets HTML; `curl` and other clients get
plain text.

A view that **panics** shows the same page, with the panic's message and the
call stack where it happened. The panic is also printed to the console.

A **404** lists the routes the path was tried against, so a typo in a pattern
is easy to spot.

A live site, with `debug = false`, never shows these. Its error pages show
only the status, using `errors/<status>.html` when the site has one.

## Checking the Site

```sh
wings check
```

builds the site without serving it, loading the settings, routes, database
and every template. It reports what fails, such as a template with a syntax
error, two routes with the same name, or an unknown middleware name.

```sh
wings routes
```

lists the URL table in the order routes match.

## Logs

Adding `events::log()` to the program's observers writes one record per
request and per failure ([Observers](observers.md)).
`[server] middleware = ["logger"]` writes one line per response.

## Development Tools

`wings mcp` serves tools a coding agent, or you through an MCP client, can
use against the project: render a template with JSON data, send one request
in-process and read the response, list migrations, and run read-only SQL against
the development database. [Agents](../agents.md) lists them.

## Common Problems

| Symptom | Cause |
|---|---|
| A 400 that names a field | The request doesn't match the route's [typed input](urls.md#typed-input) |
| A 403 on a form | The CSRF token is missing: the form needs the hidden `.csrf_field` input, and the page's route needs `csrf` |
| A template error that names a field | The template reads a field the view's data does not have |
| A 405 | A route matches the path under another method |
| The site refuses to start: no secret key | A route signs something and `[secret] key` is empty outside debug mode |
| A new static file is not found | The static hash is computed at startup: restart the site |
