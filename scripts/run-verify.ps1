<#
.SYNOPSIS
  Run the project verification gate declared in verify.config.
.DESCRIPTION
  The REAL gate (see docs/adr/0004-enforcement-hardening.md). Mirror of
  run-verify.sh for Windows developers.

  Reads verify.config (KEY=value) and runs each configured step. Fails if any
  configured step fails.

  Exit codes: 0 = pass, 1 = a step failed, 2 = verify.config missing.
#>
$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot
$configPath = Join-Path $repoRoot 'verify.config'
$isCI = $env:CI -eq 'true'

function Write-Warn($msg) {
  if ($isCI) { Write-Host "::warning::$msg" } else { Write-Host "[warn] $msg" -ForegroundColor Yellow }
}

if (-not (Test-Path $configPath)) {
  Write-Host "[blocked] verify.config not found at repo root." -ForegroundColor Red
  exit 2
}

# --- Parse verify.config ---------------------------------------------------
$cfg = @{}
foreach ($line in Get-Content $configPath) {
  $t = $line.TrimEnd("`r")
  if ($t -eq '' -or $t.TrimStart().StartsWith('#')) { continue }
  $idx = $t.IndexOf('=')
  if ($idx -lt 1) { continue }
  $key = $t.Substring(0, $idx).Trim()
  $val = $t.Substring($idx + 1)
  $cfg[$key] = $val
}

$configured = $cfg['configured']
$testCmd = $cfg['test']

Write-Host "=== Project verify gate ===" -ForegroundColor Cyan
Write-Host ""

if ($configured -ne 'true' -or [string]::IsNullOrWhiteSpace($testCmd)) {
  Write-Warn "verify.config is not fully configured - the verify gate is NOT enforcing tests."
  Write-Warn "Fill in verify.config (at minimum the 'test' slot). Tracked as tech debt; see ADR-0004."
  Write-Host ""
}

function Invoke-Step($name, $cmd) {
  if ([string]::IsNullOrWhiteSpace($cmd)) {
    Write-Host "[skip] $name - not configured" -ForegroundColor Yellow
    return $true
  }
  Write-Host "[run ] $name`: $cmd" -ForegroundColor White
  & cmd /c $cmd
  $ok = ($LASTEXITCODE -eq 0)
  if ($ok) { Write-Host "[pass] $name" -ForegroundColor Green }
  else { Write-Host "[fail] $name" -ForegroundColor Red }
  Write-Host ""
  return $ok
}

$fails = 0
foreach ($step in @('setup', 'lint', 'typecheck', 'test', 'build')) {
  if (-not (Invoke-Step $step $cfg[$step])) { $fails++ }
}

Write-Host "------------------------------------------------------------"
if ($fails -gt 0) {
  Write-Host "[FAIL] $fails verify step(s) failed." -ForegroundColor Red
  exit 1
}
Write-Host "[PASS] project verify gate." -ForegroundColor Green
exit 0
