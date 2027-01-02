---
id: BL-016
title: Add the audits and the live board
priority: Normal
assignee: Claude
depends-on: []
touches: []
created: 2027-01-01
completed: 2027-01-01
---
# BL-016: Add the audits and the live board

## Goal

The repository is audited and its board is published like the other factory repositories'.

## Context

BL-001's title named both and no criterion covered them. Tasks/README.md links to a live board that does not exist yet (GitHub Pages is off). Publishing a site is Stewart's to allow. Start from Snippy.

## Acceptance criteria

- [x] The address in Tasks/README.md shows the board, or the link is removed with Stewart's answer recorded.
- [x] A command named in README.md runs the audits and passes.

## Notes

The audit is the script Audit/audit.py. No agent writes Audit/Findings or Gap/Findings here, so those two tabs of the board are empty. GitHub Pages was turned on with the Engineering Manager's approval of 2027-01-01.

## Log

- 2027-01-01: Created.
- 2027-01-01: Backlog -> Doing. Criteria at claim: b31a8df4 bf5798e1.
- 2027-01-01: Doing -> Done. The live board renders the tasks; python Audit/audit.py passes here and in the Check workflow (47097b2).
- 2027-01-01: BL-003 on the AgentJiggy.Herdr board, renumbered BL-016 in the merge (BL-013). Other IDs in the text above are that board's.
