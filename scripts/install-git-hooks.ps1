<#
.SYNOPSIS
  Point this repo's git to use .githooks/ for hooks.
#>
$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot

if (-not (Test-Path '.git')) {
    Write-Host "Not a git repo. Run scripts/init-project.ps1 first." -ForegroundColor Red
    exit 1
}

git config core.hooksPath .githooks

# Make the LF-line-ending hooks executable on Unix (no-op on Windows)
if ($IsLinux -or $IsMacOS) {
    Get-ChildItem .githooks -File | ForEach-Object {
        chmod +x $_.FullName
    }
}

Write-Host "[+] core.hooksPath set to .githooks" -ForegroundColor Green
Write-Host "[+] Active hooks:" -ForegroundColor Green
Get-ChildItem .githooks -File | ForEach-Object { Write-Host "    - $($_.Name)" }
Write-Host ""
Write-Host "To bypass in an emergency: git commit --no-verify (document why in the commit message)." -ForegroundColor Gray
