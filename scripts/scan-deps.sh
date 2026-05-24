#!/usr/bin/env bash
# scan-deps — dependency / supply-chain vulnerability scan.
#
# WHY (see docs/adr/0007-dependency-scanning.md):
# v1 had no dependency scanning at all — no audit in CI, no Dependabot. For an
# AI-agent workflow where agents add packages, an unscanned dependency tree is a
# real supply-chain gap.
#
# Detects the project's package manager(s) and runs the matching audit tool.
# Reads `deps_fail_on` from verify.config (critical|high|moderate|low; default high).
#
# Usage:  bash scripts/scan-deps.sh
#
# Exit codes:
#   0 - clean, or nothing to scan, or the audit tool is unavailable (warned)
#   1 - vulnerabilities found at or above the fail threshold

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
RED=$'\e[31m'; YELLOW=$'\e[33m'; GREEN=$'\e[32m'; BOLD=$'\e[1m'; RESET=$'\e[0m'

warn() { echo "${YELLOW}[warn]${RESET} $*"; }

# Fail threshold from verify.config
LEVEL="high"
if [[ -f verify.config ]]; then
  v="$(grep -E '^deps_fail_on=' verify.config 2>/dev/null | head -1 | cut -d= -f2 | tr -d ' \r')"
  [[ -n "$v" ]] && LEVEL="$v"
fi

echo "${BOLD}=== Dependency / supply-chain scan ===${RESET}"
echo "Fail threshold: $LEVEL"
echo

failed=0
scanned=0

# --- Node / npm ------------------------------------------------------------
if [[ -f package.json ]]; then
  scanned=1
  if [[ ! -f package-lock.json && ! -f npm-shrinkwrap.json ]]; then
    warn "package.json present but no package-lock.json — run 'npm install' to generate one (npm audit needs a lockfile). Skipped."
  elif command -v npm >/dev/null 2>&1; then
    echo "${BOLD}[npm]${RESET} npm audit --audit-level=$LEVEL"
    if npm audit --audit-level="$LEVEL"; then
      echo "${GREEN}[npm] clean (< $LEVEL)${RESET}"
    else
      echo "${RED}[npm] vulnerabilities at or above '$LEVEL'${RESET}"
      failed=1
    fi
  else
    warn "package.json present but 'npm' is not installed — npm audit skipped."
  fi
  echo
fi

# --- Python ----------------------------------------------------------------
if [[ -f requirements.txt || -f pyproject.toml || -f Pipfile ]]; then
  scanned=1
  if command -v pip-audit >/dev/null 2>&1; then
    echo "${BOLD}[pip]${RESET} pip-audit"
    if pip-audit; then
      echo "${GREEN}[pip] clean${RESET}"
    else
      echo "${RED}[pip] vulnerabilities found${RESET}"
      failed=1
    fi
  else
    warn "Python manifest present but 'pip-audit' is not installed (pip install pip-audit) — skipped."
  fi
  echo
fi

# --- Rust / cargo ----------------------------------------------------------
if [[ -f Cargo.toml ]]; then
  scanned=1
  if [[ ! -f Cargo.lock ]]; then
    warn "Cargo.toml present but no Cargo.lock — cargo audit needs a lockfile. Skipped."
  elif cargo audit --version >/dev/null 2>&1; then
    echo "${BOLD}[cargo]${RESET} cargo audit"
    if cargo audit; then
      echo "${GREEN}[cargo] clean${RESET}"
    else
      echo "${RED}[cargo] vulnerabilities found${RESET}"
      failed=1
    fi
  else
    warn "Cargo.toml present but 'cargo audit' is not installed (cargo install cargo-audit) — skipped."
  fi
  echo
fi

# --- Go --------------------------------------------------------------------
if [[ -f go.mod ]]; then
  scanned=1
  if command -v govulncheck >/dev/null 2>&1; then
    echo "${BOLD}[go]${RESET} govulncheck ./..."
    if govulncheck ./...; then
      echo "${GREEN}[go] clean${RESET}"
    else
      echo "${RED}[go] vulnerabilities found${RESET}"
      failed=1
    fi
  else
    warn "go.mod present but 'govulncheck' is not installed (go install golang.org/x/vuln/cmd/govulncheck@latest) — skipped."
  fi
  echo
fi

# --- Verdict ---------------------------------------------------------------
if (( scanned == 0 )); then
  echo "[i] No dependency manifest found (package.json / pyproject.toml / Cargo.toml / go.mod) — nothing to scan."
  exit 0
fi
if (( failed > 0 )); then
  echo "${RED}${BOLD}[FAIL]${RESET} dependency vulnerabilities at or above '$LEVEL'."
  echo "       Update the offending package(s), or lower deps_fail_on in verify.config with a recorded reason."
  exit 1
fi
echo "${GREEN}${BOLD}[PASS]${RESET} no dependency vulnerabilities at or above '$LEVEL'."
exit 0
