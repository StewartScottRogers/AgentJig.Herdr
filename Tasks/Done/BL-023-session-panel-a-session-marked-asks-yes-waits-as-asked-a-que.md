---
id: BL-023
title: Session panel: a session marked asks=yes waits, as asked a question
priority: Normal
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-023: Session panel: a session marked asks=yes waits, as asked a question

## Goal

An agent that asked a question and stopped shows under what waits.

## Context

The Engineering Manager, through the Chief of Staff (2027-01-02T05:00:15Z). AgentJig.Claude sets the pane token asks=yes. GF-0002 stays open until the Manager judges that hook ready.

## Acceptance criteria

- [x] Marked idle or done: under Waiting on, once; marked working: ignored; no tokens: as before; no notification. Shown by tests.

## Notes

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Doing. Criteria at claim: 1d239a62.
- 2027-01-01: Doing -> Done. Built and tested against a pretend herdr.
