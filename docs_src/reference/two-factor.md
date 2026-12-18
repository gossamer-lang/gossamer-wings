---
title: "wings::two_factor - Gossamer Wings"
description: "Reference for wings::two_factor: authenticator apps (TOTP) and recovery codes."
---

# wings::two_factor

Sign-in codes from an authenticator app, and recovery codes ([Two-factor sign-in](../topics/auth.md#two-factor-sign-in)).

## Functions

### `enrolled`

```gossamer
pub fn enrolled(conn: &mut db::Db, user_id: i64) -> Result<bool, errors::Error>
```

Whether user `user_id` has an authenticator app set up.

### `enroll`

```gossamer
pub fn enroll(site: Frozen<Site>, conn: &mut db::Db, user_id: i64, secret: String, step: i64) -> Result<Vec<String>, errors::Error>
```

Sets up the authenticator app with `secret` for user `user_id`, in place of emailed codes and of any app set up before, and returns new recovery codes, which replace the old ones. `step` is the time step of the code that confirmed the app, which cannot then sign in.

### `remove`

```gossamer
pub fn remove(conn: &mut db::Db, user_id: i64) -> Result<(), errors::Error>
```

Turns off user `user_id`'s authenticator app and deletes their recovery codes.

### `new_recovery_codes`

```gossamer
pub fn new_recovery_codes(site: Frozen<Site>, conn: &mut db::Db, user_id: i64) -> Result<Vec<String>, errors::Error>
```

Replaces user `user_id`'s recovery codes with `RECOVERY_CODES` new ones, and returns them; only their digests are stored.

### `check`

```gossamer
pub fn check(site: Frozen<Site>, conn: &mut db::Db, user_id: i64, code: String) -> Result<bool, errors::Error>
```

Whether `code` is user `user_id`'s current app code or one of their recovery codes. An app code is accepted once: a later code must come from a later time step. A recovery code is used up.

### `app_setup_view`

```gossamer
pub fn app_setup_view(r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError>
```

The setup page: a new secret as a QR code; a code from the app confirms it, and the page then shows the recovery codes once.

## Constants

### `RECOVERY_CODES`

```gossamer
pub const RECOVERY_CODES: i64 = 10
```

How many recovery codes a user gets; each works once.

