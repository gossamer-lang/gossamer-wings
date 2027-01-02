---
title: A web framework for Gossamer
description: Gossamer Wings is a high-performance, batteries-included full-stack web framework for Gossamer, with a focus on correctness and development speed. Routing, typed views, templates, migrations and an embedded database are built in, and the whole site compiles to one fast native binary.
hide:
  - navigation
  - toc
---

<div class="hero" markdown>

<div class="threads" aria-hidden="true">
<svg viewBox="0 0 1000 420" preserveAspectRatio="none">
  <path d="M-10 70C160 40 300 120 470 90S780 30 1010 80"/>
  <path d="M-10 130C200 160 380 100 560 140S860 180 1010 140"/>
  <path d="M-10 250C140 220 320 290 520 260S820 210 1010 250"/>
  <path d="M-10 330C180 360 360 300 600 340S880 370 1010 330"/>
  <path d="M120 -10C150 120 90 260 140 430"/>
  <path d="M880 -10C840 140 910 280 860 430"/>
</svg>
</div>

<div class="flyers" aria-hidden="true">
<svg viewBox="0 0 24 24"><path d="M12 12C9 5 3 3 2 7S6 12 12 12ZM12 12C15 5 21 3 22 7S18 12 12 12ZM12 12C8 13 4 16 6 19S11 17 12 12ZM12 12C16 13 20 16 18 19S13 17 12 12Z"/></svg>
<svg viewBox="0 0 24 24"><path d="M12 12C9 5 3 3 2 7S6 12 12 12ZM12 12C15 5 21 3 22 7S18 12 12 12ZM12 12C8 13 4 16 6 19S11 17 12 12ZM12 12C16 13 20 16 18 19S13 17 12 12Z"/></svg>
<svg viewBox="0 0 24 24"><path d="M12 12C9 5 3 3 2 7S6 12 12 12ZM12 12C15 5 21 3 22 7S18 12 12 12ZM12 12C8 13 4 16 6 19S11 17 12 12ZM12 12C16 13 20 16 18 19S13 17 12 12Z"/></svg>
</div>

<svg class="butterfly" viewBox="0 0 128 128" role="img" aria-label="The Gossamer Wings butterfly">
  <defs>
    <g id="hero-wings">
      <path d="M61 57C50 30 25 9 13 20C3 30 13 56 59 64Z" fill="none" stroke="#ffffff" stroke-width="5" stroke-linejoin="round"/>
      <path d="M60 67C40 66 22 79 27 96C32 111 53 101 61 74Z" fill="none" stroke="#ffffff" stroke-width="5" stroke-linejoin="round"/>
      <path d="M61 57C50 30 25 9 13 20C3 30 13 56 59 64Z" fill="#3b6fb6" stroke="#14171c" stroke-width="2.4" stroke-linejoin="round"/>
      <path d="M60 67C40 66 22 79 27 96C32 111 53 101 61 74Z" fill="#5a8bcb" stroke="#14171c" stroke-width="2.4" stroke-linejoin="round"/>
      <g fill="none" stroke="#c9d2dd" stroke-width="0.9" stroke-linecap="round" opacity="0.7">
        <path d="M61 58Q40 36 19 22"/>
        <path d="M60 60Q38 48 14 38"/>
        <path d="M60 62Q42 58 22 54"/>
        <path d="M60 69Q45 78 33 95"/>
        <path d="M61 71Q53 84 47 100"/>
      </g>
      <circle cx="33" cy="93" r="3.4" fill="#e8833a" stroke="#14171c" stroke-width="1"/>
      <circle cx="41" cy="99" r="2.8" fill="#e8833a" stroke="#14171c" stroke-width="1"/>
    </g>
  </defs>
  <use class="wing" href="#hero-wings"/>
  <use class="wing right" href="#hero-wings" transform="matrix(-1 0 0 1 128 0)"/>
  <path class="antenna" d="M63 44C61 34 55 27 49 27A2.5 2.5 0 1 0 51.5 29.5" fill="none" stroke="#14171c" stroke-width="1.8" stroke-linecap="round"/>
  <path class="antenna" d="M65 44C67 34 73 27 79 27A2.5 2.5 0 1 1 76.5 29.5" fill="none" stroke="#14171c" stroke-width="1.8" stroke-linecap="round"/>
  <ellipse class="body" cx="64" cy="66" rx="3.2" ry="19" fill="#14171c"/>
  <ellipse cx="64" cy="70" rx="1.4" ry="12" fill="#6b7480"/>
  <circle class="body" cx="64" cy="45.5" r="3.6" fill="#14171c"/>
</svg>

# Gossamer Wings

<p class="tagline">A high-performance, batteries-included full-stack web framework for Gossamer, with a focus on correctness and development speed.</p>

<div class="button-row">
  <a href="installation/" class="primary">Get Wings</a>
  <a href="tutorial/" class="secondary">Build a site</a>
  <a href="https://github.com/gossamer-lang/gossamer-wings" class="secondary">View on GitHub</a>
</div>

</div>

```sh
wings new mysite
cd mysite
wings run          # http://127.0.0.1:8000
```

## Features

<div class="features" markdown>

<div class="feature" markdown>

### High Performance

Native code. Ultra low cost data abstractions. Built for high throughput on par with Rust's Axum.

</div>

<div class="feature" markdown>

### Human Friendly

Iterate quickly with an expressive language that makes errors hard.

</div>

<div class="feature" markdown>

### Agent Friendly

New projects come set up for coding agents. Agents can check the project, render templates, send requests and run migrations, and your site can offer MCP tools, resources and prompts of its own.

</div>

<div class="feature wide" markdown>

### Batteries Included

Users, sign-in and permissions, an admin site, sessions, CSRF protection, forms, mail, settings, named routes, typed input, templates, static files, migrations, an embedded database, a cache, pagination, time zones, sitemaps, OpenAPI docs, WebSockets and a test client come with Wings. Switching to PostgreSQL is one line in settings.toml.

</div>

</div>

## Learn

- **[Overview](overview.md):** what a Wings site is made of, on one page.
- **[Tutorial](tutorial/index.md):** build a blog in eight parts, from the first
  page to shipping it.
- **[Topic guides](topics/index.md):** each part of Wings explained: routing,
  views, templates, databases, forms, users, the admin, security and more.
- **[How-to guides](howto/index.md):** recipes for one task, such as
  PostgreSQL, HTTPS or adding a command.
- **[Reference](reference/index.md):** every command, setting, module and
  function.

## Built With

Wings runs on [Gossamer](https://github.com/gossamer-lang/gossamer)'s
`std::http` server and `html::template`. It uses
[sqlx-gos](https://github.com/gossamer-lang/sqlx-gos) for typed queries and migrations,
[web-gos](https://github.com/gossamer-lang/web-gos) for MCP, sessions, CSRF and tokens,
and [terndb](https://github.com/gossamer-lang/terndb) or
[pgsql-gos](https://github.com/gossamer-lang/pgsql-gos) underneath.
