---
title: Uploads - Gossamer Wings
description: Take and serve uploaded files in Gossamer Wings - types read from the bytes, size limits per kind, range requests, private files, and storage in a folder, the database or anywhere else.
---

# Uploads

`media::app()` accepts uploaded files and serves them:

```gossamer
wings::main(#[auth::app(), media::app(), blog::app()])
```

| Route | Does |
|---|---|
| `POST /media/` | Accepts a file: a form's file field, or the whole body with `?name=` |
| `GET /media/{id}` | Serves a file, or the byte range a request asks for |

By default staff can upload and anyone can see a file. An upload returns
`201` with JSON:

```json
{"id": "9f2c41d07a6e4b1c8d35e0a7f6b29c14", "url": "/media/9f2c41d07a6e4b1c8d35e0a7f6b29c14", "name": "cat.gif", "content_type": "image/gif", "size": 2048}
```

## What Is Accepted

A file's type is detected from its bytes, never from its name or the type the
upload claims. Images, audio, video and PDF files are accepted; anything else
gets a 415. Each kind has a size limit, past which the response is a 413:

| Key | Default |
|---|---|
| `[media] max_image_bytes` | 5 MiB |
| `[media] max_audio_bytes` | 50 MiB |
| `[media] max_video_bytes` | 50 MiB |
| `[media] max_document_bytes` | 20 MiB |

`[server] max_body_bytes` (10 MiB) limits every request, so raise it for
larger files. An empty file is a 400. A file's name is kept as uploaded, with
any folder part removed.

## Who May Upload and See

```gossamer
// Signed-in users upload, and only they see the files.
media::app(upload: Some(login_required()), view: Some(login_required()))
```

`upload` and `view` are route policies. A file whose `view` needs a user is
served with `Cache-Control: private, no-cache`, so shared caches never store
it. Any other file is cached for a year, since a file's id (32 random hex
digits) always refers to the same bytes.

## In Your Views

```gossamer
let item = media::save(ctx, "portrait.png", data)?          // checks type and size, keeps it
let found = media::find(ctx, item.id)?                       // the Item, or None
media::serve(ctx, r, item.id)                                // the response for a request
media::serve(ctx, r, item.id, private: true)                 // kept out of shared caches
media::remove(ctx, item.id)?
```

An `Item` has `id`, `name`, `content_type`, `size`, `created` (Unix
milliseconds) and `user_id` (0 when nobody was signed in).

`media::serve` supports range requests, so a browser can seek in a video and a
download can resume.

## Where Files Are Stored

| `[media] store` | Stores files |
|---|---|
| `"folder"` (default) | In the folder `[media] dir` (`media`), one file per id |
| `"database"` | In the `wings_media_parts` table, in parts, so every server of the site can reach them |

For anywhere else, such as object storage, implement `media::Storage` and
save through it:

```gossamer
struct Bucket {
    name: String
}

impl media::Storage for Bucket {
    fn put(&self, id: String, data: Vec<u8>) -> Result<(), errors::Error> { .. }
    fn read(&self, id: String, start: i64, count: i64) -> Result<Vec<u8>, errors::Error> { .. }
    fn remove(&self, id: String) -> Result<(), errors::Error> { .. }
}

let item = media::save_in(ctx, Bucket { name: "uploads" }, name, data)?
```

The file's details are stored in the `wings_media` table either way.

## The Admin

A `Bytes` column in the admin takes an upload on its form and offers the file
as a download ([The admin site](admin.md#files)). That is separate from
`media::app`, which stores files apart from the tables that use them: store
an `Item`'s `id` in a column to link it to a row.
