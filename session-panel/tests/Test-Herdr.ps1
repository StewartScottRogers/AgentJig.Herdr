# Tries the panel against a real herdr release, with a headless server of its own. Only on a GitHub runner: it
# starts and stops a herdr server, which must never happen beside a herdr that is in use.
param([Parameter(Mandatory)] [string] $Version)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true') { throw 'Test-Herdr.ps1 runs only on a GitHub runner.' }

if ($Version -eq 'latest') { $Version = gh release view --repo herdrdev/herdr --json tagName --jq .tagName }
$pinned = @{
    'v0.9.5' = 'sha256:d2c6c9c971c43a0bfdde8c692a9a1a7a45c3e4807cd01ae45662b4734fac1cbf'
    'v0.9.4' = 'sha256:0e4ccb5cd7b6ca464a69637cda66d3c93334ebc057c50c5878b8e89e1a20afee'
    'v0.9.3' = 'sha256:c75b1fa49f7a3ba4b8b11789912a6147e4214a3b6fd3556d0f80076c8887d795'
}
$want = $pinned[$Version]
if (-not $want) { $want = gh api "repos/herdrdev/herdr/releases/tags/$Version" --jq '.assets[] | select(.name=="herdr-windows-x86_64.zip") | .digest' }

$place = Join-Path $env:RUNNER_TEMP "herdr-$Version"
$demo = Join-Path $place 'demo'
New-Item -ItemType Directory -Force "$demo/Tasks/Backlog" | Out-Null
Set-Content "$demo/Tasks/Backlog/BL-001-x.md" "---`nid: BL-001`ntitle: A decision`nassignee: Stewart`n---"
gh release download $Version --repo herdrdev/herdr --pattern herdr-windows-x86_64.zip --dir $place --clobber
$got = 'sha256:' + (Get-FileHash "$place/herdr-windows-x86_64.zip").Hash.ToLower()
if ($got -ne $want) { throw "The download's checksum is $got, expected $want." }
Expand-Archive "$place/herdr-windows-x86_64.zip" "$place/bin" -Force
$herdr = (Get-ChildItem "$place/bin" -Recurse -Filter 'herdr*.exe' | Select-Object -First 1).FullName
$env:HERDR_BIN_PATH = $herdr
$plugin = Split-Path $PSScriptRoot
$id = 'agentjig.session-panel'

$script:passed = 0
function Assert([string] $What, [bool] $Ok, $Got) {
    if (-not $Ok) { throw "FAILED on $Version`: $What. Got:`n$($Got -join "`n")" }
    "ok: $What"
    $script:passed++
}
function Get-Log { (& $herdr plugin log list --plugin $id --limit 100 | Out-String | ConvertFrom-Json).result.logs }

$server = Start-Process $herdr -ArgumentList 'server' -PassThru -WindowStyle Hidden `
    -RedirectStandardOutput "$place/server.out" -RedirectStandardError "$place/server.err"
try {
    $up = $false
    foreach ($i in 1..30) {
        Start-Sleep 1
        if ("$(& $herdr status server 2>&1)" -match 'status: running') { $up = $true; break }
    }
    Assert 'the server starts' $up (Get-Content "$place/server.err")
    $out = "$(& $herdr plugin link $plugin 2>&1)"
    Assert 'the plugin links' ($out -match '"plugin_linked"' -and $out -notmatch 'unknown event') $out
    $raw = "$(& $herdr workspace create --cwd $demo 2>&1)"
    "workspace create: $raw"
    $made = $raw | ConvertFrom-Json
    $pane = $made.result.root_pane.pane_id
    Start-Sleep 5
    "report working: $(& $herdr pane report-agent $pane --source agentjig-test --agent testagent --state working 2>&1)"
    Start-Sleep 3
    "report blocked: $(& $herdr pane report-agent $pane --source agentjig-test --agent testagent --state blocked 2>&1)"
    Start-Sleep 10
    "agent list: $(& $herdr agent list 2>&1)"
    "pane list: $(& $herdr pane list 2>&1)"

    $out = (pwsh -NoProfile -File "$plugin/panel.ps1") -join "`n"
    Assert 'the panel lists the blocked session' ($out -match "blocked\s+$pane") $out
    Assert "the panel lists Stewart's task" ($out -match 'demo BL-001') $out
    $hooks = @(Get-Log | Where-Object { "$($_.stdout)" -match 'Told:|was not shown' })
    Assert 'the blocked session raises one notification' ($hooks.Count -eq 1) (Get-Log | ConvertTo-Json -Depth 5)
    "  herdr's answer: $("$($hooks[0].stdout)".Trim())"

    $null = & $herdr plugin action invoke open --plugin $id 2>&1
    Start-Sleep 10
    $open = @(Get-Log | Where-Object action_id -EQ 'open')
    Assert 'the open action succeeds' ($open.Count -eq 1 -and $open[0].status -eq 'succeeded' -and "$($open[0].stdout)" -match 'plugin_pane_opened') ($open | ConvertTo-Json -Depth 5)

    & $herdr plugin disable $id | Out-Null
    $out = "$(& $herdr plugin action invoke open --plugin $id 2>&1)"
    Assert 'disabled, the action is refused' ($out -match 'plugin_disabled') $out
    & $herdr plugin unlink $id | Out-Null
    $out = "$(& $herdr plugin list 2>&1)"
    Assert 'unlinked, no plugin is left' ($out -notmatch $id) $out
    Assert 'herdr is still running' ("$(& $herdr status server 2>&1)" -match 'status: running') ''
}
finally {
    & $herdr server stop 2>&1 | Out-Null
    if (-not $server.HasExited) { $server.Kill($true) }
}
"Test-Herdr.ps1: $passed checks passed on herdr $Version."
