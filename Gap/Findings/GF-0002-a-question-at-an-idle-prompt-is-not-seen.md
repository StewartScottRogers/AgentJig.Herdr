---
title: A question asked in plain text at an idle prompt is not seen as waiting
status: accepted
area: code
severity: Medium
tasks: BL-012, BL-022
---

A session that herdr reports as `idle` adds nothing under "Waiting on Stewart", whatever is on its screen.

- **Who misses it:** Stewart, when an agent asks a question and stops. The panel reads only `agent list` and task files.
- The panel's README says so. Closing this would mean reading pane text, which needs a design first.

2027-01-01: the panel now lists `done` sessions apart (BL-022). Still open: a question is not recognised. That is the
agent marking itself `blocked`, AgentJig.Claude's to design.
