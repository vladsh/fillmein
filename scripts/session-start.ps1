# The same as session-start.sh, for Windows without Git Bash. Keep the two in
# step: tests/test-session-start.sh checks that they print the same text.
# Works with Windows PowerShell 5.1. Keep this file plain ASCII, which 5.1 needs.

$project = $env:CLAUDE_PROJECT_DIR
if (-not $project) { $project = (Get-Location).ProviderPath }
$rules = "$project/.claude/rules/fillmein.md"
if (-not (Test-Path -LiteralPath $rules -PathType Leaf)) { exit 0 }

$out = New-Object System.Text.StringBuilder
function Say([string]$text) { [void]$out.Append($text).Append("`n") }

function Read-Text([string]$path) {
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return '' }
  # Decoded by hand, because ReadAllText would drop a byte order mark.
  [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes($path))
}

function Get-Lines([string]$text) {
  if ($text -eq '') { return @() }
  if ($text.EndsWith("`n")) { $text = $text.Substring(0, $text.Length - 1) }
  $text.Split("`n") | ForEach-Object { $_ -replace '\r$', '' }
}

# The text after "<name>:" on the first line that starts with it.
function Get-Setting([string]$path, [string]$name) {
  foreach ($line in @(Get-Lines (Read-Text $path))) {
    if ($line -cmatch "^${name}:(.*)$") { return $Matches[1].Trim() }
  }
  ''
}

# The number on the "Rules version:" line, or 0 if there is none.
function Get-RulesVersion([string]$path) {
  $version = Get-Setting $path 'Rules version'
  if ($version -match '^[0-9]{1,5}$') { [int]$version } else { 0 }
}

# Characters, not UTF-16 units: an emoji counts as one.
function Get-CharCount([string]$text) { ($text -replace '[\uDC00-\uDFFF]', '').Length }

# A card is a "## " heading outside code fences and HTML comments.
function Get-CardCount([string]$path) {
  $count = 0
  $comment = $false
  $fence = ''
  foreach ($line in @(Get-Lines (Read-Text $path).TrimStart([char]0xFEFF))) {
    if ($comment) {
      if ($line.Contains('-->')) { $comment = $false }
    } elseif ($fence) {
      $rest = $line -replace '^ {0,3}', '' -replace '[ \t]+$', ''
      if ($rest.StartsWith($fence, 'Ordinal') -and $rest.Trim($fence[0]) -eq '') { $fence = '' }
    } elseif ($line -match '^ {0,3}(`{3,}|~{3,})') {
      $fence = $Matches[1]
    } elseif ($line -match '^[ \t]*<!--') {
      if (-not $line.Contains('-->')) { $comment = $true }
    } elseif ($line.StartsWith('## ', 'Ordinal')) {
      $count++
    }
  }
  $count
}

$status = (Get-Setting $rules 'Status page').Replace('`', '').Trim()
# Only a file inside the project may be printed.
if ($status -eq '' -or $status -match '^/|\\|^[A-Za-z]:|(^|/)\.\.(/|$)') { $status = 'docs/STATUS.md' }

Say 'fillmein: notes for this project.'
Say ''

if (Test-Path -LiteralPath "$project/$status" -PathType Leaf) {
  $page = (Read-Text "$project/$status").Replace("`r", '')
  Say "Status page ($status):"
  Say ''
  if ((Get-CharCount $page) -le 6000) {
    Say $page
  } else {
    # Whole lines only, up to 6,000 characters.
    $total = 0
    foreach ($line in @(Get-Lines $page)) {
      $total += (Get-CharCount $line) + 1
      if ($total -gt 6000) { break }
      Say $line
    }
    Say ''
    Say "[Only the first part is shown. Read $status for the rest.]"
  }
} else {
  Say "No status page found at $status."
}
Say ''

$cards = Get-CardCount "$project/docs/TO-CHECK.md"
if ($cards -eq 0) {
  Say 'No changes are waiting to be checked.'
} else {
  if ($cards -eq 1) { Say '1 change is waiting to be checked (docs/TO-CHECK.md).' }
  else { Say "$cards changes are waiting to be checked (docs/TO-CHECK.md)." }
  Say 'Mention this to the owner in one sentence and offer a catch-up (/fillmein:catch-me-up). Then do what they asked.'
}

# The project has its own copy of the rules, which can fall behind the plugin's.
if ((Get-RulesVersion $rules) -lt (Get-RulesVersion "$PSScriptRoot/../skills/setup/fillmein.md")) {
  Say ''
  Say "This project's catch-up rules are older than the plugin's. Tell the owner in one sentence that typing /fillmein:setup shows what is new and changes nothing without their yes."
}

# Written as bytes, so that PowerShell can't change the encoding or line endings.
$bytes = [Text.Encoding]::UTF8.GetBytes($out.ToString())
$stdout = [Console]::OpenStandardOutput()
$stdout.Write($bytes, 0, $bytes.Length)
$stdout.Flush()
exit 0
