---
title: "wings::paginate - Gossamer Wings"
description: "Reference for wings::paginate: pages of a long list."
---

# wings::paginate

One page of a longer list, with links to the others ([Pagination](../topics/pagination.md)).

## Types

### `Page`

```gossamer
pub struct Page<T>
```

One page of a longer list. Pages are numbered from 1.

| Field | Meaning |
|---|---|
| `items: Vec<T>` |  |
| `number: i64` |  |
| `per_page: i64` |  |
| `count: i64` | How many items the whole list has. |
| `pages: i64` | How many pages the list has; 1 for an empty list. |
| `has_previous: bool` |  |
| `has_next: bool` |  |
| `previous: i64` | The previous page's number; 0 on the first page. |
| `next: i64` | The next page's number; 0 on the last page. |
| `start_index: i64` | The position of the page's first item in the whole list, from 1; 0 for an empty list. |
| `end_index: i64` | The position of the page's last item in the whole list; 0 for an empty list. |
| `links: Vec<Link>` | The pages to link to, near this one and at both ends, with gaps where numbers are skipped. |

### `Link`

```gossamer
pub struct Link
```

A page to link to, or a gap between two non-adjacent pages.

| Field | Meaning |
|---|---|
| `number: i64` |  |
| `current: bool` |  |
| `gap: bool` | A gap represents skipped pages; its number is 0. |

## Functions

### `number`

```gossamer
pub fn number(r: http::Request) -> i64
```

The page number in `r`'s `?page=`: 1 if missing or not a number. A number past the last page becomes the last page when the page is built.

### `pages`

```gossamer
pub fn pages(count: i64, per_page: i64) -> i64
```

How many pages `count` items fill at `per_page` each; at least 1.

### `clamp`

```gossamer
pub fn clamp(number: i64, count: i64, per_page: i64) -> i64
```

`number` clamped to the pages for `count` items: below 1 becomes the first page, and past the last becomes the last.

### `of`

```gossamer
pub fn of<T>(items: Vec<T>, number: i64, per_page: i64) -> Result<Page<T>, errors::Error>
```

Page `number` of `items`, with `per_page` items per page.

### `query`

```gossamer
pub fn query<T: Default>(conn: &mut db::Db, q: Query, number: i64, per_page: i64) -> Result<Page<T>, errors::Error>
```

Page `number` of the rows the query `q` returns, with `per_page` rows per page: one query counts the rows, then another reads that page's rows in `q`'s order.

### `page`

```gossamer
pub fn page<T>(items: Vec<T>, count: i64, number: i64, per_page: i64) -> Page<T>
```

Page `number`, already clamped (see `clamp`), of a list of `count` items, with `items` as its contents.

## Constants

### `PARAM`

```gossamer
pub const PARAM: String = "page"
```

The query parameter for the page number.
