<#
.SYNOPSIS
  framework-metrics — process-adherence telemetry from git history (Windows mirror).
.DESCRIPTION
  Reads ONLY git history and changes nothing. See docs/adr/0004-enforcement-hardening.md.

  Usage:
    pwsh scripts/framework-metrics.ps1
    pwsh scripts/framework-metrics.ps1 -Last 50
    pwsh scripts/framework-metrics.ps1 -Since 2026-01-01
#>
param(
  [int]$Last = 100,
  [string]$Since = ''
)
$ErrorActionPreference = 'Continue'
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
Set-Location $repoRoot

git rev-parse --git-dir *> $null
if ($LASTEXITCODE -ne 0) { Write-Host "Not a git repository - nothing to measure." -ForegroundColor Red; exit 0 }

if ($Since -ne '') { $logArgs = @('--since', $Since); $rangeDesc = "since $Since" }
else { $logArgs = @('-n', "$Last"); $rangeDesc = "last $Last commits" }

$convRx = '^(feat|fix|docs|style|refactor|perf|test|chore|ci|build)(\([a-z0-9-]+\))?!?: .+'

$subjects = git log @logArgs --no-merges --pretty=format:'%s' 2>$null
if ($null -eq $subjects) { $subjects = @() }
$subjects = @($subjects)
$total = $subjects.Count
if ($total -eq 0) { Write-Host "No non-merge commits in range ($rangeDesc)." -ForegroundColor Yellow; exit 0 }

$convOk = (@($subjects | Where-Object { $_ -match $convRx })).Count
$convPct = [int]($convOk * 100 / $total)

$bodies = (git log @logArgs --no-merges --pretty=format:'%B' 2>$null) -join "`n"
$fasttrack = ([regex]::Matches($bodies, '(?i)Fast-Track:')).Count
$followup  = ([regex]::Matches($bodies, '(?i)Follow-Up:')).Count
$ftPct = [int]($fasttrack * 100 / $total)

# Per-commit file lists
$featFix = 0; $featFixTested = 0; $bigCommits = 0
$curFeatFix = $false; $curHasTest = $false; $curFiles = 0
function Flush {
  if ($script:curFeatFix) {
    $script:featFix++
    if ($script:curHasTest) { $script:featFixTested++ }
  }
  if ($script:curFiles -gt 20) { $script:bigCommits++ }
}
$lines = git log @logArgs --no-merges --name-only --pretty=format:"`u{1e}%s" 2>$null
foreach ($line in $lines) {
  if ($line.StartsWith("`u{1e}")) {
    if ($curFiles -gt 0 -or $curFeatFix) { Flush }
    $subj = $line.Substring(1)
    $curFeatFix = ($subj -match '^(feat|fix)(\(|!|:)')
    $curHasTest = $false; $curFiles = 0
  } elseif ($line -ne '') {
    $curFiles++
    if ($line -match 'test|spec|__tests__') { $curHasTest = $true }
  }
}
Flush
$tddPct = if ($featFix -gt 0) { [int]($featFixTested * 100 / $featFix) } else { 0 }

$adrCount = (@(Get-ChildItem docs/adr -Filter '[0-9][0-9][0-9][0-9]-*.md' -ErrorAction SilentlyContinue)).Count
$debugFiles = git grep -I -l -E 'console\.(log|debug)|debugger;|pdb\.set_trace' -- '*.js' '*.jsx' '*.ts' '*.tsx' '*.py' '*.rb' 2>$null
$debugHits = if ($null -eq $debugFiles) { 0 } else { @($debugFiles).Count }

function Sig($v, $good, $warn) {
  if ($v -ge $good) { Write-Host "[ok]  " -ForegroundColor Green -NoNewline }
  elseif ($v -ge $warn) { Write-Host "[warn]" -ForegroundColor Yellow -NoNewline }
  else { Write-Host "[low] " -ForegroundColor Red -NoNewline }
}
function SigLo($v, $good, $warn) {
  if ($v -le $good) { Write-Host "[ok]  " -ForegroundColor Green -NoNewline }
  elseif ($v -le $warn) { Write-Host "[warn]" -ForegroundColor Yellow -NoNewline }
  else { Write-Host "[high]" -ForegroundColor Red -NoNewline }
}

Write-Host ""
Write-Host "=== Framework adherence metrics ===" -ForegroundColor Cyan
Write-Host "Range: $rangeDesc   ($total non-merge commits)"
Write-Host "------------------------------------------------------------"
Sig $convPct 95 80;        Write-Host "  Conventional Commits      $convPct% ($convOk/$total)"
Sig $tddPct 80 50;         Write-Host "  feat/fix with a test      $tddPct% ($featFixTested/$featFix)"
SigLo $ftPct 25 45;        Write-Host "  Fast-track ratio          $ftPct% ($fasttrack commits)"
SigLo $bigCommits 1 4;     Write-Host "  Large commits (>20 files) $bigCommits"
SigLo $debugHits 0 0;      Write-Host "  Debug leftovers in HEAD   $debugHits file(s)"
Write-Host "  [i]   Fast-Track trailers      $fasttrack    Follow-Up trailers $followup"
Write-Host "  [i]   ADRs on record           $adrCount"
Write-Host "------------------------------------------------------------"

$warn = $false
if ($convPct -lt 80) { Write-Host "! Low Conventional Commits - commit-msg hook may not be installed or is bypassed." -ForegroundColor Yellow; $warn = $true }
if ($featFix -gt 0 -and $tddPct -lt 50) { Write-Host "! Many feat/fix commits ship no test - /tdd discipline is slipping." -ForegroundColor Yellow; $warn = $true }
if ($ftPct -gt 45) { Write-Host "! Fast-track dominates - the light lane may be used to dodge process (ADR-0003)." -ForegroundColor Yellow; $warn = $true }
if ($fasttrack -gt $followup) { Write-Host "! Fast-track commits outnumber Follow-Up trailers - deferred debt is going unrecorded." -ForegroundColor Yellow; $warn = $true }
if ($debugHits -gt 0) { Write-Host "! Debug leftovers committed - pre-commit hook may not be installed or was bypassed." -ForegroundColor Yellow; $warn = $true }
if (-not $warn) { Write-Host "All adherence signals within healthy range." -ForegroundColor Green }
Write-Host ""
Write-Host "This is a report, not a gate. Investigate warnings; they indicate process drift."
exit 0
