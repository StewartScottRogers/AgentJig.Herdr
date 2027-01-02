# Audit findings

A finding is something wrong in this repository that was found by checking it: a wrong answer, a security fault, a test
that proves nothing, or a document that is not true. Each one is a file in `Audit/Findings`, and a card on the Audit tab
of the [live task board](https://stewartscottrogers.github.io/AgentJig.Herdr/#audit). Everything here is public.

The file is named `AF-0001-a-few-words.md`, with the next free number:

```
---
title: One sentence that says what is wrong
status: proposed
area: code, tests, security or documents
severity: High, Medium or Low
tasks:
---
```

Below that, say how anybody can see it: what was done, what happened and what was expected. A fault only suspected from
reading the code is not a finding.

| Status | Means |
|---|---|
| `proposed` | Waits for the Engineering Manager, who accepts findings (Stewart, 2027-01-01). Send it to ohreallymedia |
| `accepted` | Will be fixed. `tasks` names the tasks, such as `BL-007`. When they are done, a new check is due |
| `deferred` | Later |
| `blocked` | Waits for something else |
| `rejected` | Will not be fixed. Say why |
| `closed` | Checked again after the fix, and gone |

## Checks so far

**2027-01-01, commit a1a0560, herdr 0.9.5, Windows 11.** Three findings. Done by the Software Engineer who wrote the
code, so not independent.

- **Covered:** the session panel run against a pretend herdr with a task whose dependency is not done, a session on a
  missing drive, a failing `agent list`, and a `plugin pane open` that hangs; the test suite; the READMEs by reading.
- **Not covered:** an unwritable state folder, unreadable task folders, other herdr versions, the board page's script,
  the workflows' permissions and action pins, the message scripts (shared with ohreallymedia).
