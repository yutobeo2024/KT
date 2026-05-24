<#
.SYNOPSIS
  Sync GitHub labels from .github/labels.yml using the gh CLI.
.DESCRIPTION
  Idempotent: creates missing, updates colors/descriptions if changed, leaves extras alone unless -Prune.
.PARAMETER Prune
  Delete labels that exist on GitHub but not in labels.yml.
#>
[CmdletBinding()]
param(
    [switch]$Prune
)
$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$labelsFile = Join-Path $repoRoot '.github\labels.yml'

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "gh CLI not found. Install from https://cli.github.com/" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $labelsFile)) {
    Write-Host "labels.yml not found at $labelsFile" -ForegroundColor Red
    exit 1
}

# Minimal YAML parse: assumes labels.yml uses the shape documented in the file.
$labels = @()
$current = @{}
foreach ($line in Get-Content $labelsFile) {
    if ($line -match '^\s*-\s*name:\s*"?([^"]+)"?\s*$') {
        if ($current.Count -gt 0) { $labels += $current }
        $current = @{ name = $matches[1] }
    } elseif ($line -match '^\s*color:\s*"?([0-9a-fA-F]{6})"?\s*$') {
        $current.color = $matches[1]
    } elseif ($line -match '^\s*description:\s*"?(.*?)"?\s*$') {
        $current.description = $matches[1]
    }
}
if ($current.Count -gt 0) { $labels += $current }

Write-Host "Parsed $($labels.Count) labels from labels.yml" -ForegroundColor Cyan

# Fetch existing
$existing = gh label list --json name,color,description | ConvertFrom-Json
$existingNames = $existing | ForEach-Object { $_.name }

foreach ($lbl in $labels) {
    if ($existingNames -contains $lbl.name) {
        gh label edit $lbl.name --color $lbl.color --description $lbl.description | Out-Null
        Write-Host "  [~] updated  $($lbl.name)"
    } else {
        gh label create $lbl.name --color $lbl.color --description $lbl.description | Out-Null
        Write-Host "  [+] created  $($lbl.name)" -ForegroundColor Green
    }
}

if ($Prune) {
    $declaredNames = $labels | ForEach-Object { $_.name }
    foreach ($e in $existing) {
        if ($declaredNames -notcontains $e.name) {
            gh label delete $e.name --yes | Out-Null
            Write-Host "  [-] deleted  $($e.name)" -ForegroundColor Yellow
        }
    }
}

Write-Host ""
Write-Host "[+] Labels synced." -ForegroundColor Green
