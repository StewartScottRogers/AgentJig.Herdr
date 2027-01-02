# The front door (ohreallymedia Standards/Compatibility.md). It runs view, notify or open.ps1 separately, with a time limit.
# Whatever goes wrong there, it says the panel is off line and ends normally. Keep it small.
param([int] $TimeoutSeconds = 15, [ValidateSet('view.ps1', 'notify.ps1', 'open.ps1')] [string] $Script = 'view.ps1')
$ErrorActionPreference = 'Stop'

$local = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.local/share' }
$factory = Join-Path $local 'darkfactory'
$state = if ($env:HERDR_PLUGIN_STATE_DIR) { $env:HERDR_PLUGIN_STATE_DIR } else { Join-Path $factory 'session-panel' }
$failures = Join-Path $state $(if ($Script -eq 'view.ps1') { 'failures' } else { "failures-$($Script -replace '\.ps1$')" })
$allOff = Join-Path $factory 'tools-off'

function Write-OffLine([string] $Why) {
    "Session panel is off line: $Why"
    'herdr works as normal.'
    'Update: get the newest session-panel files (git pull, if you cloned them). Turn off: herdr plugin disable agentjig.session-panel'
}

# Changes when this tool or herdr changes, which is when a panel that gave up tries again.
function Get-Stamp {
    $files = @(Get-ChildItem -LiteralPath $PSScriptRoot -File)
    $herdr = (Get-Command $(if ($env:HERDR_BIN_PATH) { $env:HERDR_BIN_PATH } else { 'herdr' }) -ErrorAction SilentlyContinue).Source
    if ($herdr) { $files += Get-Item -LiteralPath $herdr }
    ($files | Sort-Object FullName | ForEach-Object { "$($_.Name):$($_.Length):$($_.LastWriteTimeUtc.Ticks)" }) -join ';'
}

try {
    if (Test-Path -LiteralPath $allOff) {
        Write-OffLine "every tool of ours is switched off. Delete $allOff to switch them on."
    }
    else {
        $stamp = Get-Stamp
        $count = 0
        if (Test-Path -LiteralPath $failures) {
            $saved = @(Get-Content -LiteralPath $failures)
            if ($saved.Count -eq 2 -and $saved[0] -eq $stamp) { $count = [int] $saved[1] }
        }
        if ($count -ge 3) {
            Write-OffLine "it failed three times and has stopped trying. Delete $failures to try again."
        }
        else {
            $start = [Diagnostics.ProcessStartInfo]::new((Get-Process -Id $PID).Path)
            foreach ($a in '-NoProfile', '-NonInteractive', '-File', (Join-Path $PSScriptRoot $Script)) { $start.ArgumentList.Add($a) }
            $start.RedirectStandardOutput = $true
            $start.RedirectStandardError = $true
            $start.StandardOutputEncoding = [Text.Encoding]::UTF8
            $start.StandardErrorEncoding = [Text.Encoding]::UTF8
            $child = [Diagnostics.Process]::Start($start)
            $out = $child.StandardOutput.ReadToEndAsync()
            $errors = $child.StandardError.ReadToEndAsync()
            $why = $null
            if (-not $child.WaitForExit($TimeoutSeconds * 1000)) {
                $child.Kill($true)
                $why = "no answer within $TimeoutSeconds seconds."
            }
            elseif ($child.ExitCode -ne 0) {
                $why = "$($errors.Result)".Trim()
                if (-not $why) { $why = "it ended with exit code $($child.ExitCode)." }
            }
            if ($why) {
                Write-OffLine $why
                New-Item -ItemType Directory -Force $state | Out-Null
                Set-Content -LiteralPath $failures -Value $stamp, ($count + 1)
            }
            else {
                $out.Result.TrimEnd()
                if (Test-Path -LiteralPath $failures) { Remove-Item -LiteralPath $failures }
            }
        }
    }
}
catch { Write-OffLine $_.Exception.Message }

# In a herdr pane, stay until a key is pressed; the pane closes when this ends.
if ($env:HERDR_PLUGIN_ENTRYPOINT_ID -and -not [Console]::IsInputRedirected) {
    ''
    'Press any key to close.'
    [void] [Console]::ReadKey($true)
}
exit 0
