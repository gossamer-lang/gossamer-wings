---
title: Change the admin's look - Gossamer Wings
description: Override the Gossamer Wings admin site's templates from your project.
---

# Change the Admin's Look

The admin's pages come from templates that come with Wings. A project
replaces one by writing a template of the same name in its `templates`
folder, which is searched before the admin's.

| Template | Page |
|---|---|
| `admin/base.html` | The frame around every admin page |
| `admin/index.html` | The list of tables and the latest changes |
| `admin/list.html` | A table's rows, with search, filters and actions |
| `admin/form.html` | Adding or changing a row |
| `admin/delete.html` | Asking before a delete, and saying what it takes with it |
| `admin/history.html` | A row's history |
| `admin/password.html` | Setting a user's password |

## 1. Start From the Original

Copy the one you want to change from
[`src/templates/admin/`](https://github.com/gossamer-lang/gossamer-wings/tree/main/src/templates/admin)
in the Wings repository into `templates/admin/` in your project.

## 2. Change It

To put the site's name and colours on every page, change `admin/base.html`
only. The other pages extend it, so they follow.

Keep the forms' hidden CSRF field (`{{.csrf_field}}`) and the field names the
admin reads, or the pages stop working.

## 3. Check It

```sh
wings check
```

loads every template and reports one that does not parse. Then sign in at
`/admin/` and look.

A template copied from one Wings version may miss values a later one adds.
After upgrading Wings, compare your copies with the new originals.
