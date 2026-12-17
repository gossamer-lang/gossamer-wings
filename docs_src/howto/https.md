---
title: Serve HTTPS - Gossamer Wings
description: Serve a Gossamer Wings site over HTTPS from the program itself, with a certificate and key.
---

# Serve HTTPS

A Wings site can serve HTTPS itself, alongside its plain HTTP address. The
alternative is a [reverse proxy](proxy.md) in front of it.

## 1. Get a Certificate

You need the certificate chain and its private key, each a PEM file. A
service such as Let's Encrypt issues them; `certbot certonly --standalone -d
example.com` writes `fullchain.pem` and `privkey.pem`.

## 2. Add Them to the Settings

```toml
[tls]
addr = "0.0.0.0:443"
cert = "/etc/letsencrypt/live/example.com/fullchain.pem"
key = "/etc/letsencrypt/live/example.com/privkey.pem"
```

The site serves HTTPS at `[tls] addr`, and the same site over HTTP at
`[server] addr`. A missing or malformed file stops the site at startup with an
error naming the file.

```sh
./mysite run
```

```
wings: serving on http://0.0.0.0:80/
wings: serving on https://0.0.0.0:443/
```

## 3. Tell Browsers to Stay on HTTPS

Add `hsts` to the site's middleware, so browsers use HTTPS for a year after
their first visit:

```toml
[server]
middleware = ["hsts", "security_headers"]
base_url = "https://example.com"
```

`base_url` makes links in mail, feeds and sitemaps use HTTPS.

## Renewing

The certificate is read when the site starts: restart it after a renewal,
from the renewal tool's hook (`certbot renew --deploy-hook "systemctl restart
mysite"`).

## Ports Below 1024

Ports 80 and 443 need privileges. Under systemd, give the service
`AmbientCapabilities=CAP_NET_BIND_SERVICE` instead of running it as root.
