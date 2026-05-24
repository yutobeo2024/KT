#!/usr/bin/env bash
# framework-metrics — process-adherence telemetry from git history.
#
# WHY (see docs/adr/0004-enforcement-hardening.md):
# v1 had no way to tell whether a team actually follows the workflow. The FAQ
# said "if you bypass the hook >2x/week, review" — but nothing counted. This
# script counts. It reads ONLY git history and changes nothing.
#
# Usage:
#   scripts/framework-metrics.sh                  # last 100 commits
#   scripts/framework-metrics.sh --last 50
#   scripts/framework-metrics.sh --since 2026-01-01
#
# Exit 0 always (this is a report, not a gate).

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
RED=$'\e[31m'; YELLOW=$'\e[33m'; GREEN=$'\e[32m'; BOLD=$'\e[1m'; RESET=$'\e[0m'

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "${RED}Not a git repository — nothing to measure.${RESET}"; exit 0
fi

RANGE_DESC="last 100 commits"
LOG_ARGS=(-n 100)
if [[ "${1:-}" == "--since" && -n "${2:-}" ]]; then
  LOG_ARGS=(--since "$2"); RANGE_DESC="since $2"
elif [[ "${1:-}" == "--last" && -n "${2:-}" ]]; then
  LOG_ARGS=(-n "$2"); RANGE_DESC="last $2 commits"
fi

CONV_RX='^(feat|fix|docs|style|refactor|perf|test|chore|ci|build)(\([a-z0-9-]+\))?!?: .+'

# --- Pass 1: subjects -------------------------------------------------------
mapfile -t subjects < <(git log "${LOG_ARGS[@]}" --no-merges --pretty=format:'%s' 2>/dev/null)
total=${#subjects[@]}
if (( total == 0 )); then
  echo "${YELLOW}No non-merge commits in range ($RANGE_DESC).${RESET}"; exit 0
fi

conv_ok=0
for s in "${subjects[@]}"; do
  [[ "$s" =~ $CONV_RX ]] && conv_ok=$((conv_ok + 1))
done
conv_pct=$(( conv_ok * 100 / total ))

# --- Pass 2: bodies (trailers) ---------------------------------------------
bodies="$(git log "${LOG_ARGS[@]}" --no-merges --pretty=format:'%B%x1e' 2>/dev/null)"
fasttrack=$(grep -c -i 'Fast-Track:' <<< "$bodies" 2>/dev/null) || fasttrack=0
followup=$(grep -c -i 'Follow-Up:' <<< "$bodies" 2>/dev/null) || followup=0
fasttrack=${fasttrack:-0}; followup=${followup:-0}
ft_pct=$(( fasttrack * 100 / total ))

# --- Pass 3: per-commit file lists -----------------------------------------
# feat/fix commits that also touch a test file => TDD signal.
feat_fix=0
feat_fix_tested=0
big_commits=0
current_is_featfix=0
current_has_test=0
current_files=0
flush() {
  if (( current_is_featfix )); then
    feat_fix=$((feat_fix + 1))
    (( current_has_test )) && feat_fix_tested=$((feat_fix_tested + 1))
  fi
  (( current_files > 20 )) && big_commits=$((big_commits + 1))
}
while IFS= read -r line; do
  case "$line" in
    $'\x1e'*)
      (( current_files > 0 || current_is_featfix )) && flush
      subj="${line#?}"
      current_is_featfix=0; current_has_test=0; current_files=0
      [[ "$subj" =~ ^(feat|fix)(\(|!|:) ]] && current_is_featfix=1
      ;;
    "" ) ;;
    *)
      current_files=$((current_files + 1))
      case "$line" in
        *test*|*spec*|*__tests__*|*.test.*|*.spec.*) current_has_test=1 ;;
      esac
      ;;
  esac
done < <(git log "${LOG_ARGS[@]}" --no-merges --name-only --pretty=format:$'\x1e%s' 2>/dev/null)
flush
tdd_pct=0
(( feat_fix > 0 )) && tdd_pct=$(( feat_fix_tested * 100 / feat_fix ))

# --- Other signals ----------------------------------------------------------
adr_count=$(find docs/adr -name '[0-9][0-9][0-9][0-9]-*.md' 2>/dev/null | wc -l | tr -d ' ')
debug_hits=0
if command -v grep >/dev/null; then
  debug_hits=$(git grep -I -l -E 'console\.(log|debug)|debugger;|pdb\.set_trace' -- \
    '*.js' '*.jsx' '*.ts' '*.tsx' '*.py' '*.rb' 2>/dev/null | wc -l | tr -d ' ')
fi

# --- Report -----------------------------------------------------------------
sig() { # $1=value $2=good_threshold $3=warn_threshold (higher=better)
  if (( $1 >= $2 )); then echo "${GREEN}[ok]${RESET}"
  elif (( $1 >= $3 )); then echo "${YELLOW}[warn]${RESET}"
  else echo "${RED}[low]${RESET}"; fi
}
sig_lo() { # lower=better
  if (( $1 <= $2 )); then echo "${GREEN}[ok]${RESET}"
  elif (( $1 <= $3 )); then echo "${YELLOW}[warn]${RESET}"
  else echo "${RED}[high]${RESET}"; fi
}

echo
echo "${BOLD}=== Framework adherence metrics ===${RESET}"
echo "Range: $RANGE_DESC   ($total non-merge commits)"
echo "------------------------------------------------------------"
printf "  %s Conventional Commits      %d%% (%d/%d)\n"        "$(sig "$conv_pct" 95 80)" "$conv_pct" "$conv_ok" "$total"
if (( feat_fix == 0 )); then tdd_sig="[i]  "; else tdd_sig="$(sig "$tdd_pct" 80 50)"; fi
printf "  %s feat/fix with a test      %d%% (%d/%d)\n"        "$tdd_sig" "$tdd_pct" "$feat_fix_tested" "$feat_fix"
printf "  %s Fast-track ratio          %d%% (%d commits)\n"   "$(sig_lo "$ft_pct" 25 45)" "$ft_pct" "$fasttrack"
printf "  %s Large commits (>20 files) %d\n"                  "$(sig_lo "$big_commits" 1 4)" "$big_commits"
printf "  %s Debug leftovers in HEAD   %d file(s)\n"          "$(sig_lo "$debug_hits" 0 0)" "$debug_hits"
echo   "  [i]  Fast-Track trailers      $fasttrack    Follow-Up trailers $followup"
echo   "  [i]  ADRs on record           $adr_count"
echo "------------------------------------------------------------"

warnflags=0
(( conv_pct < 80 ))    && { echo "${YELLOW}!${RESET} Low Conventional Commits — commit-msg hook may not be installed or is bypassed."; warnflags=1; }
(( feat_fix > 0 && tdd_pct < 50 )) && { echo "${YELLOW}!${RESET} Many feat/fix commits ship no test — /tdd discipline is slipping."; warnflags=1; }
(( ft_pct > 45 ))      && { echo "${YELLOW}!${RESET} Fast-track dominates — the light lane may be used to dodge process (ADR-0003)."; warnflags=1; }
(( fasttrack > followup )) && { echo "${YELLOW}!${RESET} Fast-track commits outnumber Follow-Up trailers — deferred debt is going unrecorded."; warnflags=1; }
(( debug_hits > 0 ))   && { echo "${YELLOW}!${RESET} Debug leftovers committed — pre-commit hook may not be installed or was bypassed."; warnflags=1; }
(( warnflags == 0 ))   && echo "${GREEN}All adherence signals within healthy range.${RESET}"
echo
echo "This is a report, not a gate. Investigate warnings; they indicate process drift."
exit 0
