---
title: A task is listed as waiting on Stewart while it still waits on another task
status: closed
area: code
severity: Low
tasks: BL-010
---

A repository's Backlog holds `BL-001`, `assignee: Stewart`, `depends-on: [BL-002]`, and `BL-002` is not done.

- **Happened:** `Waiting on Stewart: 1`, naming BL-001.
- **Expected:** not listed, or marked as not ready: Stewart cannot act on it yet.

**Checked again on 2027-01-01, after the fix:** gone. The test suite lists the task only once the one it depends on is done.
