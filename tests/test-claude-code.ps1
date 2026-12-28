# Starts the real Claude Code with this plugin and checks what the session-start
# hook gave it. Runs only the startup hooks, so it needs no account.
# Works with Windows PowerShell 5.1. Keep this file plain ASCII.
param([string]$Root = (Split-Path $PSScriptRoot))

$ErrorActionPreference = 'Continue'
# On Windows, npm's claude.ps1 can't start where script files are blocked.
$claude = if ($env:OS -eq 'Windows_NT') { 'claude.cmd' } else { 'claude' }
$result = @{ Failed = 0 }
function Check([string]$what, [bool]$passed) {
  if ($passed) { Write-Output "ok    $what" } else { Write-Output "FAIL  $what"; $result.Failed++ }
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('fillmein ' + [Guid]::NewGuid().ToString('N'))
$env:CLAUDE_CONFIG_DIR = "$tmp/config"
[void](New-Item -ItemType Directory -Force "$tmp/config", "$tmp/set up/.claude/rules", "$tmp/set up/docs", "$tmp/not set up")
$cyrillic = -join [char[]](0x0416, 0x0434, 0x0451, 0x043C)
[IO.File]::WriteAllText("$tmp/set up/.claude/rules/fillmein.md", "Status page: docs/STATUS.md`nRules version: 9999`n")
[IO.File]::WriteAllText("$tmp/set up/docs/STATUS.md", "# Status`n$cyrillic`n")
[IO.File]::WriteAllText("$tmp/set up/docs/TO-CHECK.md", "# To check`n`n## One`n")

function Start-Claude([string]$project) {
  Push-Location $project
  [void](& $claude --init-only --plugin-dir $Root --debug-file "$tmp/debug.log" 2>&1)
  Pop-Location
  $log = [IO.File]::ReadAllText("$tmp/debug.log")
  Remove-Item "$tmp/debug.log"
  $log
}

$log = Start-Claude "$tmp/set up"
$log.Split("`n") | Where-Object { $_ -match 'SessionStart' } | ForEach-Object { Write-Output $_ }
Check 'the hook finished without an error' ($log -match 'Hooks: SessionStart:startup .*finished with status 0')
Check 'the summary comes first' $log.Contains('SessionStart:startup (SessionStart) success:\nfillmein: notes for this project.')
Check 'non-English text is intact' $log.Contains($cyrillic)
Check 'nothing else is printed' (-not ($log -match 'stderr:|not recognized'))
Check 'the waiting change is counted' $log.Contains('1 change is waiting to be checked')

$log = Start-Claude "$tmp/not set up"
$log.Split("`n") | Where-Object { $_ -match 'SessionStart' } | ForEach-Object { Write-Output $_ }
Check 'not set up: no error' ($log -match 'Hooks: SessionStart:startup .*finished with status 0')
Check 'not set up: no output' (-not ($log -match 'SessionStart:startup \(SessionStart\) success:\\n\S'))

Remove-Item -Recurse -Force $tmp
if ($result.Failed) { throw "$($result.Failed) failed" }
