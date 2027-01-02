# Tests may-update-herdr.ps1 with pretend web replies and a pretend herdr. Windows; no network.
# Run it with powershell.exe, which the start script uses. It leaves its folder in the temporary folder.
$ErrorActionPreference = 'Stop'
$place = Join-Path ([IO.Path]::GetTempPath()) ('version-hold-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force "$place/local/darkfactory" | Out-Null
$script = Join-Path $PSScriptRoot '..\may-update-herdr.ps1'
Set-Content "$place\herdr.cmd" '@echo %FAKE_CHANNEL%'
$env:LOCALAPPDATA = "$place\local"
$env:FAKE_CHANNEL = 'stable'

function New-Run([string] $Started, [string] $Conclusion, [string] $On = 'schedule') {
    [pscustomobject]@{ event = $On; run_started_at = $Started; conclusion = $Conclusion }
}
$script:passed = 0
function Assert([string] $What, [int] $Code, [string] $Says, $Runs, [string] $Offered = '0.9.6', [scriptblock] $Fetch) {
    $global:runs = @($Runs)
    $global:offered = $Offered
    if (-not $Fetch) {
        $Fetch = {
            param($Url)
            if ($Url -like '*releases/latest') { [pscustomobject]@{ tag_name = 'v0.9.6'; published_at = '2026-11-01T12:00:00Z' } }
            elseif ($Url -like '*latest.json') { [pscustomobject]@{ version = $global:offered } }
            else { [pscustomobject]@{ workflow_runs = $global:runs } }
        }
    }
    $out = (& $script -Herdr "$place\herdr.cmd" -Fetch $Fetch 6>&1 | Out-String)
    if ($LASTEXITCODE -ne $Code -or $out -notmatch $Says) { throw "FAILED: $What. Exit $LASTEXITCODE, said: $out" }
    $script:passed++
}

$pass = New-Run '2026-11-02T08:41:00Z' 'success'
$old = New-Run '2026-10-31T08:41:00Z' 'success'
Assert 'passed: update' 0 'passed the daily run' $pass, $old
Assert 'newer but untried: hold' 1 'no daily run has tried' $old
Assert 'no runs at all: hold' 1 'no daily run has tried' @()
Assert 'newer and failed: hold' 1 'did not pass' (New-Run '2026-11-02T08:41:00Z' 'failure'), $old
Assert 'a failure after a pass: hold' 1 'did not pass' $pass, (New-Run '2026-11-03T08:41:00Z' 'failure')
Assert 'a run of another kind does not count: hold' 1 'no daily run' (New-Run '2026-11-02T08:41:00Z' 'success' 'pull_request')
Assert 'herdr.dev offers something else: hold' 1 'herdr\.dev offers' $pass -Offered '0.9.7'
Assert 'offline: hold' 1 'not updating herdr' $pass -Fetch { throw 'Unable to connect to the remote server' }
Assert 'an odd reply: hold' 1 'did not name a latest release' $pass -Fetch { '<html>rate limit</html>' }
$env:FAKE_CHANNEL = 'preview'
Assert 'preview channel: hold' 1 'not known to be stable' $pass
$env:FAKE_CHANNEL = 'stable'

Set-Content "$env:LOCALAPPDATA\darkfactory\tools-off" ''
Assert 'tools-off: update as before' 0 'switched off' @() -Fetch { throw 'must not be read' }

$log = @(Get-Content "$env:LOCALAPPDATA\darkfactory\version-hold.log")
if ($log.Count -ne $script:passed -or $log[0] -notmatch '^\d{4}-\d\d-\d\dT[\d:]{8} herdr 0\.9\.6 passed') { throw "FAILED: each answer is logged with its time. Got: $log" }
$script:passed++

$start = Get-Content (Join-Path $PSScriptRoot '..\..\hrdrClaudeNative.cmd') -Raw
if ($start -notmatch '(?s)may-update-herdr\.ps1" -Herdr "%HERDR%"\r?\nif errorlevel 1 goto :herdr_updated\r?\n.*?"%HERDR%" update') {
    throw 'FAILED: the start script does not ask before it updates herdr.'
}
$script:passed++
"Test-MayUpdate.ps1: $($script:passed) checks passed. Left in $place"
