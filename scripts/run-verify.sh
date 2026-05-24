#!/usr/bin/env bash
# Run the project verification gate declared in verify.config.
#
# This is the REAL gate (see docs/adr/0004-enforcement-hardening.md). It is
# called by developers locally and by .github/workflows/verify.yml in CI.
#
# Usage:  bash scripts/run-verify.sh
#
# Exit codes:
#   0 - all configured checks passed (or none configured yet)
#   1 - a configured check failed
#   2 - verify.config missing

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
CONFIG="$REPO_ROOT/verify.config"

RED=$'\e[31m'; YELLOW=$'\e[33m'; GREEN=$'\e[32m'; BOLD=$'\e[1m'; RESET=$'\e[0m'
IS_CI="${CI:-false}"

warn() {
  if [[ "$IS_CI" == "true" ]]; then echo "::warning::$*"; else echo "${YELLOW}[warn]${RESET} $*"; fi
}

if [[ ! -f "$CONFIG" ]]; then
  echo "${RED}[blocked]${RESET} verify.config not found at repo root."
  echo "          This file declares your test/lint/build commands. See the template copy."
  exit 2
fi

# --- Parse verify.config (KEY=value, '#' comments) -------------------------
declare -A CFG
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%$'\r'}"
  [[ -z "$line" || "${line:0:1}" == "#" ]] && continue
  [[ "$line" != *"="* ]] && continue
  key="${line%%=*}"
  val="${line#*=}"
  # trim surrounding whitespace from key
  key="${key#"${key%%[![:space:]]*}"}"
  key="${key%"${key##*[![:space:]]}"}"
  CFG["$key"]="$val"
done < "$CONFIG"

configured="${CFG[configured]:-false}"
test_cmd="${CFG[test]:-}"

echo "${BOLD}=== Project verify gate ===${RESET}"
echo

if [[ "$configured" != "true" || -z "$test_cmd" ]]; then
  warn "verify.config is not fully configured — the verify gate is NOT enforcing tests."
  warn "Fill in verify.config (at minimum the 'test' slot). Tracked as tech debt; see ADR-0004."
  echo
fi

# --- Run each configured step ---------------------------------------------
run_step() {
  local name="$1" cmd="${2:-}"
  if [[ -z "$cmd" ]]; then
    echo "${YELLOW}[skip]${RESET} ${name} — not configured"
    return 0
  fi
  echo "${BOLD}[run ]${RESET} ${name}: ${cmd}"
  if bash -c "$cmd"; then
    echo "${GREEN}[pass]${RESET} ${name}"
    echo
    return 0
  fi
  echo "${RED}[fail]${RESET} ${name}"
  echo
  return 1
}

fails=0
run_step "setup"     "${CFG[setup]:-}"     || fails=$((fails + 1))
run_step "lint"      "${CFG[lint]:-}"      || fails=$((fails + 1))
run_step "typecheck" "${CFG[typecheck]:-}" || fails=$((fails + 1))
run_step "test"      "${CFG[test]:-}"      || fails=$((fails + 1))
run_step "build"     "${CFG[build]:-}"     || fails=$((fails + 1))

echo "------------------------------------------------------------"
if (( fails > 0 )); then
  echo "${RED}${BOLD}[FAIL]${RESET} ${fails} verify step(s) failed."
  exit 1
fi
echo "${GREEN}${BOLD}[PASS]${RESET} project verify gate."
exit 0
