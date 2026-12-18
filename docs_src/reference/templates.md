---
title: "wings::templates - Gossamer Wings"
description: "Reference for wings::templates: finding and rendering templates."
---

# wings::templates

Templates looked up by name in a list of folders ([Templates](../topics/templates.md)). Views render through `render`, which uses this.

## Types

### `Templates`

```gossamer
pub struct Templates
```

Templates looked up by name in a list of folders; the first folder that has the name wins.

| Method | Does |
|---|---|
| `embed(&mut self, name: String, text: String)` | Uses `text` for `name` instead of a folder, as a release build that embeds its templates does. |
| `fallback(&mut self, name: String, text: String)` | Uses `text` for `name` if no folder has it: an app's page, which a project can override. |
| `names(&self) -> Vec<(String, String)>` | Every template in the folders and the embedded set, as `(name, folder)`: the name a view renders it by, and where it is read from (`embedded` for an embedded template). A name in two folders is listed once, from the folder searched first. |
| `has(&self, name: String) -> bool` | Whether a template named `name` exists. |
| `page_source(&self, name: String) -> Result<String, errors::Error>` | The text of the template `name`, preceded by the bases it extends. |
| `render(&self, name: String, data: json::Value) -> Result<String, errors::Error>` | The template `name` rendered with `data`. |

## Functions

### `new`

```gossamer
pub fn new(dirs: Vec<String>, reload: bool) -> Templates
```

Templates looked up in `dirs`, in order; with `reload`, they are read again on every render.
