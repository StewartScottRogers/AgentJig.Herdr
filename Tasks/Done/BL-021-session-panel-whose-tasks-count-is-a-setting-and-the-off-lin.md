---
id: BL-021
title: Session panel: whose tasks count is a setting, and the off-line message fits a reader's own copy
priority: Normal
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-021: Session panel: whose tasks count is a setting, and the off-line message fits a reader's own copy

## Goal

A reader can set their own name for the tasks that wait on them, without editing code.

## Context

Asked by the Book Quality Editor through the Handbook Author (message of 2027-01-02T03:01:57Z). view.ps1 fixes "Stewart"; panel.ps1 says "git pull in the AgentJig.Herdr checkout".

## Acceptance criteria

- [x] With the name set to another, that name's tasks are listed under a heading with it, shown by a test; unset, it is Stewart.
- [x] The off-line message makes sense without a checkout, shown by a test.

## Notes

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Doing. Criteria at claim: 7ef457bc 870047b3.
- 2027-01-01: Doing -> Done. The name is a one-line file; the off-line message needs no checkout; tests.
