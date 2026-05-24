#!/usr/bin/env bash
# Content-level secret scanning — zero-dependency regex scanner.
#
# WHY (see docs/adr/0004-enforcement-hardening.md):
# The v1 pre-commit hook only blocked secret-shaped *filenames* (.env, .pem).
# A hard-coded `const API_KEY = "sk-live-..."` inside a .ts file passed clean.
# This scanner inspects file *content*.
#
# Usage:
#   bash scripts/scan-secrets.sh --staged   # staged changes only (pre-commit)
#   bash scripts/scan-secrets.sh --all      # every tracked file (CI / audit)
#
# To exempt a known false positive, put the marker  gitleaks:allow  on the line.
#
# Exit codes: 0 = clean, 1 = potential secret found.

set -uo pipefail

MODE="--staged"
[[ "${1:-}" == "--all" ]] && MODE="--all"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
RED=$'\e[31m'; YELLOW=$'\e[33m'; GREEN=$'\e[32m'; RESET=$'\e[0m'

is_allowlisted() {
  case "$1" in
    *.env.example|.env.example) return 0 ;;
    docs/design/*.example.html) return 0 ;;
    docs/playbook/*.md|docs/adr/*.md) return 0 ;;
    scripts/scan-secrets.sh|scripts/scan-secrets.ps1) return 0 ;;
    .gitleaks.toml|skills-lock.json) return 0 ;;
    .githooks/*) return 0 ;;
    *.lock|*-lock.json|*.lockb) return 0 ;;
  esac
  return 1
}

# Secret patterns (extended regex). "label::regex"
PATTERNS=(
  "Private key block::-----BEGIN[A-Z ]*PRIVATE KEY-----"
  "AWS access key id::AKIA[0-9A-Z]{16}"
  "OpenAI-style key::sk-[A-Za-z0-9]{20,}"
  "GitHub token::gh[pousr]_[A-Za-z0-9]{30,}"
  "Slack token::xox[baprs]-[A-Za-z0-9-]{10,}"
  "Google API key::AIza[0-9A-Za-z_-]{35}"
  "JWT::eyJ[A-Za-z0-9_-]{8,}[.]eyJ[A-Za-z0-9_-]{8,}[.][A-Za-z0-9_-]{8,}"
  "Hardcoded credential assignment::(secret|token|password|passwd|pwd|api[_-]?key|access[_-]?key|client[_-]?secret)[\"'\`]?[[:space:]]*[:=][[:space:]]*[\"'\`][^\"'\`]{12,}[\"'\`]"
)

FINDINGS=0
FILES_SCANNED=0

# Scan one file's content. $1 = display path, $2 = path to readable content.
# One grep per pattern over the whole file (fast) — NOT per line.
scan_file() {
  local disp="$1" src="$2" entry label rx hit lineno line snip
  for entry in "${PATTERNS[@]}"; do
    label="${entry%%::*}"; rx="${entry#*::}"
    # -e stops option parsing so a regex starting with '-' is not read as a flag.
    while IFS= read -r hit; do
      [[ -z "$hit" ]] && continue
      lineno="${hit%%:*}"; line="${hit#*:}"
      [[ "$line" == *"gitleaks:allow"* ]] && continue
      snip="${line#"${line%%[![:space:]]*}"}"
      printf "  %s:%s  [%s]\n      %s\n" "$disp" "$lineno" "$label" "${snip:0:90}"
      FINDINGS=$((FINDINGS + 1))
    done < <(grep -E -i -n -e "$rx" -- "$src" 2>/dev/null || true)
  done
}

if [[ "$MODE" == "--staged" ]]; then
  mapfile -t files < <(git diff --cached --name-only --diff-filter=ACM 2>/dev/null)
else
  mapfile -t files < <(git ls-files 2>/dev/null)
fi

tmp=""
cleanup() { [[ -n "$tmp" && -f "$tmp" ]] && rm -f "$tmp"; }
trap cleanup EXIT

for f in "${files[@]}"; do
  [[ -z "$f" ]] && continue
  is_allowlisted "$f" && continue
  if [[ "$MODE" == "--staged" ]]; then
    tmp="$(mktemp)"
    git show ":$f" > "$tmp" 2>/dev/null || { rm -f "$tmp"; tmp=""; continue; }
    src="$tmp"
  else
    [[ -f "$f" ]] || continue
    src="$f"
  fi
  FILES_SCANNED=$((FILES_SCANNED + 1))
  scan_file "$f" "$src"
  [[ -n "$tmp" ]] && { rm -f "$tmp"; tmp=""; }
done

echo "[i] scan-secrets: scanned $FILES_SCANNED file(s), mode $MODE"
if (( FINDINGS > 0 )); then
  echo "${RED}[blocked] $FINDINGS potential secret(s) found.${RESET}"
  echo "          - Remove the secret; move it to an env var / secret manager."
  echo "          - False positive? append the marker  gitleaks:allow  to that line."
  exit 1
fi
echo "${GREEN}[+] scan-secrets: no content-level secrets detected.${RESET}"
exit 0
