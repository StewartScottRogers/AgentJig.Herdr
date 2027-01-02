---
title: A task is listed as waiting on Stewart while it still waits on another task
status: accepted
area: code
severity: Low
tasks: BL-010
---

A repository's Backlog holds `BL-001`, `assignee: Stewart`, `depends-on: [BL-002]`, and `BL-002` is not done.

- **Happened:** `Waiting on Stewart: 1`, naming BL-001.
- **Expected:** not listed, or marked as not ready: Stewart cannot act on it yet.
