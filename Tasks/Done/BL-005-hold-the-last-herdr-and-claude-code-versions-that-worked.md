---
id: BL-005
title: Hold the last herdr and Claude Code versions that worked
priority: Normal
assignee: Claude
depends-on: [BL-004]
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-005: Hold the last herdr and Claude Code versions that worked

## Goal

The factory keeps the last herdr and Claude Code versions that passed our checks.

## Context

Item 4 of the Engineering Manager's order of work (AgentJig Plan/order-of-work.md, 2027-01-01). Point 7 of the compatibility standard. A change to a start script in another repository is rolled out by the Chief of Staff: tell the Engineering Manager first.

## Acceptance criteria

- [x] With a newer version that fails the checks, the last one that passed is still the one used, shown by a test.
- [x] The Engineering Manager was told before any change reaching another repository.

## Notes

Design: Design/version-hold.md. Built for herdr only, as the Engineering Manager decided: Claude Code is left alone. No other repository was changed.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Blocked. Design/version-hold.md sent; the Engineering Manager can answer its two questions.
- 2027-01-01: Blocked -> Doing. Engineering Manager accepted the design for herdr, with changes (2027-01-02T04:22:58Z). Criteria at claim: cc25d04a e4fa7156.
- 2027-01-01: Doing -> Done. herdr hold built and tested; trial with a pretend herdr.
