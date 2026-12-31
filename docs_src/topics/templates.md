---
title: Templates
description: Gossamer Wings templates - Go template syntax, escaping by context, extending a base page, where Wings looks for templates, and the functions a template can call.
---

# Templates

Templates use Go's template syntax through Gossamer's `html::template`, which
escapes each value for where it appears: HTML text, an attribute, a URL or a
script. A view works out what the page shows and passes a struct; the
template reads its fields.

```gossamer
struct Index {
    title: String
    posts: Vec<Link>
}

render::<Index>(ctx, "blog/index.html", Index { title: "Blog", posts })
```

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}
<h1>{{.title}}</h1>
<ul>{{range .posts}}<li><a href="{{.url}}">{{.title}}</a></li>{{end}}</ul>
{{end}}
```

## Where Wings Looks for Templates

A view refers to a template by its path, such as `blog/index.html`. Wings
looks in each app's `templates` folder, in the order the program lists the
apps, then in each folder `[templates] dirs` lists (`templates` by default).
The first folder that has the file wins, so the project can override an app's
template with one of the same name.

An app puts its templates under a folder named after it
(`src/blog/templates/blog/index.html`), so two apps' `index.html` never
clash.

With `debug = true` Wings reads templates again at each render, so a change
shows on the next request. Otherwise it reads each once and caches it.

## Extending a Base Page

A page that extends another names its base in a comment on the first line,
and then contains only `define` blocks:

```html
{{/* extends "base.html" */}}
{{define "title"}}{{.title}}{{end}}
{{define "content"}}...{{end}}
```

The base defines each block, empty or with default content, and places it
with `{{template "name" .}}`:

```html
{{define "title"}}{{end}}{{define "head"}}{{end}}{{define "content"}}{{end -}}
<!doctype html>
<html lang="en">
<head>
  <title>{{template "title" .}}</title>
  {{template "head" .}}
</head>
<body><main>{{template "content" .}}</main></body>
</html>
```

The page's blocks replace the base's of the same name. A base may itself
extend another. Text outside a `define` in a page that extends another is an
error, as is a chain of bases that loops.

## The Language

| Write | For |
|---|---|
| `{{.title}}` | A field of the data |
| `{{.post.author.name}}` | A field of a field |
| `{{if .posts}}...{{else if .drafts}}...{{else}}...{{end}}` | A choice: empty text, zero, false, an empty list and null are false |
| `{{range .posts}}{{.title}}{{end}}` | Each item of a list; inside, `.` is the item |
| `{{range $i, $p := .posts}}{{$i}}: {{$p.title}}{{end}}` | Each item with its position |
| `{{range .posts}}...{{else}}No posts.{{end}}` | A list, or what to show when it is empty |
| `{{with .author}}{{.name}}{{end}}` | A block run with `.` set to a value, skipped when it is empty |
| `{{$.title}}` | The top of the data, from inside `range` or `with` |
| `{{$n := len .posts}}` | A variable |
| `{{/* a comment */}}` | A comment |
| `{{- .x -}}` | Trims the white space before or after the action |

Functions:

| Function | Returns |
|---|---|
| `eq a b`, `ne a b` | Whether two values are equal, or not |
| `lt`, `le`, `gt`, `ge` | Comparisons of numbers or text |
| `and a b`, `or a b`, `not a` | Logic, returning the deciding value |
| `len x` | The length of a list, map or text |
| `index x k` | The item at position or key `k` |
| `slice x i j` | Part of a list or text |
| `printf "%d posts" n` | Formatted text |
| `print`, `println` | Values joined as text |
| `urlquery x` | `x` escaped for a query string |

```html
{{if eq .status "draft"}}<span class="draft">Draft</span>{{end}}
{{if gt (len .comments) 0}}{{printf "%d comments" (len .comments)}}{{end}}
```

## What Every Page Gets

`render` adds values beside the view's data:

| Value | On | Contains |
|---|---|---|
| `.static` | Every page | The prefix Wings serves static files under, such as `/static/3f9a12c4e5b6/` |
| `.csrf_token`, `.csrf_field` | A route with `csrf` | The token, and the form field it goes in |
| `.user` | Every page | Who is signed in, on a route with a session or a login: `.user.username`, `.user.email`, `.user.is_staff`, `.user.id`. Empty otherwise, which `{{if .user}}` tests |

`i18n::render` adds `.t`, `.locale` and `.locales` ([Languages](i18n.md)).
Error pages get `.status`, `.message`, `.path`, `.static` and an empty `.user`.
[Template data](../reference/template-data.md) lists them all.

## Missing Fields

A field missing from the data is an error that names its path, not empty
text, so a typo in a template fails loudly in development. A field set to
`None` renders empty.

## Escaping

A template escapes everything it writes for where it appears. A title with
`<` in it shows as text; a URL in an `href` gets URL escaping; a value inside
`<script>` becomes a JavaScript value. To insert HTML the site generated
or sanitized, such as rendered Markdown, use `render_html` ([Views](views.md)).

## Checking Templates

`wings check` loads every template in the apps' folders and reports any that
fail to parse, with the line and column.
