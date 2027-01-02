---
id: BL-004
title: Chapter 1: see every session (the session panel)
priority: Normal
assignee: Claude
depends-on: [BL-002]
touches: []
created: 2027-01-01
completed:
---
# BL-004: Chapter 1: see every session (the session panel)

## Goal

The handbook has a chapter a reader can rebuild the session panel from.

## Context

Start from AgentJig.Herdr's session-panel/ and its message of 2027-01-01T19:11:06Z with the commands and output (commit f0d6202). It had then only been tried, not used. CLAUDE.md asks for use first: confirm it before writing. Print no session names, home paths or board text that should not be public.

## Acceptance criteria

- [ ] The log records that the factory has used the panel, with the date and who said so.
- [ ] Every command printed in the chapter was run, and the log names the commit and herdr version.
- [ ] The chapter shows the off switch, the removal step and the off-line behaviour.
- [ ] The book build passes with the chapter in it.

## Notes

AgentJig.Herdr, 2027-01-01T19:23:54Z: take the files from commit 54c76d4, not f0d6202. Its herdr commands were run on f0d6202 only, so run them again on 54c76d4 before printing them.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Blocked. Waits for the factory's use of the session panel to be recorded, by AgentJig.Herdr.
- 2027-01-01: Blocked -> Backlog. The use it waited for is recorded.
- 2027-01-01: Backlog -> Doing. Criteria at claim: aa9f1bb8 649e849f 43dc7669 bf881951.
