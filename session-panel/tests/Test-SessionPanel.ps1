# Tests the panel against a pretend herdr, with faults injected. Needs pwsh on Windows; no herdr.
# It leaves its folder in the temporary folder.
$ErrorActionPreference = 'Stop'
$place = Join-Path ([IO.Path]::GetTempPath()) ('session-panel-' + [Guid]::NewGuid().ToString('N'))
$plugin = Join-Path $place 'plugin'
$demo = Join-Path $place 'demo'
$calls = Join-Path $place 'calls'
New-Item -ItemType Directory -Force $plugin, "$demo/Tasks/Blocked", "$demo/Tasks/Backlog", "$demo/Tasks/Done" | Out-Null
Copy-Item (Join-Path $PSScriptRoot '../panel.ps1'), (Join-Path $PSScriptRoot '../view.ps1'), (Join-Path $PSScriptRoot '../notify.ps1'), (Join-Path $PSScriptRoot '../open.ps1') $plugin

function Set-Task([string] $Column, [string] $Id, [string] $Assignee) {
    Set-Content "$demo/Tasks/$Column/$Id-x.md" "---`nid: $Id`ntitle: Title of $Id`nassignee: $Assignee`n---`nBody"
}
Set-Task Blocked BL-001 Stewart
Set-Task Backlog BL-002 Claude
Set-Task Done BL-003 Stewart

Set-Content "$place/fake.ps1" @'
Add-Content $env:FAKE_CALLS ($args -join ' ')
if ("$args" -eq '--version') { if ($env:FAKE_MODE -eq 'newer') { 'herdr 0.10.0' } else { 'herdr 0.9.5' }; exit 0 }
if ($args[0] -eq 'notification') {
    if ($env:FAKE_MODE -eq 'hang') { Start-Sleep 60 }
    if ($env:FAKE_MODE -eq 'crash') { exit 3 }
    if ($env:FAKE_MODE -eq 'toastoff') { '{"result":{"shown":false,"reason":"disabled"}}' } else { '{"result":{"shown":true,"reason":"shown"}}' }
    exit 0
}
if ($args[0] -eq 'plugin') {
    if ($env:FAKE_MODE -eq 'hang') { Start-Sleep 60 }
    '{"result":{"type":"plugin_pane_opened"}}'
    exit 0
}
$cwd = $env:FAKE_CWD | ConvertTo-Json
switch ($env:FAKE_MODE) {
    'garbage' { '<html>not json' }
    'crash' { exit 3 }
    'hang' { Start-Sleep 60 }
    'noagents' { '{"result":{"type":"agent_list"}}' }
    'nostatus' { '{"result":{"agents":[{"pane_id":"w1:p1"}]}}' }
    'empty' { '{"result":{"agents":[]}}' }
    'asks' { "{`"result`":{`"agents`":[{`"pane_id`":`"w4:p1`",`"agent`":`"claude`",`"agent_status`":`"idle`",`"cwd`":$cwd,`"tokens`":{`"asks`":`"yes`"}},{`"pane_id`":`"w5:p1`",`"agent`":`"claude`",`"agent_status`":`"done`",`"cwd`":$cwd,`"tokens`":{`"asks`":`"yes`"}},{`"pane_id`":`"w6:p1`",`"agent`":`"claude`",`"agent_status`":`"working`",`"cwd`":$cwd,`"tokens`":{`"asks`":`"yes`"}}]}}" }
    'done' { "{`"result`":{`"agents`":[{`"pane_id`":`"w3:p1`",`"agent`":`"claude`",`"agent_status`":`"done`",`"cwd`":$cwd}]}}" }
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
Assert 'no finished heading when none is done' ($out -notmatch 'Finished, not looked at') $out
$out = Invoke-Panel 'done'
Assert 'a done session is listed under its own heading' ($out -match 'Finished, not looked at: 1\s+session\s+w3:p1') $out
Assert 'and is not counted as waiting' ($out -match 'Waiting on Stewart: 1' -and $out -notmatch 'is blocked') $out
$out = Invoke-Panel 'asks'
Assert 'a marked idle or done session waits, as asked a question' ($out -match 'session\s+w4:p1 .* asked a question' -and $out -match 'session\s+w5:p1 .* asked a question' -and $out -match 'Waiting on Stewart: 3') $out
Assert 'and is not listed again as finished' ($out -notmatch 'Finished, not looked at') $out
Assert 'the mark is ignored while working' ($out -notmatch 'w6:p1 .* asked') $out
$out = Invoke-Panel 'empty'
Assert 'no sessions is not a fault' ($out -match 'Sessions: 0' -and $out -match 'Waiting on Stewart: 0') $out
$out = Invoke-Panel 'newer'
Assert 'a newer herdr that passes keeps working, with a note' ($out -match 'Note: tested on herdr 0\.9\.3 to 0\.9\.5; this is 0\.10\.0' -and $out -match 'Sessions: 2') $out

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

Remove-Item "$place/local/darkfactory/tools-off"
Reset-Panel
function Send-Status([string] $Status, [string] $Mode = 'ok', [int] $Timeout = 30) {
    $env:FAKE_MODE = $Mode
    $env:HERDR_PLUGIN_EVENT_JSON = "{`"event`":`"pane_agent_status_changed`",`"data`":{`"pane_id`":`"w1:p1`",`"agent`":`"claude`",`"agent_status`":`"$Status`"}}"
    $out = (& (Get-Process -Id $PID).Path -NoProfile -File "$plugin/panel.ps1" -Script notify.ps1 -TimeoutSeconds $Timeout) -join "`n"
    $script:code = $LASTEXITCODE
    $out
}
function Get-Notices { @(Get-Content $calls | Where-Object { $_ -like 'notification show*' }).Count }
$null = Send-Status 'working'
Assert 'a working session raises nothing' ((Get-Notices) -eq 0) (Get-Content $calls)
$null = Send-Status 'blocked'; $null = Send-Status 'blocked'
Assert 'a session that becomes blocked raises one notification' ((Get-Notices) -eq 1) (Get-Content $calls)
$null = Send-Status 'idle'; $null = Send-Status 'blocked'
Assert 'blocked again later raises another' ((Get-Notices) -eq 2) (Get-Content $calls)
$null = Send-Status 'idle'
$out = Send-Status 'blocked' 'toastoff'
Assert 'a notification herdr does not show is said' ($out -match 'not shown: disabled') $out
Set-Content "$place/local/darkfactory/session-panel-notify-off" ''
$count = Get-Notices
$null = Send-Status 'blocked'
Assert 'its own switch turns the notification off' ((Get-Notices) -eq $count) (Get-Content $calls)
$out = Invoke-Panel 'ok'
Assert 'and leaves the panel on' ($out -match 'Sessions: 2') $out
Remove-Item "$place/local/darkfactory/session-panel-notify-off"
$out = Send-Status 'blocked' 'crash'
Assert 'a crash is off line and ends normally' ($out -match 'is off line' -and $code -eq 0) $out
$out = Send-Status 'blocked' 'hang' 3
Assert 'a hang is cut off' ($out -match 'within 3 seconds' -and $code -eq 0) $out
Set-Content "$place/local/darkfactory/tools-off" ''
$count = Get-Notices
$null = Send-Status 'blocked'
Assert 'the switch for all our tools turns the notification off' ((Get-Notices) -eq $count) (Get-Content $calls)

Remove-Item "$place/local/darkfactory/tools-off"
Reset-Panel
$drive = [char[]](90..68) | Where-Object { -not (Test-Path "$($_):\") } | Select-Object -First 1
$env:FAKE_CWD = "$($drive):\gone"
$out = Invoke-Panel 'ok'
Assert 'a folder on a missing drive is named, and the sessions still listed' ($out -match 'Sessions: 2' -and $out -match 'unread .*gone could not be read' -and $out -match 'Waiting on Stewart: 1' -and $out -notmatch 'off line') $out
$env:FAKE_CWD = $demo

function Invoke-Open([string] $Mode, [int] $Timeout = 30) {
    $env:FAKE_MODE = $Mode
    $out = (& (Get-Process -Id $PID).Path -NoProfile -File "$plugin/panel.ps1" -Script open.ps1 -TimeoutSeconds $Timeout) -join "`n"
    $script:code = $LASTEXITCODE
    $out
}
$out = Invoke-Open 'ok'
Assert 'the action opens the panel' ($out -match 'plugin_pane_opened' -and (Get-Content $calls)[-1] -like 'plugin pane open*') $out
$out = Invoke-Open 'hang' 3
Assert 'a hanging action is cut off and says so' ($out -match 'is off line' -and $out -match 'within 3 seconds' -and $code -eq 0) $out

New-Item -ItemType Directory -Force "$demo/src/deep" | Out-Null
$env:FAKE_CWD = "$demo/src/deep"
$out = Invoke-Panel 'ok'
Assert "a session below the root shows its repository's task, once" ($out -match 'demo BL-001' -and [regex]::Matches($out, 'demo BL-001').Count -eq 1) $out
$env:FAKE_CWD = $demo

Set-Content "$demo/Tasks/Backlog/BL-004-x.md" "---`nid: BL-004`ntitle: Title of BL-004`nassignee: Stewart`ndepends-on: [BL-002]`n---"
$out = Invoke-Panel 'ok'
Assert 'a task that waits on another is not listed' ($out -notmatch 'BL-004') $out
New-Item -ItemType Directory -Force "$demo/Tasks/Done/2027-01-01" | Out-Null
Set-Content "$demo/Tasks/Done/2027-01-01/BL-002-x.md" "---`nid: BL-002`n---"
$out = Invoke-Panel 'ok'
Assert 'it is listed once that one is done' ($out -match 'BL-004') $out

Reset-Panel
Set-Task Blocked BL-005 Robin
Set-Content "$place/local/darkfactory/session-panel-name" 'Robin'
$out = Invoke-Panel 'ok'
Assert 'another name: that name''s tasks, under a heading with it' ($out -match 'Waiting on Robin:' -and $out -match 'BL-005' -and $out -notmatch 'BL-001') $out
Remove-Item "$place/local/darkfactory/session-panel-name"
$out = Invoke-Panel 'ok'
Assert 'no name set: Stewart' ($out -match 'Waiting on Stewart:' -and $out -notmatch 'BL-005') $out
$out = Invoke-Panel 'garbage'
Assert 'the off-line message needs no checkout' ($out -match 'get the newest session-panel files' -and $out -notmatch 'AgentJig\.Herdr checkout') $out
Reset-Panel
Set-Content "$place/local/darkfactory/tools-off" ''

$env:LOCALAPPDATA = $null
$env:USERPROFILE = "$place/home"
New-Item -ItemType Directory -Force "$place/home/.local/share/darkfactory" | Out-Null
Set-Content "$place/home/.local/share/darkfactory/tools-off" ''
$count = @(Get-Content $calls).Count
$out = Invoke-Panel 'ok'
Assert 'without LOCALAPPDATA the switch under the home folder is read' ($out -match 'switched off' -and @(Get-Content $calls).Count -eq $count -and $code -eq 0) $out

"Test-SessionPanel.ps1: $passed checks passed. Left in $place"
