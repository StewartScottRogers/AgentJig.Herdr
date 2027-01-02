---
title: A session started in a subfolder shows none of its repository's tasks
status: closed
area: code
severity: Medium
tasks: BL-009
---

A session's `cwd` is `demo\src`, and `demo\Tasks` holds a task assigned to Stewart.

- **Happened:** `Waiting on Stewart: 0`.
- **Who misses it:** anyone whose agent runs below the repository's root. The panel looks only in `cwd` itself.

**Checked again on 2027-01-01, after the fix:** closed. A session in a subfolder listed the task of the repository above it.
