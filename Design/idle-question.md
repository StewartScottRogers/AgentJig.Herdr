# Seeing a question at an idle prompt (GF-0002, BL-012)

Status: **decided** by the Engineering Manager on 2027-01-01: C now (BL-022); A later, as an AgentJig.Claude design the
Engineering Manager accepts first; B not at all. GF-0002 stays open until A.

## Need

An agent that asks in plain text and stops is `idle` or `done` to herdr, so the panel does not list it.

## Choices

| | How | For | Against |
|---|---|---|---|
| A | The agent says it: a Claude Code hook marks the session `blocked` when its last message asks something | Reads no screen; the panel and the notification work unchanged | Needs a hook in every repository, and is AgentJig.Claude's to build |
| B | The panel reads each idle pane (`herdr agent read --source detection`) and looks for a question | Works for any agent | Reads everything on the screen, secrets included; a guess from text is often wrong |
| C | List sessions that finished and were not looked at (`done`) under their own heading | No new reading; small | Not every finished session asks anything |

## Advised

C now, A when AgentJig.Claude can take it, B not at all: it reads private text to make a guess.
