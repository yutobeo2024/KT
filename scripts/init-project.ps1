<#
.SYNOPSIS
  Initialize a new project from the Karpathy × Matt Pocock webapp template.

.DESCRIPTION
  Interactively prompts for project metadata, replaces placeholders, creates
  CONTEXT.md from template, resets git history, and prepares first commit.

.PARAMETER Force
  Re-run init on an already-initialized repo (re-prompts for metadata).

.EXAMPLE
  pwsh ./scripts/init-project.ps1
#>
[CmdletBinding()]
param(
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot

Write-Host ""
Write-Host "=== Karpathy x Matt Pocock webapp template - init ===" -ForegroundColor Cyan
Write-Host ""

# --- Safety: refuse if CONTEXT.md exists and -Force not set ---
$contextPath = Join-Path $repoRoot 'CONTEXT.md'
if ((Test-Path $contextPath) -and -not $Force) {
    Write-Host "CONTEXT.md already exists - this repo looks initialized." -ForegroundColor Yellow
    Write-Host "Re-run with -Force to re-initialize (will overwrite CONTEXT.md and reset git)." -ForegroundColor Yellow
    exit 1
}

# --- Collect metadata ---
$projectName = Read-Host "Project name (kebab-case, e.g. my-saas-app)"
if ([string]::IsNullOrWhiteSpace($projectName)) { throw "Project name is required." }
if ($projectName -notmatch '^[a-z][a-z0-9-]*$') { throw "Project name must be kebab-case (lowercase, digits, dashes; start with letter)." }

$oneLiner = Read-Host "One-line purpose"
if ([string]::IsNullOrWhiteSpace($oneLiner)) { throw "One-line purpose is required." }

$author = Read-Host "Primary maintainer (name or GitHub handle)"

# --- Replace placeholders in known files ---
$placeholders = @{
    '<project-name>' = $projectName
    '<this-template-url>' = "https://github.com/<your-org>/$projectName"
}

$filesToTouch = @(
    'README.md',
    'README.vi.md',
    'CLAUDE.md'
)

foreach ($f in $filesToTouch) {
    $full = Join-Path $repoRoot $f
    if (Test-Path $full) {
        $content = Get-Content $full -Raw
        foreach ($k in $placeholders.Keys) {
            $content = $content -replace [regex]::Escape($k), $placeholders[$k]
        }
        Set-Content -Path $full -Value $content -Encoding UTF8 -NoNewline
    }
}

# --- Create CONTEXT.md from template ---
$templatePath = Join-Path $repoRoot 'CONTEXT.md.template'
if (-not (Test-Path $templatePath)) { throw "CONTEXT.md.template missing." }

$contextContent = Get-Content $templatePath -Raw
$contextContent = $contextContent -replace '<project-name>', $projectName
$contextContent = $contextContent -replace '_What problem does this webapp solve, for whom\?_', "_$oneLiner_"
Set-Content -Path $contextPath -Value $contextContent -Encoding UTF8 -NoNewline

Write-Host "  [+] Created CONTEXT.md" -ForegroundColor Green

# --- Verify design canon files exist (per ADR-0002) ---
$designDoc = Join-Path $repoRoot 'docs\design\design-doc.html'
$proto     = Join-Path $repoRoot 'docs\design\prototype.html'
$missing = @()
if (-not (Test-Path $designDoc)) { $missing += 'docs/design/design-doc.html' }
if (-not (Test-Path $proto))     { $missing += 'docs/design/prototype.html' }
if ($missing.Count -gt 0) {
    Write-Host ""
    Write-Host "  [!] Design canon files missing:" -ForegroundColor Yellow
    $missing | ForEach-Object { Write-Host "       - $_" -ForegroundColor Yellow }
    Write-Host "      Per ADR-0002, you MUST author these two files before /grill-with-docs." -ForegroundColor Yellow
    Write-Host "      See docs/design/README.md and docs/design/*.example.html." -ForegroundColor Gray
    Write-Host ""
}

# --- Reset git history ---
$dotGit = Join-Path $repoRoot '.git'
if (Test-Path $dotGit) {
    Write-Host "  [.] Resetting git history..." -ForegroundColor Gray
    Remove-Item -Recurse -Force $dotGit
}

git init -q -b main
git add .
$commitMsg = @"
chore: initialize $projectName from karpathy-pocock template

$oneLiner

Framework: karpathy-pocock-v1
Skills: see skills-lock.json
Constitution: CLAUDE.md
Domain: CONTEXT.md
First ADR: docs/adr/0001-adopt-karpathy-pocock-framework.md
"@
git commit -q -m $commitMsg

Write-Host "  [+] Initial commit created on branch 'main'" -ForegroundColor Green

# --- Summary ---
Write-Host ""
Write-Host "=== Done. Next steps: ===" -ForegroundColor Cyan
Write-Host "  1. pwsh ./scripts/install-git-hooks.ps1     # install pre-commit guardrails"
Write-Host "  2. pwsh ./scripts/setup-github-labels.ps1   # if using GitHub Issues (needs gh CLI)"
Write-Host "  3. Open in Claude Code and run:  /grill-with-docs"
Write-Host ""
Write-Host "Read docs/playbook/01-khoi-tao-du-an.md for the full onboarding flow." -ForegroundColor Gray
Write-Host ""
