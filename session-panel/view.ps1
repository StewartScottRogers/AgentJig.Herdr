# Prints every agent session herdr knows, and what waits on one person (Stewart, unless the file
# %LOCALAPPDATA%\darkfactory\session-panel-name names another). It reads only: it asks herdr for
# "agent list" and "--version", and reads the task files in each session's folder. panel.ps1 runs it.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$oldest = [version] '0.9.3'
$newest = [version] '0.9.5'
$herdr = if ($env:HERDR_BIN_PATH) { $env:HERDR_BIN_PATH } else { 'herdr' }

# Names and titles come from other programs and files: no control characters reach the terminal.
function Format-Plain($Text) { "$Text" -replace '\p{C}', ' ' }

try {
    $local = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.local/share' }
    $nameFile = [IO.Path]::Combine($local, 'darkfactory', 'session-panel-name')
    $name = if (Test-Path -LiteralPath $nameFile) { "$(Get-Content -LiteralPath $nameFile -TotalCount 1)".Trim() }
    if (-not $name) { $name = 'Stewart' }

    $version = "$(& $herdr --version)" -replace '^herdr\s+', ''
    $raw = & $herdr agent list | Out-String
    if ($LASTEXITCODE -ne 0) { throw "'herdr agent list' ended with exit code $LASTEXITCODE." }
    try { $reply = $raw | ConvertFrom-Json } catch { throw "'herdr agent list' did not answer in JSON." }

    # Test the features used, not only the version number.
    if (-not $reply.result -or $reply.result.PSObject.Properties.Name -notcontains 'agents') {
        throw "herdr $version answers 'agent list' without result.agents."
    }
    $agents = @($reply.result.agents)
    foreach ($agent in $agents) {
        foreach ($field in 'pane_id', 'agent_status') {
            if (-not $agent.$field) { throw "herdr $version lists an agent without $field." }
        }
    }

    $number = $version -replace '[^0-9.].*$', ''
    if ($number -as [version] -and ([version] $number -lt $oldest -or [version] $number -gt $newest)) {
        "Note: tested on herdr $oldest to $newest; this is $version."
    }

    "Sessions: $($agents.Count)"
    foreach ($agent in $agents) {
        $folder = if ($agent.cwd) { Split-Path $agent.cwd -Leaf } else { '?' }
        '  {0,-8} {1,-7} {2,-8} {3}' -f (Format-Plain $agent.agent_status), (Format-Plain $agent.pane_id),
        (Format-Plain $agent.agent), (Format-Plain $folder)
    }

    # AgentJig.Claude marks a pane whose agent asked a question. A herdr without tokens marks none.
    $asked = @($agents | Where-Object { $_.tokens.asks -eq 'yes' -and $_.agent_status -in 'idle', 'done' })

    $waiting = @(
        foreach ($agent in $asked) {
            "session  $(Format-Plain $agent.pane_id) in $(Format-Plain $agent.cwd) asked a question"
        }
        foreach ($agent in $agents | Where-Object agent_status -EQ 'blocked') {
            "session  $(Format-Plain $agent.pane_id) in $(Format-Plain $agent.cwd) is blocked on a question or an approval"
        }
        # A session may sit below its repository's root: look upwards for Tasks, no further than the root.
        $roots = foreach ($cwd in $agents.cwd | Where-Object { $_ } | Sort-Object -Unique) {
            try {
                $dir = $cwd
                while ($dir -and -not (Test-Path -LiteralPath ([IO.Path]::Combine($dir, 'Tasks'))) -and
                    -not (Test-Path -LiteralPath ([IO.Path]::Combine($dir, '.git')))) { $dir = [IO.Path]::GetDirectoryName($dir) }
                if ($dir -and (Test-Path -LiteralPath ([IO.Path]::Combine($dir, 'Tasks')))) { $dir } else { $cwd }
            }
            catch { $cwd }
        }
        foreach ($cwd in $roots | Sort-Object -Unique) {
          try {
            foreach ($column in 'Doing', 'Blocked', 'Backlog') {
                $dir = Join-Path $cwd "Tasks/$column"
                if (-not (Test-Path -LiteralPath $dir)) { continue }
                foreach ($file in Get-ChildItem -LiteralPath $dir -Filter 'BL-*.md' -File | Sort-Object Name) {
                    try { $text = Get-Content -LiteralPath $file.FullName -Raw }
                    catch { "unread   $(Format-Plain $file.FullName) could not be read"; continue }
                    if ($text -notmatch '\A---\r?\n(?s)(.*?)\r?\n---') { continue }
                    $head = $Matches[1]
                    if ($head -notmatch "(?m)^assignee:\s*$([regex]::Escape($name))\s*$") { continue }
                    # Not yet theirs to do while a task it depends on is not under Tasks/Done.
                    if ($head -match '(?m)^depends-on:\s*\[(.*?)\]') {
                        $needs = [regex]::Matches($Matches[1], 'BL-\d+').Value
                        $done = @(Get-ChildItem -LiteralPath ([IO.Path]::Combine($cwd, 'Tasks', 'Done')) -Filter 'BL-*.md' -File -Recurse -ErrorAction SilentlyContinue |
                                ForEach-Object { if ($_.Name -match '^BL-\d+') { $Matches[0] } })
                        if ($needs | Where-Object { $done -notcontains $_ }) { continue }
                    }
                    $id = if ($head -match '(?m)^id:\s*(\S+)') { $Matches[1] } else { $file.BaseName }
                    $title = if ($head -match '(?m)^title:\s*(.*?)\s*$') { $Matches[1] } else { '' }
                    "task     $(Format-Plain (Split-Path $cwd -Leaf)) $(Format-Plain $id) ($column) $(Format-Plain $title)"
                }
            }
          }
          catch { "unread   $(Format-Plain $cwd) could not be read" }
        }
    )
    ''
    # What could not be read is said, and not counted as waiting.
    $unread = @($waiting | Where-Object { $_ -like 'unread *' })
    "Waiting on $(Format-Plain $name): $($waiting.Count - $unread.Count)"
    $waiting | Where-Object { $_ -notlike 'unread *' } | ForEach-Object { "  $_" }
    $unread | ForEach-Object { "  $_" }

    # "done" is herdr's word for finished and not looked at. It is not counted as waiting, and no pane is read.
    $finished = @($agents | Where-Object { $_.agent_status -eq 'done' -and $_.pane_id -notin $asked.pane_id })
    if ($finished) {
        ''
        "Finished, not looked at: $($finished.Count)"
        foreach ($agent in $finished) { "  session  $(Format-Plain $agent.pane_id) in $(Format-Plain $agent.cwd)" }
    }
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
