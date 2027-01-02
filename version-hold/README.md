# Version hold for herdr

The start script, `hrdrClaudeNative.cmd`, runs `herdr update` only when `may-update-herdr.ps1` says yes: the newest
herdr release passed the daily check here. Otherwise it keeps what is installed, says why, and carries on.

Yes needs all of:

- herdr's update channel is `stable`;
- GitHub's latest herdr release and `https://herdr.dev/latest.json` name the same version;
- the newest completed `daily.yml` run on `master` that started after that release was published succeeded.

It reads GitHub's public pages without signing in, each call with a 10 second limit. Offline, rate limited, an odd
reply or no such run: no.

Each answer is also appended, with its time, to `%LOCALAPPDATA%\darkfactory\version-hold.log`.

## What it does not do

- It does not protect this computer until every start script on it asks: herdr is installed once for all of them.
- A first install still takes the latest.
- It does not roll back a version that is already installed.
- Claude Code is not held: nothing here tries a newer one.

## Off and removal

`%LOCALAPPDATA%\darkfactory\tools-off` (an empty file): herdr is updated as before. To remove, put the two lines
`echo       updating herdr ...` and `"%HERDR%" update 2>nul` back in place of the block in step 5 of the start script.

## Tried

`powershell -File version-hold/tests/Test-MayUpdate.ps1`: pretend replies for passed, untried, failed, offline, odd
reply, preview channel and the off switch.
