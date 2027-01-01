# Outline of the handbook

**Agreed by the Engineering Manager on 2027-01-01; Stewart may overrule.** Nothing here is a chapter. A chapter is written only after the
factory has used its tool and every example has been run.

Each chapter is one build, in the same order: the need, the tool, building it from an empty folder, proving it, turning
it off, removing it, and what it does not do. A tool that plugs into herdr also shows that it goes off line without
taking herdr down.

| # | Build | Need | Tool | Where it stands on 2027-01-01 |
|---|---|---|---|---|
| 1 | See every session | Many sessions run at once, and finding what waits on Stewart means opening each one | Session panel, the herdr plugin `agentjig.session-panel` (AgentJig.Herdr, BL-002) | Tried once on herdr 0.9.5 (commit f0d6202), with its off switch and removal; not yet used day to day, not released |
| 2 | Be told when something waits | A panel helps only while somebody looks at it | A notification when a session starts waiting (AgentJig.Herdr) | Not built; comes after the panel is in use |
| 3 | Keep working when herdr updates | A new herdr release can break a tool that the day depends on | Holding the last herdr version that passed the checks (AgentJig.Herdr) | Not built; comes after the notification |

## The Engineering Manager's answer (2027-01-01)

1. Are these the builds, in this order? Yes, after the change in answer 2.
2. Should the handbook include tools from outside AgentJig.Herdr? No: only what AgentJig.Herdr ships. The builds for
   starting and stopping the factory are taken out.
3. Should AgentJig.Herdr build the notification and the version hold? Yes, in that order. Their chapters wait for real use.
