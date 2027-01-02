---
title: The "open" action has no time limit and no off-line answer
status: closed
area: code
severity: Medium
tasks: BL-008
---

`session-panel/open.ps1` was run with a pretend herdr that takes 40 seconds to answer.

- **Happened:** it waited, and ended after 41 seconds with exit code 0.
- **Expected:** point 3 of ohreallymedia `Standards/Compatibility.md`: every call has a time limit. Point 1: on failure,
  say that the tool is off line. The limit and the message are in `panel.ps1` only.

**Checked again on 2027-01-01, after the fix:** gone. Through panel.ps1 a hanging herdr is cut off and reported (5 s limit in the check).
