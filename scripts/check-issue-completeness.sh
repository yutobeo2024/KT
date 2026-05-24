#!/usr/bin/env bash
# Verify ready-for-agent issues have a complete "Design references" section.
# Mirror of check-issue-completeness.ps1.
#
# Usage:
#   bash scripts/check-issue-completeness.sh                 # all open ready-for-agent
#   bash scripts/check-issue-completeness.sh --issue 42
#   bash scripts/check-issue-completeness.sh --label ready-for-agent --repo owner/name

set -euo pipefail

ISSUE=""
LABEL="ready-for-agent"
REPO_ARG=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --issue) ISSUE="$2"; shift 2;;
    --label) LABEL="$2"; shift 2;;
    --repo)  REPO_ARG=(--repo "$2"); shift 2;;
    *) echo "Unknown arg: $1" >&2; exit 2;;
  esac
done

command -v gh >/dev/null 2>&1 || { echo "gh CLI not found. Install from https://cli.github.com/" >&2; exit 2; }

# Build issue list
if [[ -n "$ISSUE" ]]; then
  ISSUES=("$ISSUE")
else
  mapfile -t ISSUES < <(gh issue list "${REPO_ARG[@]}" --label "$LABEL" --state open --json number --limit 200 --jq '.[].number')
fi

if (( ${#ISSUES[@]} == 0 )); then
  echo "[i] No open issues with label '$LABEL'."
  exit 0
fi

# Regex patterns (egrep-style)
RE_SECTION='(^|\n)[[:space:]]*(#{1,6}[[:space:]]*Design[[:space:]]+references|\*\*[[:space:]]*Design[[:space:]]+references[[:space:]]*\*\*)'
RE_NEXT_HEAD='(^|\n)[[:space:]]*#{1,6}[[:space:]]+[^[:space:]]'
RE_OPTOUT='([Nn][[:space:]]*/[[:space:]]*[Aa]|[Bb]ackend[-[:space:]]?only|[Nn]on[-[:space:]]?visual|[Nn]o[[:space:]]+UI)'
RE_COMP='[Cc]omponents?[[:space:]]+(reused|used)'
RE_TOKEN='[Tt]okens?[[:space:]]+used'  # gitleaks:allow (regex literal, not a secret)
RE_NEW='[Nn]ew[[:space:]]+(components?(/tokens?)?|tokens?)[[:space:]]+(needed|required)'

PASS_COUNT=0
FAIL_COUNT=0
declare -a FAIL_LINES=()
declare -a PASS_LINES=()

extract_section() {
  # stdin: full issue body
  # stdout: just the "Design references" section content
  awk -v re_start="(^|.)*((#{1,6}[[:space:]]*Design[[:space:]]+references)|(\\*\\*[[:space:]]*Design[[:space:]]+references[[:space:]]*\\*\\*))" '
    BEGIN { in_sec=0 }
    {
      if (!in_sec) {
        if (match($0, /(#{1,6}[[:space:]]*Design[[:space:]]+references|\*\*[[:space:]]*Design[[:space:]]+references[[:space:]]*\*\*)/)) {
          in_sec=1; next
        }
      } else {
        if (match($0, /^[[:space:]]*#{1,6}[[:space:]]+[^[:space:]]/)) exit
        print
      }
    }
  '
}

for n in "${ISSUES[@]}"; do
  body=$(gh issue view "$n" "${REPO_ARG[@]}" --json body --jq '.body' 2>/dev/null || echo "")
  labels=$(gh issue view "$n" "${REPO_ARG[@]}" --json labels --jq '[.labels[].name] | join(",")' 2>/dev/null || echo "")

  if [[ -z "$body" ]]; then
    FAIL_LINES+=("[ERROR] #$n - Could not fetch issue body"); FAIL_COUNT=$((FAIL_COUNT+1)); continue
  fi

  # If using label filter, ensure label is actually there (defensive)
  if [[ -z "$ISSUE" && ",$labels," != *",$LABEL,"* ]]; then
    continue
  fi

  if ! echo "$body" | grep -Eq "($RE_SECTION)"; then
    FAIL_LINES+=("[FAIL] #$n - Missing 'Design references' section entirely")
    FAIL_COUNT=$((FAIL_COUNT+1)); continue
  fi

  section=$(echo "$body" | extract_section)
  if [[ -z "$(echo "$section" | tr -d '[:space:]')" ]]; then
    FAIL_LINES+=("[FAIL] #$n - 'Design references' section is empty")
    FAIL_COUNT=$((FAIL_COUNT+1)); continue
  fi

  if echo "$section" | grep -Eq "$RE_OPTOUT"; then
    PASS_LINES+=("[PASS] #$n - Explicit opt-out (backend/non-visual)")
    PASS_COUNT=$((PASS_COUNT+1)); continue
  fi

  missing=()
  echo "$section" | grep -Eq "$RE_COMP"  || missing+=("Components reused")
  echo "$section" | grep -Eq "$RE_TOKEN" || missing+=("Tokens used")
  echo "$section" | grep -Eq "$RE_NEW"   || missing+=("New components/tokens needed")

  if (( ${#missing[@]} > 0 )); then
    FAIL_LINES+=("[FAIL] #$n - Missing sub-items: $(IFS=, ; echo "${missing[*]}")")
    FAIL_COUNT=$((FAIL_COUNT+1))
  else
    PASS_LINES+=("[PASS] #$n - All 3 sub-items present")
    PASS_COUNT=$((PASS_COUNT+1))
  fi
done

echo
echo "Checked $((PASS_COUNT+FAIL_COUNT)) issue(s) - $PASS_COUNT PASS, $FAIL_COUNT FAIL"
echo
for line in "${PASS_LINES[@]}"; do echo "  $line"; done
for line in "${FAIL_LINES[@]}"; do echo "  $line"; done

if (( FAIL_COUNT > 0 )); then
  cat <<EOF

How to fix a failing issue:
  1. Edit the issue body to include a 'Design references' section with three sub-items:
       - Components reused (from docs/design/prototype.html)
       - Tokens used (from CONTEXT.md § Design System)
       - New components/tokens needed (usually: none)
  2. If the slice is backend-only / non-visual, write any of:
       'N/A', 'Backend-only', 'Non-visual slice', 'No UI'
     inside the Design references section.
  3. Re-run this script to confirm.
EOF
  exit 1
fi
exit 0
