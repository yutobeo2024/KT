<#
.SYNOPSIS
  Verify .claude/skills/ contents match the hashes pinned in skills-lock.json.
.DESCRIPTION
  Computes SHA-256 of each SKILL.md and compares with computedHash in the lockfile.
  Reports drift (modified locally) or missing skill files. Exits 1 on any drift.
#>
$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot

$lockPath = Join-Path $repoRoot 'skills-lock.json'
if (-not (Test-Path $lockPath)) { Write-Host "skills-lock.json missing." -ForegroundColor Red; exit 1 }

$lock = Get-Content $lockPath -Raw | ConvertFrom-Json
$drift = @()
$ok = 0

foreach ($name in $lock.skills.PSObject.Properties.Name) {
    $entry = $lock.skills.$name
    $localPath = Join-Path $repoRoot ".claude\skills\$name\SKILL.md"
    if (-not (Test-Path $localPath)) {
        $drift += [pscustomobject]@{ skill = $name; status = 'MISSING'; expected = $entry.computedHash; actual = '-' }
        continue
    }
    $hash = (Get-FileHash $localPath -Algorithm SHA256).Hash.ToLower()
    if ($hash -ne $entry.computedHash.ToLower()) {
        $drift += [pscustomobject]@{ skill = $name; status = 'DRIFTED'; expected = $entry.computedHash; actual = $hash }
    } else {
        $ok++
    }
}

# Find local skills not in lockfile
$lockNames = $lock.skills.PSObject.Properties.Name
$localSkills = Get-ChildItem .claude\skills -Directory | Select-Object -ExpandProperty Name
foreach ($s in $localSkills) {
    if ($lockNames -notcontains $s) {
        $drift += [pscustomobject]@{ skill = $s; status = 'UNLOCKED'; expected = '-'; actual = 'present-on-disk' }
    }
}

if ($drift.Count -eq 0) {
    Write-Host "[+] All $ok skills match skills-lock.json" -ForegroundColor Green
    exit 0
}

Write-Host "[!] Skill drift detected:" -ForegroundColor Yellow
$drift | Format-Table -AutoSize
Write-Host ""
Write-Host "Statuses:" -ForegroundColor Gray
Write-Host "  DRIFTED   - SKILL.md modified locally. Re-fetch from upstream or update lockfile."
Write-Host "  MISSING   - lockfile entry but no file on disk. Re-fetch from upstream."
Write-Host "  UNLOCKED  - file on disk but no lockfile entry. Either lock it or remove it."
exit 1
