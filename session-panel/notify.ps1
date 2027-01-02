# One notification when a session becomes blocked. herdr runs it through panel.ps1 on every status change.
# It asks herdr to show a notification and does nothing else to any session.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
try {
    $local = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.local/share' }
    $factory = Join-Path $local 'darkfactory'
    if (Test-Path -LiteralPath (Join-Path $factory 'session-panel-notify-off')) { exit 0 }

    $reply = "$env:HERDR_PLUGIN_EVENT_JSON" | ConvertFrom-Json
    $event_ = if ($reply.data) { $reply.data } else { $reply }
    if (-not $event_.pane_id -or -not $event_.agent_status) { throw 'the event has no pane_id or agent_status.' }

    # A marker for each blocked pane, so that one wait is told once.
    $state = if ($env:HERDR_PLUGIN_STATE_DIR) { $env:HERDR_PLUGIN_STATE_DIR } else { Join-Path $factory 'session-panel' }
    $marker = Join-Path $state ('blocked-' + ($event_.pane_id -replace '[^A-Za-z0-9]', '-'))
    if ($event_.agent_status -ne 'blocked') {
        if (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker }
        exit 0
    }
    if (Test-Path -LiteralPath $marker) { exit 0 }

    $herdr = if ($env:HERDR_BIN_PATH) { $env:HERDR_BIN_PATH } else { 'herdr' }
    $who = "$($event_.agent) in pane $($event_.pane_id)" -replace '\p{C}', ' '
    $raw = & $herdr notification show 'A session is waiting' --body $who | Out-String
    if ($LASTEXITCODE -ne 0) { throw "'herdr notification show' ended with exit code $LASTEXITCODE." }
    $shown = ($raw | ConvertFrom-Json).result
    if ($shown.shown) {
        New-Item -ItemType Directory -Force $state | Out-Null
        Set-Content -LiteralPath $marker -Value ''
        "Told: $who"
    }
    else { "The notification was not shown: $($shown.reason)" }
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
