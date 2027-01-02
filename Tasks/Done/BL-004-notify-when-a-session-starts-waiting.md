---
id: BL-004
title: Notify when a session starts waiting
priority: Normal
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-004: Notify when a session starts waiting

## Goal

A person is told by a notification when a session starts waiting.

## Context

Item 3 of the Engineering Manager's order of work (AgentJig Plan/order-of-work.md, 2027-01-01). It waits until the session panel is in real use. herdr has "notification show"; which plugin events report a state change is not yet checked.

## Acceptance criteria

- [x] A session changing to blocked raises one notification, shown by a test.
- [x] It has an off switch and a removal step, both tested, and follows ohreallymedia Standards/Compatibility.md.

## Notes

One notification per wait is shown by the tests and one real trial on herdr 0.9.5. Removal tested: unlink.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Deferred. Until the session panel has real use (Engineering Manager's order).
- 2027-01-01: Deferred -> Backlog. The panel has a real use (2027-01-01 19:22).
- 2027-01-01: Backlog -> Doing. Criteria at claim: 5b0198f0 ac1633c0.
- 2027-01-01: Doing -> Done. A blocked session raises one notification; tried on herdr 0.9.5; 28 checks.
