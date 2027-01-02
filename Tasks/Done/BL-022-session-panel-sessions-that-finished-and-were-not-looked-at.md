---
id: BL-022
title: Session panel: sessions that finished and were not looked at, under their own heading
priority: Normal
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-022: Session panel: sessions that finished and were not looked at, under their own heading

## Goal

A session that finished and was not looked at is visible apart from what waits.

## Context

Choice C of Design/idle-question.md, decided by the Engineering Manager on 2027-01-01 (GF-0002).

## Acceptance criteria

- [x] A done session is under its own heading, is not counted as waiting and raises no notification, shown by tests.

## Notes

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Doing. Criteria at claim: db3d8732.
- 2027-01-01: Doing -> Done. Heading built and tested; notify.ps1 acts only on blocked, unchanged.
