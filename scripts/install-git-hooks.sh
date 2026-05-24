#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if [[ ! -d .git ]]; then
  echo "Not a git repo. Run scripts/init-project.sh first." >&2
  exit 1
fi

git config core.hooksPath .githooks
chmod +x .githooks/* 2>/dev/null || true

echo "[+] core.hooksPath set to .githooks"
echo "[+] Active hooks:"
for f in .githooks/*; do
  [[ -f "$f" ]] && echo "    - $(basename "$f")"
done
echo
echo "To bypass in an emergency: git commit --no-verify (document why in the commit message)."
