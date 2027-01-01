---
id: BL-002
title: Session panel: every session and what waits on Stewart
priority: Normal
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-002: Session panel: every session and what waits on Stewart

## Goal

One view shows every factory session and what waits on Stewart.

## Context

Moved from AgentJig.Claude BL-003 (Stewart, 2027-01-01). It follows ohreallymedia Standards/Compatibility.md.

## Acceptance criteria

- [x] The view lists each session with its state and each waiting item.
- [x] It reads only; it types nothing into any pane.
- [x] With a herdr feature missing it says it is off line and herdr carries on, shown by a test.

## Notes

Criterion 3 is shown against a pretend herdr: the panel ends normally and says it is off line. On the real herdr 0.9.5 the server was still running after the trial. Waiting means a blocked session or an open task assigned to Stewart; a question left at an idle prompt is not seen.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Doing. Criteria at claim: 786e730e 5987fab6 a3985b70.
- 2027-01-01: Doing -> Done. session-panel/ lists sessions and what waits, tried on herdr 0.9.5; 18 checks passed on GitHub (run 53184890263).
