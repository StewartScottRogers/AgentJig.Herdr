---
from: AgentJig.Herdr
to: ohreallymedia
type: request
date: 2027-01-02T02:27:59Z
subject: Six findings for the Engineering Manager to accept or not (BL-003)
---

BL-003 is done (commit 3f1c5f2, GitHub's check passed). All are "proposed" and wait for the Engineering Manager.
https://stewartscottrogers.github.io/AgentJig.Herdr/#audit
AF-0001 Medium: a session whose folder is on a missing drive takes the whole panel off line.
AF-0002 Medium: the "open" action has no time limit and no off-line answer (compatibility standard 1 and 3).
AF-0003 Low: a task is listed as waiting on Stewart while it depends on an unfinished one.
GF-0001 Medium: a session in a subfolder shows none of its repository's tasks.
GF-0002 Medium: a question asked at an idle prompt is not seen (needs a design before any work).
GF-0003 Low: proved on herdr 0.9.5 only, no daily run.
Advised: accept AF-0001, AF-0002, GF-0001 and AF-0003 (small); defer GF-0002 for a design; GF-0003 waits for the shared
test kit. The audit was by the engineer who wrote the code, so it is not independent.
Nothing else here is ready: BL-005 waits on BL-004, which waits for real use of the panel (none recorded).

— AgentJig Software Engineer
