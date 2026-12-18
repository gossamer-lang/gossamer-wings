---
title: Forms and validation - Gossamer Wings
description: Bind HTML forms to structs in Gossamer Wings, validate them field by field, show them again with what was typed and what was wrong, and protect them with CSRF tokens.
---

# Forms and Validation

Wings has two ways to read what a request sends:

- **Typed input** (`post_with::<In>`) fills a struct before the view runs
  and returns a 400 if the request doesn't match. Use it for APIs and links,
  where a bad request is the client's mistake
  ([URLs and routing](urls.md#typed-input)).
- **Forms** (`web::form`) bind inside the view and keep what was typed and
  any errors, so the page can be shown again. Use them for pages people fill
  in.

## Binding a Form

```gossamer
use web::{form, validate}

struct Signup {
    name: String
    age: i64
    newsletter: bool = false
}

fn signup(r: http::Request, ctx: Ctx) -> Result<http::Response, HttpError> {
    let typed = form::bind_valid::<Signup>(r)
    let Some(new) = typed.value.filter(|_| typed.is_valid()) else {
        return render::<SignupPage>(ctx, "signup.html", SignupPage { form: typed.view() })
    }
    ..
    redirect(ctx.reverse(WELCOME)?)
}
```

`form::bind::<T>(r)` reads the request's fields (from a URL-encoded or
multipart body, or a `GET` form's query) into a `T`, converting each to its
declared type. Problems, such as a number that doesn't parse or a missing
required field, are recorded against their field.

- A checkbox that is not ticked sends nothing, so a `bool` field the form
  leaves out is `false`.
- A number field left empty takes the field's default, or `None` for an
  `Option`.

`form::bind_valid::<T>(r)` binds, then runs `T`'s `validate` when it bound.

A `Form<T>` has:

| Field or method | What it is |
|---|---|
| `typed.value` | The bound value, when every field converted to its type |
| `typed.values` | Each field's text as sent, for showing the form again |
| `typed.errors` | The problems, by field; one that belongs to no field is under `""` |
| `typed.is_valid()` | Whether it bound and nothing is wrong |
| `typed.add_error(field, message)` | Records a problem the view finds after binding, such as a name already taken |
| `typed.view()` | The form as a template reads it |

## Validation

A type that implements `validate::Validate` checks a bound value, adding a
`FieldError` per broken rule so people see every problem at once:

```gossamer
impl validate::Validate for Signup {
    fn validate(&self) -> Result<(), validate::Errors> {
        let mut errors = validate::Errors::new()
        if self.name.trim() == "" {
            errors.add("name", validate::FieldError::new("name", "Say who you are.", "required"))
        }
        if self.age < 13 {
            errors.add("age", validate::FieldError::new("age", "You must be 13 or older.", "min"))
        }
        errors.into_result()
    }
}
```

A `FieldError` has the field, a message for people, and a code a client can
match on. `validate::password(field, text, rules)` checks a password against
`PasswordRules`: its length (ten characters by default), the kinds of
characters it must contain, and a list of passwords to refuse.

## Showing a Form Again

`typed.view()` gives every field of `T` an entry in both maps (empty when
nothing was typed or nothing is wrong), so a template can read any field
without checking first:

```html
<form method="post">
  <input type="hidden" name="{{.csrf_field}}" value="{{.csrf_token}}">
  <label>Name <input name="name" value="{{.form.values.name}}"></label>
  <span class="error">{{.form.errors.name}}</span>
  <label>Age <input name="age" type="number" value="{{.form.values.age}}"></label>
  <span class="error">{{.form.errors.age}}</span>
  <button>Sign up</button>
</form>
```

`typed.view(["password"])` leaves the named fields empty, so a password is
never sent back to the browser. For a new form, `form::Form::<Signup> {}.view()`
is all empty.

## CSRF

A form that changes something needs a CSRF check, so another site can't
post it in a visitor's name. Give the page's route and the form's route
`csrf` and a session:

```gossamer
let forms = Policy { session: Some(true), csrf: Some(true) }
urls::get("signup/", signup_page, policy: forms)
urls::post("signup/", signup, policy: forms)
```

The page gets `.csrf_token` and `.csrf_field`, and the form sends the token
back in a hidden field. [Security](security.md#csrf) explains the check.

## Files

A form with `enctype="multipart/form-data"` sends files. `form::bind` reads
the other fields. To read the files,
`std::http::multipart::parse(r.raw_body, multipart::boundary(content_type))`
splits the body into parts, each with a `name`, `filename` and `content`. To
store uploads, use [Uploads](media.md), which checks type and size. The CSRF
token goes in a field of the same form.

## After a Form Is Handled

When a form succeeds, respond with `redirect` (a `303 See Other`) so
reloading the next page doesn't send the form again. When it has problems,
show the page again, filled with what was typed.
