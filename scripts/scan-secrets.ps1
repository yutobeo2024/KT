<#
.SYNOPSIS
  Content-level secret scanning — zero-dependency regex scanner.
.DESCRIPTION
  Mirror of scan-secrets.sh for Windows. Inspects file CONTENT (not just
  filenames) for secret-shaped strings. See docs/adr/0004-enforcement-hardening.md.

  Usage:
    pwsh scripts/scan-secrets.ps1 -Staged   # staged changes (pre-commit)
    pwsh scripts/scan-secrets.ps1 -All      # every tracked file (CI / audit)

  Exempt a false positive by putting the marker  gitleaks:allow  on the line.
  Exit codes: 0 = clean, 1 = potential secret found.
#>
param(
  [switch]$Staged,
  [switch]$All
)
$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot
if (-not $All) { $Staged = $true }

$patterns = @(
  @{ label = 'Private key block'; rx = '-----BEGIN[A-Z ]*PRIVATE KEY-----' },
  @{ label = 'AWS access key id'; rx = 'AKIA[0-9A-Z]{16}' },
  @{ label = 'OpenAI-style key';  rx = 'sk-[A-Za-z0-9]{20,}' },
  @{ label = 'GitHub token';      rx = 'gh[pousr]_[A-Za-z0-9]{30,}' },
  @{ label = 'Slack token';       rx = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
  @{ label = 'Google API key';    rx = 'AIza[0-9A-Za-z_-]{35}' },
  @{ label = 'JWT';               rx = 'eyJ[A-Za-z0-9_-]{8,}\.eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}' },
  @{ label = 'Hardcoded credential assignment'; rx = '(?i)(secret|token|password|passwd|pwd|api[_-]?key|access[_-]?key|client[_-]?secret)["''`]?\s*[:=]\s*["''`][^"''`]{12,}["''`]' }
)

function Test-Allowlisted($path) {
  $p = $path -replace '\\', '/'
  return (
    $p -match '\.env\.example$' -or
    $p -match 'docs/design/.*\.example\.html$' -or
    $p -match 'docs/playbook/.*\.md$' -or
    $p -match 'docs/adr/.*\.md$' -or
    $p -match 'scripts/scan-secrets\.(sh|ps1)$' -or
    $p -match '(^|/)\.gitleaks\.toml$' -or
    $p -match '(^|/)skills-lock\.json$' -or
    $p -match '(^|/)\.githooks/' -or
    $p -match '(\.lock|-lock\.json|\.lockb)$'
  )
}

if ($Staged) {
  $files = git diff --cached --name-only --diff-filter=ACM 2>$null
} else {
  $files = git ls-files 2>$null
}

$findings = 0
$scanned = 0
foreach ($f in $files) {
  if ([string]::IsNullOrWhiteSpace($f)) { continue }
  if (Test-Allowlisted $f) { continue }
  if ($Staged) {
    $content = git show ":$f" 2>$null
  } else {
    if (-not (Test-Path $f)) { continue }
    $content = Get-Content $f -Raw -ErrorAction SilentlyContinue
  }
  if ($null -eq $content) { continue }
  if ($content -match "`0") { continue }  # skip binary
  $scanned++
  $lineNo = 0
  foreach ($line in ($content -split "`n")) {
    $lineNo++
    if ($line -match 'gitleaks:allow') { continue }
    foreach ($p in $patterns) {
      if ($line -match $p.rx) {
        $snippet = $line.Trim()
        if ($snippet.Length -gt 90) { $snippet = $snippet.Substring(0, 90) }
        Write-Host ("  {0}:{1}  [{2}]" -f $f, $lineNo, $p.label) -ForegroundColor Red
        Write-Host ("      {0}" -f $snippet)
        $findings++
      }
    }
  }
}

Write-Host "[i] scan-secrets: scanned $scanned file(s)"
if ($findings -gt 0) {
  Write-Host "[blocked] $findings potential secret(s) found." -ForegroundColor Red
  Write-Host "          - Remove the secret; move it to an env var / secret manager."
  Write-Host "          - False positive? append the marker  gitleaks:allow  to that line."
  exit 1
}
Write-Host "[+] scan-secrets: no content-level secrets detected." -ForegroundColor Green
exit 0
