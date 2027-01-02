# Tests the panel against a pretend herdr, with faults injected. Needs pwsh on Windows; no herdr.
# It leaves its folder in the temporary folder.
$ErrorActionPreference = 'Stop'
$place = Join-Path ([IO.Path]::GetTempPath()) ('session-panel-' + [Guid]::NewGuid().ToString('N'))
$plugin = Join-Path $place 'plugin'
$demo = Join-Path $place 'demo'
$calls = Join-Path $place 'calls'
New-Item -ItemType Directory -Force $plugin, "$demo/Tasks/Blocked", "$demo/Tasks/Backlog", "$demo/Tasks/Done" | Out-Null
Copy-Item (Join-Path $PSScriptRoot '../panel.ps1'), (Join-Path $PSScriptRoot '../view.ps1') $plugin

function Set-Task([string] $Column, [string] $Id, [string] $Assignee) {
    Set-Content "$demo/Tasks/$Column/$Id-x.md" "---`nid: $Id`ntitle: Title of $Id`nassignee: $Assignee`n---`nBody"
}
Set-Task Blocked BL-001 Stewart
Set-Task Backlog BL-002 Claude
Set-Task Done BL-003 Stewart

Set-Content "$place/fake.ps1" @'
Add-Content $env:FAKE_CALLS ($args -join ' ')
if ("$args" -eq '--version') { if ($env:FAKE_MODE -eq 'newer') { 'herdr 0.10.0' } else { 'herdr 0.9.5' }; exit 0 }
$cwd = $env:FAKE_CWD | ConvertTo-Json
switch ($env:FAKE_MODE) {
    'garbage' { '<html>not json' }
    'crash' { exit 3 }
    'hang' { Start-Sleep 60 }
    'noagents' { '{"result":{"type":"agent_list"}}' }
    'nostatus' { '{"result":{"agents":[{"pane_id":"w1:p1"}]}}' }
    'empty' { '{"result":{"agents":[]}}' }
    default { "{`"result`":{`"agents`":[{`"pane_id`":`"w1:p1`",`"agent`":`"claude`",`"agent_status`":`"blocked`",`"cwd`":$cwd},{`"pane_id`":`"w2:p1`",`"agent`":`"claude`",`"agent_status`":`"idle`",`"cwd`":$cwd}]}}" }
}
'@
Set-Content "$place/herdr.cmd" "@pwsh -NoProfile -File `"%~dp0fake.ps1`" %*"

$env:HERDR_BIN_PATH = "$place/herdr.cmd"
$env:HERDR_PLUGIN_STATE_DIR = "$place/state"
$env:HERDR_PLUGIN_ENTRYPOINT_ID = $null
$env:LOCALAPPDATA = "$place/local"
$env:FAKE_CALLS = $calls
$env:FAKE_CWD = $demo

$script:passed = 0
function Assert([string] $What, [bool] $Ok, $Got) {
    if (-not $Ok) { throw "FAILED: $What. Got:`n$($Got -join "`n")" }
    $script:passed++
}
function Invoke-Panel([string] $Mode, [int] $Timeout = 30) {
    $env:FAKE_MODE = $Mode
    $out = (& (Get-Process -Id $PID).Path -NoProfile -File "$plugin/panel.ps1" -TimeoutSeconds $Timeout) -join "`n"
    $script:code = $LASTEXITCODE
    $out
}
function Reset-Panel { if (Test-Path "$place/state/failures") { Remove-Item "$place/state/failures" } }
function Get-Board { (Get-ChildItem "$demo/Tasks" -Recurse -File | Get-FileHash | ForEach-Object { "$($_.Path) $($_.Hash)" }) -join ';' }

$before = Get-Board
$out = Invoke-Panel 'ok'
Assert 'every session is listed with its state' ($out -match 'Sessions: 2' -and $out -match 'blocked\s+w1:p1' -and $out -match 'idle\s+w2:p1') $out
Assert 'a blocked session waits' ($out -match 'session\s+w1:p1 .* is blocked') $out
Assert "Stewart's open task waits, once" ($out -match 'Waiting on Stewart: 2' -and $out -match 'demo BL-001 \(Blocked\) Title of BL-001') $out
Assert 'other and finished tasks do not' ($out -notmatch 'BL-002|BL-003') $out
Assert 'no note on the tested herdr' ($out -notmatch 'Note:') $out
$asked = @(Get-Content $calls | Sort-Object -Unique)
Assert 'herdr is only asked for the list and the version' (($asked -join ',') -eq '--version,agent list') $asked
Assert 'the task files are unchanged' ((Get-Board) -eq $before) (Get-Board)
$out = Invoke-Panel 'empty'
Assert 'no sessions is not a fault' ($out -match 'Sessions: 0' -and $out -match 'Waiting on Stewart: 0') $out
$out = Invoke-Panel 'newer'
Assert 'a newer herdr that passes keeps working, with a note' ($out -match 'Note: tested on herdr 0\.9\.5; this is 0\.10\.0' -and $out -match 'Sessions: 2') $out

foreach ($fault in @(
        @{ mode = 'garbage'; says = 'did not answer in JSON' }
        @{ mode = 'crash'; says = 'exit code 3' }
        @{ mode = 'noagents'; says = 'without result\.agents' }
        @{ mode = 'nostatus'; says = 'without agent_status' }
        @{ mode = 'hang'; says = 'within 3 seconds' })) {
    Reset-Panel
    $out = Invoke-Panel $fault.mode $(if ($fault.mode -eq 'hang') { 3 } else { 30 })
    Assert "$($fault.mode): off line, says why, ends normally" ($out -match 'is off line' -and $out -match $fault.says -and $out -match 'herdr works as normal' -and $code -eq 0) $out
}

Reset-Panel
1..3 | ForEach-Object { $null = Invoke-Panel 'garbage' }
$count = @(Get-Content $calls).Count
$out = Invoke-Panel 'ok'
Assert 'after three failures it stops trying' ($out -match 'failed three times' -and @(Get-Content $calls).Count -eq $count) $out
Add-Content "$plugin/view.ps1" '# changed'
$out = Invoke-Panel 'ok'
Assert 'a changed tool tries again' ($out -match 'Sessions: 2') $out
1..3 | ForEach-Object { $null = Invoke-Panel 'garbage' }
Reset-Panel
$out = Invoke-Panel 'ok'
Assert 'a reset tries again' ($out -match 'Sessions: 2') $out

New-Item -ItemType Directory -Force "$place/local/darkfactory" | Out-Null
Set-Content "$place/local/darkfactory/tools-off" ''
$count = @(Get-Content $calls).Count
$out = Invoke-Panel 'ok'
Assert 'the switch for all our tools turns it off' ($out -match 'switched off' -and @(Get-Content $calls).Count -eq $count -and $code -eq 0) $out

$env:LOCALAPPDATA = $null
$env:USERPROFILE = "$place/home"
New-Item -ItemType Directory -Force "$place/home/.local/share/darkfactory" | Out-Null
Set-Content "$place/home/.local/share/darkfactory/tools-off" ''
$count = @(Get-Content $calls).Count
$out = Invoke-Panel 'ok'
Assert 'without LOCALAPPDATA the switch under the home folder is read' ($out -match 'switched off' -and @(Get-Content $calls).Count -eq $count -and $code -eq 0) $out

"Test-SessionPanel.ps1: $passed checks passed. Left in $place"
