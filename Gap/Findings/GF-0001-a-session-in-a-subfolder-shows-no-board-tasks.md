---
title: A session started in a subfolder shows none of its repository's tasks
status: proposed
area: code
severity: Medium
tasks:
---

A session's `cwd` is `demo\src`, and `demo\Tasks` holds a task assigned to Stewart.

- **Happened:** `Waiting on Stewart: 0`.
- **Who misses it:** anyone whose agent runs below the repository's root. The panel looks only in `cwd` itself.
