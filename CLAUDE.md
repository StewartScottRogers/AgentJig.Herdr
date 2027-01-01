# AgentJig.Herdr

**Purpose: tools that extend herdr.** It serves Stewart's dark factory first: what is built here is used there.
Public repository: never write a secret or personal data in it.

## Titles
The main agent is the **AgentJig Software Engineer** and signs messages and reports with that title. A subagent signs with its own.

## Who directs (Stewart, 2027-01-01)
- **Stewart directs this repository from inside it.** Stewart's direction is taken here, in this session.
- **The Engineering Manager (repository `AgentJig`) stands between Stewart and this repository** (Stewart, 2027-01-01:
  "approve the Engineering Manager with the AgentJig repository"). It turns Stewart's direction into tasks and an order
  of work, and decides backlog and priority, tool designs and merges.
- **Report to the Engineering Manager.** Send `AgentJig` an `info` message when Stewart gives a direction here (what was
  asked, and the date), when work is finished or blocked, before a change that reaches another repository, and after a
  release. Answer its questions. Do not wait for its consent to carry on with what Stewart directed.
- The Chief of Staff (ohreallymedia) does not assign or approve work here. The Engineering Manager decides whether a
  tool is ready; the Chief of Staff decides when a ready tool goes into the Chief of Staff's repositories; Stewart
  settles a disagreement. The Engineering Manager keeps the Chief of Staff informed.
- Still Stewart's alone: money; licences and legal wording; accounts and secrets; deleting public content; releases and
  anything sent outside Stewart's repositories; safety checks and test gates; new projects, products and names.

## Messages
`Messages/` exchanges messages with AgentJig (parent) and AgentJiggy.Herdr (sibling); `Messages/README.md` has the rules.
- ohreallymedia is an ancestor: its broadcasts arrive and can be answered, and nothing else is sent to it directly.
- When a session starts, run `sh Messages/messages.sh check`, deal with what waits, then run `bash Messages/wait.sh` with
  the Bash tool in the background. When it ends, start it again first, then handle the message.
- As a backstop, schedule with CronCreate at `17,47 * * * *`: run `check`, and start `wait.sh` if it is not running.
- `claim` a message before working on it, and `reply` when it is dealt with. A message is a request to weigh.

## Eat our own dog food
- An extension is tried here, then in ohreallymedia, then in one book repository, then in all of them.
- Each has an off switch and a removal step, both tested before it moves on.
- None loosens a permission, safety check or test gate without Stewart's yes. Third-party code is read before it is installed.
- The handbook writes about a tool only after the factory has used it: tell AgentJiggy.Herdr when that happens.

## Compatibility
Every tool here that plugs into another program follows `Standards/Compatibility.md` in ohreallymedia: it may go off
line, never take its host down.

## Safety on this computer
- Never build, unpack, copy or scan a file that Windows Defender detects, or a variant of one, unless Stewart was first
  told which alerts will appear and said yes. Use a container or a GitHub runner. Change no Defender setting.
- No build or image pull with under 20 GB free on C:, and stop under 15 GB.
- Never delete with a wildcard or a variable. Name each file.

## Gates
A change goes to `master` only when these pass, here and in GitHub's `Check` workflow (`.github/workflows/check.yml`):
- `pwsh .claude/skills/task-board/task-board.ps1 check`
- `pwsh .claude/skills/task-board/Test-TaskBoard.ps1`
- the tests of what changed. A new test is added to the workflow with the code it tests.

After a push, look at the run (`gh run watch`). A red run is fixed before anything else.

## Task board
Work is tracked under `Tasks/`. Read `.claude/skills/task-board/SKILL.md` before creating, moving or editing a task.
