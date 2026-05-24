#!/usr/bin/env bash
# Initialize a new project from the Karpathy x Matt Pocock webapp template.
# Mirror of init-project.ps1 for Linux/macOS.
#
# Usage:  bash ./scripts/init-project.sh [--force]

set -euo pipefail

FORCE=0
if [[ "${1:-}" == "--force" ]]; then FORCE=1; fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo
echo "=== Karpathy x Matt Pocock webapp template - init ==="
echo

if [[ -f CONTEXT.md && $FORCE -eq 0 ]]; then
  echo "CONTEXT.md already exists - this repo looks initialized." >&2
  echo "Re-run with --force to re-initialize." >&2
  exit 1
fi

read -rp "Project name (kebab-case, e.g. my-saas-app): " PROJECT_NAME
[[ -n "$PROJECT_NAME" ]] || { echo "Project name is required." >&2; exit 1; }
[[ "$PROJECT_NAME" =~ ^[a-z][a-z0-9-]*$ ]] || { echo "Must be kebab-case." >&2; exit 1; }

read -rp "One-line purpose: " ONE_LINER
[[ -n "$ONE_LINER" ]] || { echo "Purpose required." >&2; exit 1; }

read -rp "Primary maintainer (name or GitHub handle): " AUTHOR

# Replace placeholders
for f in README.md README.vi.md CLAUDE.md; do
  if [[ -f "$f" ]]; then
    # Use a different delimiter than / since URLs contain /
    sed -i.bak \
      -e "s|<project-name>|${PROJECT_NAME}|g" \
      -e "s|<this-template-url>|https://github.com/<your-org>/${PROJECT_NAME}|g" \
      "$f"
    rm -f "${f}.bak"
  fi
done

# CONTEXT.md from template
[[ -f CONTEXT.md.template ]] || { echo "CONTEXT.md.template missing." >&2; exit 1; }
sed \
  -e "s|<project-name>|${PROJECT_NAME}|g" \
  -e "s|_What problem does this webapp solve, for whom?_|_${ONE_LINER}_|g" \
  CONTEXT.md.template > CONTEXT.md

echo "  [+] Created CONTEXT.md"

# Verify design canon files exist (per ADR-0002)
missing=()
[[ -f docs/design/design-doc.html ]] || missing+=("docs/design/design-doc.html")
[[ -f docs/design/prototype.html ]]  || missing+=("docs/design/prototype.html")
if (( ${#missing[@]} > 0 )); then
  echo
  echo "  [!] Design canon files missing:"
  for f in "${missing[@]}"; do echo "       - $f"; done
  echo "      Per ADR-0002, you MUST author these two files before /grill-with-docs."
  echo "      See docs/design/README.md and docs/design/*.example.html."
  echo
fi

# Reset git
if [[ -d .git ]]; then
  echo "  [.] Resetting git history..."
  rm -rf .git
fi

git init -q -b main
git add .
git commit -q -m "$(cat <<EOF
chore: initialize ${PROJECT_NAME} from karpathy-pocock template

${ONE_LINER}

Framework: karpathy-pocock-v1
Skills: see skills-lock.json
Constitution: CLAUDE.md
Domain: CONTEXT.md
First ADR: docs/adr/0001-adopt-karpathy-pocock-framework.md
EOF
)"

echo "  [+] Initial commit created on branch 'main'"
echo
echo "=== Done. Next steps: ==="
echo "  1. bash ./scripts/install-git-hooks.sh"
echo "  2. bash ./scripts/setup-github-labels.sh   # if using GitHub Issues"
echo "  3. Open Claude Code and run:  /grill-with-docs"
echo
echo "Read docs/playbook/01-khoi-tao-du-an.md for the full onboarding flow."
echo
