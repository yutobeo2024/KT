<#
.SYNOPSIS
  Dependency / supply-chain vulnerability scan (Windows mirror of scan-deps.sh).
.DESCRIPTION
  Detects the project's package manager(s) and runs the matching audit tool.
  Reads `deps_fail_on` from verify.config (critical|high|moderate|low; default high).
  See docs/adr/0007-dependency-scanning.md.

  Usage:  pwsh scripts/scan-deps.ps1
  Exit:   0 = clean / nothing to scan / tool unavailable, 1 = vulnerabilities found.
#>
$ErrorActionPreference = 'Continue'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot

$level = 'high'
if (Test-Path 'verify.config') {
  $line = Select-String -Path 'verify.config' -Pattern '^deps_fail_on=' | Select-Object -First 1
  if ($line) { $v = ($line.Line -split '=', 2)[1].Trim(); if ($v) { $level = $v } }
}

Write-Host "=== Dependency / supply-chain scan ===" -ForegroundColor Cyan
Write-Host "Fail threshold: $level"
Write-Host ""

$failed = 0
$scanned = 0

function Have($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

if (Test-Path 'package.json') {
  $scanned = 1
  if (-not (Test-Path 'package-lock.json') -and -not (Test-Path 'npm-shrinkwrap.json')) {
    Write-Host "[warn] package.json present but no package-lock.json - run 'npm install' first. Skipped." -ForegroundColor Yellow
  } elseif (Have 'npm') {
    Write-Host "[npm] npm audit --audit-level=$level"
    npm audit --audit-level=$level
    if ($LASTEXITCODE -eq 0) { Write-Host "[npm] clean" -ForegroundColor Green }
    else { Write-Host "[npm] vulnerabilities at or above '$level'" -ForegroundColor Red; $failed = 1 }
  } else { Write-Host "[warn] package.json present but npm not installed - skipped" -ForegroundColor Yellow }
  Write-Host ""
}

if ((Test-Path 'requirements.txt') -or (Test-Path 'pyproject.toml') -or (Test-Path 'Pipfile')) {
  $scanned = 1
  if (Have 'pip-audit') {
    Write-Host "[pip] pip-audit"
    pip-audit
    if ($LASTEXITCODE -eq 0) { Write-Host "[pip] clean" -ForegroundColor Green }
    else { Write-Host "[pip] vulnerabilities found" -ForegroundColor Red; $failed = 1 }
  } else { Write-Host "[warn] Python manifest present but pip-audit not installed - skipped" -ForegroundColor Yellow }
  Write-Host ""
}

if (Test-Path 'Cargo.toml') {
  $scanned = 1
  if (-not (Test-Path 'Cargo.lock')) {
    Write-Host "[warn] Cargo.toml present but no Cargo.lock - cargo audit needs a lockfile. Skipped." -ForegroundColor Yellow
  } elseif (Have 'cargo-audit') {
    Write-Host "[cargo] cargo audit"
    cargo audit
    if ($LASTEXITCODE -eq 0) { Write-Host "[cargo] clean" -ForegroundColor Green }
    else { Write-Host "[cargo] vulnerabilities found" -ForegroundColor Red; $failed = 1 }
  } else { Write-Host "[warn] Cargo.toml present but cargo-audit not installed - skipped" -ForegroundColor Yellow }
  Write-Host ""
}

if (Test-Path 'go.mod') {
  $scanned = 1
  if (Have 'govulncheck') {
    Write-Host "[go] govulncheck ./..."
    govulncheck ./...
    if ($LASTEXITCODE -eq 0) { Write-Host "[go] clean" -ForegroundColor Green }
    else { Write-Host "[go] vulnerabilities found" -ForegroundColor Red; $failed = 1 }
  } else { Write-Host "[warn] go.mod present but govulncheck not installed - skipped" -ForegroundColor Yellow }
  Write-Host ""
}

if ($scanned -eq 0) {
  Write-Host "[i] No dependency manifest found - nothing to scan."
  exit 0
}
if ($failed -gt 0) {
  Write-Host "[FAIL] dependency vulnerabilities at or above '$level'." -ForegroundColor Red
  exit 1
}
Write-Host "[PASS] no dependency vulnerabilities at or above '$level'." -ForegroundColor Green
exit 0
