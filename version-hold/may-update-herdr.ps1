# Says whether the start script may run "herdr update": exit code 0 yes, 1 no. It changes nothing.
# Yes only when the newest release passed the daily check: the newest daily.yml run started after that
# release was published succeeded. Any doubt or failure means no. Runs in Windows PowerShell 5.1.
param(
    [string] $Herdr = 'herdr',
    [int] $TimeoutSeconds = 10,
    # How a page is read. The tests pass their own.
    [scriptblock] $Fetch = {
        param($Url, $Seconds)
        Invoke-RestMethod -Uri $Url -TimeoutSec $Seconds -UseBasicParsing -Headers @{ 'User-Agent' = 'version-hold' }
    }
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$local = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.local/share' }
# Says the answer, and keeps it: the start window scrolls away. A log that cannot be written changes nothing.
function Write-Answer([string] $Text) {
    Write-Host "      $Text"
    try {
        $folder = [IO.Path]::Combine($local, 'darkfactory')
        [IO.Directory]::CreateDirectory($folder) | Out-Null
        Add-Content -LiteralPath ([IO.Path]::Combine($folder, 'version-hold.log')) -Value "$(Get-Date -Format s) $Text"
    }
    catch { Write-Verbose 'The log could not be written.' }
}

if (Test-Path -LiteralPath ([IO.Path]::Combine($local, 'darkfactory', 'tools-off'))) {
    Write-Answer 'version hold is switched off (darkfactory\tools-off): updating as usual.'
    exit 0
}

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    # A preview channel would install a release that no run tries.
    $info = New-Object Diagnostics.ProcessStartInfo -Property @{
        FileName = $Herdr; Arguments = 'channel show'; UseShellExecute = $false
        RedirectStandardOutput = $true; CreateNoWindow = $true
    }
    $process = [Diagnostics.Process]::Start($info)
    $reply = $process.StandardOutput.ReadToEndAsync()
    if (-not $process.WaitForExit($TimeoutSeconds * 1000)) { $process.Kill(); throw 'herdr did not say its channel in time.' }
    if (-not $reply.Wait($TimeoutSeconds * 1000)) { throw 'herdr did not say its channel in time.' }
    $channel = "$($reply.Result)".Trim()
    if ($process.ExitCode -ne 0 -or $channel -ne 'stable') { throw "herdr's update channel is not known to be stable." }

    $release = & $Fetch 'https://api.github.com/repos/herdrdev/herdr/releases/latest' $TimeoutSeconds
    $version = "$($release.tag_name)" -replace '^v', ''
    if (-not $version -or -not $release.published_at) { throw 'GitHub did not name a latest release.' }
    $published = [datetimeoffset] $release.published_at

    # "herdr update" follows herdr.dev, not GitHub: both must name the same release.
    $offered = & $Fetch 'https://herdr.dev/latest.json' $TimeoutSeconds
    if ("$($offered.version)" -ne $version) { throw "herdr.dev offers '$($offered.version)', GitHub's latest is '$version'." }

    $list = & $Fetch 'https://api.github.com/repos/StewartScottRogers/AgentJig.Herdr/actions/workflows/daily.yml/runs?branch=master&status=completed&per_page=30' $TimeoutSeconds
    $run = @($list.workflow_runs) |
        Where-Object { $_.event -in 'schedule', 'workflow_dispatch' -and ([datetimeoffset] $_.run_started_at) -gt $published } |
        Sort-Object { [datetimeoffset] $_.run_started_at } -Descending | Select-Object -First 1
    if (-not $run) { throw "no daily run has tried herdr $version yet." }
    if ($run.conclusion -ne 'success') { throw "herdr $version did not pass the daily run." }

    Write-Answer "herdr $version passed the daily run: updating."
    exit 0
}
catch {
    Write-Answer "not updating herdr: $($_.Exception.Message -replace '\p{C}', ' ')"
    exit 1
}
