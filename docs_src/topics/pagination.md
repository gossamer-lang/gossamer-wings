---
title: Pagination - Gossamer Wings
description: Show a long list a page at a time in Gossamer Wings, counted and read from the database or cut from a list, with links to the other pages.
---

# Pagination

`wings::paginate` shows a long list a page at a time.

## From a Query

```gossamer
let posts = paginate::query::<Post>(&mut db, query::select("blog_posts").order_by_desc("id"), paginate::number(r), 20)?
render::<Index>(ctx, "blog/index.html", Index { posts })
```

`paginate::query` counts the rows the select matches, then reads the one page of
them, in the select's order. `paginate::number(r)` reads `?page=`; a missing or
unreadable number is the first page, and a number past the end shows the
last.

`paginate::of(items, number, per_page)` cuts a list the view already has.
`paginate::page(items, count, number, per_page)` builds a page around items
the view made, such as summaries of the rows a query read.

## In a Template

A `Page` holds:

| Field | Holds |
|---|---|
| `items` | The page's items |
| `number`, `pages` | This page's number, from 1, and how many there are |
| `count`, `per_page` | How many items the whole list holds, and how many a page shows |
| `has_previous`, `previous` | Whether there is a page before, and its number |
| `has_next`, `next` | Whether there is a page after, and its number |
| `start_index`, `end_index` | The positions of the page's first and last item in the whole list |
| `links` | The pages to link to: near this one and at both ends |

Each link has a `number`, whether it is the `current` page, and whether it is
a `gap` standing for the pages left out between two:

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
