---
title: Deployment - Gossamer Wings
description: Build a Gossamer Wings site for a server, configure it from the environment, run migrations, and run it on one server or several, with a checklist for going live.
---

# Deployment

A Wings site is one native program plus the folders it reads. The server
needs nothing else installed: no runtime, no interpreter.

## Building

```sh
wings build
```

writes `dist/NAME-VERSION`, from `project.toml`:

- the program, built with `--release` for the database set in
  `[database] driver`;
- the templates, static files, and the folders each app lists in
  `App { folders: .. }`;
- `settings.toml`, with `debug` off and the secret key removed. Everything
  else, including comments, is kept.

```sh
wings build --target x86_64-unknown-linux-musl   # for another platform
wings build --features search                     # turn on the project's features
```

A folder outside the project can't be packed and is reported as an error.
`wings build` won't overwrite an existing folder: raise the version, or
remove the folder.

## Configuring

Every setting can come from the environment, as `GOSWINGS_<SECTION>_<KEY>`,
so secrets stay out of files:

```sh
export GOSWINGS_SECRET_KEY="..."                  # a long random string
export GOSWINGS_SERVER_ADDR=0.0.0.0:8000
export GOSWINGS_DATABASE_URL="host=db user=app dbname=mysite password=..."
export GOSWINGS_MAIL_PASSWORD="..."
export GOSWINGS_SERVER_BASE_URL=https://example.com
```

`openssl rand -hex 32` generates a good secret key. Keep it the same across
restarts and across every server of the site.

## Running

In the built folder:

```sh
./mysite migrate
./mysite run
```

`run` serves until the process is stopped. Run `migrate` before starting a
new version. The program also takes the project commands `wings` has
(`routes`, `check`, `createsuperuser`, `clearcache`, `agent-key`) and any the
apps add.

A systemd unit:

```ini
[Unit]
Description=mysite
After=network.target

[Service]
WorkingDirectory=/srv/mysite
EnvironmentFile=/etc/mysite.env
ExecStartPre=/srv/mysite/mysite migrate
ExecStart=/srv/mysite/mysite run
Restart=on-failure
User=mysite

[Install]
WantedBy=multi-user.target
```

## HTTPS

Serve HTTPS from the program with `[tls]` ([Serve HTTPS](../howto/https.md)),
or from a reverse proxy in front of it ([Run behind a proxy](../howto/proxy.md)).
Cookies go over HTTPS only on a live site, so one of the two is needed.

## One Server or Several

Only one process can write to a terndb folder, so a terndb site runs as one
process on one server.

To run several servers, use PostgreSQL and keep anything a request might need
in the database:

- `[sessions] store = "database"`, or the default signed-cookie sessions,
  which need no storage at all;
- `[media] store = "database"`, or a custom `media::Storage`, for uploads;
- the same `[secret] key` on every server.

Failed sign-in counts are already in the database, so every server sees
them. Each server keeps its own cache folder.

## Containers

The program needs only its folder, so an image can start from `scratch` or
`distroless` with the built folder copied in. Time zone names come from the
host's zone database; if the image has none, set `tzdata = "all"` under
`[project]` in `project.toml`, or use only `UTC`
([Time zones](timezones.md)).

## Going Live

- `debug` is off: `wings build` sets it.
- `[secret] key` comes from `GOSWINGS_SECRET_KEY`, and is long and random.
- HTTPS is in front of the site, and `[server] base_url` is its address.
- Mail is set up, if the site uses password resets or sign-in codes.
- A superuser exists: `./mysite createsuperuser`.
- The database is backed up: copy the terndb folder while the site is stopped,
  or use PostgreSQL's backup tools.
- `gos test` and `gos test --native` pass.
