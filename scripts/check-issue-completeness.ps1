<#
.SYNOPSIS
  Verify ready-for-agent issues have a complete "Design references" section
  (per framework convention in CLAUDE.md and ADR-0002).

.DESCRIPTION
  An issue labeled "ready-for-agent" must EITHER:
    (a) Contain a "Design references" section with all three sub-items:
        "Components reused", "Tokens used", "New components".
    OR
    (b) Explicitly opt out for backend/non-visual work using one of the
        phrases: "N/A", "Backend-only", "Non-visual slice", "No UI"
        anywhere inside the Design references section.

  Used by humans (local CLI), by /triage skill, and by
  .github/workflows/check-issue.yml on issue events.

.PARAMETER Issue
  Issue number to check. Mutually exclusive with -Label.

.PARAMETER Label
  Check all open issues with this label. Default: ready-for-agent.

.PARAMETER Repo
  Override repo (owner/name). Default: current repo via gh.

.EXAMPLE
  pwsh ./scripts/check-issue-completeness.ps1 -Issue 42
  pwsh ./scripts/check-issue-completeness.ps1                # default: all open ready-for-agent
#>
[CmdletBinding(DefaultParameterSetName='ByLabel')]
param(
    [Parameter(ParameterSetName='ByIssue')]
    [int]$Issue,

    [Parameter(ParameterSetName='ByLabel')]
    [string]$Label = 'ready-for-agent',

    [string]$Repo
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "gh CLI not found. Install from https://cli.github.com/" -ForegroundColor Red
    exit 2
}

$repoArg = if ($Repo) { @('--repo', $Repo) } else { @() }

# --- Build the list of issue numbers to check ---
$issueNumbers = @()
if ($PSCmdlet.ParameterSetName -eq 'ByIssue') {
    $issueNumbers = @($Issue)
} else {
    $json = gh issue list @repoArg --label $Label --state open --json number --limit 200 2>$null
    if (-not $json) {
        Write-Host "[i] No open issues with label '$Label'." -ForegroundColor Gray
        exit 0
    }
    $issueNumbers = ($json | ConvertFrom-Json) | ForEach-Object { $_.number }
}

if ($issueNumbers.Count -eq 0) {
    Write-Host "[i] Nothing to check." -ForegroundColor Gray
    exit 0
}

# --- Compile regex once ---
# Section heading: any heading level "Design references" OR bold-only
$sectionStart = [regex]'(?im)^\s*(#{1,6}\s*Design\s+references|\*\*\s*Design\s+references\s*\*\*)'
# Next heading (any level) used as section terminator
$nextHeading  = [regex]'(?m)^\s*#{1,6}\s+\S'
# Sub-item markers — accept variations
$reCompReused = [regex]'(?im)\bComponents?\s+(?:reused|used)\b'
$reTokensUsed = [regex]'(?im)\bTokens?\s+used\b'
$reNewNeeded  = [regex]'(?im)\bNew\s+(?:components?(?:/tokens?)?|tokens?)\s+(?:needed|required)\b'
$reOptOut     = [regex]'(?im)\b(N\s*/\s*A|Backend[-\s]only|Non[-\s]visual|No\s+UI)\b'

# --- Per-issue check ---
$results = @()
foreach ($n in $issueNumbers) {
    $body = gh issue view $n @repoArg --json body --jq '.body' 2>$null
    $labels = gh issue view $n @repoArg --json labels --jq '[.labels[].name] | join(",")' 2>$null
    if (-not $body) {
        $results += [pscustomobject]@{ issue=$n; status='ERROR'; reason='Could not fetch issue body'; section='' }
        continue
    }

    # Only enforce on issues with the target label
    if ($PSCmdlet.ParameterSetName -eq 'ByLabel' -and ($labels -notmatch [regex]::Escape($Label))) {
        continue
    }

    $startMatch = $sectionStart.Match($body)
    if (-not $startMatch.Success) {
        $results += [pscustomobject]@{
            issue=$n; status='FAIL'
            reason='Missing "Design references" section entirely'
            section=''
        }
        continue
    }

    # Extract section content: from end of heading line to next heading or EOF
    $sliceStart = $startMatch.Index + $startMatch.Length
    $remainder = $body.Substring($sliceStart)
    $nextH = $nextHeading.Match($remainder)
    $section = if ($nextH.Success) { $remainder.Substring(0, $nextH.Index).Trim() } else { $remainder.Trim() }

    if ($section.Length -eq 0) {
        $results += [pscustomobject]@{ issue=$n; status='FAIL'; reason='Design references section is empty'; section='' }
        continue
    }

    # Opt-out path
    if ($reOptOut.IsMatch($section)) {
        $results += [pscustomobject]@{ issue=$n; status='PASS'; reason='Explicit opt-out (backend/non-visual)'; section=$section }
        continue
    }

    # Strict path: must contain all 3 markers
    $missing = @()
    if (-not $reCompReused.IsMatch($section)) { $missing += 'Components reused' }
    if (-not $reTokensUsed.IsMatch($section)) { $missing += 'Tokens used' }
    if (-not $reNewNeeded.IsMatch($section))  { $missing += 'New components/tokens needed' }

    if ($missing.Count -gt 0) {
        $results += [pscustomobject]@{
            issue=$n; status='FAIL'
            reason="Missing sub-items: $($missing -join ', ')"
            section=$section
        }
    } else {
        $results += [pscustomobject]@{ issue=$n; status='PASS'; reason='All 3 sub-items present'; section=$section }
    }
}

# --- Report ---
$fails = $results | Where-Object { $_.status -eq 'FAIL' -or $_.status -eq 'ERROR' }
$passes = $results | Where-Object { $_.status -eq 'PASS' }

Write-Host ""
Write-Host "Checked $($results.Count) issue(s) — $($passes.Count) PASS, $($fails.Count) FAIL" -ForegroundColor Cyan
Write-Host ""

foreach ($r in $results) {
    $color = switch ($r.status) { 'PASS' {'Green'} 'FAIL' {'Red'} default {'Yellow'} }
    Write-Host ("  [{0}] #{1} — {2}" -f $r.status, $r.issue, $r.reason) -ForegroundColor $color
}

if ($fails.Count -gt 0) {
    Write-Host ""
    Write-Host "How to fix a failing issue:" -ForegroundColor Yellow
    Write-Host "  1. Edit the issue body to include a 'Design references' section with three sub-items:"
    Write-Host "       - Components reused (from docs/design/prototype.html)"
    Write-Host "       - Tokens used (from CONTEXT.md § Design System)"
    Write-Host "       - New components/tokens needed (usually: none)"
    Write-Host "  2. If the slice is backend-only / non-visual, write any of:"
    Write-Host "       'N/A', 'Backend-only', 'Non-visual slice', 'No UI'"
    Write-Host "     inside the Design references section."
    Write-Host "  3. Re-run this script to confirm."
    exit 1
}
exit 0
