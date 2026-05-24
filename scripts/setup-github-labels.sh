#!/usr/bin/env bash
# Sync GitHub labels from .github/labels.yml via gh CLI.
# Usage: bash scripts/setup-github-labels.sh [--prune]
set -euo pipefail

PRUNE=0
[[ "${1:-}" == "--prune" ]] && PRUNE=1

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LABELS="$REPO_ROOT/.github/labels.yml"

command -v gh >/dev/null 2>&1 || { echo "gh CLI not found." >&2; exit 1; }
[[ -f "$LABELS" ]] || { echo "labels.yml missing." >&2; exit 1; }

# Parse minimal yaml (name/color/description triples)
mapfile -t lines < "$LABELS"
declared_names=()

apply() {
  local name="$1" color="$2" desc="$3"
  declared_names+=("$name")
  if gh label list --json name | grep -q "\"name\":\"$name\""; then
    gh label edit "$name" --color "$color" --description "$desc" >/dev/null
    echo "  [~] updated  $name"
  else
    gh label create "$name" --color "$color" --description "$desc" >/dev/null
    echo "  [+] created  $name"
  fi
}

name="" color="" desc=""
flush() {
  if [[ -n "$name" ]]; then apply "$name" "$color" "$desc"; fi
  name=""; color=""; desc=""
}

for line in "${lines[@]}"; do
  if [[ "$line" =~ ^[[:space:]]*-[[:space:]]*name:[[:space:]]*\"?([^\"]+)\"?[[:space:]]*$ ]]; then
    flush
    name="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^[[:space:]]*color:[[:space:]]*\"?([0-9a-fA-F]{6})\"?[[:space:]]*$ ]]; then
    color="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^[[:space:]]*description:[[:space:]]*\"?(.*)\"?[[:space:]]*$ ]]; then
    desc="${BASH_REMATCH[1]}"
  fi
done
flush

if [[ $PRUNE -eq 1 ]]; then
  while IFS= read -r existing; do
    keep=0
    for d in "${declared_names[@]}"; do [[ "$d" == "$existing" ]] && keep=1 && break; done
    if [[ $keep -eq 0 ]]; then
      gh label delete "$existing" --yes >/dev/null
      echo "  [-] deleted  $existing"
    fi
  done < <(gh label list --json name --jq '.[].name')
fi

echo
echo "[+] Labels synced."
