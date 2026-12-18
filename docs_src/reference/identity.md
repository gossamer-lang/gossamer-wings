---
title: "wings::identity - Gossamer Wings"
description: "Reference for wings::identity: signing in with OpenID Connect and OAuth 2.0 providers, linked accounts, and the jwt backend."
---

# wings::identity

Accounts at other sites: signing in with a provider from `[oidc]`, and bearer JWTs from `[jwt]` ([Signing in with another site](../topics/auth.md#signing-in-with-another-site), [JWTs from an identity provider](../topics/auth.md#jwts-from-an-identity-provider)).

## Types

### `Cache`

```gossamer
pub struct Cache
```

What the site keeps between requests for providers and tokens: their discovered endpoints, and their key sets, each fetched once and refreshed as `web::jwks` says.

| Field | Meaning |
|---|---|
| `jwt_pem: String = ""` | The `[jwt] public_key` file's contents, read when the site starts. |

| Method | Does |
|---|---|
| `discovered(&self, issuer: String) -> Result<oidc::Provider, errors::Error>` | The provider for OpenID Connect `issuer`, discovered on first use. |
| `key_set(&self, url: String) -> jwks::Remote` | The key set at `url`; one `jwks::Remote` per URL, so its cache lasts across requests. |

### `Person`

```gossamer
pub struct Person
```

Who another site says someone is.

| Field | Meaning |
|---|---|
| `issuer: String` |  |
| `subject: String` |  |
| `email: String = ""` |  |
| `email_verified: bool = false` | Whether the provider says it verified `email`. |
| `username: String = ""` | The username the person prefers, if the provider gives one. |

### `ProviderLink`

```gossamer
pub struct ProviderLink
```

A provider as the sign-in page links to it.

| Field | Meaning |
|---|---|
| `name: String` |  |
| `label: String` |  |
| `url: String` |  |

## Functions

### `cache`

```gossamer
pub fn cache(settings: Settings) -> Result<Cache, errors::Error>
```

The cache for `settings`, with `[jwt] public_key` read.

### `linked_user`

```gossamer
pub fn linked_user(conn: &mut db::Db, issuer: String, subject: String) -> Result<Option<Account>, errors::Error>
```

The user signed in as `subject` at `issuer`, if one is linked.

### `link`

```gossamer
pub fn link(conn: &mut db::Db, user_id: i64, issuer: String, subject: String) -> Result<(), errors::Error>
```

Links `subject` at `issuer` to user `user_id`; linking it again is harmless.

### `account_for`

```gossamer
pub fn account_for(conn: &mut db::Db, p: Person, create: bool, link_by_email: bool) -> Result<Option<Account>, errors::Error>
```

The account for `p`: the user its identity is linked to; else, with `link_by_email`, the user with its verified email, now linked; else, with `create`, a new user, linked. `None` if none of these applies.

### `jwt_backend`

```gossamer
pub fn jwt_backend() -> Backend
```

The `jwt` backend: bearer tokens `[jwt]` describes, from the issuer's key set, `[jwt] public_key`, or `[jwt] secret`. The token's scopes (`scope` or `scp`) are added to the user's permissions as `scope:<name>`.

### `verify_jwt`

```gossamer
pub fn verify_jwt(site: Frozen<Site>, token: String) -> Result<json::Value, errors::Error>
```

The claims of `token`, verified as `[jwt]` says.

### `provider_links`

```gossamer
pub fn provider_links(ctx: Ctx, next: String) -> Result<Vec<ProviderLink>, errors::Error>
```

The links to sign in with each `[oidc]` provider, carrying `next`.

### `resolved`

```gossamer
pub fn resolved(name: String, p: OidcProvider) -> OidcProvider
```

The settings of provider `name` with its preset filled in where the settings leave a value empty.

### `login_view`

```gossamer
pub fn login_view(r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError>
```

Starts signing in with the provider in the URL: keeps a new state, nonce, and PKCE verifier in the session, and redirects to the provider.

### `callback_view`

```gossamer
pub fn callback_view(r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError>
```

Where the provider sends the visitor back: checks the state, exchanges the code, reads who the person is, and signs in their account.

