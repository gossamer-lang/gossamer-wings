---
title: WebSockets - Gossamer Wings
description: Handle WebSocket connections in Gossamer Wings on the same port and route table as the site's pages.
---

# WebSockets

`urls::socket` handles WebSocket upgrades, on the same port and route table
as the site's pages:

```gossamer
pub const LIVE: String = "blog-live"

urls::socket("blog/live", live, name: LIVE)

fn live(_r: http::Request, ws: websocket::Conn, ctx: Ctx) {
    while let Ok(message) = websocket::recv(ws) {
        let _ = websocket::send_text(ws, f"echo: {message}")
    }
}
```

The handler gets the upgrade request, the open connection and the context. The
connection closes when the handler returns. A plain HTTP request to a path only
a socket route matches gets a 426 Upgrade Required.

A socket route and a page route may use the same pattern: an upgrade goes to
the socket route, and any other request to the page route. A site with no
socket routes never reads the upgrade headers.

`websocket` is `std::http::websocket`: `recv` returns the next text message,
or an error once the connection closes; `send_text` and `send_binary` send a
frame, and `close` ends the connection. Each connection runs its handler in a
separate goroutine, so to broadcast, store the connections' senders where
every handler can reach them, such as in a `sync::MutexCell`.
