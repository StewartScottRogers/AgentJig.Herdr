---
title: A session whose folder is on a missing drive takes the whole panel off line
status: closed
area: code
severity: Medium
tasks: BL-007
---

`agent list` answers with one session whose `cwd` is `Q:\gone`, on a computer with no drive Q.

- **Happened:** `Session panel is off line: Cannot find drive. A drive with the name 'Q' does not exist.` No session is listed.
- **Expected:** every session listed, and at most a line saying that this folder could not be read.

**Checked again on 2027-01-01, after the fix:** gone. With a session on a missing drive, every session is listed and the folder is named as unread.
