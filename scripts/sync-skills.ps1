<#
.SYNOPSIS
  Sync skills from upstream mattpocock/skills (Windows mirror of sync-skills.sh).
.DESCRIPTION
  Skill content is hash-pinned in skills-lock.json. This is the "dependency
  bump" tool: fetch the current upstream SKILL.md, show the diff, and (with
  -Apply) adopt it — rewriting the local file and bumping the hash.

  Treat every upstream change like a dependency bump — READ THE DIFF first.

  Usage:
    pwsh scripts/sync-skills.ps1                    # status of all upstream skills
    pwsh scripts/sync-skills.ps1 -Skill <name>      # show the upstream diff
    pwsh scripts/sync-skills.ps1 -Skill <name> -Apply  # adopt: rewrite + bump hash

  'origin: template' skills are maintained in-repo and are never synced.
#>
param(
  [string]$Skill = '',
  [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot
$lockPath = Join-Path $repoRoot 'skills-lock.json'
$rawBase = 'https://raw.githubusercontent.com/mattpocock/skills/main'

if (-not (Test-Path $lockPath)) { Write-Host "skills-lock.json missing." -ForegroundColor Red; exit 1 }
$lock = Get-Content $lockPath -Raw | ConvertFrom-Json

function Get-Sha256($path) {
  return (Get-FileHash $path -Algorithm SHA256).Hash.ToLower()
}

Write-Host "=== sync-skills (upstream: mattpocock/skills) ===" -ForegroundColor Cyan
Write-Host ""

$names = $lock.skills.PSObject.Properties.Name
$found = $false
foreach ($name in $names) {
  if ($Skill -ne '' -and $name -ne $Skill) { continue }
  $found = $true
  $entry = $lock.skills.$name
  $localFile = Join-Path $repoRoot ".claude/skills/$name/SKILL.md"

  if ($entry.origin -ne 'mattpocock/skills') {
    Write-Host "  SKIP       $name - origin '$($entry.origin)' (template-maintained)" -ForegroundColor Yellow
    continue
  }

  $tmp = [System.IO.Path]::GetTempFileName()
  try {
    Invoke-WebRequest -Uri "$rawBase/$($entry.skillPath)" -OutFile $tmp -UseBasicParsing
  } catch {
    Write-Host "  FETCH-FAIL $name - could not fetch $rawBase/$($entry.skillPath)" -ForegroundColor Red
    Remove-Item $tmp -ErrorAction SilentlyContinue
    continue
  }

  $upHash = Get-Sha256 $tmp
  $localHash = if (Test-Path $localFile) { Get-Sha256 $localFile } else { '-' }

  if ($upHash -eq $localHash) {
    Write-Host "  IN-SYNC    $name" -ForegroundColor Green
  } else {
    Write-Host "  CHANGED    $name - upstream differs from local" -ForegroundColor Yellow
    if ($Skill -ne '') {
      Write-Host "--- diff: local vs upstream ($name) ---"
      $diff = Compare-Object (Get-Content $localFile) (Get-Content $tmp)
      $diff | Format-Table -AutoSize | Out-String | Write-Host
      Write-Host "--- end diff ---"
      if ($Apply) {
        Copy-Item $tmp $localFile -Force
        $entry.computedHash = $upHash
        $lock | ConvertTo-Json -Depth 10 | Set-Content $lockPath
        Write-Host "  APPLIED    $name - local file + lockfile updated." -ForegroundColor Green
      } else {
        Write-Host "  Re-run with -Apply to adopt:  pwsh scripts/sync-skills.ps1 -Skill $name -Apply"
      }
    }
  }
  Remove-Item $tmp -ErrorAction SilentlyContinue
}

if ($Skill -ne '' -and -not $found) {
  Write-Host "No skill named '$Skill' in skills-lock.json." -ForegroundColor Red
  exit 1
}
Write-Host ""
Write-Host "Done. Always read the diff before adopting an upstream change."
