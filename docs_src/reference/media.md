---
title: "wings::media - Gossamer Wings"
description: "Reference for wings::media: uploaded files and where they are stored."
---

# wings::media

Uploaded files ([Uploads](../topics/media.md)).

## Types

### `Item`

```gossamer
pub struct Item
```

An uploaded file's details, without its contents.

| Field | Meaning |
|---|---|
| `id: String = ""` |  |
| `name: String = ""` | The file name it was uploaded with. |
| `content_type: String = ""` |  |
| `size: i64 = 0` |  |
| `created: i64 = 0` | When it was uploaded, in Unix milliseconds. |
| `user_id: i64 = 0` | Who uploaded it; 0 when nobody was signed in. |

### `Storage`

```gossamer
pub trait Storage
```

Where the contents of uploaded files are stored.

| Method | Does |
|---|---|
| `fn put(&self, id: String, data: Vec<u8>) -> Result<(), errors::Error>` | Stores `data` under the new id `id`. |
| `fn read(&self, id: String, start: i64, count: i64) -> Result<Vec<u8>, errors::Error>` | The `count` bytes of `id` from `start`. |
| `fn remove(&self, id: String) -> Result<(), errors::Error>` | Deletes `id`. |

### `Folder`

```gossamer
pub struct Folder
```

Files in the folder `dir`, each named by its id.

| Field | Meaning |
|---|---|
| `dir: String` |  |

Implements: `Storage`.

### `Database`

```gossamer
pub struct Database
```

Files in the `wings_media_parts` table.

| Field | Meaning |
|---|---|
| `pool: db::Pool` |  |

Implements: `Storage`.

### `Chosen`

```gossamer
pub enum Chosen
```

The storage selected by `[media] store`.

| Variant | Meaning |
|---|---|
| `Folder(Folder)` |  |
| `Database(Database)` |  |

Implements: `Storage`.

## Functions

### `storage`

```gossamer
pub fn storage(ctx: Ctx) -> Result<Chosen, errors::Error>
```

Where the site stores its files, as configured in `[media]`.

### `limits`

```gossamer
pub fn limits(settings: Settings) -> media::Limits
```

The size limits `[media]` sets.

### `save`

```gossamer
pub fn save(ctx: Ctx, name: String, data: Vec<u8>) -> Result<Item, HttpError>
```

Stores the file `data`, uploaded as `name`, in the site's storage. An empty file is a 400, a file that is too large a 413, and a file of a type the site does not accept a 415.

### `save_in`

```gossamer
pub fn save_in<S: Storage>(ctx: Ctx, storage: S, name: String, data: Vec<u8>) -> Result<Item, HttpError>
```

Stores the file `data`, uploaded as `name`, in `storage`.

### `find`

```gossamer
pub fn find(ctx: Ctx, id: String) -> Result<Option<Item>, errors::Error>
```

The file `id`, or `None`.

### `remove`

```gossamer
pub fn remove(ctx: Ctx, id: String) -> Result<(), errors::Error>
```

Deletes the file `id` and its contents from the site's storage.

### `serve`

```gossamer
pub fn serve(ctx: Ctx, r: http::Request, id: String, private: bool = false) -> Result<http::Response, HttpError>
```

The response to `r` for the file `id`: the whole file, or the requested range. `private` stops shared caches from storing it, for a file that only some people may see.

### `app`

```gossamer
pub fn app(prefix: String = "media/", upload: Option<Policy> = None, view: Option<Policy> = None) -> App
```

The app that accepts and serves files under `prefix`. Staff can upload unless `upload` says otherwise, and anyone can view a file unless `view` says otherwise.

## Constants

### `TABLE`

```gossamer
pub const TABLE: String = "wings_media"
```

The table of uploaded files, and the table for their contents when they are stored in the database.

### `PARTS`

```gossamer
pub const PARTS: String = "wings_media_parts"
```

### `FILE`

```gossamer
pub const FILE: String = "media-file"
```

The route that serves a file, with its id as `id`.

### `UPLOAD`

```gossamer
pub const UPLOAD: String = "media-upload"
```

The route that files are posted to.
