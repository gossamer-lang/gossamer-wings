---
title: Tutorial - Gossamer Wings
description: Build a blog with Gossamer Wings in eight parts - pages, data, the admin, views, templates, forms, tests, static files and shipping.
---

# Tutorial

This tutorial builds a small blog. Visitors read posts and leave comments.
Staff write and publish posts in the admin site. The finished site is one
native program with its tests.

It assumes you know a little Gossamer. The
[language's skill card](https://github.com/gossamer-lang/gossamer/blob/main/SKILL.md)
covers what you need. You will need the `wings` command and the Gossamer
toolchain ([Installation](../installation.md)). Check both:

```sh
wings --version
gos --version
```

## The Parts

1. [Projects and pages](part1.md): create a project and an app, and serve a
   first page.
2. [Data and the admin](part2.md): declare a table, apply the migration, and
   add posts in the admin site.
3. [Views and templates](part3.md): list the posts and show each one.
4. [Forms](part4.md): let visitors comment, with validation and CSRF
   protection.
5. [Tests](part5.md): check the site with the test client.
6. [Static files](part6.md): give the blog a stylesheet.
7. [Shaping the admin](part7.md): searches, filters, checks and an action
   that publishes posts.
8. [Shipping](part8.md): build the site for a server and run it there.

Each part builds on the one before. If something doesn't work, `wings check`
loads the settings, routes, database and templates, and reports any
problems.
