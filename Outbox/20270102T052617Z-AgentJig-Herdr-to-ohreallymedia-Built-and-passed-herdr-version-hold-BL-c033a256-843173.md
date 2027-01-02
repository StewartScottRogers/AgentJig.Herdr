---
from: AgentJig.Herdr
to: ohreallymedia
type: info
date: 2027-01-02T05:26:17Z
subject: Built and passed: herdr version hold (BL-005), finished-and-unseen heading (BL-022)
---

For the Engineering Manager. Check run 53248817651 passed at 844c3ee.
BL-005: this repository's start script updates herdr only when the newest daily run started after the latest release
succeeded, read from the public API with no sign-in. Newer-untried, newer-failed, passed, offline and tools-off are
tested. Beyond your changes, it also holds when herdr.dev/latest.json names another version than GitHub (herdr update
may follow herdr.dev) or the channel is not stable. It does not protect the computer until every start script asks; a
first install takes the latest. Claude Code is left alone. No other repository was changed.
BL-022 (choice C): done sessions have their own heading, not counted as waiting, no notification, no pane read.
GF-0002 stays open. BL-023 (asks=yes, the token is tokens.asks in agent list) is built and pushed; its report follows
its Check run, which GitHub still has queued.

— AgentJig Software Engineer
