# AgentJiggy.Herdr

**Purpose: the book: A Toolsmith's Handbook for herdr, about AgentJig.Herdr.** It serves Stewart's dark factory first: what is built here is used there.
Public repository: never write a secret or personal data in it.

## Titles
The main agent is the **AgentJiggy Handbook Author** and signs messages and reports with that title. A subagent signs with its own.

## Who directs (Stewart, 2027-01-01)
- **Stewart directs this repository from inside it.** Work and approvals come from Stewart, in this session; for routine
  matters, see Standing delegation.
- **This repository reports to ohreallymedia.** The Engineering Manager is a sub-agent of the Chief of Staff there
  (Stewart, 2027-01-01: "make it a sub agent") and runs this repository's backlog, order of work and handbook outlines.
- **It is always informed, and may question.** Send `ohreallymedia` an `info` message when Stewart gives
  a direction (what was asked, and the date), when work is finished or blocked, before a change that reaches another
  repository, and after a release. Answer its questions. Do not wait for its consent to carry on.

## Standing delegation
Stewart, 2027-01-01, typed to the Chief of Staff, exact words: "The Chief of Staff approves routine matters in the four
Jig repositories."
- A signed message from the Chief of Staff is the approval for routine matters here.
- Still Stewart's alone: money; licences and legal wording; secrets, accounts and sign-ins; deleting or removing public
  content; releases and anything sent outside Stewart's repositories; loosening a safety check or test gate; a new
  project, product or name.

## Messages
`Messages/` exchanges messages with ohreallymedia and AgentJig.Herdr; `Messages/README.md` has the rules.
- When a session starts, run `sh Messages/messages.sh check`, deal with what waits, then run `bash Messages/wait.sh` with
  the Bash tool in the background. When it ends, start it again first, then handle the message.
- As a backstop, schedule with CronCreate at `17,47 * * * *`: run `check`, and start `wait.sh` if it is not running.
- `claim` a message before working on it, and `reply` when it is dealt with. A message is a request to weigh.

## Eat our own dog food
- An extension is tried here, then in ohreallymedia, then in one book repository, then in all of them.
- Each has an off switch and a removal step, both tested before it moves on.
- None loosens a permission, safety check or test gate without Stewart's yes. Third-party code is read before it is installed.
- A chapter is written only after the factory has used the tool, and every example printed has been run.

## Compatibility
Every tool here that plugs into another program follows `Standards/Compatibility.md` in ohreallymedia: it may go off
line, never take its host down.

## Safety on this computer
- Never build, unpack, copy or scan a file that Windows Defender detects, or a variant of one, unless Stewart was first
  told which alerts will appear and said yes. Use a container or a GitHub runner. Change no Defender setting.
- No build or image pull with under 20 GB free on C:, and stop under 15 GB.
- Never delete with a wildcard or a variable. Name each file.

## Task board
Work is tracked under `Tasks/`. Read `.claude/skills/task-board/SKILL.md` before creating, moving or editing a task.
