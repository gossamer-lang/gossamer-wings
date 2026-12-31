---
title: About
description: Gossamer Wings is a high-performance, batteries-included full-stack web framework for Gossamer, with a focus on correctness and development speed. Apache 2.0 licensed.
---

# About

Gossamer Wings is a high-performance, batteries-included full-stack web framework for
[Gossamer](https://github.com/gossamer-lang/gossamer), with a focus on correctness and
development speed. A Wings site is one
Gossamer program. It serves the pages, runs the migrations and serves the
development tools. In production it's one native
binary with no runtime to install.

Gossamer compiles quickly, runs the same code on a VM during development and
as native code in production, and frees memory deterministically, so request
latency doesn't spike while a garbage collector catches up.

The name comes from the gossamer-winged butterflies: small blue butterflies
with black-edged wings and orange spots. The site's colors come from them too.

## Built On

- [Gossamer](https://github.com/gossamer-lang/gossamer)'s `std::http` server,
  router and middleware, and `html::template`.
- [sqlx-gos](https://github.com/gossamer-lang/sqlx-gos): typed queries and
  migrations over `std::database::sql`.
- [web-gos](https://github.com/gossamer-lang/web-gos): MCP servers, sessions,
  CSRF checks and JSON Web Tokens.
- [terndb](https://github.com/gossamer-lang/terndb), the embedded database,
  and [pgsql-gos](https://github.com/gossamer-lang/pgsql-gos) for PostgreSQL.

## License

Apache 2.0 - see [LICENSE](https://github.com/gossamer-lang/gossamer-wings/blob/main/LICENSE).

**Documentation:** Built with [Material for MkDocs](https://squidfunk.github.io/mkdocs-material/) by Martin Donath.

## Author

[Dan Pozmanter](https://github.com/danpozmanter)
