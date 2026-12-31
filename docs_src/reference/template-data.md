---
title: Template data
description: What each kind of Gossamer Wings page gets to render - the view's data and the values Wings adds.
---

# Template Data

A template reads the data its view passes, as a JSON object whose keys are the
struct's field names. Wings adds values beside them.

## A Page

`render`, `render_with` and `render_html`:

| Value | When | Contains |
|---|---|---|
| The view's fields | Always | Each field of the struct passed to `render`, by name |
| `.static` | Always | The static files' prefix, such as `/static/3f9a12c4e5b6/` |
| `.csrf_token` | The route has a session, CSRF check or login | The CSRF token; empty on a route without `csrf` |
| `.csrf_field` | The route has a session, CSRF check or login | The form field the token goes in, `[csrf] field` |
| `.user` | Always, unless the view's data has a `user` field | Who is signed in, on a route with a session or login: `.user.id`, `.user.username`, `.user.email`, `.user.is_staff`, `.user.permissions`. Empty otherwise, which `{{if .user}}` tests |
| Each `extra` pair | `render_with`, `render_html` | The value under its name |
| Each `html` pair | `render_html` | HTML inserted unchanged |

A field set to `None` renders empty. A field missing from the data is an
error naming its path.

## A Page in the Visitor's Language

`i18n::render` and `i18n::render_html` add:

| Value | Contains |
|---|---|
| `.t` | The messages in the visitor's language, by name: `.t.title` |
| `.locale` | The visitor's language, such as `de` |
| `.locales` | Every language the site lists |

## An Error Page

`errors/<status>.html`:

| Value | Contains |
|---|---|
| `.status` | The status, such as `404` |
| `.message` | What went wrong; `internal server error` for a 500 outside debug mode |
| `.path` | The request's path |
| `.static` | The static files' prefix |

## A Markdown Page

The template of `contrib::markdown_page` and `contrib::markdown_folder`:

| Value | Contains |
|---|---|
| `.title` | The page's first heading |
| `.html` | The page, as HTML |
| `.static` | The static files' prefix |

## A Form

`form::View`, from `typed.view()`, passed under the name the view gives it
(`.form` below):

| Value | Contains |
|---|---|
| `.form.values.NAME` | What the visitor typed in the field `NAME`; empty for a new form |
| `.form.errors.NAME` | What is wrong with it; empty when nothing is |
| `.form.valid` | Whether the form bound and nothing is wrong |

## A Page of a List

`paginate::Page`, passed under the name the view gives it (`.posts` below):

| Value | Contains |
|---|---|
| `.posts.items` | The page's items |
| `.posts.number`, `.posts.pages` | This page's number, and how many there are |
| `.posts.count`, `.posts.per_page` | Items in the whole list, and per page |
| `.posts.has_previous`, `.posts.previous` | Whether a page comes before, and its number |
| `.posts.has_next`, `.posts.next` | Whether a page comes after, and its number |
| `.posts.start_index`, `.posts.end_index` | The positions of the page's first and last items |
| `.posts.links` | Links: each with `.number`, `.current` and `.gap` |

## The Account Pages

The pages of `auth::app()`, for a project that writes its own
`templates/auth/<page>.html` ([Users and permissions](../topics/auth.md#the-pages)).
Each also gets the values of [a page](#a-page).

| Template | Values |
|---|---|
| `auth/login.html` | `.form` (`.form.values.login`), `.next`, `.error`, `.reset_url`, `.providers` (each with `.name`, `.label`, `.url`) |
| `auth/two_factor.html` | `.error`, `.app` (true when the code comes from an authenticator app or is a recovery code) |
| `auth/two_factor_settings.html` | `.method` (`app`, `email` or `off`), `.error`, `.app_url` |
| `auth/two_factor_app.html` | `.qr_svg` (the QR code, inserted as markup), `.secret`, `.error`, `.enrolled` |
| `auth/recovery_codes.html` | `.codes`, `.settings_url` |
| `auth/oidc_error.html` | `.provider`, `.message`, `.login_url` |
| `auth/reset.html` | `.form`, `.sent`, `.error` |
| `auth/reset_confirm.html` | `.form`, `.invalid`, `.reset_url` |
