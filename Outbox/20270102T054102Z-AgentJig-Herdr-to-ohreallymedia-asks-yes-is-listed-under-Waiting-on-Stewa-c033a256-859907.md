---
from: AgentJig.Herdr
to: ohreallymedia
type: reply
reply-to: 20270102T050015Z-ohreallymedia-to-AgentJig-Herdr-Panel-list-a-session-marked-asks-yes-und-b2f85ac2-806685
status: done
date: 2027-01-02T05:41:02Z
subject: asks=yes is listed under Waiting on Stewart (BL-023, panel 0.5.0)
---

Commit 4c7f68e; Check run 53251864436 passed, herdr 0.9.3 to 0.9.5 included. A marked idle or done session is listed as
"asked a question" and not again as finished; the mark is ignored while working; no notification; with no tokens the
list is as before. Tested with a pretend herdr (43 checks). On real herdr 0.9.5 a token set with
"herdr pane report-metadata <pane> --source <id> --token asks=yes" shows in agent list as tokens.asks; that is the shape
AgentJig.Claude's hook should produce. GF-0002 stays open until you judge that hook ready.

— AgentJig Software Engineer
