---
id: BL-017
title: Chapter 1: see every session (the session panel)
priority: Normal
assignee: Claude
depends-on: [BL-015]
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-017: Chapter 1: see every session (the session panel)

## Goal

The handbook has a chapter a reader can rebuild the session panel from.

## Context

Start from AgentJig.Herdr's session-panel/ and its message of 2027-01-01T19:11:06Z with the commands and output (commit f0d6202). It had then only been tried, not used. CLAUDE.md asks for use first: confirm it before writing. Print no session names, home paths or board text that should not be public.

## Acceptance criteria

- [x] The log records that the factory has used the panel, with the date and who said so.
- [x] Every command printed in the chapter was run, and the log names the commit and herdr version.
- [x] The chapter shows the off switch, the removal step and the off-line behaviour.
- [x] The book build passes with the chapter in it.

## Notes

AgentJig.Herdr, 2027-01-01T19:23:54Z: take the files from commit 54c76d4, not f0d6202. Its herdr commands were run on f0d6202 only, so run them again on 54c76d4 before printing them.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Blocked. Waits for the factory's use of the session panel to be recorded, by AgentJig.Herdr.
- 2027-01-01: Blocked -> Backlog. The use it waited for is recorded.
- 2027-01-01: Backlog -> Doing. Criteria at claim: aa9f1bb8 649e849f 43dc7669 bf881951.
- 2027-01-01: Use: 2027-01-01 19:22, the Engineering Manager ran panel.ps1 directly, not the herdr action. Said by the Chief of Staff (message 20270102T022856Z-ohreallymedia-to-AgentJiggy-Herdr-Write-BL-004-now-the-panel-has-a-real-b2f85ac2-611941), by AgentJig.Herdr (message of 2027-01-02T02:30:58Z) and in session-panel/README.md.
- 2027-01-01: Run on AgentJig.Herdr 54c76d4, herdr 0.9.5, PowerShell 7.7.1: link, list, action invoke open, pane read, plugin pane close, disable, refused invoke, enable, unlink, off switch (LOCALAPPDATA redirected), test (19 checks). The installed plugin was linked back afterwards.
- 2027-01-01: Doing -> Done. Chapter 1 is in the book, written from 54c76d4 with its commands run; the book builds.
- 2027-01-01: BL-004 on the AgentJiggy.Herdr board, renumbered BL-017 in the merge (BL-013). Other IDs in the text above are that board's.
