# Outline of the handbook

**Proposed on 2027-01-01. Stewart has not answered yet.** Nothing here is a chapter. A chapter is written only after the
factory has used its tool and every example has been run.

Each chapter is one build, in the same order: the need, the tool, building it from an empty folder, proving it, turning
it off, removing it, and what it does not do. A tool that plugs into herdr also shows that it goes off line without
taking herdr down.

| # | Build | Need | Tool | Where it stands on 2027-01-01 |
|---|---|---|---|---|
| 1 | See every session | Many sessions run at once, and finding what waits on Stewart means opening each one | Session panel, the herdr plugin `agentjig.session-panel` (AgentJig.Herdr, BL-002) | Tried once on herdr 0.9.5 (commit f0d6202), with its off switch and removal; not yet used day to day, not released |
| 2 | Be told when something waits | A panel helps only while somebody looks at it | A notification when a session starts waiting | Not planned on any board |
| 3 | Start everything after a reboot | Each repository's session has to be started and its questions answered | The factory's start scripts | They exist and are used; they are not in AgentJig.Herdr |
| 4 | Stop without losing work | Closing sessions by hand can leave work that is only on one computer | The factory's close and panic stop | They exist in ohreallymedia; no run of them has been checked for this outline |
| 5 | Keep working when herdr updates | A new herdr release can break a tool that the day depends on | Holding the last herdr version that passed the checks | Not built (item 7 of the compatibility standard) |

## For Stewart

1. Are these the builds, in this order?
2. Builds 3 and 4 use tools that live outside AgentJig.Herdr. Should the handbook include them, or only what
   AgentJig.Herdr ships?
3. Builds 2 and 5 are new tools. Should AgentJig.Herdr be asked to build them?

## Stewart's answer

None yet.
