---
title: "wings::mail - Gossamer Wings"
description: "Reference for wings::mail: the site's mailer."
---

# wings::mail

The site's email ([Mail](../topics/mail.md)). Messages are `web::mail::Message`.

## Types

### `Mailer`

```gossamer
pub enum Mailer
```

Where a site's email goes.

| Variant | Meaning |
|---|---|
| `Console` |  |
| `Files(String)` |  |
| `Memory(MutexCell<Vec<mail::Message>>)` |  |
| `Smtp(mail::Smtp)` |  |

| Method | Does |
|---|---|
| `send(&self, message: mail::Message) -> Result<(), errors::Error>` | Sends `message`, or keeps it for a memory mailer. |
| `sent(&self) -> Vec<mail::Message>` | The messages a memory mailer kept, oldest first; empty for other mailers. |

## Functions

### `mailer`

```gossamer
pub fn mailer(settings: Settings) -> Mailer
```

The mailer described by `[mail]`.

### `send`

```gossamer
pub fn send(ctx: Ctx, message: mail::Message) -> Result<(), errors::Error>
```

Sends `message` through the site's mailer, from `[mail] from` if it has no sender.
