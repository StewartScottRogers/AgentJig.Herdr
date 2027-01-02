# Session panel

A herdr plugin that shows every agent session with its state, and what waits on Stewart.

```
Sessions: 2
  blocked  w1:p1   claude   demo
  idle     w2:p1   claude   demo

Waiting on Stewart: 2
  session  w1:p1 in C:\repos\demo is blocked on a question or an approval
  task     demo BL-001 (Blocked) Title of BL-001
```

(The layout, with made-up names.)

## The notification

When a session becomes `blocked`, the plugin asks herdr to show "A session is waiting" with the agent and pane, once for
each wait. herdr already plays its own sound; this adds no sound.

**herdr may not show it.** herdr's pop-ups are a setting, `[ui.toast] delivery`, whose default is `"off"`. With default
settings on a GitHub runner herdr 0.9.3 to 0.9.5 answered `disabled`. On the factory's computer herdr 0.9.5 answered
`shown` with no such setting; why is not established, and nobody has confirmed seeing it. If you see none, set
`delivery` to `"herdr"` or `"system"` in herdr's `config.toml`. herdr runs the hook on every status change, which
starts two short `pwsh` processes each time. Turn only the notification off with the file
`%LOCALAPPDATA%\darkfactory\session-panel-notify-off`. Disabling or unlinking the plugin removes it too.

## What counts as waiting

- A session that herdr reports as `blocked`.
- A task with `assignee: Stewart` in `Tasks/Doing`, `Tasks/Blocked` or `Tasks/Backlog` of a session's repository
  (the session's folder, or the nearest one above it that has `Tasks`), unless a task it depends on is not done.

A session that herdr reports as `done` (finished, not looked at) is listed under "Finished, not looked at". It is not
counted as waiting, raises no notification, and its screen is not read.

An `idle` or `done` session whose pane carries the token `asks=yes` is listed as "asked a question", under what waits,
with no notification. Something else has to set the mark (AgentJig.Claude's hook, not yet judged ready). Without it, a
question that an agent asks in plain text and then sits on is **not** seen as waiting. A repository with no
session running is not looked at. Panes without an agent are not listed.

## Your own name

The panel lists the tasks with `assignee: Stewart`. To list another person's, put the name alone on the first line of
`%LOCALAPPDATA%\darkfactory\session-panel-name`; the heading follows it.

## Using it

Needs herdr 0.9.3 or later on Windows and PowerShell 7 (`pwsh`). From the root of a checkout of this repository:

```
herdr plugin link "<full path of the checkout>\session-panel"
herdr plugin action invoke open --plugin agentjig.session-panel
```

The panel opens beside the focused pane and takes the focus. Press any key to close it. Without linking anything,
`pwsh -File session-panel/panel.ps1` prints the same in the current terminal.

## Turning it off, and removing it

```
herdr plugin disable agentjig.session-panel     # off; "enable" turns it on again
herdr plugin unlink agentjig.session-panel      # removed; the files stay
```

Creating the file `%LOCALAPPDATA%\darkfactory\tools-off` makes the panel say it is off line without asking herdr
anything. It is the one switch for all our tools (ohreallymedia `Standards/Compatibility.md`, point 3). Without
`LOCALAPPDATA` the file is `~/.local/share/darkfactory/tools-off`.

## If something is wrong

The panel says `Session panel is off line:` and why, and ends normally. It gives herdr 15 seconds. After three
failures in a row it stops trying until the plugin's files or herdr change, or the `failures` file it names is
deleted.

## Real use

Each use for real work, not a test: the date and who.

- 2027-01-01 19:22, Engineering Manager: ran `pwsh -File session-panel/panel.ps1` (the script, not the herdr action) to
  see which factory sessions were working. It listed 14 sessions and 4 things waiting. As reported by the Manager.

## Tried on

| What | Result (2027-01-01, Windows 11, herdr 0.9.5) |
|---|---|
| `pwsh -File session-panel/panel.ps1` | Listed the 14 sessions then running, and 3 tasks waiting |
| `plugin link`, `plugin action invoke open` | The panel opened in a split pane and showed the list |
| `plugin disable`, then invoke and `pane open` | Both refused: `plugin_disabled` |
| `plugin enable` | `plugin list` showed it enabled again |
| The `tools-off` file made, `panel.ps1` run, the file deleted | Off line, `switched off`; then listed the sessions again |
| `plugin unlink`, then `plugin list` | `No plugins installed.` |
| `tests/Test-SessionPanel.ps1` | 43 checks passed, against a pretend herdr with faults injected |
| 0.2.0 linked; a spare pane reported `blocked` twice (`pane report-agent`) | One hook run said `Told:`; `notification show` answered `shown`. Nobody watched the screen |
| The same with the `notify-off` file, with the plugin disabled, and unlinked | No notice; no hook ran when disabled |

`tests/Test-Herdr.ps1` passed on GitHub against herdr 0.9.3, 0.9.4 and 0.9.5 (a headless server, no screen): link, the
panel listing a blocked pane and a task, one notification hook run, the open action, disable and unlink. Every push runs
it, and `daily.yml` runs it on the newest release each day.

Not tried: Linux and
macOS, `herdr plugin install` from GitHub, and a key bound to the action. Nothing is released.
