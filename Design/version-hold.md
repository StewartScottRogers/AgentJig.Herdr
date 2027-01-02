# Holding herdr and Claude Code at versions that passed (BL-005)

Status: **built for herdr** (2027-01-01), with the Engineering Manager's changes: see `version-hold/README.md`. The text below is what was proposed.

## Need

Point 7 of ohreallymedia `Standards/Compatibility.md`. Each repository's `hrdrClaudeNative.cmd` runs `herdr update` and
`claude update` at every start. `herdr update` takes only the latest (`herdr update --help`: no version option).

## herdr

- The signal exists: `daily.yml` runs the panel against the newest release each day.
- Before `herdr update`, the start script asks: did the newest release pass? The release's tag is compared with a
  one-line file on GitHub, `version-hold/herdr`, which `daily.yml` raises only after a pass.
- Newer than that line: skip the update and say so. Keep what is installed.
- The question cannot be answered (offline, GitHub down): skip the update and carry on. The start never stops here.
- Off switch: `%LOCALAPPDATA%\darkfactory\tools-off` updates as before. Removal: take the lines out of the start script.
- `daily.yml` would need `contents: write` to save that line. That is more than it has today.

## Claude Code

There is no daily check of a newer Claude Code here, so nothing can say that one passed. It should come from
AgentJig.Claude's kit. Until then this design leaves `claude update` alone.

## Limits

herdr is installed once for the computer, so holding it works only when every start script asks. That change reaches
the other repositories and is the Chief of Staff's rollout. A version that fails is not rolled back.

## Questions

1. Is a held herdr with an unheld Claude Code worth building now?
2. May `daily.yml` write that one file? The other way is for the start script to read the run's result from GitHub,
   which needs no new permission but depends on `gh` being signed in. Advised: this second way.
