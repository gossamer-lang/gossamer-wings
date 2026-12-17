---
title: Add a command - Gossamer Wings
description: Add a command to the wings tool from a Gossamer Wings app, with arguments and the site's database.
---

# Add a Command

An app adds commands to `wings`, for work done outside a request: a report,
an import, a cleanup run from cron.

## 1. Write the Function

A command gets the site's settings and the arguments after its name. Write
`src/blog/commands.gos`:

```gossamer
use {
    std::errors
    sqlx
    sqlx::query
    wings
    wings::settings::Settings
}

/// Prints how many posts and comments the blog holds, or one post's comments with `--post ID`.
pub fn stats(settings: Settings, args: Vec<String>) -> Result<(), errors::Error> {
    let mut db = wings::db::open(settings)?
    match args {
        ["--post", id] => {
            let id = id.to_i64().ok_or_else(|| errors::new(f"{id} is not a post id"))?
            let n = sqlx::count(&mut db, query::count("blog_comments").where_eq("post_id", id))?
            println(f"post {id}: {n} comments")
        }
        [] => {
            let posts = sqlx::count(&mut db, query::count("blog_posts"))?
            let comments = sqlx::count(&mut db, query::count("blog_comments"))?
            println(f"{posts} posts, {comments} comments")
        }
        _ => return Err(errors::new("usage: wings blog-stats [--post ID]"))
    }
    Ok(())
}
```

A command opens the database itself when it needs one.

## 2. List It in the App

```gossamer
pub fn app() -> wings::App {
    wings::App {
        name: "blog"
        urls: views::urls()
        migrations: migrations()
        commands: #[wings::Command { name: "blog-stats", about: "Counts the blog's posts and comments", run: commands::stats }]
    }
}
```

## 3. Run It

```sh
wings blog-stats
wings blog-stats --post 1
```

```
2 posts, 3 comments
post 1: 3 comments
```

`wings help` lists it with its `about`. An error the command returns is
printed after `wings blog-stats:`, and `wings` exits with status 1.

On a server, the built program runs it the same way:
`./mysite blog-stats`.

## Names

A name is lowercase letters, digits, `-` and `_`. It may not be one of the
built-in commands (`run`, `migrate`, `check` and the rest), and two apps may
not add the same name. Start it with the app's name to keep it apart from
another app's.
