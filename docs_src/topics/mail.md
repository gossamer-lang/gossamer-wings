---
title: Mail - Gossamer Wings
description: Send mail from a Gossamer Wings site through SMTP, or print it, write it to files, or keep it for tests.
---

# Mail

```gossamer
use {web::mail, wings}

wings::mail::send(ctx, mail::Message { to: #[user.email], subject: "Welcome", text: body })?
```

A message has `to`, `subject` and `text`, and may add `cc`, `bcc`, `reply_to`,
and `html`, an HTML version sent alongside the text. `from` defaults to
`[mail] from`. A line break in a header is refused, so text a visitor typed
can't inject a header.

## Where Mail Goes

`[mail] backend` chooses:

| Backend | Mail is |
|---|---|
| `console` (default) | Printed to standard output, for development |
| `files` | Written to the folder `[mail] dir`, one `.eml` file per message |
| `memory` | Kept in memory, for tests to read back |
| `smtp` | Sent through an SMTP server |

```toml
[mail]
backend = "smtp"
host = "smtp.example.com"
username = "site"
from = "Site <site@example.com>"
```

Set the password in `GOSWINGS_MAIL_PASSWORD`, not in the file.

| Key | Default | Meaning |
|---|---|---|
| `[mail] backend` | `"console"` | Where mail goes |
| `[mail] from` | `"webmaster@localhost"` | The sender when a message sets none |
| `[mail] dir` | `"mail"` | The folder of the `files` backend |
| `[mail] host`, `port` | `""`, `587` | The SMTP server |
| `[mail] username`, `password` | `""`, `""` | Its credentials |
| `[mail] security` | `"starttls"` | `starttls`; `implicit` for TLS from the first byte, on port 465; `plain` for a relay on this machine, with no credentials |

Credentials are never sent without TLS.

## Links in Mail

A link in a mail needs the site's full address. Build it with
`views::absolute(ctx, r, ctx.reverse(..)?)`, and set `[server] base_url` so it
uses the public address, not the one a request came in on.

## Mail in Tests

The test client stores mail in memory:

```gossamer
let sent = c.sent_mail()
assert(sent.any(|m| m.to.contains("ada@example.com") && m.subject == "Welcome"))
```

`wings::auth` sends mail for password resets and sign-in codes, so set a
backend before using them on a live site.
