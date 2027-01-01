---
id: BL-001
title: Finish the factory setup: checks on GitHub, audits, gates and the live board
priority: High
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-001: Finish the factory setup: checks on GitHub, audits, gates and the live board

## Goal

This repository is checked and watched like the other factory repositories.

## Context

The setup script gave rules, messages, start script and board only.

## Acceptance criteria

- [x] A GitHub workflow runs the board check on every push and passes.
- [x] The gates a change must pass are written in CLAUDE.md.

## Notes

The live board is published; the audits named in the title are BL-003. Neither is in the criteria above.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Doing. Criteria at claim: d8946d13 b8d648f9.
- 2027-01-01: Doing -> Done. Check runs on GitHub and passed (run 53184101386); gates are in CLAUDE.md; the board is published. Audits are BL-003.
