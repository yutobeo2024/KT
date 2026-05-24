<#
.SYNOPSIS
  Verify all hex colors in frontend code come from the palette defined in
  docs/design/prototype.html :root{} block.

.DESCRIPTION
  1. Parses docs/design/prototype.html, extracts every "--name:#hex;" inside
     the FIRST :root{ ... } block. That set IS the project's palette.
  2. Walks frontend source files (configurable extensions) and finds every
     #RGB / #RRGGBB / rgb()/rgba() value.
  3. Reports any color value that is not in the palette.
  4. Exits 0 if conformant, 1 if any violation, 2 if prototype.html missing.

.PARAMETER Path
  Root path to scan. Defaults to repo root (one level up from this script).

.PARAMETER Extensions
  Comma-separated file extensions to scan. Default: css,scss,less,html,jsx,tsx,vue,svelte,astro

.PARAMETER Strict
  Also flag rgb()/rgba() literals (default: only #hex flagged).

.EXAMPLE
  pwsh ./scripts/check-design-conformance.ps1
  pwsh ./scripts/check-design-conformance.ps1 -Path ./src -Strict
#>
[CmdletBinding()]
param(
    [string]$Path = $(Resolve-Path (Join-Path $PSScriptRoot '..')),
    [string]$Extensions = 'css,scss,less,html,jsx,tsx,vue,svelte,astro',
    [switch]$Strict
)

$ErrorActionPreference = 'Stop'
$repoRoot = Resolve-Path $Path
$prototype = Join-Path $repoRoot 'docs\design\prototype.html'

if (-not (Test-Path $prototype)) {
    Write-Host "[skip] docs/design/prototype.html not found - design canon not yet set." -ForegroundColor Yellow
    Write-Host "       See docs/design/README.md for how to author it." -ForegroundColor Gray
    exit 2
}

# --- 1. Extract palette from the FIRST :root{} block of prototype.html ---
$raw = Get-Content $prototype -Raw
# Match the first :root{ ... } block that ACTUALLY contains at least one --token
# (skips :root{} mentions in comments, which would otherwise be picked up first)
$rootMatch = [regex]::Match($raw, ':root\s*\{([^}]*?--[a-z0-9-]+\s*:[^}]*?)\}', [System.Text.RegularExpressions.RegexOptions]::Singleline)
if (-not $rootMatch.Success) {
    Write-Host "[fail] prototype.html does not contain a :root{...} block." -ForegroundColor Red
    Write-Host "       See docs/design/README.md for the required structure." -ForegroundColor Gray
    exit 1
}

$rootBody = $rootMatch.Groups[1].Value
$palette = New-Object System.Collections.Generic.HashSet[string]
$tokenList = @()
foreach ($m in [regex]::Matches($rootBody, '--([a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{3,8})')) {
    $name = $m.Groups[1].Value
    $hex  = $m.Groups[2].Value.ToLower()
    [void]$palette.Add($hex)
    # Also accept expanded form of 3-digit hex (e.g. #fff -> #ffffff)
    if ($hex.Length -eq 4) {
        $expanded = "#$($hex[1])$($hex[1])$($hex[2])$($hex[2])$($hex[3])$($hex[3])"
        [void]$palette.Add($expanded)
    }
    $tokenList += [pscustomobject]@{ name = $name; hex = $hex }
}

if ($palette.Count -eq 0) {
    Write-Host "[fail] :root{} contains no --name:#hex; tokens." -ForegroundColor Red
    exit 1
}

# Always allow pure black & white (used for shadows/text on dark BGs)
[void]$palette.Add('#000000'); [void]$palette.Add('#fff'); [void]$palette.Add('#ffffff')

Write-Host "[+] Palette loaded: $($tokenList.Count) tokens" -ForegroundColor Green
$tokenList | ForEach-Object { Write-Host "    --$($_.name) = $($_.hex)" -ForegroundColor Gray }
Write-Host ""

# --- 2. Scan code for hex colors ---
$extList = $Extensions -split ',' | ForEach-Object { ".$($_.Trim())" }
$violations = @()
$filesScanned = 0

# Exclude these dirs from scanning (they're not project code)
$excludeDirs = @('node_modules', '.git', 'dist', 'build', 'out', '.next', '.nuxt', 'docs\design', 'docs/design', '.claude\skills', '.claude/skills')

Get-ChildItem -Path $repoRoot -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
    $relPath = $_.FullName.Substring($repoRoot.Path.Length).TrimStart('\','/')
    $skip = $false
    foreach ($ex in $excludeDirs) {
        if ($relPath -like "$ex*") { $skip = $true; break }
    }
    -not $skip -and ($extList -contains $_.Extension.ToLower())
} | ForEach-Object {
    $filesScanned++
    $relPath = $_.FullName.Substring($repoRoot.Path.Length).TrimStart('\','/')
    $lineNo = 0
    foreach ($line in Get-Content $_.FullName) {
        $lineNo++
        foreach ($hm in [regex]::Matches($line, '#[0-9a-fA-F]{3,8}\b')) {
            $hex = $hm.Value.ToLower()
            if (-not $palette.Contains($hex)) {
                # Try 3-digit expansion match
                if ($hex.Length -eq 4) {
                    $exp = "#$($hex[1])$($hex[1])$($hex[2])$($hex[2])$($hex[3])$($hex[3])"
                    if ($palette.Contains($exp)) { continue }
                }
                $violations += [pscustomobject]@{
                    file = $relPath; line = $lineNo; hex = $hex
                    snippet = $line.Trim().Substring(0, [Math]::Min(80, $line.Trim().Length))
                }
            }
        }
        # Opaque color functions rgb()/hsl()/etc. -> default violations.
        foreach ($rm in [regex]::Matches($line, '(?<![a-zA-Z_-])(rgb|hsl|hwb|lab|lch|oklch|oklab)\([^)]+\)')) {
            $violations += [pscustomobject]@{
                file = $relPath; line = $lineNo; hex = $rm.Groups[1].Value + '()'
                snippet = $line.Trim().Substring(0, [Math]::Min(80, $line.Trim().Length))
            }
        }
        if ($Strict) {
            # Alpha color functions + named CSS colors -> strict only.
            foreach ($rm in [regex]::Matches($line, '(rgba|hsla)\([^)]+\)')) {
                $violations += [pscustomobject]@{
                    file = $relPath; line = $lineNo; hex = $rm.Groups[1].Value + '()'
                    snippet = $line.Trim().Substring(0, [Math]::Min(80, $line.Trim().Length))
                }
            }
            foreach ($rm in [regex]::Matches($line, ':\s*(aqua|blue|brown|coral|crimson|cyan|fuchsia|gold|gray|grey|green|indigo|khaki|lime|magenta|maroon|navy|olive|orange|orchid|pink|plum|purple|red|salmon|silver|tan|teal|tomato|violet|yellow)(\s*[;}!]|\s*$)')) {
                $violations += [pscustomobject]@{
                    file = $relPath; line = $lineNo; hex = 'named:' + $rm.Groups[1].Value
                    snippet = $line.Trim().Substring(0, [Math]::Min(80, $line.Trim().Length))
                }
            }
        }
    }
}

# --- Tailwind / utility-class awareness ---
$twDetected = $null -ne (Get-ChildItem -Path $repoRoot -Recurse -File -Filter 'tailwind.config.*' -ErrorAction SilentlyContinue | Select-Object -First 1)
if (-not $twDetected) {
    $pkg = Join-Path $repoRoot 'package.json'
    if ((Test-Path $pkg) -and (Select-String -Path $pkg -Pattern 'tailwindcss' -Quiet -ErrorAction SilentlyContinue)) { $twDetected = $true }
}
if ($twDetected) {
    Write-Host "[warn] Tailwind detected - KNOWN BLIND SPOT." -ForegroundColor Yellow
    Write-Host "       This check inspects hex / rgb() / hsl() in source. It does NOT see"
    Write-Host "       colors expressed as Tailwind utility classes (e.g. bg-blue-500),"
    Write-Host "       which bypass palette conformance entirely. Drive tailwind.config"
    Write-Host "       theme.colors FROM the prototype tokens and lint against it."
    Write-Host ""
}

# --- 3. Report ---
Write-Host "[i] Scanned $filesScanned files (extensions: $Extensions)" -ForegroundColor Gray
Write-Host ""

if ($violations.Count -eq 0) {
    Write-Host "[+] PASS - all colors conform to the design canon palette." -ForegroundColor Green
    exit 0
}

Write-Host "[!] FAIL - $($violations.Count) color violation(s):" -ForegroundColor Red
$violations | Format-Table file, line, hex, snippet -AutoSize -Wrap
Write-Host ""
Write-Host "How to fix:" -ForegroundColor Yellow
Write-Host "  - Replace each hex with the matching CSS variable from prototype.html, e.g. var(--primary)"
Write-Host "  - If you genuinely need a new color, add it to the :root{} block in docs/design/prototype.html"
Write-Host "    and write an ADR documenting the palette change."
exit 1
