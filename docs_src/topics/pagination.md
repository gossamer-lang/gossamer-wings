---
title: Pagination
description: Show a long list a page at a time in Gossamer Wings, counted and read from the database or cut from a list, with links to the other pages.
---

# Pagination

`wings::paginate` shows a long list a page at a time.

## From a Query

```gossamer
let posts = paginate::query::<Post>(&mut db, query::select("blog_posts").order_by_desc("id"), paginate::number(r), 20)?
render::<Index>(ctx, "blog/index.html", Index { posts })
```

`paginate::query` counts the rows the select matches, then reads one page of
them, in the select's order. `paginate::number(r)` reads `?page=`. A missing
or invalid number means the first page, and a number past the end shows the
last.

Each row is on exactly one page when no two rows share a place in the order, as
with `id`. For a column that can repeat, terndb keeps equal rows in the order
they were added. PostgreSQL gives them no order, so one can show on two pages
and another on none: there, end the order with the key,
`.order_by_desc("published").order_by_desc("id")`. terndb sorts by one column.

`paginate::of(items, number, per_page)` pages a list the view already has.
`paginate::page(items, count, number, per_page)` builds a page around items
the view made, such as summaries of the rows a query read.

## In a Template

A `Page` has:

| Field | Contains |
|---|---|
| `items` | The page's items |
| `number`, `pages` | This page's number, from 1, and how many there are |
| `count`, `per_page` | How many items the whole list has, and how many a page shows |
| `has_previous`, `previous` | Whether there is a page before, and its number |
| `has_next`, `next` | Whether there is a page after, and its number |
| `start_index`, `end_index` | The positions of the page's first and last item in the whole list |
| `links` | The pages to link to: near this one and at both ends |

Each link has a `number`, whether it is the `current` page, and whether it is
a `gap` that stands for skipped pages:

```html
{{range .posts.items}}<li>{{.title}}</li>{{end}}
<nav>
  {{if .posts.has_previous}}<a href="?page={{.posts.previous}}">Newer</a>{{end}}
  {{range .posts.links}}{{if .gap}}...{{else if .current}}<strong>{{.number}}</strong>{{else}}<a href="?page={{.number}}">{{.number}}</a>{{end}} {{end}}
  {{if .posts.has_next}}<a href="?page={{.posts.next}}">Older</a>{{end}}
</nav>
<p>{{.posts.start_index}} to {{.posts.end_index}} of {{.posts.count}}</p>
```

## Cost

`paginate::query` runs two statements: a count with the select's conditions,
and the page with a limit and an offset. A page deep in a very long list still
skips every row before it; for that, page by a key instead
(`.filter("id", Op::Lt, last_seen).limit(20)`).
