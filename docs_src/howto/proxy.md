---
title: Run behind a proxy - Gossamer Wings
description: Run a Gossamer Wings site behind nginx, Caddy or another reverse proxy, with the client's address, scheme and host passed through.
---

# Run Behind a Proxy

A reverse proxy in front of the site can serve HTTPS, several sites on one
address, and static files. The site then sees every request come from the
proxy, so it needs to be told which proxy to believe.

## 1. Listen Locally

```toml
[server]
addr = "127.0.0.1:8000"
trusted_proxies = ["127.0.0.1"]
base_url = "https://example.com"
```

`trusted_proxies` lists the proxies whose forwarded headers are believed:
addresses, or ranges such as `"10.0.0.0/8"`. From them, Wings reads:

| Header | For |
|---|---|
| `X-Forwarded-For` | The client's address, for sign-in throttling and rate limits |
| `X-Forwarded-Proto` | Whether the client used HTTPS |
| `X-Forwarded-Host` | The host the client asked for, for absolute URLs |

A request from anywhere else has those headers ignored, so a client cannot
claim another address by sending them.

## 2. Configure the Proxy

nginx:

```nginx
server {
    listen 443 ssl;
    server_name example.com;
    # ssl_certificate ...; ssl_certificate_key ...;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host $host;
    }
}
```

Caddy sets the forwarded headers itself:

```
example.com {
    reverse_proxy 127.0.0.1:8000
}
```

## WebSockets

A proxy passes WebSocket upgrades only when told to. In nginx, add to the
`location`:

```nginx
proxy_http_version 1.1;
proxy_set_header Upgrade $http_upgrade;
proxy_set_header Connection "upgrade";
```

## Uploads

A proxy limits request bodies too: raise nginx's `client_max_body_size` to match
`[server] max_body_bytes` when the site takes large uploads.
